// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'alert.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_Alert _$AlertFromJson(Map<String, dynamic> json) => _Alert(
  id: json['id'] as String,
  title: json['title'] as String,
  stationId: json['stationId'] as String,
  location: json['location'] as String,
  source: $enumDecode(_$AlertSourceEnumMap, json['source']),
  severity: $enumDecode(_$AlertSeverityEnumMap, json['severity']),
  raisedAt: DateTime.parse(json['raisedAt'] as String),
  code: json['code'] as String?,
  cabinetId: json['cabinetId'] as String?,
  bayNumber: (json['bayNumber'] as num?)?.toInt(),
  detail: json['detail'] as String?,
  packId: json['packId'] as String?,
  reportedBy: json['reportedBy'] as String?,
  issueId: json['issueId'] as String?,
  workOrderId: json['workOrderId'] as String?,
  resolved: json['resolved'] as bool? ?? false,
);

Map<String, dynamic> _$AlertToJson(_Alert instance) => <String, dynamic>{
  'id': instance.id,
  'title': instance.title,
  'stationId': instance.stationId,
  'location': instance.location,
  'source': _$AlertSourceEnumMap[instance.source]!,
  'severity': _$AlertSeverityEnumMap[instance.severity]!,
  'raisedAt': instance.raisedAt.toIso8601String(),
  'code': ?instance.code,
  'cabinetId': ?instance.cabinetId,
  'bayNumber': ?instance.bayNumber,
  'detail': ?instance.detail,
  'packId': ?instance.packId,
  'reportedBy': ?instance.reportedBy,
  'issueId': ?instance.issueId,
  'workOrderId': ?instance.workOrderId,
  'resolved': instance.resolved,
};

const _$AlertSourceEnumMap = {
  AlertSource.controller: 'controller',
  AlertSource.heartbeat: 'heartbeat',
  AlertSource.rider: 'rider',
};

const _$AlertSeverityEnumMap = {
  AlertSeverity.critical: 'critical',
  AlertSeverity.warning: 'warning',
  AlertSeverity.info: 'info',
};
