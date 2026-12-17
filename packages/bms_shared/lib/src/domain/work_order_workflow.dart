import 'package:bms_models/bms_models.dart';

/// Everything that can happen to a work order.
enum WorkOrderAction {
  assign,
  reassign,
  decline,
  accept,
  startTravel,
  arrive,
  startRepair,

  /// The assigned engineer opens the bay door from the Service app once on
  /// site. The Station Manager never opens it (brief §4).
  openDoor,

  /// Service Manager remote unlock: backup only, for when the engineer's
  /// app cannot reach the cabinet.
  remoteOpenDoor,
  putOnHold,
  resume,
  orderPart,
  resolve,
  approveAndClose,
  reopen,
  escalate,
  changePriority,
  confirmResolution,
  reportNotFixed,
}

/// Pure business rules for the work-order lifecycle (docs/app_workflows.md §2).
/// Shared by the mock backend and the presentation layer (to enable/disable
/// actions), so both always agree.
abstract final class WorkOrderWorkflow {
  static const _sm = UserRole.serviceManager;
  static const _se = UserRole.serviceEngineer;
  static const _st = UserRole.stationManager;

  /// Checked in on site, or later in the repair.
  static const _onSite = {WorkOrderStatus.onSite, WorkOrderStatus.repairing, WorkOrderStatus.onHold};

  static const _open = {
    WorkOrderStatus.unassigned,
    WorkOrderStatus.assigned,
    WorkOrderStatus.accepted,
    WorkOrderStatus.enRoute,
    WorkOrderStatus.onSite,
    WorkOrderStatus.repairing,
    WorkOrderStatus.onHold,
    WorkOrderStatus.resolved,
    WorkOrderStatus.reopened,
    WorkOrderStatus.escalated,
  };

  /// action → (role allowed, from-states, resulting status or null if unchanged)
  static final Map<WorkOrderAction, (UserRole, Set<WorkOrderStatus>, WorkOrderStatus?)> _rules = {
    WorkOrderAction.assign: (_sm, {WorkOrderStatus.unassigned}, WorkOrderStatus.assigned),
    WorkOrderAction.reassign: (
      _sm,
      {
        WorkOrderStatus.assigned,
        WorkOrderStatus.accepted,
        WorkOrderStatus.onHold,
        WorkOrderStatus.reopened,
        WorkOrderStatus.escalated,
      },
      WorkOrderStatus.assigned,
    ),
    WorkOrderAction.decline: (_se, {WorkOrderStatus.assigned}, WorkOrderStatus.unassigned),
    WorkOrderAction.accept: (_se, {WorkOrderStatus.assigned, WorkOrderStatus.reopened}, WorkOrderStatus.accepted),
    WorkOrderAction.startTravel: (_se, {WorkOrderStatus.accepted}, WorkOrderStatus.enRoute),
    WorkOrderAction.arrive: (_se, {WorkOrderStatus.enRoute}, WorkOrderStatus.onSite),
    WorkOrderAction.startRepair: (_se, {WorkOrderStatus.onSite}, WorkOrderStatus.repairing),
    WorkOrderAction.openDoor: (_se, _onSite, null),
    WorkOrderAction.remoteOpenDoor: (_sm, _onSite, null),
    WorkOrderAction.putOnHold: (_se, {WorkOrderStatus.repairing}, WorkOrderStatus.onHold),
    WorkOrderAction.resume: (_se, {WorkOrderStatus.onHold}, WorkOrderStatus.repairing),
    WorkOrderAction.orderPart: (_sm, {WorkOrderStatus.onHold}, null),
    WorkOrderAction.resolve: (_se, {WorkOrderStatus.repairing}, WorkOrderStatus.resolved),
    WorkOrderAction.approveAndClose: (_sm, {WorkOrderStatus.resolved}, WorkOrderStatus.closed),
    WorkOrderAction.reopen: (_sm, {WorkOrderStatus.resolved}, WorkOrderStatus.reopened),
    WorkOrderAction.escalate: (_sm, _open.difference({WorkOrderStatus.escalated}), WorkOrderStatus.escalated),
    WorkOrderAction.changePriority: (_sm, _open, null),
    WorkOrderAction.confirmResolution: (_st, {WorkOrderStatus.closed}, WorkOrderStatus.confirmed),
    WorkOrderAction.reportNotFixed: (_st, {WorkOrderStatus.closed}, WorkOrderStatus.reopened),
  };

