// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'inventory.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_StationStock _$StationStockFromJson(Map<String, dynamic> json) =>
    _StationStock(
      stationId: json['stationId'] as String,
      stationName: json['stationName'] as String,
      ready: (json['ready'] as num).toInt(),
      charging: (json['charging'] as num).toInt(),
      empty: (json['empty'] as num).toInt(),
      fault: (json['fault'] as num).toInt(),
      online: json['online'] as bool? ?? true,
    );

Map<String, dynamic> _$StationStockToJson(_StationStock instance) =>
    <String, dynamic>{
      'stationId': instance.stationId,
      'stationName': instance.stationName,
      'ready': instance.ready,
      'charging': instance.charging,
      'empty': instance.empty,
      'fault': instance.fault,
      'online': instance.online,
    };

_TransferPack _$TransferPackFromJson(Map<String, dynamic> json) =>
    _TransferPack(
      packId: json['packId'] as String,
      received: json['received'] as bool? ?? false,
    );

Map<String, dynamic> _$TransferPackToJson(_TransferPack instance) =>
    <String, dynamic>{'packId': instance.packId, 'received': instance.received};

_PackRequest _$PackRequestFromJson(Map<String, dynamic> json) => _PackRequest(
  id: json['id'] as String,
  stationId: json['stationId'] as String,
  stationName: json['stationName'] as String,
  quantity: (json['quantity'] as num).toInt(),
  requestedById: json['requestedById'] as String,
  requestedAt: DateTime.parse(json['requestedAt'] as String),
  stage: $enumDecode(_$TransferStageEnumMap, json['stage']),
  note: json['note'] as String? ?? '',
  transferId: json['transferId'] as String?,
  approvedAt: json['approvedAt'] == null
      ? null
      : DateTime.parse(json['approvedAt'] as String),
  vehicle: json['vehicle'] as String?,
  eta: json['eta'] == null ? null : DateTime.parse(json['eta'] as String),
  receivedAt: json['receivedAt'] == null
      ? null
      : DateTime.parse(json['receivedAt'] as String),
  packs:
      (json['packs'] as List<dynamic>?)
          ?.map((e) => TransferPack.fromJson(e as Map<String, dynamic>))
          .toList() ??
      const [],
);

Map<String, dynamic> _$PackRequestToJson(_PackRequest instance) =>
    <String, dynamic>{
      'id': instance.id,
      'stationId': instance.stationId,
      'stationName': instance.stationName,
      'quantity': instance.quantity,
      'requestedById': instance.requestedById,
      'requestedAt': instance.requestedAt.toIso8601String(),
      'stage': _$TransferStageEnumMap[instance.stage]!,
      'note': instance.note,
      'transferId': ?instance.transferId,
      'approvedAt': ?instance.approvedAt?.toIso8601String(),
      'vehicle': ?instance.vehicle,
      'eta': ?instance.eta?.toIso8601String(),
      'receivedAt': ?instance.receivedAt?.toIso8601String(),
      'packs': instance.packs.map((e) => e.toJson()).toList(),
    };

const _$TransferStageEnumMap = {
  TransferStage.requested: 'requested',
  TransferStage.approved: 'approved',
  TransferStage.onTheWay: 'on_the_way',
  TransferStage.received: 'received',
  TransferStage.rejected: 'rejected',
};
