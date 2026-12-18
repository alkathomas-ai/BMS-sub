import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di.dart';
import '../../../../app/routes.dart';
import '../../../../core/format.dart';
import '../../../../core/ui_feedback.dart';
import '../../../../core/widgets/widgets.dart';
import '../cubit/verify_cubit.dart';
import '../widgets/wo_detail_widgets.dart';
import '../widgets/wo_timeline.dart';

/// SM 04 Verify and close (VerifyStory behaviour for every work order).
class VerifyPage extends StatelessWidget {
  const VerifyPage({super.key, required this.workOrderId});
  final String workOrderId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => VerifyCubit(workOrderId, di<WorkOrderRepository>()),
    child: const FeedbackListener<VerifyCubit, VerifyState>(child: _VerifyView()),
  );
}

/// First name of the Station Manager who confirms fixes at [stationId].
String? stationManagerFor(String stationId) => Fixtures.snehaStations.contains(stationId) ? 'Sneha' : null;

class _VerifyView extends StatelessWidget {
  const _VerifyView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<VerifyCubit, VerifyState>(
      builder: (context, s) {
        final c = context.read<VerifyCubit>();
        final wo = s.workOrder;
        if (s.status != LoadStatus.ready || wo == null || !s.found) {
          return SvcStatusPage(status: s.status, error: s.error, onRetry: c.retry, notFound: !s.found);
        }
        if (s.outcome != null) return _Result(state: s);
        final t = context.bms;
        final first = SvcFormat.first(wo.assigneeName);
        final r = wo.resolution;
        final resolvedAt = wo.events.where((e) => e.title == 'Marked resolved').lastOrNull?.at;
        final canVerify = wo.status == WorkOrderStatus.resolved;
        final fixedAt = wo.events.where((e) => e.status == WorkOrderStatus.resolved).lastOrNull?.at ?? resolvedAt;
        return SvcScreen(
          gap: 16,
          bottomBar: canVerify ? _BottomBar(state: s) : null,
          children: [
            SvcHeaderRow(
              onBack: () => context.canPop() ? context.pop() : context.go(Routes.smWorkOrders),
              title: Text(
                '${wo.id} · Verify',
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
                const SizedBox(height: 4),
                Text(
                  [wo.asset.label, if (wo.asset.packId != null) wo.asset.packId!].join(' · '),
                  style: SvcText.s(14, color: t.mute),
                ),
                const SizedBox(height: 12),
                WoProgress8(
                  step: WorkOrderWorkflow.smStep(wo.status),
                  label: canVerify ? 'Verify' : smStepLabel(wo.status),
                ),
              ],
            ),
            if (!canVerify)
              SvcStatusStrip(
                title: '${wo.id} is ${wo.status.label.toLowerCase()} now',
                subtitle: 'Only resolved work orders can be verified.',
                icon: BmsIcons.alert,
                tone: BmsTone.info,
              ),
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: t.surf,
                borderRadius: BorderRadius.circular(24),
                border: Border.all(color: t.line),
              ),
              child: Row(
                children: [
                  SvcAvatar(
                    initials: SvcFormat.initials(wo.assigneeName ?? '?'),
                    size: 44,
                    background: t.surf2,
                    foreground: t.text,
                    fontSize: 14,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(wo.assigneeName ?? '—', style: SvcText.strong(15, t.text)),
                        Text(
                          fixedAt == null ? wo.asset.label : 'Marked fixed · ${BmsFormat.hm(fixedAt)}',
                          style: SvcText.s(12, color: t.mute),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  // Scales down rather than overflowing at large text sizes.
                  Flexible(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerRight,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            r == null ? '—' : SvcFormat.hm(Duration(minutes: r.minutes)).replaceAll(' m', ' min'),
                            style: SvcText.h1(20, t.accText),
                          ),
                          Text('time to repair', style: SvcText.s(11, color: t.mute)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SvcSection(label: first.isEmpty ? 'Engineer’s evidence' : '$first’s evidence'),
                const SizedBox(height: 10),
                _Evidence(workOrder: wo),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                SvcSection(label: 'Safety checks', trailing: '${s.checks.length} of 4'),
                const SizedBox(height: 10),
                for (final (i, label) in s.checkLabels.indexed) ...[
                  if (i > 0) const SizedBox(height: 8),
                  SvcCheckRow(
                    key: Key('safety-$i'),
                    label: label,
                    checked: s.checks.contains(i),
                    onChanged: canVerify ? (_) => c.toggle(i) : null,
                  ),
                ],
              ],
            ),
          ],
        );
      },
    );
  }
}

/// 84px evidence tile: glyph top-left, title + caption bottom-left.
class _EvidenceTile extends StatelessWidget {
  const _EvidenceTile({required this.icon, required this.title, required this.caption});
  final String icon;
  final String title;
  final String caption;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Container(
      height: 84,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(color: t.surf2, borderRadius: BorderRadius.circular(14)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          BmsIcon(icon, size: 18, color: t.mute),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: SvcText.strong(12, t.text), maxLines: 1, overflow: TextOverflow.ellipsis),
              Text(
                caption,
                style: SvcText.s(11, color: t.mute),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EvidenceRow extends StatelessWidget {
  const _EvidenceRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(label, style: SvcText.s(13, color: t.mute)),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(value, textAlign: TextAlign.end, style: SvcText.strong(13, t.text)),
        ),
      ],
    );
  }
}

