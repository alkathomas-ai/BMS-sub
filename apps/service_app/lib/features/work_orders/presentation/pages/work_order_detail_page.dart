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
import '../../../../core/tone.dart';
import '../../../../core/ui_feedback.dart';
import '../../../../core/widgets/widgets.dart';
import '../cubit/work_order_detail_cubit.dart';
import '../widgets/engineer_option.dart';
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
        return SvcScreen(
          bottomBar: _BottomBar(state: s),
          children: [
            if (wo.status == WorkOrderStatus.escalated) _EscalatedBanner(workOrder: wo, now: now),
            SvcHeaderRow(
              onBack: () => context.canPop() ? context.pop() : context.go(Routes.smWorkOrders),
              title: Text(
                wo.id,
                style: SvcText.s(14, color: t.mute, weight: FontWeight.w600),
              ),
              trailing: [
                WoStatusChip(status: wo.status, header: true),
                PriorityChip(priority: wo.priority),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(header: true, child: Text(wo.title, style: SvcText.h1(26, t.text))),
                const SizedBox(height: 12),
                WoProgress8(
                  step: WorkOrderWorkflow.smStep(wo.status),
                  label: smStepLabel(wo.status),
                  hold: hold,
                ),
              ],
            ),
            SvcGrid(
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
                  value: wo.assigneeName ?? 'Not assigned',
                  valueColor: wo.assigneeName == null ? t.mute : null,
                ),
              ],
            ),
            if (wo.description != null) _Notes(text: wo.description!),
            if (hold) _HoldBlock(workOrder: wo, now: now),
            if (!hold && wo.assigneeName != null && wo.status.isOpen)
              _AssignedCard(workOrder: wo, engineer: assignee, now: now),
            if (wo.status == WorkOrderStatus.unassigned) _AssignPicker(state: s, onSelect: c.select),
            const SvcSection(label: 'Timeline'),
            WoTimeline(workOrder: wo, now: now),
          ],
        );
      },
    );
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

class _AssignedCard extends StatelessWidget {
  const _AssignedCard({required this.workOrder, required this.engineer, required this.now});
  final WorkOrder workOrder;
  final Engineer? engineer;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final wo = workOrder;
    final assignedAt = wo.events.where((e) => e.title.contains('ssigned to')).lastOrNull?.at;
    final km = engineer?.distanceKm;
    final (chip, tone) = switch (wo.status) {
      WorkOrderStatus.assigned => ('Waiting to accept', BmsTone.info),
      _ => (wo.status.label, statusTone(wo.status)),
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SvcSection(label: 'Assigned engineer'),
        const SizedBox(height: 10),
        BmsCard(
          radius: 20,
          child: Column(
            children: [
              Row(
                children: [
                  SvcAvatar(initials: SvcFormat.initials(wo.assigneeName!), size: 44, highlighted: true),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(wo.assigneeName!, style: SvcText.strong(16, t.text)),
                        Text(
                          [
                            if (km != null) '${BmsFormat.km(km)} from ${wo.asset.stationName}',
                            if (assignedAt != null) 'notified ${BmsFormat.hm(assignedAt)}',
                          ].join(' · '),
                          style: SvcText.s(12, color: t.mute),
                        ),
                      ],
                    ),
                  ),
                  SvcStatusChip(label: chip, tone: tone),
                ],
              ),
              if (engineer != null) ...[
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: SvcSoftButton(
                        label: 'Call',
                        icon: BmsIcons.phone,
                        onPressed: () => callOrMessage(context, engineer!.phone),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: SvcSoftButton(
                        label: 'Message',
                        icon: BmsIcons.msg,
                        onPressed: () => callOrMessage(context, engineer!.phone, message: true),
                      ),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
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
    final reason = await showReasonSheet(
      context,
      title: 'Escalate to Super Admin',
      subtitle: 'Kiran Das is notified and can take it over.',
      hint: 'What’s blocking this repair?',
      confirmLabel: 'Escalate',
    );
    if (reason != null) await c.escalate(reason);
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
      return BmsButton(
        label: 'Verify and close',
        icon: BmsIcons.shield,
        height: 54,
        radius: 16,
        onPressed: () => context.pushReplacement(Routes.smVerify(wo.id)),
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
        Expanded(child: reassign),
        const SizedBox(width: 10),
        Expanded(
          child: SvcColumnButton(
            label: 'Priority',
            icon: BmsIcons.flag,
            onPressed: state.can(WorkOrderAction.changePriority) && !busy ? () => _priority(context) : null,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(child: escalate),
      ],
    );
  }
}
