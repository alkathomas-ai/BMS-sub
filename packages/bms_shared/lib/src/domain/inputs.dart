import 'package:bms_models/bms_models.dart';

/// Station Manager "New work order" form (creates an Issue + locks the asset).
class ReportIssueInput {
  const ReportIssueInput({
    required this.asset,
    required this.faultType,
    required this.priority,
    this.note = '',
    this.photos = const [],
    this.alertId,
  });
  final AssetRef asset;
  final String faultType;
  final Priority priority;
  final String note;
  final List<String> photos;
  final String? alertId;
}

/// Service Manager "New work order" form.
class CreateWorkOrderInput {
  const CreateWorkOrderInput({
    required this.asset,
    required this.title,
    required this.priority,
    this.description,
    this.kind = WorkOrderKind.repair,
    this.lockAsset = true,
  });
  final AssetRef asset;
  final String title;
  final Priority priority;
  final String? description;
  final WorkOrderKind kind;
  final bool lockAsset;
}

/// Engineer "Mark resolved" payload.
class ResolveInput {
  const ResolveInput({
    required this.checklistDone,
    required this.photoCount,
    required this.rootCause,
    this.parts = const [],
    this.notes,
    this.summary,
  });
  final List<String> checklistDone;
  final int photoCount;
  final String rootCause;
  final List<String> parts;
  final String? notes;
  final String? summary;
}

/// Inventory pack request (goes to the web-based Inventory Manager).
class PackRequestInput {
  const PackRequestInput({required this.stationId, required this.quantity, this.note = ''});
  final String stationId;
  final int quantity;
  final String note;
}
