import 'package:bms_auth/bms_auth.dart';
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
import '../../../../core/tone.dart';
import '../../../../core/ui_feedback.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../work_orders/presentation/widgets/wo_sheets.dart';
import '../cubit/issue_review_cubit.dart';
import '../widgets/issue_cards.dart';
import '../widgets/issue_escalate_sheet.dart';

/// SM 11 Issue review.
class IssueReviewPage extends StatelessWidget {
  const IssueReviewPage({super.key, required this.issueId});
  final String issueId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => IssueReviewCubit(issueId, di<IssueRepository>(), di<MessageRepository>()),
    child: const FeedbackListener<IssueReviewCubit, IssueReviewState>(child: _IssueView()),
  );
}

/// Issue status chip ("New" / "Asked" / "Ready" …).
(String, BmsTone) issueChip(IssueStatus s) => switch (s) {
  IssueStatus.open => ('New', BmsTone.bad),
  IssueStatus.asked => ('Asked', BmsTone.warn),
  IssueStatus.ready => ('Ready', BmsTone.ok),
  IssueStatus.converted => ('Converted', BmsTone.mute),
  IssueStatus.returned => ('Returned', BmsTone.mute),
};

class _IssueView extends StatelessWidget {
  const _IssueView();

  void _back(BuildContext context) => context.canPop() ? context.pop() : context.go(Routes.smNotifications);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<IssueReviewCubit, IssueReviewState>(
      builder: (context, s) {
        final c = context.read<IssueReviewCubit>();
        final issue = s.issue;
        if (s.status != LoadStatus.ready || issue == null || !s.found) {
          return SvcStatusPage(status: s.status, error: s.error, onRetry: c.retry, notFound: !s.found);
        }
        final reporter = SvcFormat.first(issue.reportedByName);
        if (s.returned) {
          return SvcResultView(
            icon: BmsIcons.cycle,
            tone: BmsTone.warn,
            title: 'Issue returned to $reporter',
            body:
                'She’s been told why. ${issue.asset.kind == AssetKind.bay ? 'Bay ${issue.asset.bayNumber}' : issue.asset.shortLabel} stays locked until she reports it again.',
            actions: [
              BmsButton(
                label: 'Back to notifications',
                height: 54,
                radius: 16,
                onPressed: () => context.go(Routes.smNotifications),
              ),
            ],
          );
        }
        final t = context.bms;
        final (chip, tone) = issueChip(issue.status);
        return SvcScreen(
          gap: 14,
          bottomBar: _BottomBar(state: s, reporter: reporter),
          children: [
            SvcHeaderRow(
              onBack: () => _back(context),
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'New issue · ${BmsFormat.hm(issue.createdAt)}',
                    style: SvcText.s(12, color: t.mute, weight: FontWeight.w700),
                  ),
                  Text(issue.faultType, style: SvcText.h1(21, t.text), maxLines: 1, overflow: TextOverflow.ellipsis),
                ],
              ),
              trailing: [SvcStatusChip(label: chip, tone: tone, header: true)],
            ),
            ReporterCard(issue: issue),
            AssetCard(issue: issue),
            SvcSection(label: 'Conversation with $reporter'),
            _Conversation(state: s, reporter: reporter),
          ],
        );
      },
    );
  }
}

class _Conversation extends StatelessWidget {
  const _Conversation({required this.state, required this.reporter});
  final IssueReviewState state;
  final String reporter;

