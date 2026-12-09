import 'package:bms_core/bms_core.dart';
import 'package:dio/dio.dart';

import 'auth_token_provider.dart';

/// Adds `Authorization: Bearer …` and retries once after a token refresh on 401.
class AuthInterceptor extends QueuedInterceptor {
  AuthInterceptor(this._tokens, this._dio);

  final AuthTokenProvider _tokens;
  final Dio _dio;

  static const _retried = 'bms_retried';

  @override
  Future<void> onRequest(RequestOptions options, RequestInterceptorHandler handler) async {
    final token = await _tokens.accessToken();
    if (token != null) options.headers['Authorization'] = 'Bearer $token';
    handler.next(options);
  }

  @override
  Future<void> onError(DioException err, ErrorInterceptorHandler handler) async {
    final isAuthError = err.response?.statusCode == 401;
    if (!isAuthError || err.requestOptions.extra[_retried] == true) {
      if (isAuthError) await _tokens.onSessionExpired();
      return handler.next(err);
    }
    final fresh = await _tokens.refresh();
    if (fresh == null) {
      await _tokens.onSessionExpired();
      return handler.next(err);
    }
    final opts = err.requestOptions
      ..headers['Authorization'] = 'Bearer $fresh'
      ..extra[_retried] = true;
    try {
      handler.resolve(await _dio.fetch<dynamic>(opts));
    } on DioException catch (e) {
      handler.next(e);
    }
  }
}

/// Adds static client headers.
class ClientHeadersInterceptor extends Interceptor {
  ClientHeadersInterceptor(this.appId);
  final String appId;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    options.headers['X-BMS-App'] = appId;
    options.headers['Accept'] = 'application/json';
    handler.next(options);
  }
}

/// Request/response logging (never logs Authorization headers or bodies of auth calls).
class LoggingInterceptor extends Interceptor {
  LoggingInterceptor(this._log);
  final BmsLogger _log;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    _log.debug('→ ${options.method} ${options.path}');
    handler.next(options);
  }

  @override
  void onResponse(Response<dynamic> response, ResponseInterceptorHandler handler) {
    _log.debug('← ${response.statusCode} ${response.requestOptions.path}');
    handler.next(response);
  }

  @override
  void onError(DioException err, ErrorInterceptorHandler handler) {
    _log.warning('✕ ${err.response?.statusCode ?? err.type.name} ${err.requestOptions.path}');
    handler.next(err);
  }
}
