import 'package:bms_core/bms_core.dart';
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
import '../../../work_orders/presentation/widgets/wo_sheets.dart';
import '../../data/onboarding_repository.dart';
import '../cubit/onboarding_cubit.dart';
import '../widgets/onboarding_tracker.dart';

/// SM 05 Station onboarding review (Station7). Shows the live request at any
/// stage; the Approve / Reject actions only at "Site report · your review".
class OnboardingReviewPage extends StatelessWidget {
  const OnboardingReviewPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => OnboardingCubit(di<OnboardingRepository>()),
    child: const FeedbackListener<OnboardingCubit, OnboardingState>(child: _ReviewView()),
  );
}

class _ReviewView extends StatefulWidget {
  const _ReviewView();

  @override
  State<_ReviewView> createState() => _ReviewViewState();
}

enum _Done { approved, rejected }

class _ReviewViewState extends State<_ReviewView> {
  _Done? _done;

  Future<void> _approve(OnboardingCubit c) async {
    if (await c.approve() && mounted) setState(() => _done = _Done.approved);
  }

  Future<void> _reject(OnboardingCubit c, OnboardingRequest r) async {
    final reason = await showReasonSheet(
      context,
      title: 'Reject ${r.stationName}?',
      subtitle: 'The applicant sees your reason. This can’t be undone from the app.',
      hint: 'e.g. Site floods in monsoon, no covered parking',
      confirmLabel: 'Reject site',
    );
    if (reason == null || !mounted) return;
    if (await c.reject(reason) && mounted) setState(() => _done = _Done.rejected);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OnboardingCubit, OnboardingState>(
      builder: (context, s) {
        final c = context.read<OnboardingCubit>();
        final r = s.request;
        if (s.status != LoadStatus.ready || r == null) {
          return SvcStatusPage(status: s.status, error: s.error, onRetry: c.retry);
        }
        if (_done != null) return _Result(request: r, done: _done!);
        final t = context.bms;
        final now = di<Clock>().now();
        final reviewing = r.stage == OnboardingStage.siteReview && !r.rejected;
        return SvcScreen(
          bottomBar: reviewing
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    BmsButton(
                      key: const Key('onboarding-approve'),
                      label: 'Approve and send to Admin',
                      icon: SvcIcons.arrowRight,
                      height: 54,
                      radius: 16,
                      loading: s.busy,
                      onPressed: () => _approve(c),
                    ),
                    const SizedBox(height: 8),
                    SvcSoftButton(
                      label: 'Reject this site',
                      height: 48,
                      color: t.bad,
                      background: t.surf,
                      bordered: true,
                      onPressed: s.busy ? null : () => _reject(c, r),
                    ),
                  ],
                )
              : null,
          children: [
            SvcHeaderRow(
              onBack: () => context.canPop() ? context.pop() : context.go(Routes.smHome),
              title: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Station onboarding',
                      style: SvcText.s(14, color: t.mute, weight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text('Step ${r.stage.step} of 8', style: SvcText.strong(12, t.mute)),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(r.title, style: SvcText.h1(26, t.text)),
                Text(
                  'Applied by ${r.applicant} · ${SvcFormat.day(r.appliedAt, now)}',
                  style: SvcText.s(13, color: t.mute),
                ),
              ],
            ),
            if (r.rejected)
              SvcStatusStrip(
                title: 'Site rejected',
                subtitle: r.rejectedReason,
                icon: BmsIcons.close,
                tone: BmsTone.bad,
              )
            else if (!reviewing)
              SvcStatusStrip(
                title: switch (r.stage) {
                  OnboardingStage.siteInspection when r.siteEngineerId == null =>
                    'Waiting for a site inspection engineer',
                  OnboardingStage.siteInspection => '${SvcFormat.first(r.siteEngineerName)} is inspecting the site',
                  OnboardingStage.adminStockCheck => 'Waiting on Admin for the stock check',
                  OnboardingStage.hardwareDelivered => 'Hardware delivered · assign the installation',
                  OnboardingStage.installation => '${SvcFormat.first(r.installEngineerName)} is installing',
                  OnboardingStage.live => '${r.stationName} is live',
                  _ => r.stage.label,
                },
                subtitle: 'Nothing to review right now.',
                icon: BmsIcons.clock,
                tone: r.stage == OnboardingStage.live ? BmsTone.ok : BmsTone.info,
              ),
            OnboardingTracker(request: r),
            const SvcSection(label: 'Station specs'),
            Row(
              children: [
                Expanded(
                  child: SvcFactTile(label: 'Cabinets', value: '${r.cabinets}'),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SvcFactTile(label: 'Batteries', value: '${r.batteries}'),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SvcFactTile(label: 'AC chargers', value: '${r.chargers}'),
                ),
              ],
            ),
            BmsCard(
              radius: 20,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              child: Column(
                children: [
                  SvcKvRow(divider: false, label: 'Location', value: r.location),
                  SvcKvRow(label: 'Applicant', value: r.applicant),
                  SvcKvRow(label: 'Notes', value: r.notes),
                ],
              ),
            ),
            const SvcSection(label: 'Step records'),
            if (r.siteReport == null)
              const BmsEmptyState(
                title: 'No site report yet',
                message: 'The engineer’s report shows up here once the site visit is done.',
                icon: BmsIcons.note,
                tone: BmsTone.mute,
              )
            else
              _SiteReportCard(report: r.siteReport!, now: now),
          ],
        );
      },
    );
  }
}

