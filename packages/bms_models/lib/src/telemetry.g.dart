// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'telemetry.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_PackTelemetry _$PackTelemetryFromJson(Map<String, dynamic> json) =>
    _PackTelemetry(
      packId: json['packId'] as String,
      at: DateTime.parse(json['at'] as String),
      soc: (json['soc'] as num).toInt(),
      voltage: (json['voltage'] as num).toDouble(),
      currentA: (json['currentA'] as num).toDouble(),
      tempC: (json['tempC'] as num).toDouble(),
      soh: (json['soh'] as num).toInt(),
      charging: json['charging'] as bool? ?? false,
      stationId: json['stationId'] as String?,
      cabinetId: json['cabinetId'] as String?,
      bayNumber: (json['bayNumber'] as num?)?.toInt(),
      faultCode: json['faultCode'] as String?,
    );

Map<String, dynamic> _$PackTelemetryToJson(_PackTelemetry instance) =>
    <String, dynamic>{
      'packId': instance.packId,
      'at': instance.at.toIso8601String(),
      'soc': instance.soc,
      'voltage': instance.voltage,
      'currentA': instance.currentA,
      'tempC': instance.tempC,
      'soh': instance.soh,
      'charging': instance.charging,
      'stationId': ?instance.stationId,
      'cabinetId': ?instance.cabinetId,
      'bayNumber': ?instance.bayNumber,
      'faultCode': ?instance.faultCode,
    };

_DeviceHeartbeat _$DeviceHeartbeatFromJson(Map<String, dynamic> json) =>
    _DeviceHeartbeat(
      stationId: json['stationId'] as String,
      at: DateTime.parse(json['at'] as String),
      state: $enumDecode(_$DeviceLinkStateEnumMap, json['state']),
    );

Map<String, dynamic> _$DeviceHeartbeatToJson(_DeviceHeartbeat instance) =>
    <String, dynamic>{
      'stationId': instance.stationId,
      'at': instance.at.toIso8601String(),
      'state': _$DeviceLinkStateEnumMap[instance.state]!,
    };

const _$DeviceLinkStateEnumMap = {
  DeviceLinkState.online: 'online',
  DeviceLinkState.offline: 'offline',
};
