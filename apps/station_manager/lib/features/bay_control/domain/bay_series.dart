import 'dart:math' as math;

import 'package:bms_models/bms_models.dart';

// DERIVED DATA. The backend has no telemetry history, so every "today" series
// on the bay screen is a deterministic curve seeded by the pack id that ends
// at the live reading. Replace with real history once an endpoint exists.

/// Stable seed from a string (not `hashCode`, which can change between runs).
int _seed(String s) => s.codeUnits.fold(7, (a, c) => (a * 31 + c) & 0x7fffffff);

/// Start of "today" for the charts: 08:00 (07:00 for charge), or two hours
/// ago early in the morning so the chart is never empty.
DateTime _dayStart(DateTime now, int hour) {
  final start = DateTime(now.year, now.month, now.day, hour);
  final latest = now.subtract(const Duration(hours: 2));
  return start.isBefore(latest) ? start : latest;
}

/// Temperature today, rising to the pack's current temperature.
class TempSeries {
  const TempSeries({required this.points, required this.start});
  final List<double> points;
  final DateTime start;

  /// Rise since [start] in whole degrees.
  int get rise => (points.last - points.first).round();
}

TempSeries temperatureToday(Pack p, DateTime now, {int n = 13}) {
  final seed = _seed(p.id);
  final start = math.min(p.tempC, 28 + (seed % 10).toDouble());
  return TempSeries(
    start: _dayStart(now, 8),
    points: [
      for (var i = 0; i < n; i++)
        if (i == n - 1)
          p.tempC
        else
          start + (p.tempC - start) * math.pow(i / (n - 1), 1.8) + (((seed >> i) % 3) - 1) * 0.6,
    ],
  );
}

/// Charge today for a pack that is sitting charged (ready / reserved).
class ChargeToday {
  const ChargeToday({required this.points, required this.start, required this.fullSince});
  final List<double> points;
  final DateTime start;

  /// When the pack reached its current charge.
  final DateTime fullSince;
}

ChargeToday chargeToday(Pack p, DateTime now, {int n = 13}) {
  final seed = _seed(p.id);
  final start = _dayStart(now, 7);
  final span = now.difference(start).inMinutes;
  // Full 20–120 min ago, but never in the first half hour of the chart.
  final ago = math.min(20 + seed % 100, math.max(0, span - 30));
  final fullSince = now.subtract(Duration(minutes: ago));
  final from = math.min(p.soc, 15 + seed % 20).toDouble();
  final rampEnd = (span - ago) / span;
  return ChargeToday(
    start: start,
    fullSince: fullSince,
    points: [
      for (var i = 0; i < n; i++)
        () {
          final x = i / (n - 1);
          if (x >= rampEnd || rampEnd <= 0) return p.soc.toDouble();
          final f = x / rampEnd;
          return from + (p.soc - from) * (1 - math.pow(1 - f, 2));
        }(),
    ],
  );
}

/// Charging plan for a pack on charge.
///
/// Assumed rates: 1 % a minute up to 90 %, 0.5 % a minute above it (the
/// constant-voltage taper). The plug-in charge is seeded by the pack id.
class ChargePlan {
  const ChargePlan({
    required this.plugged,
    required this.fullAt,
    required this.minutesToReady,
    required this.minutesToFull,
    required this.points,
    required this.solidUntil,
  });

  final DateTime plugged;
  final DateTime fullAt;

  /// Minutes until 90 % ("swap-ready"); 0 when already there.
  final int minutesToReady;
  final int minutesToFull;

  /// Charge from [plugged] to [fullAt], evenly spaced.
  final List<double> points;

  /// Index of the last point at or before now (drawn solid; the rest dotted).
  final int solidUntil;

  static const swapReady = 90;
}

double _minutesBetween(double from, double to) {
  if (to <= from) return 0;
  const knee = ChargePlan.swapReady;
  final lo = math.max(0, math.min(to, knee) - from).toDouble();
  final hi = math.max(0, to - math.max(from, knee)).toDouble();
  return lo + hi * 2;
}

double _socAfter(double from, double minutes) {
  const knee = ChargePlan.swapReady;
  final toKnee = _minutesBetween(from, knee.toDouble());
  if (minutes <= toKnee) return from + minutes;
  final base = math.max(from, knee.toDouble());
  return math.min(100, base + (minutes - toKnee) / 2);
}

ChargePlan chargePlan(Pack p, DateTime now, {int n = 16}) {
  final seed = _seed(p.id);
  final soc = p.soc.toDouble();
  final startSoc = math.min(soc, 10 + (seed % 20).toDouble());
  final sincePlug = _minutesBetween(startSoc, soc);
  final toFull = _minutesBetween(soc, 100);
  final total = sincePlug + toFull;
  final plugged = now.subtract(Duration(minutes: sincePlug.round()));
  return ChargePlan(
    plugged: plugged,
    fullAt: now.add(Duration(minutes: toFull.round())),
    minutesToReady: _minutesBetween(soc, ChargePlan.swapReady.toDouble()).round(),
    minutesToFull: toFull.round(),
    points: [for (var i = 0; i < n; i++) total == 0 ? soc : _socAfter(startSoc, total * i / (n - 1))],
    solidUntil: total == 0 ? n - 1 : ((sincePlug / total) * (n - 1)).floor(),
  );
}
