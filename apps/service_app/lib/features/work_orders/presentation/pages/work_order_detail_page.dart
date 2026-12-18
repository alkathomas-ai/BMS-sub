import 'dart:math' as math;

import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di.dart';
import '../../../../app/routes.dart';
import '../../../../core/format.dart';
import '../../../../core/svc_icons.dart';
import '../../../../core/ui_feedback.dart';
import '../../../../core/widgets/widgets.dart';
import '../cubit/work_order_detail_cubit.dart';
import '../widgets/engineer_option.dart';
import '../widgets/wo_detail_widgets.dart';
import '../widgets/wo_sheets.dart';
import '../widgets/wo_timeline.dart';

/// SM 03 Work order (unassigned / assigned / on hold / escalated …).
class WorkOrderDetailPage extends StatelessWidget {
  const WorkOrderDetailPage({super.key, required this.workOrderId});
  final String workOrderId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => WorkOrderDetailCubit(workOrderId, di<WorkOrderRepository>(), di<EngineerRepository>()),
    child: const FeedbackListener<WorkOrderDetailCubit, WorkOrderDetailState>(child: _DetailView()),
  );
}

/// Copies a phone number (no dialer plugin in the app yet) and tells the user.
void callOrMessage(BuildContext context, String phone, {bool message = false}) {
  final dial = SvcFormat.dial(phone);
  Clipboard.setData(ClipboardData(text: dial));
  showBmsToast(context, '${message ? 'Message' : 'Call'} $dial · number copied');
}

/// "Navigate": copies the destination (no maps plugin in the app yet) so it
/// can be pasted into any maps app, and tells the user.
void copyDirections(BuildContext context, String place) {
  Clipboard.setData(ClipboardData(text: place));
  showBmsToast(context, 'Address copied · paste it into your maps app');
}

