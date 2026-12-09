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
import '../../../../core/svc_icons.dart';
import '../../../../core/ui_feedback.dart';
import '../../../../core/widgets/widgets.dart';
import '../cubit/verify_cubit.dart';
import '../widgets/wo_sheets.dart';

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

  static const _icons = [BmsIcons.shield, BmsIcons.temp, BmsIcons.lock, BmsIcons.camera];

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
        return SvcScreen(
          gap: 14,
          bottomBar: canVerify ? _BottomBar(state: s) : null,
          children: [
            SvcHeaderRow(
              onBack: () => context.canPop() ? context.pop() : context.go(Routes.smWorkOrders),
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${wo.id} · Verify',
                    style: SvcText.s(12, color: t.mute, weight: FontWeight.w700),
                  ),
                  Text(wo.title, style: SvcText.h1(21, t.text), maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ),
              trailing: [WoStatusChip(status: wo.status, header: true)],
            ),
            if (!canVerify)
              SvcStatusStrip(
                title: '${wo.id} is ${wo.status.label.toLowerCase()} now',
                subtitle: 'Only resolved work orders can be verified.',
                icon: BmsIcons.alert,
                tone: BmsTone.info,
              ),
            BmsHeroCard(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  SvcAvatar(
                    initials: SvcFormat.initials(wo.assigneeName ?? '?'),
                    size: 46,
                    highlighted: true,
                    fontSize: 14,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(wo.assigneeName ?? '—', style: SvcText.strong(15, t.hText)),
                        Text(
                          '${wo.asset.label}${resolvedAt == null ? '' : ' · resolved ${BmsFormat.hm(resolvedAt)}'}',
                          style: SvcText.s(12, color: t.hMute),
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
                            style: SvcText.h1(22, t.hAcc),
                          ),
                          Text('to repair', style: SvcText.s(11, color: t.hMute)),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            SvcSection(label: first.isEmpty ? 'Engineer’s evidence' : '$first’s evidence'),
            _Evidence(workOrder: wo),
            SvcSection(label: 'Safety checks', trailing: '${s.checks.length} of 4'),
            for (final (i, label) in s.checkLabels.indexed)
              SvcCheckRow(
                key: Key('safety-$i'),
                label: label,
                icon: _icons[i],
                checked: s.checks.contains(i),
                onChanged: canVerify ? (_) => c.toggle(i) : null,
              ),
          ],
        );
      },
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
    const bars = [Color(0xFFFF7A6B), Color(0xFFC9CED3), Color(0xFFC8F560)];
    const labels = ['Before', 'During', 'After'];
    final checklist = workOrder.checklistDone.isEmpty ? 5 : workOrder.checklistDone.length;
    return BmsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (photos > 0)
            Row(
              children: [
                for (var i = 0; i < 3; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: i < photos
                        ? SvcCabinetThumb(barColor: bars[i], label: '${labels[i]} photo')
                        : const SizedBox.shrink(),
                  ),
                ],
              ],
            ),
          if (r?.notes != null || r?.summary != null) ...[
            const SizedBox(height: 12),
            Text(r!.notes ?? r.summary, style: SvcText.s(14, color: t.text, height: 1.5)),
          ],
          const SizedBox(height: 4),
          SvcKvRow(icon: BmsIcons.check, iconColor: t.accText, label: 'Checklist', value: '$checklist of 5'),
          SvcKvRow(
            icon: BmsIcons.box,
            iconColor: t.info,
            label: 'Parts used · from van stock',
            value: (r?.parts.isEmpty ?? true) ? 'None' : r!.parts.join(', '),
          ),
          SvcKvRow(
            icon: SvcIcons.fault(r?.rootCause ?? ''),
            iconColor: t.warn,
            label: 'Root cause',
            value: r?.rootCause ?? '—',
          ),
          SvcKvRow(icon: BmsIcons.camera, label: 'Photos', value: '${r?.photoCount ?? 0}'),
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
    final reason = await showReasonSheet(
      context,
      title: 'Escalate to Super Admin',
      subtitle: 'Kiran Das is notified and can take it over.',
      hint: 'What needs Kiran’s decision?',
      rows: 3,
      confirmLabel: 'Escalate',
    );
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
                radius: 16,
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
                radius: 16,
                background: t.surf,
                bordered: true,
                color: t.bad,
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
      title: 'Reopen ${wo.id}?',
      subtitle: 'It goes back to $first as Reopened. ${wo.asset.shortLabel} stays locked.',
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
          label: 'Send back to $first',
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
        actions: [home],
        children: [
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