class _SiteReportCard extends StatelessWidget {
  const _SiteReportCard({required this.report, required this.now});
  final SiteReport report;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return BmsCard(
      radius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text('Site visit report', style: SvcText.strong(15, t.text))),
              Text(
                '${report.engineerName} · ${SvcFormat.day(report.sentAt, now)}',
                style: SvcText.s(12, color: t.mute),
              ),
            ],
          ),
          const SizedBox(height: 10),
          for (final check in report.checks)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: [
                  BmsIcon(BmsIcons.check, size: 16, color: t.accText, strokeWidth: 2.6),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(check, style: SvcText.s(13, color: t.text)),
                  ),
                ],
              ),
            ),
          const SizedBox(height: 6),
          SvcKvRow(label: 'Feasible cabinets', value: '${report.cabinets}'),
          SvcKvRow(label: 'Feasible batteries', value: '${report.batteries}'),
          SvcKvRow(label: 'Feasible chargers', value: '${report.chargers}'),
          SvcKvRow(label: 'Photos', value: '${report.photos}'),
        ],
      ),
    );
  }
}

class _Result extends StatelessWidget {
  const _Result({required this.request, required this.done});
  final OnboardingRequest request;
  final _Done done;

  @override
  Widget build(BuildContext context) {
    final approved = done == _Done.approved;
    return SvcResultView(
      title: approved ? 'Sent to Admin' : '${request.stationName} rejected',
      body: approved
          ? 'Admin checks the stock next. You’ll be told when the hardware reaches ${request.stationName}.'
          : '${request.applicant} sees your reason.',
      icon: approved ? BmsIcons.check : BmsIcons.close,
      tone: approved ? BmsTone.ok : BmsTone.bad,
      topAligned: true,
      actions: [
        BmsButton(
          label: 'Back to home',
          icon: BmsIcons.home,
          height: 54,
          radius: 16,
          onPressed: () => context.go(Routes.smHome),
        ),
      ],
      children: [
        BmsCard(
          radius: 20,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
          child: Column(
            children: [
              SvcKvRow(divider: false, label: 'Request', value: request.id),
              SvcKvRow(label: 'Site', value: request.location),
              if (!approved) SvcKvRow(label: 'Reason', value: request.rejectedReason ?? ''),
            ],
          ),
        ),
      ],
    );
  }
}