class _Evidence extends StatelessWidget {
  const _Evidence({required this.workOrder});
  final WorkOrder workOrder;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final r = workOrder.resolution;
    final photos = (r?.photoCount ?? 0).clamp(0, 3);
    final tiles = <(String, String, String)>[
      (BmsIcons.camera, 'Before', 'Photo'),
      (
        BmsIcons.box,
        (r?.parts.isNotEmpty ?? false) ? 'New pack' : 'During',
        (r?.parts.isNotEmpty ?? false) ? r!.parts.first : 'Photo',
      ),
      (BmsIcons.camera, 'After', 'Photo'),
    ];
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: t.surf,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: t.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (photos > 0) ...[
            Row(
              children: [
                for (var i = 0; i < 3; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: i < photos
                        ? _EvidenceTile(icon: tiles[i].$1, title: tiles[i].$2, caption: tiles[i].$3)
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 14),
          ],
          if (r?.notes != null || r?.summary != null)
            Text(r!.notes ?? r.summary, style: SvcText.s(14, color: t.text, height: 1.5)),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.only(top: 12),
            decoration: BoxDecoration(
              border: Border(top: BorderSide(color: t.line)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _EvidenceRow(label: 'Root cause', value: r?.rootCause ?? '—'),
                if (r == null || r.parts.isEmpty) ...[
                  const SizedBox(height: 8),
                  const _EvidenceRow(label: 'Parts used', value: 'None'),
                ] else
                  for (final p in r.parts) ...[
                    const SizedBox(height: 8),
                    _EvidenceRow(label: p, value: '× 1'),
                  ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.state});
  final VerifyState state;

  Future<void> _reopen(BuildContext context) async {
    final c = context.read<VerifyCubit>();
    final wo = state.workOrder!;
    final reason = await showSvcSheet<String>(context, builder: (_) => _ReopenSheet(workOrder: wo));
    if (reason != null) await c.reopen(reason);
  }

  Future<void> _escalate(BuildContext context) async {
    final c = context.read<VerifyCubit>();
    final reason = await showWoEscalateSheet(context, state.workOrder!, reasons: woVerifyEscalateReasons);
    if (reason != null) await c.escalate(reason);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final c = context.read<VerifyCubit>();
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (state.allChecked)
          BmsButton(
            key: const Key('approve-close'),
            label: 'Approve and close',
            icon: BmsIcons.check,
            height: 54,
            radius: 16,
            loading: state.busy,
            onPressed: c.approve,
          )
        else
          const SvcDisabledButton(label: 'Tick all 4 checks to close'),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: SvcSoftButton(
                label: 'Reopen',
                icon: BmsIcons.cycle,
                height: 48,
                radius: 14,
                background: t.surf,
                bordered: true,
                onPressed: state.busy ? null : () => _reopen(context),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SvcSoftButton(
                label: 'Escalate',
                icon: BmsIcons.arrowUp,
                height: 48,
                radius: 14,
                background: t.surf,
                bordered: true,
                iconColor: t.bad,
                onPressed: state.busy ? null : () => _escalate(context),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ReopenSheet extends StatefulWidget {
  const _ReopenSheet({required this.workOrder});
  final WorkOrder workOrder;

  @override
  State<_ReopenSheet> createState() => _ReopenSheetState();
}

class _ReopenSheetState extends State<_ReopenSheet> {
  String _reason = reopenReasons.first;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final wo = widget.workOrder;
    final first = SvcFormat.first(wo.assigneeName);
    return SvcSheetBody(
      title: 'Send back to $first?',
      subtitle:
          '${wo.id} goes back to Repairing. $first sees your reason in Today’s jobs and '
          '${wo.asset.shortLabel} stays locked.',
      gap: 8,
      children: [
        for (final r in reopenReasons)
          SvcRadioCard(
            selected: r == _reason,
            tintSelected: true,
            background: t.bg,
            radius: 14,
            padding: const EdgeInsets.symmetric(horizontal: 14),
            onTap: () => setState(() => _reason = r),
            semanticLabel: r,
            child: SizedBox(
              height: 46,
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  r,
                  style: SvcText.s(14, color: t.text, weight: FontWeight.w600),
                ),
              ),
            ),
          ),
        const SizedBox(height: 4),
        BmsButton(
          label: 'Reopen ${wo.id}',
          height: 54,
          radius: 16,
          onPressed: () => Navigator.pop(context, _reason),
        ),
      ],
    );
  }
}

class _Result extends StatelessWidget {
  const _Result({required this.state});
  final VerifyState state;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final wo = state.workOrder!;
    final first = SvcFormat.first(wo.assigneeName);
    final sm = stationManagerFor(wo.asset.stationId);
    final home = BmsButton(label: 'Back to home', height: 54, radius: 16, onPressed: () => context.go(Routes.smHome));
    return switch (state.outcome!) {
      VerifyOutcome.closed => SvcResultView(
        square: true,
        title: '${wo.id} closed',
        body:
            '${sm ?? 'The Station Manager'} has been asked to confirm ${wo.asset.shortLabel} works '
            'before it goes back to riders.',
        actions: [
          Row(
            children: [
              Expanded(
                child: BmsButton.secondary(
                  label: 'Work orders',
                  height: 54,
                  radius: 16,
                  onPressed: () => context.go(Routes.smWorkOrders),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: BmsButton(label: 'Home', height: 54, radius: 16, onPressed: () => context.go(Routes.smHome)),
              ),
            ],
          ),
        ],
        children: [
          _CloseStats(workOrder: wo),
          const SizedBox(height: 14),
          Center(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              decoration: BoxDecoration(
                color: t.surf,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: t.line),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (wo.status == WorkOrderStatus.confirmed)
                    BmsIcon(BmsIcons.check, size: 14, color: t.accText, strokeWidth: 2.6)
                  else
                    const SvcSpinner(size: 14),
                  const SizedBox(width: 8),
                  Text(
                    wo.status == WorkOrderStatus.confirmed
                        ? '${sm ?? 'Station'} confirmed · back in service'
                        : 'Waiting for ${sm ?? 'the station'} to confirm',
                    style: SvcText.strong(13, t.text),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
      VerifyOutcome.reopened => SvcResultView(
        square: true,
        icon: BmsIcons.cycle,
        tone: BmsTone.warn,
        title: 'Reopened · back to $first',
        body: '“${state.reopenReason}”. $first sees it at the top of My jobs. ${wo.asset.shortLabel} stays locked.',
        actions: [home],
      ),
      VerifyOutcome.escalated => SvcResultView(
        square: true,
        icon: BmsIcons.arrowUp,
        tone: BmsTone.bad,
        title: 'Escalated to Super Admin',
        body: 'Kiran Das has been notified. ${wo.id} stays open until he decides.',
        actions: [home],
      ),
    };
  }
}

/// Closed summary tiles: repair time, report to close, in time / overdue.
class _CloseStats extends StatelessWidget {
  const _CloseStats({required this.workOrder});
  final WorkOrder workOrder;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final wo = workOrder;
    final now = di<Clock>().now();
    final mins = wo.resolution?.minutes;
    final tiles = <(String, String)>[
      (mins == null ? '—' : SvcFormat.hm(Duration(minutes: mins)), 'repair time'),
      (SvcFormat.hm(now.difference(wo.createdAt)), 'report to close'),
      (now.isAfter(wo.dueAt) ? 'Overdue' : 'In time', 'due ${BmsFormat.hm(wo.dueAt)}'),
    ];
    return Row(
      children: [
        for (final (i, x) in tiles.indexed) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 10),
              decoration: BoxDecoration(
                color: t.surf,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: t.line),
              ),
              child: Column(
                children: [
                  Text(x.$1, style: SvcText.strong(16, t.text), maxLines: 1, overflow: TextOverflow.ellipsis),
                  const SizedBox(height: 2),
                  Text(x.$2, style: SvcText.s(11, color: t.mute)),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}
