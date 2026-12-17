import 'package:freezed_annotation/freezed_annotation.dart';

part 'inventory.freezed.dart';
part 'inventory.g.dart';

@freezed
abstract class StationStock with _$StationStock {
  const factory StationStock({
    required String stationId,
    required String stationName,
    required int ready,
    required int charging,
    required int empty,
    required int fault,
    @Default(true) bool online,
  }) = _StationStock;

  const StationStock._();

  factory StationStock.fromJson(Map<String, dynamic> json) => _$StationStockFromJson(json);

  bool get lowStock => online && ready <= 2;
}

/// Pack request lifecycle. Requests are approved by the Inventory Manager in
/// the web console; approved requests become transfers.
@JsonEnum(fieldRename: FieldRename.snake)
enum TransferStage {
  requested('Requested'),
  approved('Approved'),
  onTheWay('On the way'),
  received('Received'),
  rejected('Rejected')
  ;

  const TransferStage(this.label);
  final String label;
}

@freezed
abstract class TransferPack with _$TransferPack {
  const factory TransferPack({required String packId, @Default(false) bool received}) = _TransferPack;
  factory TransferPack.fromJson(Map<String, dynamic> json) => _$TransferPackFromJson(json);
}

@freezed
abstract class PackRequest with _$PackRequest {
  const factory PackRequest({
    required String id,
    required String stationId,
    required String stationName,
    required int quantity,
    required String requestedById,
    required DateTime requestedAt,
    required TransferStage stage,
    @Default('') String note,
    String? transferId,
    DateTime? approvedAt,
    String? vehicle,
    DateTime? eta,
    DateTime? receivedAt,
    @Default([]) List<TransferPack> packs,
  }) = _PackRequest;

  const PackRequest._();

  factory PackRequest.fromJson(Map<String, dynamic> json) => _$PackRequestFromJson(json);

  /// Display id: transfer id once approved, otherwise request id.
  String get displayId => transferId ?? id;
  int get receivedCount => packs.where((p) => p.received).length;
}
