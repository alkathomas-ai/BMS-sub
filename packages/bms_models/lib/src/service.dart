import 'package:freezed_annotation/freezed_annotation.dart';

part 'service.freezed.dart';
part 'service.g.dart';

/// Priority and its SLA (due time measured from work-order creation).
@JsonEnum(fieldRename: FieldRename.snake)
enum Priority {
  high('High', Duration(hours: 4)),
  medium('Medium', Duration(hours: 8)),
  low('Low', Duration(hours: 24));

  const Priority(this.label, this.sla);
  final String label;
  final Duration sla;
}

@JsonEnum(fieldRename: FieldRename.snake)
enum AssetKind { bay, charger, cabinet, station }

/// What an issue / work order is about.
@freezed
abstract class AssetRef with _$AssetRef {
  const factory AssetRef({
    required String stationId,
    required String stationName,
    required AssetKind kind,
    String? cabinetId,
    int? bayNumber,
    String? chargerId,
    String? packId,
  }) = _AssetRef;

  const AssetRef._();

  factory AssetRef.fromJson(Map<String, dynamic> json) => _$AssetRefFromJson(json);

  /// `C1 · Bay 4`, `Charger 1`, or the station name.
  String get shortLabel => switch (kind) {
        AssetKind.bay => '$cabinetId · Bay $bayNumber',
        AssetKind.charger => chargerId ?? 'Charger',
        AssetKind.cabinet => 'Cabinet $cabinetId',
        AssetKind.station => stationName,
      };

  /// `Station1 · C1 · Bay 4`
  String get label => kind == AssetKind.station ? stationName : '$stationName · $shortLabel';
}

/// Issue raised by a Station Manager, reviewed by the Service Manager before
/// it becomes a work order.
@JsonEnum(fieldRename: FieldRename.snake)
enum IssueStatus {
  /// Reported, not yet reviewed (SM sees "New", Station Manager sees "Sent").
  open('New', 'Sent'),

  /// Service Manager asked a question ("Asked" / "Needs reply").
  asked('Asked', 'Needs reply'),

  /// Station Manager replied ("Ready" / "Reviewing").
  ready('Ready', 'Reviewing'),
  converted('Converted', 'Work order created'),
  returned('Returned', 'Returned to you');

  const IssueStatus(this.serviceLabel, this.stationLabel);

  /// Label in the Service app.
  final String serviceLabel;

  /// Label in the Station Manager app.
  final String stationLabel;
}

@freezed
abstract class Issue with _$Issue {
  const factory Issue({
    required String id,
    required AssetRef asset,
    required String faultType,
    required Priority priority,
    required String reportedById,
    required String reportedByName,
    required DateTime createdAt,
    required IssueStatus status,
    @Default('') String note,
    @Default([]) List<String> photos,
    String? alertId,
    String? workOrderId,
    String? threadId,
    String? returnReason,

    /// Readings captured at report time (e.g. max cell temp, fault code, SoC).
    double? maxCellTempC,
    String? faultCode,
    int? soc,
  }) = _Issue;

  factory Issue.fromJson(Map<String, dynamic> json) => _$IssueFromJson(json);
}

/// Work-order lifecycle. Labels match the designs exactly.
@JsonEnum(fieldRename: FieldRename.snake)
enum WorkOrderStatus {
  unassigned('Unassigned'),
  assigned('Assigned'),
  accepted('Accepted'),
  enRoute('En route'),
  onSite('On site'),
  repairing('Repairing'),
  onHold('On hold'),
  resolved('Resolved'),
  closed('Closed'),
  confirmed('Confirmed'),
  reopened('Reopened'),
  escalated('Escalated'),
  cancelled('Cancelled');

  const WorkOrderStatus(this.label);
  final String label;

  bool get isOpen => !{closed, confirmed, cancelled}.contains(this);

  /// Engineer is actively working (or travelling to) the job.
  bool get isActiveForEngineer => {accepted, enRoute, onSite, repairing}.contains(this);
}

