import 'package:bms_core/bms_core.dart';

/// Latency + failure-injection hooks shared by the rider mock repositories.
///
/// ```dart
/// di<MockControl>().failNext('wallet.topUp');          // next top-up fails
/// di<MockControl>().failAlways(const NetworkFailure()); // simulate offline
/// ```
class MockControl {
  MockControl({this.latency = const Duration(milliseconds: 450)});

  Duration latency;
  final Map<String, Failure> _failNext = {};
  Failure? _failAll;

  /// Makes the next call of [op] (e.g. `stations.nearby`) fail with [failure].
  void failNext(String op, [Failure failure = const NetworkFailure()]) => _failNext[op] = failure;

  /// Makes every call fail until cleared with `failAlways(null)`.
  void failAlways(Failure? failure) => _failAll = failure;

  void reset() {
    _failNext.clear();
    _failAll = null;
  }

  Future<void> delay([double factor = 1]) async {
    if (latency > Duration.zero) await Future<void>.delayed(latency * factor);
  }

  Failure? _failureFor(String op) => _failNext.remove(op) ?? _failAll;

  /// Simulates a request: waits [latency], applies injected failures, then
  /// evaluates [body] (which may itself return a business failure).
  Future<Result<T>> run<T>(String op, Result<T> Function() body, {double latencyFactor = 1}) async {
    await delay(latencyFactor);
    final f = _failureFor(op);
    if (f != null) return Result.err(f);
    return body();
  }
}
