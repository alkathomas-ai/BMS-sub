import 'package:freezed_annotation/freezed_annotation.dart';

part 'telemetry.freezed.dart';
part 'telemetry.g.dart';

/// One BMS telemetry frame for a pack in a bay (or on a vehicle).
@freezed
abstract class PackTelemetry with _$PackTelemetry {
  const factory PackTelemetry({
    required String packId,
    required DateTime at,
    required int soc,
    required double voltage,
    required double currentA,
    required double tempC,
    required int soh,
    @Default(false) bool charging,
    String? stationId,
    String? cabinetId,
    int? bayNumber,
    String? faultCode,
  }) = _PackTelemetry;

  factory PackTelemetry.fromJson(Map<String, dynamic> json) => _$PackTelemetryFromJson(json);
}

@JsonEnum(fieldRename: FieldRename.snake)
enum DeviceLinkState { online, offline }

/// Station controller heartbeat / connectivity.
@freezed
abstract class DeviceHeartbeat with _$DeviceHeartbeat {
  const factory DeviceHeartbeat({
    required String stationId,
    required DateTime at,
    required DeviceLinkState state,
  }) = _DeviceHeartbeat;

  factory DeviceHeartbeat.fromJson(Map<String, dynamic> json) => _$DeviceHeartbeatFromJson(json);
}