@JsonEnum(fieldRename: FieldRename.snake)
enum WorkOrderKind {
  repair('Repair'),
  maintenance('Maintenance'),
  inspection('Inspection'),
  installation('Installation');

  const WorkOrderKind(this.label);
  final String label;
}

@freezed
abstract class WorkOrderEvent with _$WorkOrderEvent {
  const factory WorkOrderEvent({
    required DateTime at,
    required String title,
    String? detail,
    String? actorName,
    WorkOrderStatus? status,
  }) = _WorkOrderEvent;

  factory WorkOrderEvent.fromJson(Map<String, dynamic> json) => _$WorkOrderEventFromJson(json);
}

@freezed
abstract class Resolution with _$Resolution {
  const factory Resolution({
    required String summary,
    @Default([]) List<String> parts,
    @Default(0) int photoCount,
    required int minutes,
    String? rootCause,
    String? notes,
    @Default([]) List<String> safetyChecksPassed,
  }) = _Resolution;

  factory Resolution.fromJson(Map<String, dynamic> json) => _$ResolutionFromJson(json);
}

@freezed
abstract class WorkOrder with _$WorkOrder {
  const factory WorkOrder({
    required String id,
    required String title,
    required AssetRef asset,
    required Priority priority,
    required WorkOrderStatus status,
    required DateTime createdAt,
    required DateTime dueAt,
    required String createdById,
    @Default(WorkOrderKind.repair) WorkOrderKind kind,
    String? issueId,
    String? threadId,
    String? description,
    String? assigneeId,
    String? assigneeName,
    int? etaMinutes,
    double? distanceKm,
    @Default([]) List<WorkOrderEvent> events,
    Resolution? resolution,
    /// Can't-fix reason key (Needs a part / Needs help / Unsafe to continue / Something else).
    String? holdReason,

    /// Engineer's "What did you find?" text when putting the job on hold.
    String? holdFinding,
    @Default(false) bool partRequested,
    String? escalationReason,
    String? reopenReason,
    String? declineReason,

    /// Legacy, never set: the engineer now opens the bay door themselves
    /// (docs/app_workflows.md, bay door rule). Kept to avoid regenerating code.
    @Default(false) bool doorRequested,

    /// The bay door was opened on site for this job (logged as an event).
    @Default(false) bool doorOpened,

    /// Repair checklist items ticked by the engineer.
    @Default([]) List<String> checklistDone,

    /// Station Manager confirmed the fix (A13).
    DateTime? confirmedAt,
  }) = _WorkOrder;

  const WorkOrder._();

  factory WorkOrder.fromJson(Map<String, dynamic> json) => _$WorkOrderFromJson(json);

  bool isOverdue(DateTime now) => status.isOpen && now.isAfter(dueAt);
}

@JsonEnum(fieldRename: FieldRename.snake)
enum MessageKind { user, system }

@JsonEnum(fieldRename: FieldRename.snake)
enum MessageReceipt { sent, delivered, read }

@freezed
abstract class ChatMessage with _$ChatMessage {
  const factory ChatMessage({
    required String id,
    required String threadId,
    required MessageKind kind,
    required DateTime sentAt,
    required String text,
    String? senderId,
    String? senderName,
    String? photo,
    @Default(MessageReceipt.sent) MessageReceipt receipt,
  }) = _ChatMessage;

  factory ChatMessage.fromJson(Map<String, dynamic> json) => _$ChatMessageFromJson(json);
}

@JsonEnum(fieldRename: FieldRename.snake)
enum EngineerAvailability {
  available('Free'),
  busy('Busy'),
  offline('Off shift');

  const EngineerAvailability(this.label);
  final String label;
}

@freezed
abstract class Engineer with _$Engineer {
  const factory Engineer({
    required String id,
    required String name,
    required String phone,
    required EngineerAvailability availability,
    @Default([]) List<String> skills,
    @Default(0) int activeJobs,
    double? distanceKm,
    String? base,
    @Default(0) double rating,
  }) = _Engineer;

  factory Engineer.fromJson(Map<String, dynamic> json) => _$EngineerFromJson(json);
}
