import 'package:freezed_annotation/freezed_annotation.dart';

part 'station.freezed.dart';
part 'station.g.dart';

@JsonEnum(fieldRename: FieldRename.snake)
enum StationMode { online, maintenance, offline }

/// Bay states as labelled in the designs.
@JsonEnum(fieldRename: FieldRename.snake)
enum BayState {
  ready('Ready'),
  charging('Charging'),
  reserved('Reserved'),
  faulted('Faulted'),
  empty('Empty')
  ;

  const BayState(this.label);
  final String label;
}

@JsonEnum(fieldRename: FieldRename.snake)
enum ChargerState {
  available('Available'),
  charging('Charging'),
  faulted('Faulted'),
  offline('Offline')
  ;

  const ChargerState(this.label);
  final String label;
}

/// A battery pack (e.g. `PK-127`, Exicom, 812 cycles).
@freezed
abstract class Pack with _$Pack {
  const factory Pack({
    required String id,
    @Default('Exicom') String make,
    required int soc,
    required double tempC,
    @Default(51.8) double voltage,
    @Default(100) int soh,
    @Default(0) int cycles,
  }) = _Pack;

  factory Pack.fromJson(Map<String, dynamic> json) => _$PackFromJson(json);
}

@freezed
abstract class Bay with _$Bay {
  const factory Bay({
    required String cabinetId,
    required int number,
    required BayState state,
    Pack? pack,
    @Default(false) bool lockedOut,
    @Default(false) bool doorOpen,
    String? workOrderId,
    String? faultCode,
    DateTime? faultSince,
    DateTime? holdUntil,
  }) = _Bay;

  const Bay._();

  factory Bay.fromJson(Map<String, dynamic> json) => _$BayFromJson(json);

  /// `C1 · Bay 4`
  String get label => '$cabinetId · Bay $number';
}

@freezed
abstract class Cabinet with _$Cabinet {
  const factory Cabinet({
    required String id,
    required String stationId,
    String? locationHint,
    @Default(true) bool online,
    @Default([]) List<Bay> bays,
  }) = _Cabinet;

  factory Cabinet.fromJson(Map<String, dynamic> json) => _$CabinetFromJson(json);
}

@freezed
abstract class ChargingSessionInfo with _$ChargingSessionInfo {
  const factory ChargingSessionInfo({
    required String vehicle,
    required int minutes,
    required int soc,
    required double powerKw,
  }) = _ChargingSessionInfo;

  factory ChargingSessionInfo.fromJson(Map<String, dynamic> json) => _$ChargingSessionInfoFromJson(json);
}

@freezed
abstract class Charger with _$Charger {
  const factory Charger({
    required String id,
    required String stationId,
    required String name,
    required String connector,
    required double powerKw,
    required ChargerState state,
    ChargingSessionInfo? session,
  }) = _Charger;

  factory Charger.fromJson(Map<String, dynamic> json) => _$ChargerFromJson(json);
}

@freezed
abstract class Station with _$Station {
  const factory Station({
    required String id,
    required String name,
    required String area,
    @Default(StationMode.online) StationMode mode,
    DateTime? lastHeartbeatAt,
    @Default([]) List<Cabinet> cabinets,
    @Default([]) List<Charger> chargers,
    @Default(0) int swapsToday,
    double? lat,
    double? lng,
  }) = _Station;

  const Station._();

  factory Station.fromJson(Map<String, dynamic> json) => _$StationFromJson(json);

  bool get isOnline => mode != StationMode.offline;
  Iterable<Bay> get bays => cabinets.expand((c) => c.bays);
  int countBays(BayState s) => bays.where((b) => b.state == s).length;
  int get ready => countBays(BayState.ready);
  int get charging => countBays(BayState.charging);
  int get faulted => countBays(BayState.faulted);
  int get empty => countBays(BayState.empty);

  Bay? bay(String cabinetId, int number) {
    for (final b in bays) {
      if (b.cabinetId == cabinetId && b.number == number) return b;
    }
    return null;
  }
}
