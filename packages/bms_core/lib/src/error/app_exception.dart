/// Exceptions thrown by data sources. Repositories map these to `Failure`s.
sealed class AppException implements Exception {
  const AppException(this.message);
  final String message;
  @override
  String toString() => '$runtimeType: $message';
}

final class NetworkException extends AppException {
  const NetworkException([super.message = 'Network unavailable']);
}

final class ServerException extends AppException {
  const ServerException(super.message, {this.statusCode});
  final int? statusCode;
}

final class UnauthorizedException extends AppException {
  const UnauthorizedException([super.message = 'Unauthorized']);
}

final class ForbiddenException extends AppException {
  const ForbiddenException([super.message = 'Forbidden']);
}

final class NotFoundException extends AppException {
  const NotFoundException([super.message = 'Not found']);
}

final class ValidationException extends AppException {
  const ValidationException(super.message, {this.fieldErrors = const {}});
  final Map<String, String> fieldErrors;
}

final class ConflictException extends AppException {
  const ConflictException(super.message);
}

final class CacheException extends AppException {
  const CacheException([super.message = 'Cache error']);
}
