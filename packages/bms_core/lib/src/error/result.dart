import 'app_exception.dart';
import 'failure.dart';

/// Minimal success/failure union returned by repositories and use cases.
sealed class Result<T> {
  const Result();

  const factory Result.ok(T value) = Ok<T>;
  const factory Result.err(Failure failure) = Err<T>;

  bool get isOk => this is Ok<T>;
  bool get isErr => this is Err<T>;

  T? get valueOrNull => switch (this) {
        Ok<T>(:final value) => value,
        Err<T>() => null,
      };

  Failure? get failureOrNull => switch (this) {
        Ok<T>() => null,
        Err<T>(:final failure) => failure,
      };

  R fold<R>(R Function(Failure failure) onErr, R Function(T value) onOk) => switch (this) {
        Ok<T>(:final value) => onOk(value),
        Err<T>(:final failure) => onErr(failure),
      };

  Result<R> map<R>(R Function(T value) transform) => switch (this) {
        Ok<T>(:final value) => Result.ok(transform(value)),
        Err<T>(:final failure) => Result.err(failure),
      };

  /// Runs [body] and converts thrown [AppException]s into [Err].
  static Future<Result<T>> guard<T>(Future<T> Function() body) async {
    try {
      return Result.ok(await body());
    } on AppException catch (e) {
      return Result.err(failureFromException(e));
    } catch (e) {
      return Result.err(UnexpectedFailure(e.toString()));
    }
  }
}

final class Ok<T> extends Result<T> {
  const Ok(this.value);
  final T value;
}

final class Err<T> extends Result<T> {
  const Err(this.failure);
  final Failure failure;
}

/// Maps data-layer exceptions to presentation-safe failures.
Failure failureFromException(AppException e) => switch (e) {
      NetworkException() => const NetworkFailure(),
      ServerException(:final statusCode) => ServerFailure(e.message, statusCode),
      UnauthorizedException() => const UnauthorizedFailure(),
      ForbiddenException() => const ForbiddenFailure(),
      NotFoundException() => NotFoundFailure(e.message),
      ValidationException(:final fieldErrors) => ValidationFailure(e.message, fieldErrors: fieldErrors),
      ConflictException() => ConflictFailure(e.message),
      CacheException() => UnexpectedFailure(e.message),
    };
