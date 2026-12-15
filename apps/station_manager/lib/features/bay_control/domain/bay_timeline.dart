import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';

import '../../../core/icons.dart';
import '../../../core/ui/sm_people.dart';
import 'bay_view.dart';

enum FixStepState { done, current, future }

/// One row of the "Fix in progress" timeline.
class FixStep {
  const FixStep({required this.title, required this.icon, required this.state, this.subtitle, this.tone});
  final String title;
  final String? subtitle;
  final String icon;
  final FixStepState state;

  /// Overrides the state colour (e.g. on hold, escalated).
  final BmsTone? tone;

  BmsTone get effectiveTone =>
      tone ??
      switch (state) {
        FixStepState.done => BmsTone.ok,
        FixStepState.current => BmsTone.info,
        FixStepState.future => BmsTone.mute,
      };

  @override
  String toString() => '$state $title';
}

/// The fix timeline for a bay (brief §3.4): You reported → Service manager
/// assigned the engineer → the engineer opened the bay on site (from the
/// Service app) → repairing → Service manager verifies → You confirm.
/// Built from the work order's status, fields and events.
List<FixStep> fixTimeline(BayView v) {
  final wo =
      v.activeWorkOrder ?? (v.bay.workOrderId != null && v.workOrder?.id == v.bay.workOrderId ? v.workOrder : null);
  final issue = v.issue;
  final sm = SmRoles.withRole(v.serviceManager, SmRoles.serviceManager);
  String at(DateTime? t, [String? rest]) => [if (t != null) BmsFormat.hm(t), ?rest].join(' · ');

  // 1. Reported.
  final reportedAt = issue?.createdAt ?? BayView.eventAt(wo, (e) => e.title.startsWith('Reported')) ?? wo?.createdAt;
  final steps = <FixStep>[
    if (wo != null && wo.issueId == null && issue == null)
      FixStep(
        title: '$sm raised ${wo.id}',
        subtitle: at(reportedAt, 'bay locked'),
        icon: BmsIcons.flag,
        state: FixStepState.done,
      )
    else
      FixStep(
        title: 'You reported it',
        subtitle: at(reportedAt, 'bay locked'),
        icon: BmsIcons.flag,
        state: FixStepState.done,
      ),
  ];

  if (wo == null) {
    // Only the report exists: the Service manager is reviewing it.
    final asked = issue?.status == IssueStatus.asked;
    steps
      ..add(
        FixStep(
          title: asked ? '$sm asked you a question' : '$sm is reviewing it',
          subtitle: asked ? 'Now · reply in the messages' : 'Now · then assigns an engineer',
          icon: asked ? BmsIcons.msg : BmsIcons.user,
          state: FixStepState.current,
          tone: asked ? BmsTone.warn : null,
        ),
      )
      ..add(
        const FixStep(
          title: 'An engineer repairs it',
          subtitle: 'On site',
          icon: BmsIcons.wrench,
          state: FixStepState.future,
        ),
      )
      ..addAll(_closing(sm, 2));
    return steps;
  }

  final progress = WoProgress.of(workOrder: wo).current;
  final eng = wo.assigneeName == null ? null : SmRoles.withRole(wo.assigneeName!, SmRoles.engineer);
  final engOrAn = eng ?? 'An engineer';

  // 2. Assigned.
  if (wo.status == WorkOrderStatus.unassigned || eng == null) {
    steps.add(
      FixStep(
        title: '$sm is finding an engineer',
        subtitle: 'Now',
        icon: BmsIcons.user,
        state: progress <= 1 ? FixStepState.current : FixStepState.done,
      ),
    );
  } else {
    final assignedAt = BayView.eventAt(
      wo,
      (e) => e.status == WorkOrderStatus.assigned || e.title.startsWith('Assigned'),
    );
    steps.add(
      FixStep(title: '$sm assigned $eng', subtitle: at(assignedAt), icon: BmsIcons.user, state: FixStepState.done),
    );
  }

  // The engineer opens the bay door from the Service app once on site.
  if (wo.doorOpened) {
    final openedAt = BayView.eventAt(wo, (e) => e.title.toLowerCase().contains('door opened'));
    steps.add(
      FixStep(
        title: '$engOrAn opened Bay ${v.bay.number} on site${openedAt == null ? '' : ' · ${BmsFormat.hm(openedAt)}'}',
        subtitle: 'Door opened from the Service app',
        icon: BmsIcons.latch,
        state: FixStepState.done,
      ),
    );
  }

  // 3. Repair.
  if (progress < 2) {
    steps.add(
      FixStep(title: '$engOrAn repairs it', subtitle: 'On site', icon: BmsIcons.wrench, state: FixStepState.future),
    );
  } else if (progress == 2) {
    steps.add(_repairNow(wo, engOrAn));
  } else {
    final resolvedAt = BayView.eventAt(wo, (e) => e.status == WorkOrderStatus.resolved);
    steps.add(
      FixStep(
        title: '$engOrAn fixed it',
        subtitle: at(resolvedAt, wo.resolution?.summary),
        icon: BmsIcons.wrench,
        state: FixStepState.done,
      ),
    );
  }

  steps.addAll(_closing(sm, progress, wo: wo, closedAt: v.closedAt));
  return steps;
}

