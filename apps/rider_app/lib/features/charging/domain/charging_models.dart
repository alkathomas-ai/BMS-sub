import 'package:equatable/equatable.dart';

import '../../../core/json.dart';

enum ChargingMode {
  normal('Normal charging', 'AC · 3.3 kW', 3.3),
  fast('Fast charging', 'DC · 15 kW', 15)
  ;

  const ChargingMode(this.title, this.sub, this.powerKw);
  final String title;
  final String sub;
  final double powerKw;
}

enum ChargingStatus { connected, charging, full, stopped }

class ChargingSession extends Equatable {
  const ChargingSession({
    required this.id,
    required this.stationId,
    required this.stationName,
    required this.chargerName,
    required this.connector,
    required this.mode,
    required this.soc,
    required this.energyAddedKwh,
    required this.timeToFull,
    required this.rangeAtFullKm,
    required this.notifyAtFull,
    required this.status,
    this.costInr = 0,
  });

  factory ChargingSession.fromJson(Json j) => ChargingSession(
    id: j.str('id'),
    stationId: j.str('stationId'),
    stationName: j.str('stationName'),
    chargerName: j.str('chargerName'),
    connector: j.str('connector'),
    mode: j.enumOf('mode', ChargingMode.values, ChargingMode.normal),
    soc: j.dbl('soc'),
    energyAddedKwh: j.dbl('energyAddedKwh'),
    timeToFull: Duration(minutes: j.integer('minutesToFull')),
    rangeAtFullKm: j.integer('rangeAtFullKm'),
    notifyAtFull: j.flag('notifyAtFull'),
    status: j.enumOf('status', ChargingStatus.values, ChargingStatus.charging),
    costInr: j.dbl('costInr'),
  );

  final String id;
  final String stationId;
  final String stationName;
  final String chargerName;
  final String connector;
  final ChargingMode mode;
  final double soc;
  final double energyAddedKwh;
  final Duration timeToFull;
  final int rangeAtFullKm;
  final bool notifyAtFull;
  final ChargingStatus status;
  final double costInr;

  String get statusLabel => switch (status) {
    ChargingStatus.connected => 'Connected',
    ChargingStatus.charging => mode == ChargingMode.fast ? 'Charging fast' : 'Charging normally',
    ChargingStatus.full => 'Fully charged',
    ChargingStatus.stopped => 'Stopped',
  };

  ChargingSession copyWith({
    ChargingMode? mode,
    double? soc,
    double? energyAddedKwh,
    Duration? timeToFull,
    bool? notifyAtFull,
    ChargingStatus? status,
    double? costInr,
  }) => ChargingSession(
    id: id,
    stationId: stationId,
    stationName: stationName,
    chargerName: chargerName,
    connector: connector,
    mode: mode ?? this.mode,
    soc: soc ?? this.soc,
    energyAddedKwh: energyAddedKwh ?? this.energyAddedKwh,
    timeToFull: timeToFull ?? this.timeToFull,
    rangeAtFullKm: rangeAtFullKm,
    notifyAtFull: notifyAtFull ?? this.notifyAtFull,
    status: status ?? this.status,
    costInr: costInr ?? this.costInr,
  );

  @override
  List<Object?> get props => [id, mode, soc, energyAddedKwh, timeToFull, notifyAtFull, status, costInr];
}
