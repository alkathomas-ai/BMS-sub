import 'dart:math' as math;

/// Exponential backoff with jitter for reconnecting transports.
class ReconnectPolicy {
  const ReconnectPolicy({
    this.initial = const Duration(seconds: 1),
    this.max = const Duration(seconds: 30),
    this.multiplier = 2,
    this.jitter = 0.2,
  });

  final Duration initial;
  final Duration max;
  final double multiplier;

  /// ± fraction applied to each delay.
  final double jitter;

  Duration delayFor(int attempt, [math.Random? random]) {
    final base = initial.inMilliseconds * math.pow(multiplier, attempt);
    final capped = math.min(base, max.inMilliseconds.toDouble());
    final r = random ?? math.Random();
    final factor = 1 + (r.nextDouble() * 2 - 1) * jitter;
    return Duration(milliseconds: (capped * factor).round());
  }
}
