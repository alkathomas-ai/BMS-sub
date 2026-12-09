// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'service.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_AssetRef _$AssetRefFromJson(Map<String, dynamic> json) => _AssetRef(
  stationId: json['stationId'] as String,
  stationName: json['stationName'] as String,
  kind: $enumDecode(_$AssetKindEnumMap, json['kind']),
  cabinetId: json['cabinetId'] as String?,
  bayNumber: (json['bayNumber'] as num?)?.toInt(),
  chargerId: json['chargerId'] as String?,
  packId: json['packId'] as String?,
);

Map<String, dynamic> _$AssetRefToJson(_AssetRef instance) => <String, dynamic>{
  'stationId': instance.stationId,
  'stationName': instance.stationName,
  'kind': _$AssetKindEnumMap[instance.kind]!,
  'cabinetId': ?instance.cabinetId,
  'bayNumber': ?instance.bayNumber,
  'chargerId': ?instance.chargerId,
  'packId': ?instance.packId,
};

const _$AssetKindEnumMap = {
  AssetKind.bay: 'bay',
  AssetKind.charger: 'charger',
  AssetKind.cabinet: 'cabinet',
  AssetKind.station: 'station',
};

_Issue _$IssueFromJson(Map<String, dynamic> json) => _Issue(
  id: json['id'] as String,
  asset: AssetRef.fromJson(json['asset'] as Map<String, dynamic>),
  faultType: json['faultType'] as String,
  priority: $enumDecode(_$PriorityEnumMap, json['priority']),
  reportedById: json['reportedById'] as String,
  reportedByName: json['reportedByName'] as String,
  createdAt: DateTime.parse(json['createdAt'] as String),
  status: $enumDecode(_$IssueStatusEnumMap, json['status']),
  note: json['note'] as String? ?? '',
  photos:
      (json['photos'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  alertId: json['alertId'] as String?,
  workOrderId: json['workOrderId'] as String?,
  threadId: json['threadId'] as String?,
  returnReason: json['returnReason'] as String?,
  maxCellTempC: (json['maxCellTempC'] as num?)?.toDouble(),
  faultCode: json['faultCode'] as String?,
  soc: (json['soc'] as num?)?.toInt(),
);

Map<String, dynamic> _$IssueToJson(_Issue instance) => <String, dynamic>{
  'id': instance.id,
  'asset': instance.asset.toJson(),
  'faultType': instance.faultType,
  'priority': _$PriorityEnumMap[instance.priority]!,
  'reportedById': instance.reportedById,
  'reportedByName': instance.reportedByName,
  'createdAt': instance.createdAt.toIso8601String(),
  'status': _$IssueStatusEnumMap[instance.status]!,
  'note': instance.note,
  'photos': instance.photos,
  'alertId': ?instance.alertId,
  'workOrderId': ?instance.workOrderId,
  'threadId': ?instance.threadId,
  'returnReason': ?instance.returnReason,
  'maxCellTempC': ?instance.maxCellTempC,
  'faultCode': ?instance.faultCode,
  'soc': ?instance.soc,
};

const _$PriorityEnumMap = {
  Priority.high: 'high',
  Priority.medium: 'medium',
  Priority.low: 'low',
};

const _$IssueStatusEnumMap = {
  IssueStatus.open: 'open',
  IssueStatus.asked: 'asked',
  IssueStatus.ready: 'ready',
  IssueStatus.converted: 'converted',
  IssueStatus.returned: 'returned',
};

_WorkOrderEvent _$WorkOrderEventFromJson(Map<String, dynamic> json) =>
    _WorkOrderEvent(
      at: DateTime.parse(json['at'] as String),
      title: json['title'] as String,
      detail: json['detail'] as String?,
      actorName: json['actorName'] as String?,
      status: $enumDecodeNullable(_$WorkOrderStatusEnumMap, json['status']),
    );

Map<String, dynamic> _$WorkOrderEventToJson(_WorkOrderEvent instance) =>
    <String, dynamic>{
      'at': instance.at.toIso8601String(),
      'title': instance.title,
      'detail': ?instance.detail,
      'actorName': ?instance.actorName,
      'status': ?_$WorkOrderStatusEnumMap[instance.status],
    };

const _$WorkOrderStatusEnumMap = {
  WorkOrderStatus.unassigned: 'unassigned',
  WorkOrderStatus.assigned: 'assigned',
  WorkOrderStatus.accepted: 'accepted',
  WorkOrderStatus.enRoute: 'en_route',
  WorkOrderStatus.onSite: 'on_site',
  WorkOrderStatus.repairing: 'repairing',
  WorkOrderStatus.onHold: 'on_hold',
  WorkOrderStatus.resolved: 'resolved',
  WorkOrderStatus.closed: 'closed',
  WorkOrderStatus.confirmed: 'confirmed',
  WorkOrderStatus.reopened: 'reopened',
  WorkOrderStatus.escalated: 'escalated',
  WorkOrderStatus.cancelled: 'cancelled',
};

_Resolution _$ResolutionFromJson(Map<String, dynamic> json) => _Resolution(
  summary: json['summary'] as String,
  parts:
      (json['parts'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  photoCount: (json['photoCount'] as num?)?.toInt() ?? 0,
  minutes: (json['minutes'] as num).toInt(),
  rootCause: json['rootCause'] as String?,
  notes: json['notes'] as String?,
  safetyChecksPassed:
      (json['safetyChecksPassed'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
);

Map<String, dynamic> _$ResolutionToJson(_Resolution instance) =>
    <String, dynamic>{
      'summary': instance.summary,
      'parts': instance.parts,
      'photoCount': instance.photoCount,
      'minutes': instance.minutes,
      'rootCause': ?instance.rootCause,
      'notes': ?instance.notes,
      'safetyChecksPassed': instance.safetyChecksPassed,
    };

_WorkOrder _$WorkOrderFromJson(Map<String, dynamic> json) => _WorkOrder(
  id: json['id'] as String,
  title: json['title'] as String,
  asset: AssetRef.fromJson(json['asset'] as Map<String, dynamic>),
  priority: $enumDecode(_$PriorityEnumMap, json['priority']),
  status: $enumDecode(_$WorkOrderStatusEnumMap, json['status']),
  createdAt: DateTime.parse(json['createdAt'] as String),
  dueAt: DateTime.parse(json['dueAt'] as String),
  createdById: json['createdById'] as String,
  kind:
      $enumDecodeNullable(_$WorkOrderKindEnumMap, json['kind']) ??
      WorkOrderKind.repair,
  issueId: json['issueId'] as String?,
  threadId: json['threadId'] as String?,
  description: json['description'] as String?,
  assigneeId: json['assigneeId'] as String?,
  assigneeName: json['assigneeName'] as String?,
  etaMinutes: (json['etaMinutes'] as num?)?.toInt(),
  distanceKm: (json['distanceKm'] as num?)?.toDouble(),
  events:
      (json['events'] as List<dynamic>?)
          ?.map((e) => WorkOrderEvent.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
  resolution: json['resolution'] == null
      ? null
      : Resolution.fromJson(json['resolution'] as Map<String, dynamic>),
  holdReason: json['holdReason'] as String?,
  holdFinding: json['holdFinding'] as String?,
  partRequested: json['partRequested'] as bool? ?? false,
  escalationReason: json['escalationReason'] as String?,
  reopenReason: json['reopenReason'] as String?,
  declineReason: json['declineReason'] as String?,
  doorRequested: json['doorRequested'] as bool? ?? false,
  doorOpened: json['doorOpened'] as bool? ?? false,
  checklistDone:
      (json['checklistDone'] as List<dynamic>?)
          ?.map((e) => e as String)
          .toList() ??
      const [],
  confirmedAt: json['confirmedAt'] == null
      ? null
      : DateTime.parse(json['confirmedAt'] as String),
);

Map<String, dynamic> _$WorkOrderToJson(_WorkOrder instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'asset': instance.asset.toJson(),
      'priority': _$PriorityEnumMap[instance.priority]!,
      'status': _$WorkOrderStatusEnumMap[instance.status]!,
      'createdAt': instance.createdAt.toIso8601String(),
      'dueAt': instance.dueAt.toIso8601String(),
      'createdById': instance.createdById,
      'kind': _$WorkOrderKindEnumMap[instance.kind]!,
      'issueId': ?instance.issueId,
      'threadId': ?instance.threadId,
      'description': ?instance.description,
      'assigneeId': ?instance.assigneeId,
      'assigneeName': ?instance.assigneeName,
      'etaMinutes': ?instance.etaMinutes,
      'distanceKm': ?instance.distanceKm,
      'events': instance.events.map((e) => e.toJson()).toList(),
      'resolution': ?instance.resolution?.toJson(),
      'holdReason': ?instance.holdReason,
      'holdFinding': ?instance.holdFinding,
      'partRequested': instance.partRequested,
      'escalationReason': ?instance.escalationReason,
      'reopenReason': ?instance.reopenReason,
      'declineReason': ?instance.declineReason,
      'doorRequested': instance.doorRequested,
      'doorOpened': instance.doorOpened,
      'checklistDone': instance.checklistDone,
      'confirmedAt': ?instance.confirmedAt?.toIso8601String(),
    };

const _$WorkOrderKindEnumMap = {
  WorkOrderKind.repair: 'repair',
  WorkOrderKind.maintenance: 'maintenance',
  WorkOrderKind.inspection: 'inspection',
  WorkOrderKind.installation: 'installation',
};

_ChatMessage _$ChatMessageFromJson(Map<String, dynamic> json) => _ChatMessage(
  id: json['id'] as String,
  threadId: json['threadId'] as String,
  kind: $enumDecode(_$MessageKindEnumMap, json['kind']),
  sentAt: DateTime.parse(json['sentAt'] as String),
  text: json['text'] as String,
  senderId: json['senderId'] as String?,
  senderName: json['senderName'] as String?,
  photo: json['photo'] as String?,
  receipt:
      $enumDecodeNullable(_$MessageReceiptEnumMap, json['receipt']) ??
      MessageReceipt.sent,
);

Map<String, dynamic> _$ChatMessageToJson(_ChatMessage instance) =>
    <String, dynamic>{
      'id': instance.id,
      'threadId': instance.threadId,
      'kind': _$MessageKindEnumMap[instance.kind]!,
      'sentAt': instance.sentAt.toIso8601String(),
      'text': instance.text,
      'senderId': ?instance.senderId,
      'senderName': ?instance.senderName,
      'photo': ?instance.photo,
      'receipt': _$MessageReceiptEnumMap[instance.receipt]!,
    };

const _$MessageKindEnumMap = {
  MessageKind.user: 'user',
  MessageKind.system: 'system',
};

const _$MessageReceiptEnumMap = {
  MessageReceipt.sent: 'sent',
  MessageReceipt.delivered: 'delivered',
  MessageReceipt.read: 'read',
};

_Engineer _$EngineerFromJson(Map<String, dynamic> json) => _Engineer(
  id: json['id'] as String,
  name: json['name'] as String,
  phone: json['phone'] as String,
  availability: $enumDecode(
    _$EngineerAvailabilityEnumMap,
    json['availability'],
  ),
  skills:
      (json['skills'] as List<dynamic>?)?.map((e) => e as String).toList() ??
      const [],
  activeJobs: (json['activeJobs'] as num?)?.toInt() ?? 0,
  distanceKm: (json['distanceKm'] as num?)?.toDouble(),
  base: json['base'] as String?,
  rating: (json['rating'] as num?)?.toDouble() ?? 0,
);

Map<String, dynamic> _$EngineerToJson(_Engineer instance) => <String, dynamic>{
  'id': instance.id,
  'name': instance.name,
  'phone': instance.phone,
  'availability': _$EngineerAvailabilityEnumMap[instance.availability]!,
  'skills': instance.skills,
  'activeJobs': instance.activeJobs,
  'distanceKm': ?instance.distanceKm,
  'base': ?instance.base,
  'rating': instance.rating,
};

const _$EngineerAvailabilityEnumMap = {
  EngineerAvailability.available: 'available',
  EngineerAvailability.busy: 'busy',
  EngineerAvailability.offline: 'offline',
};