FixStep _repairNow(WorkOrder wo, String eng) => switch (wo.status) {
  WorkOrderStatus.assigned => FixStep(
    title: '$eng has the job',
    subtitle: 'Now · waiting to accept',
    icon: BmsIcons.wrench,
    state: FixStepState.current,
  ),
  WorkOrderStatus.accepted => FixStep(
    title: '$eng accepted the job',
    subtitle: 'Now · getting ready to travel',
    icon: BmsIcons.wrench,
    state: FixStepState.current,
  ),
  WorkOrderStatus.enRoute => FixStep(
    title: '$eng is on the way',
    subtitle: wo.etaMinutes == null ? 'Now' : 'Now · ETA ${wo.etaMinutes} min',
    icon: BmsIcons.truck,
    state: FixStepState.current,
  ),
  WorkOrderStatus.onSite => FixStep(
    title: '$eng is on site',
    subtitle: 'Now · at ${wo.asset.stationName}',
    icon: BmsIcons.pin,
    state: FixStepState.current,
  ),
  WorkOrderStatus.onHold => FixStep(
    title: '$eng paused the repair',
    subtitle: 'Now · ${wo.holdReason ?? 'on hold'}',
    icon: SmIcons.pause,
    state: FixStepState.current,
    tone: BmsTone.warn,
  ),
  WorkOrderStatus.escalated => FixStep(
    title: 'Escalated to the Super Admin',
    subtitle: 'Now · ${wo.escalationReason ?? 'overdue'}',
    icon: BmsIcons.alert,
    state: FixStepState.current,
    tone: BmsTone.bad,
  ),
  WorkOrderStatus.reopened => FixStep(
    title: '$eng is repairing again',
    subtitle: 'Now · ${wo.reopenReason ?? 'sent back'}',
    icon: BmsIcons.wrench,
    state: FixStepState.current,
  ),
  _ => FixStep(
    title: '$eng is repairing',
    subtitle: 'Now · ${wo.title}',
    icon: BmsIcons.wrench,
    state: FixStepState.current,
  ),
};

/// Verify (step 4) and confirm (step 5).
List<FixStep> _closing(String sm, int progress, {WorkOrder? wo, DateTime? closedAt}) {
  FixStepState state(int i) => progress < i
      ? FixStepState.future
      : progress == i
      ? FixStepState.current
      : FixStepState.done;
  return [
    FixStep(
      title: switch (state(3)) {
        FixStepState.future => '$sm verifies',
        FixStepState.current => '$sm is verifying',
        FixStepState.done => '$sm verified the fix',
      },
      subtitle: switch (state(3)) {
        FixStepState.done => [if (closedAt != null) BmsFormat.hm(closedAt), 'checks passed'].join(' · '),
        FixStepState.current => 'Now · safety checks',
        FixStepState.future => 'Safety checks',
      },
      icon: SmIcons.shieldCheck,
      state: state(3),
    ),
    FixStep(
      title: switch (state(4)) {
        FixStepState.future => 'You confirm the fix',
        FixStepState.current => 'Confirm the fix',
        FixStepState.done => 'You confirmed the fix',
      },
      subtitle: state(4) == FixStepState.current
          ? 'Now · open ${wo?.id ?? 'the work order'} to confirm'
          : 'Bay goes back in service',
      icon: BmsIcons.check,
      state: state(4),
      tone: state(4) == FixStepState.current ? BmsTone.ok : null,
    ),
  ];
}