class _DetailView extends StatelessWidget {
  const _DetailView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WorkOrderDetailCubit, WorkOrderDetailState>(
      builder: (context, s) {
        final c = context.read<WorkOrderDetailCubit>();
        final wo = s.workOrder;
        if (s.status != LoadStatus.ready || wo == null || !s.found) {
          return SvcStatusPage(status: s.status, error: s.error, onRetry: c.retry, notFound: !s.found);
        }
        final t = context.bms;
        final now = di<Clock>().now();
        final hold = wo.status == WorkOrderStatus.onHold;
        final assignee = s.engineers.where((e) => e.id == wo.assigneeId).firstOrNull;
        final first = SvcFormat.first(wo.assigneeName);
        return SvcScreen(
          gap: 12,
          bottomBar: _BottomBar(state: s),
          children: [
            if (wo.status == WorkOrderStatus.escalated) _EscalatedBanner(workOrder: wo, now: now),
            _Header(workOrder: wo, state: s),
            WoProgress8(
              step: WorkOrderWorkflow.smStep(wo.status),
              label: smStepLabel(wo.status),
              hold: hold,
            ),
            SvcGrid(
              gap: 10,
              children: [
                SvcFactTile(label: 'Asset', value: wo.asset.label),
                SvcFactTile(
                  label: 'Due',
                  value: wo.status.isOpen ? SvcFormat.due(wo, now) : 'Done',
                  valueColor: wo.status.isOpen
                      ? (wo.isOverdue(now) ? t.bad : (wo.priority == Priority.high ? t.warn : t.text))
                      : t.mute,
                ),
                SvcFactTile(label: 'Raised by', value: _raisedBy(wo)),
                SvcFactTile(
                  label: 'Engineer',
                  value: wo.assigneeName == null ? 'Not assigned' : '${wo.assigneeName} · ${_engineerState(wo)}',
                  valueColor: wo.assigneeName == null ? t.mute : null,
                ),
              ],
            ),
            if (hold) _HoldBlock(workOrder: wo, now: now),
            if (!hold && wo.assigneeName != null && wo.status.isOpen)
              _EngineerCard(workOrder: wo, engineer: assignee, now: now),
            if (wo.status.isOpen) WoNextStepStrip(text: _nextStep(wo, first)),
            if (wo.description != null) _Notes(text: wo.description!),
            if (wo.status == WorkOrderStatus.unassigned) _AssignPicker(state: s, onSelect: c.select),
            WoTimeline(workOrder: wo, now: now),
            if ((wo.resolution?.photoCount ?? 0) > 0)
              WoPhotosCard(
                title: '${first.isEmpty ? 'Engineer' : first}’s photos',
                meta: '${wo.resolution!.photoCount}',
                labels: [
                  for (var i = 0; i < math.min(3, wo.resolution!.photoCount); i++) ['Before', 'After', 'Result'][i],
                ],
              ),
          ],
        );
      },
    );
  }

  static String _engineerState(WorkOrder wo) => switch (wo.status) {
    WorkOrderStatus.assigned => 'notified',
    WorkOrderStatus.accepted => 'accepted',
    WorkOrderStatus.enRoute => 'en route',
    WorkOrderStatus.onSite || WorkOrderStatus.repairing => 'on site',
    WorkOrderStatus.resolved => 'done',
    _ => wo.status.label.toLowerCase(),
  };

  static String _nextStep(WorkOrder wo, String first) {
    final who = first.isEmpty ? 'the engineer' : first;
    return switch (wo.status) {
      WorkOrderStatus.unassigned => 'pick an engineer below, then assign the job.',
      WorkOrderStatus.assigned => 'nothing yet. $who needs to accept the job.',
      WorkOrderStatus.onHold => 'order the part, reassign or escalate.',
      WorkOrderStatus.resolved => 'check $who’s photos and readings, then close ${wo.id}.',
      WorkOrderStatus.escalated => 'Super Admin is deciding. Nothing to do right now.',
      WorkOrderStatus.reopened => 'reassign the job or wait for $who to restart it.',
      _ => 'verify the fix when $who marks it done. Nothing to do right now.',
    };
  }

  static String _raisedBy(WorkOrder wo) {
    final first = wo.events.firstOrNull;
    if (first == null) return BmsFormat.hm(wo.createdAt);
    final who = first.title.startsWith('Reported by ') ? first.title.substring(12) : (first.actorName ?? 'Vikram');
    return '$who · ${BmsFormat.hm(first.at)}';
  }
}

class _Notes extends StatelessWidget {
  const _Notes({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return BmsCard(
      radius: 18,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'NOTES',
            style: SvcText.s(11, color: t.mute, weight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text('“$text”', style: SvcText.s(14, color: t.text, height: 1.45)),
        ],
      ),
    );
  }
}

class _EscalatedBanner extends StatelessWidget {
  const _EscalatedBanner({required this.workOrder, required this.now});
  final WorkOrder workOrder;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final at = workOrder.events.where((e) => e.title.startsWith('Escalated')).lastOrNull?.at;
    final when = at == null ? 'earlier' : (now.difference(at).inMinutes < 2 ? 'just now' : BmsFormat.ago(at, now));
    return SvcStatusStrip(
      title: 'Escalated to Super Admin',
      subtitle: 'Kiran Das notified · $when · stays open until he decides',
      icon: BmsIcons.arrowUp,
      tone: BmsTone.bad,
    );
  }
}