  static bool can(WorkOrder wo, WorkOrderAction action, UserRole role) {
    final rule = _rules[action]!;
    if (rule.$1 != role || !rule.$2.contains(wo.status)) return false;
    return switch (action) {
      WorkOrderAction.orderPart => !wo.partRequested,
      // Bay doors only; every opening is logged, so it may happen again.
      WorkOrderAction.openDoor || WorkOrderAction.remoteOpenDoor => wo.asset.kind == AssetKind.bay,
      _ => true,
    };
  }

  /// Status after [action], or the same status for non-transition actions.
  /// Which role performs [action].
  static UserRole roleFor(WorkOrderAction action) => _rules[action]!.$1;

  static WorkOrderStatus next(WorkOrder wo, WorkOrderAction action) => _rules[action]!.$3 ?? wo.status;

  static Set<WorkOrderAction> available(WorkOrder wo, UserRole role) => {
    for (final a in WorkOrderAction.values)
      if (can(wo, a, role)) a,
  };

  /// SM list grouping ("Assigned" groups Accepted / En route / Reopened…).
  static String smGroup(WorkOrderStatus s) => switch (s) {
    WorkOrderStatus.unassigned => 'Unassigned',
    WorkOrderStatus.assigned ||
    WorkOrderStatus.accepted ||
    WorkOrderStatus.enRoute ||
    WorkOrderStatus.onSite ||
    WorkOrderStatus.reopened => 'Assigned',
    WorkOrderStatus.repairing || WorkOrderStatus.onHold => 'Repairing',
    WorkOrderStatus.escalated => 'Escalated',
    WorkOrderStatus.resolved => 'To verify',
    WorkOrderStatus.closed || WorkOrderStatus.confirmed || WorkOrderStatus.cancelled => 'Closed',
  };

  /// SM 8-step progress (1-based): New, Assigned, Accepted, En route, On site,
  /// Repairing/On hold, Resolved, Closed.
  static int smStep(WorkOrderStatus s) => switch (s) {
    WorkOrderStatus.unassigned => 1,
    WorkOrderStatus.assigned || WorkOrderStatus.reopened => 2,
    WorkOrderStatus.accepted => 3,
    WorkOrderStatus.enRoute => 4,
    WorkOrderStatus.onSite => 5,
    WorkOrderStatus.repairing || WorkOrderStatus.onHold || WorkOrderStatus.escalated => 6,
    WorkOrderStatus.resolved => 7,
    WorkOrderStatus.closed || WorkOrderStatus.confirmed || WorkOrderStatus.cancelled => 8,
  };

  /// SE-facing label ("New" for an assigned-but-not-accepted job).
  static String engineerLabel(WorkOrderStatus s) => switch (s) {
    WorkOrderStatus.assigned => 'New',
    WorkOrderStatus.resolved => 'Awaiting verify',
    _ => s.label,
  };

  /// Status → tone key (`ok|warn|bad|info|mute`) per the designs' tone map.
  static String tone(WorkOrderStatus s) => switch (s) {
    WorkOrderStatus.unassigned || WorkOrderStatus.escalated => 'bad',
    WorkOrderStatus.assigned || WorkOrderStatus.accepted || WorkOrderStatus.enRoute || WorkOrderStatus.onSite => 'info',
    WorkOrderStatus.repairing || WorkOrderStatus.onHold || WorkOrderStatus.reopened => 'warn',
    WorkOrderStatus.resolved || WorkOrderStatus.confirmed => 'ok',
    WorkOrderStatus.closed || WorkOrderStatus.cancelled => 'mute',
  };

  /// Bay is locked for riders from report until the Station Manager
  /// confirms the fix (closing alone does not unlock).
  static bool keepsBayLocked(WorkOrderStatus s) => s != WorkOrderStatus.confirmed && s != WorkOrderStatus.cancelled;

  /// Due time from priority SLA.
  static DateTime dueFor(Priority p, DateTime createdAt) => createdAt.add(p.sla);
}