  Future<void> _ask(BuildContext context) async {
    final c = context.read<IssueReviewCubit>();
    final q = await showReasonSheet(
      context,
      title: 'Ask $reporter',
      label: 'Question',
      hint: 'What do you need to know?',
      initial: 'Is the cabinet fan running?',
      rows: 3,
      confirmLabel: '→ Send to $reporter',
      style: ReasonButtonStyle.primary,
    );
    if (q != null) await c.ask(q);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final me = di<AuthCubit>().state.user?.id;
    return BmsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (state.messages.isEmpty)
            Text(
              'Need more detail before assigning an engineer? Ask $reporter.',
              style: SvcText.s(13, color: t.mute),
            ),
          for (final (i, m) in state.messages.indexed) ...[
            if (i > 0) const SizedBox(height: 10),
            ChatBubble(message: m, mine: m.senderId == me),
          ],
          if (state.waitingForReply) ...[
            const SizedBox(height: 10),
            Row(
              children: [
                const SvcSpinner(size: 14),
                const SizedBox(width: 8),
                Text('Waiting for $reporter', style: SvcText.s(12, color: t.mute)),
              ],
            ),
          ],
          if (state.canAsk) ...[
            const SizedBox(height: 10),
            SvcSoftButton(
              label: 'Ask $reporter a question',
              icon: BmsIcons.msg,
              background: t.bg,
              bordered: true,
              fontSize: 13,
              onPressed: state.busy ? null : () => _ask(context),
            ),
          ],
        ],
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.state, required this.reporter});
  final IssueReviewState state;
  final String reporter;

  Future<void> _return(BuildContext context) async {
    final c = context.read<IssueReviewCubit>();
    final reason = await showReasonSheet(
      context,
      title: 'Return this issue to $reporter?',
      subtitle: 'No work order is created. $reporter sees your reason and can report it again.',
      hint: 'e.g. Duplicate of WO-1035',
      confirmLabel: 'Return issue',
      style: ReasonButtonStyle.secondary,
    );
    if (reason != null) await c.returnToReporter(reason);
  }

  Future<void> _create(BuildContext context) async {
    final c = context.read<IssueReviewCubit>();
    final issue = state.issue!;
    final p = await showCreateFromIssueSheet(context, issue);
    if (p == null || !context.mounted) return;
    final wo = await c.convert(p);
    if (wo != null && context.mounted) context.pushReplacement(Routes.smCreated(wo.id));
  }

  @override
  Widget build(BuildContext context) {
    final issue = state.issue!;
    if (issue.status == IssueStatus.converted && issue.workOrderId != null) {
      return BmsButton(
        label: 'View ${issue.workOrderId}',
        icon: BmsIcons.wo,
        height: 54,
        radius: 16,
        onPressed: () => context.push(Routes.smWorkOrder(issue.workOrderId!)),
      );
    }
    if (!state.canAct) {
      return Text(
        'Returned to $reporter · ${issue.returnReason ?? ''}',
        textAlign: TextAlign.center,
        style: SvcText.s(13, color: context.bms.mute, weight: FontWeight.w600),
      );
    }
    return Row(
      children: [
        Expanded(
          flex: 10,
          child: SvcColumnButton(
            label: 'Send back',
            icon: BmsIcons.cycle,
            onPressed: state.busy ? null : () => _return(context),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 10,
          child: SvcColumnButton(
            label: 'Escalate',
            icon: issueArrowUpIcon,
            color: context.bms.bad,
            onPressed: state.busy
                ? null
                : () => showIssueEscalateSheet(
                    context,
                    issue,
                    onWorkOrders: () => context.go(Routes.smWorkOrders),
                  ),
          ),
        ),
        const SizedBox(width: 8),
        Expanded(
          flex: 15,
          child: BmsButton(
            label: 'Assign engineer',
            icon: BmsIcons.user,
            height: 54,
            radius: 16,
            loading: state.busy,
            onPressed: () => _create(context),
          ),
        ),
      ],
    );
  }
}

/// Confirmation sheet for converting an issue: pick the priority (SLA).
Future<Priority?> showCreateFromIssueSheet(BuildContext context, Issue issue) =>
    showSvcSheet<Priority>(context, builder: (_) => _CreateSheet(issue: issue));

class _CreateSheet extends StatefulWidget {
  const _CreateSheet({required this.issue});
  final Issue issue;

  @override
  State<_CreateSheet> createState() => _CreateSheetState();
}

class _CreateSheetState extends State<_CreateSheet> {
  late Priority _p = widget.issue.priority;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final i = widget.issue;
    return SvcSheetBody(
      title: 'Create work order',
      subtitle:
          '${SvcFormat.first(i.reportedByName)} asked for ${i.priority.label} priority. '
          '${i.asset.shortLabel} stays locked for riders until the work order is closed.',
      children: [
        for (final p in Priority.values)
          SvcRadioCard(
            selected: p == _p,
            background: t.bg,
            radius: 16,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            onTap: () => setState(() => _p = p),
            semanticLabel: p.label,
            child: SizedBox(
              height: 52,
              child: Row(
                children: [
                  SvcSwatch(color: priorityColor(t, p), size: 10),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      p.label,
                      style: SvcText.s(15, color: t.text, weight: FontWeight.w600),
                    ),
                  ),
                  Text('Due in ${p.sla.inHours} h', style: SvcText.s(13, color: t.mute)),
                ],
              ),
            ),
          ),
        BmsButton(
          label: 'Create work order',
          trailingIcon: SvcIcons.arrowRight,
          height: 54,
          radius: 16,
          onPressed: () => Navigator.pop(context, _p),
        ),
      ],
    );
  }
}
