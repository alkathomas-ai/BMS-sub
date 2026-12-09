import 'package:bms_core/bms_core.dart';
import 'package:dio/dio.dart';

/// Converts Dio errors into typed [AppException]s.
///
/// Expected error body (proposed contract, see docs/api_contracts.md):
/// `{"error": {"code": "WO_ALREADY_ASSIGNED", "message": "...", "fields": {"title": "Required"}}}`
AppException mapDioException(DioException e) {
  switch (e.type) {
    case DioExceptionType.connectionTimeout:
    case DioExceptionType.sendTimeout:
    case DioExceptionType.receiveTimeout:
    case DioExceptionType.transformTimeout:
    case DioExceptionType.connectionError:
      return const NetworkException();
    case DioExceptionType.cancel:
      return const NetworkException('Request cancelled');
    case DioExceptionType.badCertificate:
      return const NetworkException('Insecure connection');
    case DioExceptionType.badResponse:
    case DioExceptionType.unknown:
      break;
  }
  final status = e.response?.statusCode;
  final body = e.response?.data;
  var message = 'Request failed';
  var fields = <String, String>{};
  if (body is Map<String, dynamic> && body['error'] is Map<String, dynamic>) {
    final err = body['error'] as Map<String, dynamic>;
    message = (err['message'] as String?) ?? message;
    final f = err['fields'];
    if (f is Map<String, dynamic>) fields = f.map((k, v) => MapEntry(k, '$v'));
  }
  return switch (status) {
    400 || 422 => ValidationException(message, fieldErrors: fields),
    401 => const UnauthorizedException(),
    403 => ForbiddenException(message),
    404 => NotFoundException(message),
    409 => ConflictException(message),
    null => const NetworkException(),
    _ => ServerException(message, statusCode: status),
  };
}
