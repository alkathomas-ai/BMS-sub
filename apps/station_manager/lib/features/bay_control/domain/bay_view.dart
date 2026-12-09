import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:bms_theme/bms_theme.dart';

import 'bay_command.dart';

/// Matches an issue / work-order asset to a bay.
bool isBayAsset(AssetRef a, String stationId, String cabinetId, int bay) =>
    a.kind == AssetKind.bay && a.stationId == stationId && a.cabinetId == cabinetId && a.bayNumber == bay;

/// Everything the Bay control screen shows, derived from live data
/// (spec §3.5 / §4.3). Pure so it can be unit tested.
class BayView {
  BayView({
    required this.station,
    required this.bay,
    required this.workOrder,
    required this.issue,
    required this.serviceManager,
    required this.now,
  });

  final Station station;
  final Bay bay;

  /// Most recent work order on this bay (any status).
  final WorkOrder? workOrder;

  /// Most recent issue on this bay that has not been returned.
  final Issue? issue;
  final String serviceManager;
  final DateTime now;

  bool get offline => !station.isOnline;

  /// Open (not yet converted) issue.
  Issue? get openIssue =>
      issue != null && issue!.status != IssueStatus.converted && issue!.status != IssueStatus.returned ? issue : null;

  /// Work order that still concerns the bay (open, or closed awaiting confirmation).
  WorkOrder? get activeWorkOrder =>
      workOrder != null && WorkOrderWorkflow.keepsBayLocked(workOrder!.status) ? workOrder : null;

  bool get hasFault => bay.state == BayState.faulted || bay.faultCode != null;

  BayMode get mode {
    if (bay.state == BayState.faulted || bay.lockedOut) return BayMode.faulted;
    if (bay.state == BayState.reserved) return BayMode.reserved;
    return BayMode.ready;
  }

  /// Header chip (label, tone).
  (String, BmsTone) get stateChip {
    if (bay.state == BayState.faulted) return ('Faulted', BmsTone.bad);
    if (bay.lockedOut) return ('Locked out', BmsTone.warn);
    return switch (bay.state) {
      BayState.ready => ('Ready', BmsTone.ok),
      BayState.reserved => ('Reserved', BmsTone.warn),
      BayState.charging => ('Charging', BmsTone.info),
      BayState.empty => ('Empty', BmsTone.mute),
      BayState.faulted => ('Faulted', BmsTone.bad),
    };
  }

  String get faultName =>
      FaultCatalog.codes[bay.faultCode] ??
      activeWorkOrder?.title ??
      openIssue?.faultType ??
      workOrder?.title ??
      'Bay fault';

  String get faultTitle => bay.faultCode == null ? faultName : '${bay.faultCode} · $faultName';

  String get faultSub {
    final since = bay.faultSince == null ? null : 'Since ${BmsFormat.hm(bay.faultSince!)}';
    final wo = activeWorkOrder;
    if (wo != null && wo.status == WorkOrderStatus.closed) {
      return '${wo.resolution?.summary ?? 'Repaired'} · checks passed';
    }
    if (wo != null && wo.status == WorkOrderStatus.resolved) {
      return '${wo.resolution?.summary ?? 'Repaired'} · $serviceManager is checking';
    }
    if (wo == null && openIssue == null) return [?since, 'not reported yet'].join(' · ');
    return [?since, if (bay.lockedOut) 'bay locked out'].join(' · ');
  }

  /// "Report this fault" is offered while nothing is tracking the fault.
  bool get canReport => hasFault && activeWorkOrder == null && openIssue == null;

  /// Engineer asked the station to open the door and it is still closed.
  bool get doorRequested => activeWorkOrder != null && activeWorkOrder!.doorRequested && !activeWorkOrder!.doorOpened;

  DateTime? get doorRequestedAt => _eventAt(activeWorkOrder, (e) => e.title.startsWith('Asked the station'));

  DateTime? get closedAt => _eventAt(workOrder, (e) => e.status == WorkOrderStatus.closed);

  /// The bay came back after this work order was confirmed (A13).
  bool get backInService =>
      workOrder?.status == WorkOrderStatus.confirmed &&
      !bay.lockedOut &&
      bay.state != BayState.faulted &&
      workOrder!.confirmedAt != null &&
      now.difference(workOrder!.confirmedAt!) < const Duration(hours: 12);

