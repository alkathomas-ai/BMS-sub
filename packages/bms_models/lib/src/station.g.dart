// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'station.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Pack _$PackFromJson(Map<String, dynamic> json) => _Pack(
  id: json['id'] as String,
  make: json['make'] as String? ?? 'Exicom',
  soc: (json['soc'] as num).toInt(),
  tempC: (json['tempC'] as num).toDouble(),
  voltage: (json['voltage'] as num?)?.toDouble() ?? 51.8,
  soh: (json['soh'] as num?)?.toInt() ?? 100,
  cycles: (json['cycles'] as num?)?.toInt() ?? 0,
);

Map<String, dynamic> _$PackToJson(_Pack instance) => <String, dynamic>{
  'id': instance.id,
  'make': instance.make,
  'soc': instance.soc,
  'tempC': instance.tempC,
  'voltage': instance.voltage,
  'soh': instance.soh,
  'cycles': instance.cycles,
};

_Bay _$BayFromJson(Map<String, dynamic> json) => _Bay(
  cabinetId: json['cabinetId'] as String,
  number: (json['number'] as num).toInt(),
  state: $enumDecode(_$BayStateEnumMap, json['state']),
  pack: json['pack'] == null
      ? null
      : Pack.fromJson(json['pack'] as Map<String, dynamic>),
  lockedOut: json['lockedOut'] as bool? ?? false,
  doorOpen: json['doorOpen'] as bool? ?? false,
  workOrderId: json['workOrderId'] as String?,
  faultCode: json['faultCode'] as String?,
  faultSince: json['faultSince'] == null
      ? null
      : DateTime.parse(json['faultSince'] as String),
  holdUntil: json['holdUntil'] == null
      ? null
      : DateTime.parse(json['holdUntil'] as String),
);

Map<String, dynamic> _$BayToJson(_Bay instance) => <String, dynamic>{
  'cabinetId': instance.cabinetId,
  'number': instance.number,
  'state': _$BayStateEnumMap[instance.state]!,
  'pack': ?instance.pack?.toJson(),
  'lockedOut': instance.lockedOut,
  'doorOpen': instance.doorOpen,
  'workOrderId': ?instance.workOrderId,
  'faultCode': ?instance.faultCode,
  'faultSince': ?instance.faultSince?.toIso8601String(),
  'holdUntil': ?instance.holdUntil?.toIso8601String(),
};

const _$BayStateEnumMap = {
  BayState.ready: 'ready',
  BayState.charging: 'charging',
  BayState.reserved: 'reserved',
  BayState.faulted: 'faulted',
  BayState.empty: 'empty',
};

_Cabinet _$CabinetFromJson(Map<String, dynamic> json) => _Cabinet(
  id: json['id'] as String,
  stationId: json['stationId'] as String,
  locationHint: json['locationHint'] as String?,
  online: json['online'] as bool? ?? true,
  bays:
      (json['bays'] as List<dynamic>?)
          ?.map((e) => Bay.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$CabinetToJson(_Cabinet instance) => <String, dynamic>{
  'id': instance.id,
  'stationId': instance.stationId,
  'locationHint': ?instance.locationHint,
  'online': instance.online,
  'bays': instance.bays.map((e) => e.toJson()).toList(),
};

_ChargingSessionInfo _$ChargingSessionInfoFromJson(Map<String, dynamic> json) =>
    _ChargingSessionInfo(
      vehicle: json['vehicle'] as String,
      minutes: (json['minutes'] as num).toInt(),
      soc: (json['soc'] as num).toInt(),
      powerKw: (json['powerKw'] as num).toDouble(),
    );

Map<String, dynamic> _$ChargingSessionInfoToJson(
  _ChargingSessionInfo instance,
) => <String, dynamic>{
  'vehicle': instance.vehicle,
  'minutes': instance.minutes,
  'soc': instance.soc,
  'powerKw': instance.powerKw,
};

_Charger _$ChargerFromJson(Map<String, dynamic> json) => _Charger(
  id: json['id'] as String,
  stationId: json['stationId'] as String,
  name: json['name'] as String,
  connector: json['connector'] as String,
  powerKw: (json['powerKw'] as num).toDouble(),
  state: $enumDecode(_$ChargerStateEnumMap, json['state']),
  session: json['session'] == null
      ? null
      : ChargingSessionInfo.fromJson(json['session'] as Map<String, dynamic>),
);

Map<String, dynamic> _$ChargerToJson(_Charger instance) => <String, dynamic>{
  'id': instance.id,
  'stationId': instance.stationId,
  'name': instance.name,
  'connector': instance.connector,
  'powerKw': instance.powerKw,
  'state': _$ChargerStateEnumMap[instance.state]!,
  'session': ?instance.session?.toJson(),
};

const _$ChargerStateEnumMap = {
  ChargerState.available: 'available',
  ChargerState.charging: 'charging',
  ChargerState.faulted: 'faulted',
  ChargerState.offline: 'offline',
};

_Station _$StationFromJson(Map<String, dynamic> json) => _Station(
  id: json['id'] as String,
  name: json['name'] as String,
  area: json['area'] as String,
  mode:
      $enumDecodeNullable(_$StationModeEnumMap, json['mode']) ??
      StationMode.online,
  lastHeartbeatAt: json['lastHeartbeatAt'] == null
      ? null
      : DateTime.parse(json['lastHeartbeatAt'] as String),
  cabinets:
      (json['cabinets'] as List<dynamic>?)
          ?.map((e) => Cabinet.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  chargers:
      (json['chargers'] as List<dynamic>?)
          ?.map((e) => Charger.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  swapsToday: (json['swapsToday'] as num?)?.toInt() ?? 0,
  lat: (json['lat'] as num?)?.toDouble(),
  lng: (json['lng'] as num?)?.toDouble(),
);

Map<String, dynamic> _$StationToJson(_Station instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'area': instance.area,
  'mode': _$StationModeEnumMap[instance.mode]!,
  'lastHeartbeatAt': ?instance.lastHeartbeatAt?.toIso8601String(),
  'cabinets': instance.cabinets.map((e) => e.toJson()).toList(),
  'chargers': instance.chargers.map((e) => e.toJson()).toList(),
  'swapsToday': instance.swapsToday,
  'lat': ?instance.lat,
  'lng': ?instance.lng,
};

const _$StationModeEnumMap = {
  StationMode.online: 'online',
  StationMode.maintenance: 'maintenance',
  StationMode.offline: 'offline',
};
