import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';

import '../../../core/format.dart';
import 'bay_command.dart';

/// Matches an issue / work-order asset to a bay.
bool isBayAsset(AssetRef a, String stationId, String cabinetId, int bay) =>
    a.kind == AssetKind.bay && a.stationId == stationId && a.cabinetId == cabinetId && a.bayNumber == bay;

/// Which of the bay screen's states to draw (brief §3.4: one layout, four
/// states, plus reserved and empty).
enum BayScreen {
  /// Bay faulted and nobody has reported it yet.
  faultNew,

  /// A report or work order is tracking the fault.
  fixInProgress,
  ready,
  charging,
  reserved,
  empty,
}

/// Everything the Bay screen shows, derived from live data (spec §3.5 /
/// §4.3). Pure so it can be unit tested.
class BayView {
  BayView({
    required this.station,
    required this.bay,
    required this.workOrder,
    required this.issue,
    required this.serviceManager,
    required this.now,
    this.bayWorkOrders = const [],
    this.swaps = const [],
  });

  final Station station;
  final Bay bay;

  /// Most recent work order on this bay (any status).
  final WorkOrder? workOrder;

  /// Most recent issue on this bay that has not been returned.
  final Issue? issue;
  final String serviceManager;
  final DateTime now;

  /// Every work order on this bay (for "last service").
  final List<WorkOrder> bayWorkOrders;

  /// Today's swaps at this bay, newest first.
  final List<SwapRecord> swaps;

  bool get offline => !station.isOnline;

  /// Open (not yet converted) issue.
  Issue? get openIssue =>
      issue != null && issue!.status != IssueStatus.converted && issue!.status != IssueStatus.returned ? issue : null;

  /// Work order that still concerns the bay (open, or closed awaiting confirmation).
  WorkOrder? get activeWorkOrder =>
      workOrder != null && WorkOrderWorkflow.keepsBayLocked(workOrder!.status) ? workOrder : null;

  bool get hasFault => bay.state == BayState.faulted || bay.faultCode != null;

  /// A report or work order is tracking this bay (the bay stays locked).
  bool get fixInProgress => activeWorkOrder != null || openIssue != null || (bay.lockedOut && bay.workOrderId != null);

  BayScreen get screen {
    if (fixInProgress) return BayScreen.fixInProgress;
    if (hasFault) return BayScreen.faultNew;
    if (bay.pack == null || bay.state == BayState.empty) return BayScreen.empty;
    return switch (bay.state) {
      BayState.charging => BayScreen.charging,
      BayState.reserved => BayScreen.reserved,
      _ => BayScreen.ready,
    };
  }

  String get faultName =>
      FaultCatalog.codes[bay.faultCode] ??
      activeWorkOrder?.title ??
      openIssue?.faultType ??
      workOrder?.title ??
      'Bay fault';

  /// "Report this fault" is offered while nothing is tracking the fault.
  bool get canReport => hasFault && !fixInProgress;

  /// "Lock bay" makes sense while the bay is not locked yet.
  bool get canLock => !offline && !bay.lockedOut && !fixInProgress;

  DateTime? get closedAt => eventAt(workOrder, (e) => e.status == WorkOrderStatus.closed);

  /// The bay came back after this work order was confirmed (A13).
  bool get backInService =>
      workOrder?.status == WorkOrderStatus.confirmed &&
      !bay.lockedOut &&
      bay.state != BayState.faulted &&
      workOrder!.confirmedAt != null &&
      now.difference(workOrder!.confirmedAt!) < const Duration(hours: 12);

  /// Whether "Return to service" (Unlock bay) can be sent, and its subline.
  (bool, String) get returnToService {
    final wo = activeWorkOrder;
    if (openIssue != null || wo != null) return (false, 'Only after the fix is confirmed');
    if (bay.faultCode != null) return (false, 'Report the fault first');
    return (
      true,
      workOrder?.status == WorkOrderStatus.confirmed ? '${workOrder!.id} closed · ready' : 'Let riders use it again',
    );
  }

  /// Whether [c] can be tapped right now (offline / blocked rules).
  bool enabled(BayCommand c) {
    if (offline) return false;
    return switch (c) {
      BayCommand.back => returnToService.$1,
      BayCommand.lock => canLock,
      BayCommand.release => bay.state == BayState.reserved,
      BayCommand.hold || BayCommand.faulty => bay.pack != null,
      _ => true,
    };
  }

  /// "2 Dec · Fan replaced" from the last confirmed work order on the bay.
  String? get lastService {
    WorkOrder? best;
    DateTime at(WorkOrder w) => w.confirmedAt ?? w.createdAt;
    for (final w in bayWorkOrders) {
      if (w.status != WorkOrderStatus.confirmed) continue;
      if (best == null || at(w).isAfter(at(best))) best = w;
    }
    if (best == null) return null;
    return '${SmFormat.shortDate(at(best))} · ${best.resolution?.summary ?? best.title}';
  }

  /// Time of the latest event on [wo] that passes [test].
  static DateTime? eventAt(WorkOrder? wo, bool Function(WorkOrderEvent) test) {
    if (wo == null) return null;
    for (final e in wo.events.reversed) {
      if (test(e)) return e.at;
    }
    return null;
  }
}

/// `C1` → `Cabinet 1`; other ids are kept as they are.
String cabinetName(String id) {
  final m = RegExp(r'^C(\d+)$').firstMatch(id);
  return m == null ? 'Cabinet $id' : 'Cabinet ${m.group(1)}';
}