  /// Whether "Return to service" can be sent, and its subline.
  (bool, String) get returnToService {
    final wo = activeWorkOrder;
    if (openIssue != null) return (false, 'Waiting for $serviceManager to review the issue');
    if (wo != null && wo.status == WorkOrderStatus.closed) return (false, 'Confirm the fix on ${wo.id} first');
    if (wo != null) return (false, 'Waiting for $serviceManager to close ${wo.id}');
    if (bay.faultCode != null) return (false, 'Report the fault first');
    return (
      true,
      workOrder?.status == WorkOrderStatus.confirmed ? '${workOrder!.id} closed · ready' : 'Unlock it for riders',
    );
  }

  /// Whether [c] can be tapped right now (offline / blocked rules).
  bool enabled(BayCommand c) {
    if (offline) return false;
    return switch (c) {
      BayCommand.back => returnToService.$1,
      BayCommand.release => bay.state == BayState.reserved,
      BayCommand.hold || BayCommand.faulty => bay.pack != null,
      _ => true,
    };
  }

  String subFor(BayCommand c) => c == BayCommand.back ? returnToService.$2 : c.sub;

  /// Temperature marker position on the 20…70 °C gradient bar.
  static double tempPosition(double c) => ((c - 20) / 50).clamp(0, 1);

  static DateTime? _eventAt(WorkOrder? wo, bool Function(WorkOrderEvent) test) {
    if (wo == null) return null;
    for (final e in wo.events.reversed) {
      if (test(e)) return e.at;
    }
    return null;
  }
}

/// Linked work-order row copy: (sub, tag, tone).
(String, String, BmsTone) workOrderRowCopy(WorkOrder wo, String serviceManager, DateTime? closedAt) =>
    switch (wo.status) {
      WorkOrderStatus.unassigned => ('Finding an engineer', 'New', BmsTone.info),
      WorkOrderStatus.assigned => ('Assigned · waiting to accept', 'Assigned', BmsTone.info),
      WorkOrderStatus.accepted => ('Accepted · getting ready to travel', 'Accepted', BmsTone.info),
      WorkOrderStatus.enRoute => (
        'Engineer on the way${wo.etaMinutes == null ? '' : ' · ETA ${wo.etaMinutes} min'}',
        'En route',
        BmsTone.info,
      ),
      WorkOrderStatus.onSite => ('On site · at ${wo.asset.stationName}', 'On site', BmsTone.info),
      WorkOrderStatus.repairing => ('On site · repairing this bay', 'Repairing', BmsTone.warn),
      WorkOrderStatus.onHold => ('On hold · ${wo.holdReason ?? 'paused'}', 'On hold', BmsTone.warn),
      WorkOrderStatus.resolved => ('Resolved · $serviceManager is checking', 'Resolved', BmsTone.ok),
      WorkOrderStatus.closed => (
        'Closed${closedAt == null ? '' : ' ${BmsFormat.hm(closedAt)}'} · confirm the fix',
        'Closed',
        BmsTone.ok,
      ),
      WorkOrderStatus.confirmed => ('Closed · confirmed by you', 'Closed', BmsTone.ok),
      WorkOrderStatus.reopened => ('Reopened · ${wo.reopenReason ?? 'sent back'}', 'Reopened', BmsTone.warn),
      WorkOrderStatus.escalated => ('Escalated to the Super Admin', 'Escalated', BmsTone.bad),
      WorkOrderStatus.cancelled => ('Cancelled', 'Cancelled', BmsTone.mute),
    };

/// Issue-only row copy: (sub, tag, tone).
(String, String, BmsTone) issueRowCopy(Issue i, String serviceManager) => switch (i.status) {
  IssueStatus.open => ('Waiting for $serviceManager to review', i.status.stationLabel, BmsTone.info),
  IssueStatus.asked => ('$serviceManager asked a question · reply', i.status.stationLabel, BmsTone.warn),
  IssueStatus.ready => ('$serviceManager is creating the work order', i.status.stationLabel, BmsTone.info),
  IssueStatus.converted => ('Work order created', i.status.stationLabel, BmsTone.info),
  IssueStatus.returned => ('Returned to you', i.status.stationLabel, BmsTone.mute),
};
