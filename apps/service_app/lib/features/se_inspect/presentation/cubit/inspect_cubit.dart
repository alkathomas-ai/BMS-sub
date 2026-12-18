import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Inspection verdicts (spec §7.2).
enum Verdict {
  ok('Back in service'),
  maintenance('Send to workshop'),
  damaged('Scrap pack')
  ;

  const Verdict(this.label);
  final String label;
}

/// A pack metric tile: label, value, out of range.
class PackMetric extends Equatable {
  const PackMetric(this.label, this.value, {this.bad = false});
  final String label;
  final String value;
  final bool bad;

  @override
  List<Object?> get props => [label, value, bad];
}

class InspectState extends Equatable {
  const InspectState({
    this.packId = 'PK-1987',
    this.make = 'Exicom',
    this.where = 'Station1 · C1 · Bay 4',
    this.soh = 71,
    this.metrics = defaultMetrics,
    this.fault = 'BMS_E12',
    this.faultTitle = 'Cell over-temperature',
    this.verdict = Verdict.maintenance,
    this.photos = 0,
    this.recorded = false,
  });

  static const defaultMetrics = [
    PackMetric('SOC', '72%'),
    PackMetric('SOH', '71%'),
    PackMetric('Voltage', '51.8 V'),
    PackMetric('Current', '0.0 A'),
    PackMetric('Max cell', '61 °C', bad: true),
    PackMetric('Cell delta', '85 mV', bad: true),
    PackMetric('Insulation', '>500 MΩ'),
    PackMetric('Cycles', '812'),
  ];

  /// Per-cell temperatures in °C (16 cells; cell 7 is the hot one).
  static const cellTemps = [33, 34, 36, 35, 38, 44, 61, 41, 34, 37, 39, 36, 32, 33, 35, 34];

  final String packId;
  final String make;
  final String where;
  final int soh;
  final List<PackMetric> metrics;
  final String? fault;
  final String faultTitle;
  final Verdict verdict;
  final int photos;
  final bool recorded;

  /// A verdict other than OK flags the pack for the Inventory Manager.
  bool get flagsPack => verdict != Verdict.ok;

  InspectState copyWith({Verdict? verdict, int? photos, bool? recorded}) => InspectState(
    packId: packId,
    make: make,
    where: where,
    soh: soh,
    metrics: metrics,
    fault: fault,
    faultTitle: faultTitle,
    verdict: verdict ?? this.verdict,
    photos: photos ?? this.photos,
    recorded: recorded ?? this.recorded,
  );

  @override
  List<Object?> get props => [packId, verdict, photos, recorded];
}

/// SE 04 Battery inspection (local form; inspections are not part of the
/// shared backend yet).
class InspectCubit extends Cubit<InspectState> {
  InspectCubit() : super(const InspectState());

  void setVerdict(Verdict v) => emit(state.copyWith(verdict: v));
  void addPhoto() => emit(state.copyWith(photos: (state.photos + 1).clamp(0, 2)));
  void record() => emit(state.copyWith(recorded: true));
}
