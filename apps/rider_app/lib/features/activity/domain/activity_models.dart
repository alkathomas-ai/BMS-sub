import 'package:equatable/equatable.dart';

import '../../../core/json.dart';

enum ImpactPeriod {
  day('Day'),
  week('Week'),
  month('Month')
  ;

  const ImpactPeriod(this.label);
  final String label;
}

enum ActivityKind {
  swap('Swaps'),
  reservation('Reservations'),
  charging('Charging')
  ;

  const ActivityKind(this.label);
  final String label;
}

class ImpactStats extends Equatable {
  const ImpactStats({
    required this.period,
    required this.co2TotalKg,
    required this.co2ThisMonthKg,
    required this.bars,
    required this.barLabels,
    required this.nextMilestoneKg,
    required this.totalSwaps,
    required this.swapsThisMonth,
  });

  factory ImpactStats.fromJson(Json j) => ImpactStats(
    period: j.enumOf('period', ImpactPeriod.values, ImpactPeriod.week),
    co2TotalKg: j.dbl('co2TotalKg'),
    co2ThisMonthKg: j.dbl('co2ThisMonthKg'),
    bars: ((j['bars'] as List<dynamic>?) ?? const []).map((e) => (e as num).toDouble()).toList(),
    barLabels: ((j['barLabels'] as List<dynamic>?) ?? const []).cast<String>(),
    nextMilestoneKg: j.dbl('nextMilestoneKg'),
    totalSwaps: j.integer('totalSwaps'),
    swapsThisMonth: j.integer('swapsThisMonth'),
  );

  final ImpactPeriod period;
  final double co2TotalKg;
  final double co2ThisMonthKg;

  /// Relative bar heights 0–1 for the chart.
  final List<double> bars;
  final List<String> barLabels;
  final double nextMilestoneKg;
  final int totalSwaps;
  final int swapsThisMonth;

  int get highlightIndex {
    var best = 0;
    for (var i = 1; i < bars.length; i++) {
      if (bars[i] > bars[best]) best = i;
    }
    return best;
  }

  double get toMilestoneKg => (nextMilestoneKg - co2TotalKg).clamp(0, double.infinity);
  double get milestoneProgress => nextMilestoneKg == 0 ? 0 : (co2TotalKg / nextMilestoneKg).clamp(0, 1);

  @override
  List<Object?> get props => [period, co2TotalKg, co2ThisMonthKg, bars, nextMilestoneKg, totalSwaps, swapsThisMonth];
}

class ActivityEntry extends Equatable {
  const ActivityEntry({
    required this.id,
    required this.kind,
    required this.stationName,
    required this.at,
    this.tag,
    this.detail,
    this.hasInvoice = true,
  });

  factory ActivityEntry.fromJson(Json j) => ActivityEntry(
    id: j.str('id'),
    kind: j.enumOf('kind', ActivityKind.values, ActivityKind.swap),
    stationName: j.str('stationName'),
    at: j.date('at'),
    tag: j.strOrNull('tag'),
    detail: j.strOrNull('detail'),
    hasInvoice: j.flag('hasInvoice', true),
  );

  final String id;
  final ActivityKind kind;
  final String stationName;
  final DateTime at;

  /// "walk-in" / "reserved" / "no-show"…
  final String? tag;
  final String? detail;
  final bool hasInvoice;

  @override
  List<Object?> get props => [id, kind, stationName, at, tag, detail, hasInvoice];
}