class _HoldBlock extends StatelessWidget {
  const _HoldBlock({required this.workOrder, required this.now});
  final WorkOrder workOrder;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final wo = workOrder;
    final holdAt = wo.events.where((e) => e.title.startsWith('On hold')).lastOrNull?.at;
    final started = wo.events.where((e) => e.title == 'Repair started' || e.title == 'Arrived on site').firstOrNull?.at;
    final mins = holdAt != null && started != null ? holdAt.difference(started).inMinutes : null;
    final first = SvcFormat.first(wo.assigneeName);
    final bay = wo.asset.bayNumber == null ? wo.asset.shortLabel : 'Bay ${wo.asset.bayNumber}';
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SvcSection(label: 'Engineer can’t fix it', color: t.warn),
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: t.warnBg, borderRadius: BorderRadius.circular(20)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  SvcAvatar(initials: SvcFormat.initials(wo.assigneeName ?? '?'), size: 42, background: t.surf),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(wo.assigneeName ?? '', style: SvcText.strong(15, t.text)),
                        Text(
                          [
                            if (holdAt != null) 'Sent ${BmsFormat.hm(holdAt)}',
                            if (mins != null && mins > 0) 'after $mins min on site',
                          ].join(' · '),
                          style: SvcText.s(12, color: t.mute),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                    decoration: BoxDecoration(color: t.surf, borderRadius: BorderRadius.circular(9)),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        BmsIcon(BmsIcons.alert, size: 12, color: t.warn),
                        const SizedBox(width: 4),
                        Text(wo.holdReason ?? 'On hold', style: SvcText.strong(11, t.warn)),
                      ],
                    ),
                  ),
                ],
              ),
              if (wo.holdFinding != null) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                  decoration: BoxDecoration(color: t.surf, borderRadius: BorderRadius.circular(14)),
                  child: Text('“${wo.holdFinding}”', style: SvcText.s(14, color: t.text, height: 1.45)),
                ),
              ],
              const SizedBox(height: 12),
              Wrap(
                spacing: 14,
                runSpacing: 6,
                children: [
                  _Meta(icon: BmsIcons.lock, text: '$bay still locked'),
                  _Meta(icon: BmsIcons.check, text: '${wo.checklistDone.length} of 5 checks done'),
                ],
              ),
              if (wo.partRequested) ...[
                const SizedBox(height: 12),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                  decoration: BoxDecoration(color: t.surf, borderRadius: BorderRadius.circular(14)),
                  child: Row(
                    children: [
                      Container(
                        width: 24,
                        height: 24,
                        decoration: BoxDecoration(color: t.acc, shape: BoxShape.circle),
                        child: Center(child: BmsIcon(BmsIcons.check, size: 13, color: t.onAcc, strokeWidth: 3)),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text('Part requested from depot · $first notified', style: SvcText.strong(13, t.text)),
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

class _Meta extends StatelessWidget {
  const _Meta({required this.icon, required this.text});
  final String icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        BmsIcon(icon, size: 14, color: t.mute),
        const SizedBox(width: 5),
        Text(
          text,
          style: SvcText.s(12, color: t.mute, weight: FontWeight.w600),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.workOrder, required this.state});
  final WorkOrder workOrder;
  final WorkOrderDetailState state;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final wo = workOrder;
    final canPriority = state.can(WorkOrderAction.changePriority) && !state.busy;
    final chip = PriorityChip(priority: wo.priority);
    return SvcHeaderRow(
      onBack: () => context.canPop() ? context.pop() : context.go(Routes.smWorkOrders),
      title: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            '${wo.id} · ${wo.asset.label}',
            style: SvcText.s(12, color: t.mute, weight: FontWeight.w700),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          Semantics(
            header: true,
            child: Text(
              wo.title,
              style: SvcText.h1(20, t.text).copyWith(fontWeight: FontWeight.w800),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
      trailing: [
        if (canPriority)
          Semantics(
            button: true,
            label: 'Change priority',
            child: GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () async {
                final c = context.read<WorkOrderDetailCubit>();
                final p = await showPrioritySheet(context, wo.priority);
                if (p != null && p != wo.priority) await c.changePriority(p);
              },
              child: chip,
            ),
          )
        else
          chip,
      ],
    );
  }
}

class _EngineerCard extends StatelessWidget {
  const _EngineerCard({required this.workOrder, required this.engineer, required this.now});
  final WorkOrder workOrder;
  final Engineer? engineer;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final wo = workOrder;
    final name = wo.assigneeName!;
    final first = SvcFormat.first(name);
    final done = wo.checklistDone.length.clamp(0, 5);
    final assignedAt = wo.events.where((e) => e.title.contains('ssigned to')).lastOrNull?.at;
    final started = wo.events.where((e) => e.title == 'Repair started' || e.title == 'Arrived on site').lastOrNull?.at;
    final km = engineer?.distanceKm;
    final (tag, title, sub, progress) = switch (wo.status) {
      WorkOrderStatus.assigned => (
        'WAITING TO ACCEPT',
        '$first has the job',
        [
          if (km != null) '${BmsFormat.km(km)} from ${wo.asset.stationName}',
          if (assignedAt != null) 'notified ${BmsFormat.hm(assignedAt)}',
        ].join(' · '),
        0.08,
      ),
      WorkOrderStatus.accepted => ('ACCEPTED', '$first accepted the job', 'Heading out soon', 0.15),
      WorkOrderStatus.enRoute => (
        'EN ROUTE',
        '$first is on the way',
        wo.etaMinutes == null ? wo.asset.stationName : 'ETA ${wo.etaMinutes} min · ${wo.asset.stationName}',
        0.3,
      ),
      WorkOrderStatus.resolved => (
        'BACK WITH YOU',
        '$first marked it fixed',
        [
          '5 of 5 repair steps',
          if (wo.resolution != null) '${wo.resolution!.minutes} min on site',
        ].join(' · '),
        1.0,
      ),
      WorkOrderStatus.onSite || WorkOrderStatus.repairing => (
        'NOW WITH THE ENGINEER',
        '$first is repairing on site',
        [
          '$done of 5 repair steps',
          if (started != null) 'started ${BmsFormat.hm(started)}',
        ].join(' · '),
        (done / 5).clamp(0.1, 1.0),
      ),
      _ => (wo.status.label.toUpperCase(), '$first · ${wo.status.label}', wo.asset.stationName, 0.1),
    };
    return WoEngineerStatusCard(
      initials: SvcFormat.initials(name),
      tag: tag,
      title: title,
      sub: sub,
      progress: progress,
    );
  }
}

class _AssignPicker extends StatelessWidget {
  const _AssignPicker({required this.state, required this.onSelect});
  final WorkOrderDetailState state;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SvcSection(label: 'Assign engineer', trailing: 'Your team only'),
        const SizedBox(height: 10),
        for (final (i, e) in state.engineers.indexed) ...[
          if (i > 0) const SizedBox(height: 8),
          EngineerOption(
            engineer: e,
            selected: e.id == state.selectedEngineerId,
            bestFit: e.id == state.bestFitId,
            sub: engineerSub(e, const []),
            onTap: () => onSelect(e.id),
          ),
        ],
      ],
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.state});
  final WorkOrderDetailState state;

  Future<void> _priority(BuildContext context) async {
    final c = context.read<WorkOrderDetailCubit>();
    final p = await showPrioritySheet(context, state.workOrder!.priority);
    if (p != null && p != state.workOrder!.priority) await c.changePriority(p);
  }

  Future<void> _escalate(BuildContext context) async {
    final c = context.read<WorkOrderDetailCubit>();
    final reason = await showWoEscalateSheet(context, state.workOrder!);
    if (reason != null) await c.escalate(reason);
  }

  Future<void> _message(BuildContext context) {
    final wo = state.workOrder!;
    final eng = state.engineers.where((e) => e.id == wo.assigneeId).firstOrNull;
    return showWoMessageSheet(
      context,
      engineerName: wo.assigneeName ?? 'Engineer',
      subtitle: '${wo.status.label} · ${wo.asset.stationName} · ${wo.id}',
      onSend: (_) {
        if (eng != null) callOrMessage(context, eng.phone, message: true);
      },
    );
  }

  Future<void> _reassign(BuildContext context) async {
    final c = context.read<WorkOrderDetailCubit>();
    final id = await showReassignSheet(context, workOrder: state.workOrder!, engineers: state.engineers);
    if (id != null) await c.reassign(id);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final wo = state.workOrder!;
    final c = context.read<WorkOrderDetailCubit>();
    final busy = state.busy;
    if (wo.status == WorkOrderStatus.unassigned) {
      final first = SvcFormat.first(state.selected?.name);
      return Row(
        children: [
          SizedBox(
            width: 52,
            child: BmsIconButton(
              icon: BmsIcons.flag,
              semanticLabel: 'Change priority',
              size: 52,
              radius: 16,
              onPressed: () => _priority(context),
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            width: 52,
            child: BmsIconButton(
              icon: BmsIcons.arrowUp,
              semanticLabel: 'Escalate to Super Admin',
              size: 52,
              radius: 16,
              color: t.bad,
              onPressed: state.can(WorkOrderAction.escalate) ? () => _escalate(context) : null,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: BmsButton(
              label: first.isEmpty ? 'Pick an engineer' : 'Assign $first',
              height: 52,
              radius: 16,
              loading: busy,
              onPressed: state.selected == null ? null : c.assign,
            ),
          ),
        ],
      );
    }
    if (wo.status == WorkOrderStatus.resolved) {
      final fixedAt =
          wo.events.where((e) => e.status == WorkOrderStatus.resolved).lastOrNull?.at ?? wo.events.lastOrNull?.at;
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          WoFixedBanner(
            title:
                '${SvcFormat.first(wo.assigneeName).isEmpty ? 'Engineer' : SvcFormat.first(wo.assigneeName)} marked it fixed'
                '${fixedAt == null ? '' : ' · ${BmsFormat.hm(fixedAt)}'}',
            sub: 'Check the evidence, then close ${wo.id}',
            onVerify: () => context.pushReplacement(Routes.smVerify(wo.id)),
          ),
        ],
      );
    }
    if (!wo.status.isOpen) {
      return Text(
        wo.status == WorkOrderStatus.confirmed
            ? 'Closed · ${wo.asset.shortLabel} is back in service'
            : 'Closed · waiting for the station to confirm the fix',
        textAlign: TextAlign.center,
        style: SvcText.s(13, color: t.mute, weight: FontWeight.w600),
      );
    }
    final message = SvcColumnButton(
      label: 'Message',
      icon: 'M4 5h16v11H9l-5 4z',
      onPressed: wo.assigneeId != null && !busy ? () => _message(context) : null,
    );
    final reassign = SvcColumnButton(
      label: 'Reassign',
      icon: SvcIcons.swap,
      onPressed: state.can(WorkOrderAction.reassign) && !busy ? () => _reassign(context) : null,
    );
    final escalate = SvcColumnButton(
      label: 'Escalate',
      icon: BmsIcons.arrowUp,
      color: t.bad,
      onPressed: state.can(WorkOrderAction.escalate) && !busy ? () => _escalate(context) : null,
    );
    if (wo.status == WorkOrderStatus.onHold) {
      return Row(
        children: [
          Expanded(
            flex: 14,
            child: SvcColumnButton(
              label: wo.partRequested ? 'Part ordered' : 'Order part',
              icon: BmsIcons.box,
              primary: true,
              onPressed: state.can(WorkOrderAction.orderPart) && !busy ? c.orderPart : null,
            ),
          ),
          const SizedBox(width: 10),
          Expanded(flex: 10, child: reassign),
          const SizedBox(width: 10),
          Expanded(flex: 10, child: escalate),
        ],
      );
    }
    return Row(
      children: [
        Expanded(child: message),
        const SizedBox(width: 8),
        Expanded(child: reassign),
        const SizedBox(width: 8),
        Expanded(child: escalate),
      ],
    );
  }
}
