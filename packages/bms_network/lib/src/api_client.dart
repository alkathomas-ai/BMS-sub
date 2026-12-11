import 'package:bms_core/bms_core.dart';
import 'package:dio/dio.dart';

import 'api_config.dart';
import 'api_error_mapper.dart';
import 'auth_token_provider.dart';
import 'interceptors.dart';

/// Typed JSON HTTP client. Remote data sources depend on this, never on Dio
/// directly, so transport details stay in one place.
class ApiClient {
  ApiClient({
    required ApiConfig config,
    AuthTokenProvider? tokens,
    BmsLogger? logger,
    Dio? dio,
  }) : _dio =
           dio ??
           Dio(
             BaseOptions(
               baseUrl: config.baseUrl,
               connectTimeout: config.connectTimeout,
               receiveTimeout: config.receiveTimeout,
               contentType: Headers.jsonContentType,
             ),
           ) {
    _dio.interceptors.add(ClientHeadersInterceptor(config.appId));
    if (tokens != null) _dio.interceptors.add(AuthInterceptor(tokens, _dio));
    if (logger != null) _dio.interceptors.add(LoggingInterceptor(logger));
  }

  final Dio _dio;

  Future<Map<String, dynamic>> getJson(String path, {Map<String, Object?>? query}) =>
      _send(() => _dio.get<dynamic>(path, queryParameters: query));

  Future<List<dynamic>> getList(String path, {Map<String, Object?>? query}) async {
    final res = await _sendRaw(() => _dio.get<dynamic>(path, queryParameters: query));
    final data = _unwrap(res);
    if (data is List<dynamic>) return data;
    throw const ServerException('Expected a list');
  }

  Future<Map<String, dynamic>> postJson(String path, {Object? body}) =>
      _send(() => _dio.post<dynamic>(path, data: body));

  Future<Map<String, dynamic>> patchJson(String path, {Object? body}) =>
      _send(() => _dio.patch<dynamic>(path, data: body));

  Future<void> delete(String path) async => _sendRaw(() => _dio.delete<dynamic>(path));

  Future<Map<String, dynamic>> _send(Future<Response<dynamic>> Function() call) async {
    final data = _unwrap(await _sendRaw(call));
    if (data is Map<String, dynamic>) return data;
    throw const ServerException('Expected an object');
  }

  Future<Response<dynamic>> _sendRaw(Future<Response<dynamic>> Function() call) async {
    try {
      return await call();
    } on DioException catch (e) {
      throw mapDioException(e);
    }
  }

  /// Supports both bare payloads and the proposed `{"data": …}` envelope.
  Object? _unwrap(Response<dynamic> res) {
    final body = res.data;
    if (body is Map<String, dynamic> && body.containsKey('data')) return body['data'];
    return body;
  }
}
