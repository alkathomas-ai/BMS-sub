import 'dart:math' as math;

import 'package:bms_models/bms_models.dart';

/// Pure helpers behind the Home dashboard (brief §3.1).
///
/// There is no history API, so the "today" series and the comparison with
/// yesterday are DERIVED deterministically from the current station figures
/// (seeded by the station ids). They are stable between rebuilds and add up
/// to the real totals, but they are not measured data.
abstract final class HomeMetrics {
  /// Stable 31-bit seed from the station ids (String.hashCode isn't stable
  /// across runs).
  static int seedOf(Iterable<Station> stations) {
    var h = 17;
    for (final s in stations) {
      for (final c in s.id.codeUnits) {
        h = (h * 31 + c) & 0x7fffffff;
      }
    }
    return h;
  }

  /// First hour shown on the swaps chart.
  static const firstHour = 6;

  /// Swaps per hour (or per 2-hour bucket once the day is long) from
  /// [firstHour] to now. DERIVED: a commute-shaped profile (morning and
  /// evening peaks) with a seeded wobble, scaled so the bars sum to [total].
  static SwapSeries swapsByHour({required int total, required DateTime now, required int seed}) {
    final lastHour = math.max(now.hour, firstHour);
    final hours = lastHour - firstHour + 1;
    final bucket = (hours / 9).ceil();
    final buckets = (hours / bucket).ceil();
    final rnd = math.Random(seed);
    double g(double h, double mu, double sd) => math.exp(-((h - mu) * (h - mu)) / (2 * sd * sd));
    final weights = <double>[
      for (var b = 0; b < buckets; b++)
        () {
          var w = 0.0;
          for (var k = 0; k < bucket; k++) {
            final h = (firstHour + b * bucket + k).toDouble();
            if (h > lastHour) break;
            w +=
                (0.6 + 2.2 * g(h, 9, 1.4) + 0.8 * g(h, 13, 2) + 1.8 * g(h, 18.5, 1.6)) *
                (0.85 + rnd.nextDouble() * 0.3);
          }
          return w;
        }(),
    ];
    final values = _apportion(total, weights);
    var peak = 0;
    for (var i = 1; i < values.length; i++) {
      if (values[i] > values[peak]) peak = i;
    }
    return SwapSeries(values: values, peakHour: firstHour + peak * bucket, bucketHours: bucket);
  }

  /// Largest-remainder rounding so the parts sum exactly to [total].
  static List<int> _apportion(int total, List<double> weights) {
    final sum = weights.fold<double>(0, (a, w) => a + w);
    if (total <= 0 || sum <= 0) return [for (final _ in weights) 0];
    final raw = [for (final w in weights) w / sum * total];
    final out = [for (final r in raw) r.floor()];
    var left = total - out.fold<int>(0, (a, v) => a + v);
    final order = List.generate(raw.length, (i) => i)..sort((a, b) => (raw[b] - out[b]).compareTo(raw[a] - out[a]));
    for (final i in order) {
      if (left <= 0) break;
      out[i]++;
      left--;
    }
    return out;
  }

  /// % change vs yesterday. DERIVED (no history): a seeded value in
  /// −8 … +18 %, stable for the same set of stations.
  static int changeVsYesterday(int seed) => seed % 27 - 8;

  /// "9 am", "12 pm", "6 pm".
  static String hourLabel(int h) {
    final h12 = h % 12 == 0 ? 12 : h % 12;
    return '$h12 ${h < 12 ? 'am' : 'pm'}';
  }

  /// The live work order Home shows: one actively being worked first, then
  /// the ones waiting on someone, newest first. Prefers my stations.
  static WorkOrder? featured(List<WorkOrder> live, Iterable<String> myStationIds) {
    if (live.isEmpty) return null;
    final ids = myStationIds.toSet();
    final mine = live.where((w) => ids.contains(w.asset.stationId)).toList();
    final pool = mine.isEmpty ? [...live] : mine;
    pool.sort((a, b) {
      final r = _rank(a.status).compareTo(_rank(b.status));
      return r != 0 ? r : b.createdAt.compareTo(a.createdAt);
    });
    return pool.first;
  }

  static int _rank(WorkOrderStatus s) => switch (s) {
    WorkOrderStatus.repairing => 0,
    WorkOrderStatus.onSite => 1,
    WorkOrderStatus.enRoute => 2,
    WorkOrderStatus.accepted => 3,
    WorkOrderStatus.escalated => 4,
    WorkOrderStatus.closed => 5,
    WorkOrderStatus.resolved => 6,
    WorkOrderStatus.onHold => 7,
    WorkOrderStatus.assigned => 8,
    WorkOrderStatus.reopened => 9,
    WorkOrderStatus.unassigned => 10,
    WorkOrderStatus.confirmed || WorkOrderStatus.cancelled => 11,
  };

  /// "GreenMile Fleet · Kochi": the organisation and the region; falls back
  /// to the stations' areas when no region is known.
  static String fleetLine({String? organisation, String? region, required List<Station> stations}) {
    String? place = region;
    if (place == null || place.isEmpty) {
      final areas = {for (final s in stations) s.area.split(' · ').last.trim()}..removeWhere((a) => a.isEmpty);
      if (areas.isNotEmpty) {
        final list = areas.toList();
        place = list.length <= 2 ? list.join(', ') : '${list.take(2).join(', ')} +${list.length - 2}';
      }
    }
    return [?organisation, ?place].join(' · ');
  }

  /// Packs in the bays of [stations] (offline ones count with their last
  /// known reading).
  static Iterable<Pack> packs(Iterable<Station> stations) => [
    for (final s in stations)
      for (final b in s.bays)
        if (b.pack != null && b.state != BayState.empty) b.pack!,
  ];

  /// Average state of health, or null with no packs.
  static int? avgHealth(Iterable<Station> stations) {
    final p = packs(stations).toList();
    if (p.isEmpty) return null;
    return (p.fold<int>(0, (a, x) => a + x.soh) / p.length).round();
  }

  /// Packs above [hotC] right now.
  static const hotC = 45.0;
  static int hotPacks(Iterable<Station> stations) => packs(stations).where((p) => p.tempC > hotC).length;

  static int percent(int part, int whole) => whole <= 0 ? 0 : (part * 100 / whole).round();
}

class SwapSeries {
  const SwapSeries({required this.values, required this.peakHour, required this.bucketHours});
  final List<int> values;
  final int peakHour;
  final int bucketHours;
}
