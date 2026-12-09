import 'package:equatable/equatable.dart';

/// A business-level failure surfaced to the presentation layer.
///
/// Data sources throw [AppException]s; repositories translate them into
/// [Failure]s wrapped in a `Result` so blocs never deal with raw exceptions.
sealed class Failure extends Equatable {
  const Failure(this.message);

  /// Human readable message that is safe to show in the UI.
  final String message;

  @override
  List<Object?> get props => [runtimeType, message];
}

/// Device has no connectivity or the request timed out.
final class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'You are offline. Check your connection and try again.']);
}

/// Server returned a 5xx or an unexpected payload.
final class ServerFailure extends Failure {
  const ServerFailure([super.message = 'Something went wrong on our side. Please try again.', this.statusCode]);
  final int? statusCode;
  @override
  List<Object?> get props => [...super.props, statusCode];
}

/// Session missing/expired (401).
final class UnauthorizedFailure extends Failure {
  const UnauthorizedFailure([super.message = 'Your session has expired. Please sign in again.']);
}

/// Authenticated but not allowed (403) — e.g. role mismatch.
/// Non-final so packages can add specific forbidden cases (e.g. role refused).
class ForbiddenFailure extends Failure {
  const ForbiddenFailure([super.message = 'You do not have access to this.']);
}

/// Resource does not exist (404).
final class NotFoundFailure extends Failure {
  const NotFoundFailure([super.message = 'We could not find that.']);
}

/// Input rejected by client- or server-side validation (400/422).
final class ValidationFailure extends Failure {
  const ValidationFailure(super.message, {this.fieldErrors = const {}});
  final Map<String, String> fieldErrors;
  @override
  List<Object?> get props => [...super.props, fieldErrors];
}

/// Business rule conflict (409) — e.g. work order already assigned.
final class ConflictFailure extends Failure {
  const ConflictFailure(super.message);
}

/// Anything else.
final class UnexpectedFailure extends Failure {
  const UnexpectedFailure([super.message = 'Unexpected error.']);
}
