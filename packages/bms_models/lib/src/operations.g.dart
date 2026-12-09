// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'operations.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_SwapRecord _$SwapRecordFromJson(Map<String, dynamic> json) => _SwapRecord(
  id: json['id'] as String,
  stationId: json['stationId'] as String,
  riderName: json['riderName'] as String,
  vehicle: json['vehicle'] as String,
  at: DateTime.parse(json['at'] as String),
  status: $enumDecode(_$SwapStatusEnumMap, json['status']),
  packInId: json['packInId'] as String,
  packInSoc: (json['packInSoc'] as num).toInt(),
  packOutId: json['packOutId'] as String?,
  packOutSoc: (json['packOutSoc'] as num?)?.toInt(),
  amount: (json['amount'] as num?)?.toInt() ?? 0,
  reason: json['reason'] as String?,
  bayLabel: json['bayLabel'] as String?,
);

Map<String, dynamic> _$SwapRecordToJson(_SwapRecord instance) =>
    <String, dynamic>{
      'id': instance.id,
      'stationId': instance.stationId,
      'riderName': instance.riderName,
      'vehicle': instance.vehicle,
      'at': instance.at.toIso8601String(),
      'status': _$SwapStatusEnumMap[instance.status]!,
      'packInId': instance.packInId,
      'packInSoc': instance.packInSoc,
      'packOutId': ?instance.packOutId,
      'packOutSoc': ?instance.packOutSoc,
      'amount': instance.amount,
      'reason': ?instance.reason,
      'bayLabel': ?instance.bayLabel,
    };

const _$SwapStatusEnumMap = {
  SwapStatus.completed: 'completed',
  SwapStatus.rejected: 'rejected',
  SwapStatus.interrupted: 'interrupted',
};

_DeviceCommand _$DeviceCommandFromJson(Map<String, dynamic> json) =>
    _DeviceCommand(
      id: json['id'] as String,
      type: $enumDecode(_$CommandTypeEnumMap, json['type']),
      stationId: json['stationId'] as String,
      cabinetId: json['cabinetId'] as String?,
      bayNumber: (json['bayNumber'] as num?)?.toInt(),
      status: $enumDecode(_$CommandStatusEnumMap, json['status']),
      issuedAt: DateTime.parse(json['issuedAt'] as String),
      completedAt: json['completedAt'] == null
          ? null
          : DateTime.parse(json['completedAt'] as String),
      error: json['error'] as String?,
    );

Map<String, dynamic> _$DeviceCommandToJson(_DeviceCommand instance) =>
    <String, dynamic>{
      'id': instance.id,
      'type': _$CommandTypeEnumMap[instance.type]!,
      'stationId': instance.stationId,
      'cabinetId': ?instance.cabinetId,
      'bayNumber': ?instance.bayNumber,
      'status': _$CommandStatusEnumMap[instance.status]!,
      'issuedAt': instance.issuedAt.toIso8601String(),
      'completedAt': ?instance.completedAt?.toIso8601String(),
      'error': ?instance.error,
    };

const _$CommandTypeEnumMap = {
  CommandType.lockOut: 'lock_out',
  CommandType.hold: 'hold',
  CommandType.markFaultyBattery: 'mark_faulty_battery',
  CommandType.podMaintenance: 'pod_maintenance',
  CommandType.openDoor: 'open_door',
  CommandType.remoteReleaseDoor: 'remote_release_door',
  CommandType.releaseHold: 'release_hold',
  CommandType.returnToService: 'return_to_service',
  CommandType.maintenanceOn: 'maintenance_on',
  CommandType.maintenanceOff: 'maintenance_off',
  CommandType.takeOffline: 'take_offline',
  CommandType.bringOnline: 'bring_online',
};

const _$CommandStatusEnumMap = {
  CommandStatus.pending: 'pending',
  CommandStatus.acknowledged: 'acknowledged',
  CommandStatus.failed: 'failed',
};

_AppNotification _$AppNotificationFromJson(Map<String, dynamic> json) =>
    _AppNotification(
      id: json['id'] as String,
      kind: $enumDecode(_$NotificationKindEnumMap, json['kind']),
      title: json['title'] as String,
      body: json['body'] as String,
      createdAt: DateTime.parse(json['createdAt'] as String),
      read: json['read'] as bool? ?? false,
      deepLink: json['deepLink'] as String?,
      tone: json['tone'] as String? ?? 'info',
    );

Map<String, dynamic> _$AppNotificationToJson(_AppNotification instance) =>
    <String, dynamic>{
      'id': instance.id,
      'kind': _$NotificationKindEnumMap[instance.kind]!,
      'title': instance.title,
      'body': instance.body,
      'createdAt': instance.createdAt.toIso8601String(),
      'read': instance.read,
      'deepLink': ?instance.deepLink,
      'tone': instance.tone,
    };

const _$NotificationKindEnumMap = {
  NotificationKind.workOrder: 'work_order',
  NotificationKind.alert: 'alert',
  NotificationKind.inventory: 'inventory',
  NotificationKind.swap: 'swap',
  NotificationKind.account: 'account',
  NotificationKind.system: 'system',
};
