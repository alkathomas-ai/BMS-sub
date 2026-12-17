import 'package:bms_auth/bms_auth.dart';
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
import '../../../work_orders/presentation/pages/work_order_detail_page.dart' show copyDirections;
import '../../data/onboarding_repository.dart';
import '../cubit/onboarding_cubit.dart';

/// Site checks (spec §7.2).
const siteChecks = [
  'Power supply rated for 2 cabinets',
  'Earthing pit tested',
  'Covered, ventilated enclosure',
  'Rider access and parking',
  'Network signal for telemetry',
];

/// SE 08 Site visit · Station7 (job SV-0412).
class SiteVisitPage extends StatelessWidget {
  const SiteVisitPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => OnboardingCubit(di<OnboardingRepository>()),
    child: const FeedbackListener<OnboardingCubit, OnboardingState>(child: _SiteVisitView()),
  );
}

class _SiteVisitView extends StatefulWidget {
  const _SiteVisitView();

  @override
  State<_SiteVisitView> createState() => _SiteVisitViewState();
}

class _SiteVisitViewState extends State<_SiteVisitView> {
  final Set<int> _checks = {};
  int _cab = 2;
  int _bat = 24;
  int _chg = 2;
  int _photos = 0;

  void _back() => context.canPop() ? context.pop() : context.go(Routes.seJobs);

  Future<void> _submit(OnboardingCubit c) async {
    final me = di<AuthCubit>().state.user;
    await c.submitSiteReport(
      SiteReport(
        checks: [for (final i in _checks.toList()..sort()) siteChecks[i]],
        cabinets: _cab,
        batteries: _bat,
        chargers: _chg,
        photos: _photos,
        sentAt: di<Clock>().now(),
        engineerName: me?.name ?? 'Engineer',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return BlocBuilder<OnboardingCubit, OnboardingState>(
      builder: (context, s) {
        final c = context.read<OnboardingCubit>();
        final r = s.request;
        if (s.status != LoadStatus.ready || r == null) {
          return SvcStatusPage(status: s.status, error: s.error, onRetry: c.retry);
        }
        final report = r.siteReport;
        if (r.stage != OnboardingStage.siteInspection && report != null) return _Done(request: r, report: report);
        if (r.stage != OnboardingStage.siteInspection || r.rejected) {
          return const SvcStatusPage(status: LoadStatus.ready, notFound: true);
        }
        final ready = _checks.length == siteChecks.length && _photos >= 1;
        return SvcScreen(
          bottomBar: ready
              ? BmsButton(
                  label: 'Submit site report',
                  trailingIcon: SvcIcons.arrowRight,
                  height: 54,
                  radius: 16,
                  loading: s.busy,
                  onPressed: () => _submit(c),
                )
              : SvcDisabledButton(
                  label: _checks.length < siteChecks.length ? 'Finish the site checks' : 'Add at least one photo',
                ),
          children: [
            SvcHeaderRow(
              onBack: _back,
              title: Text(
                '${r.siteJobId} · Site visit',
                style: SvcText.s(14, color: t.mute, weight: FontWeight.w600),
              ),
              trailing: const [SvcStatusChip(label: 'In progress', tone: BmsTone.info, header: true)],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Inspect ${r.stationName} site', style: SvcText.h1(26, t.text)),
                const SizedBox(height: 4),
                Text('From Vikram · report what the site can take', style: SvcText.s(14, color: t.mute)),
              ],
            ),
            BmsCard(
              radius: 24,
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  SvcMap(
                    radius: 0,
                    height: 120,
                    canvas: const Size(350, 120),
                    roads: const [
                      MapLine([Offset(-10, 90), Offset(120, 60), Offset(360, 76)], 12),
                      MapLine([Offset(100, -10), Offset(140, 140)], 8),
                      MapLine([Offset(-10, 24), Offset(360, 34)], 5),
                    ],
                    children: [
                      MapPin(
                        at: const Offset(210, 97),
                        size: const Size(60, 30),
                        child: Container(
                          decoration: BoxDecoration(color: t.chip, borderRadius: BorderRadius.circular(7)),
                        ),
                      ),
                      MapPin(
                        at: const Offset(210, 72),
                        size: const Size(22, 22),
                        child: Container(
                          decoration: BoxDecoration(color: t.acc, shape: BoxShape.circle),
                          child: Center(child: BmsIcon(BmsIcons.bolt, size: 12, color: t.onAcc)),
                        ),
                      ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(r.location, style: SvcText.strong(15, t.text)),
                              Text(
                                '${r.applicant} · asked for ${r.cabinets} cabinets',
                                style: SvcText.s(12, color: t.mute),
                              ),
                            ],
                          ),
                        ),
                        SvcSoftButton(
                          label: 'Navigate',
                          icon: BmsIcons.nav,
                          height: 42,
                          onPressed: () => copyDirections(context, '${r.location}, ${r.area}'),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SvcSection(label: 'Site checks', trailing: '${_checks.length} of 5'),
            Column(
              children: [
                for (final (i, label) in siteChecks.indexed) ...[
                  if (i > 0) const SizedBox(height: 8),
                  SvcCheckRow(
                    label: label,
                    checked: _checks.contains(i),
                    minHeight: 50,
                    onChanged: (_) => setState(() => _checks.contains(i) ? _checks.remove(i) : _checks.add(i)),
                  ),
                ],
              ],
            ),
            const SvcSection(label: 'What’s feasible here'),
            BmsCard(
              radius: 20,
              child: Column(
                children: [
                  _StepRow(
                    label: 'Cabinets',
                    value: _cab,
                    onMinus: _cab > 1 ? () => setState(() => _cab--) : null,
                    onPlus: _cab < 6 ? () => setState(() => _cab++) : null,
                  ),
                  const SizedBox(height: 10),
                  _StepRow(
                    label: 'Batteries',
                    value: _bat,
                    onMinus: _bat > 8 ? () => setState(() => _bat -= 4) : null,
                    onPlus: _bat < 96 ? () => setState(() => _bat += 4) : null,
                  ),
                  const SizedBox(height: 10),
                  _StepRow(
                    label: 'AC chargers',
                    value: _chg,
                    onMinus: _chg > 0 ? () => setState(() => _chg--) : null,
                    onPlus: _chg < 4 ? () => setState(() => _chg++) : null,
                  ),
                ],
              ),
            ),
            SvcSection(label: 'Photos · $_photos'),
            Row(
              children: [
                for (var i = 0; i < 3; i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: i < _photos
                        ? SvcPhotoTile(label: 'Photo ${i + 1}', icon: SvcIcons.image, filled: true)
                        : i == _photos
                        ? SvcPhotoTile(
                            label: 'Add photo',
                            icon: SvcIcons.cameraAlt,
                            onTap: () => setState(() => _photos++),
                          )
                        : const SizedBox.shrink(),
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

class _StepRow extends StatelessWidget {
  const _StepRow({required this.label, required this.value, this.onMinus, this.onPlus});
  final String label;
  final int value;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: SvcText.s(14, color: t.text, weight: FontWeight.w600),
          ),
        ),
        SvcStepper(value: value, label: label, onMinus: onMinus, onPlus: onPlus),
      ],
    );
  }
}

class _Done extends StatelessWidget {
  const _Done({required this.request, required this.report});
  final OnboardingRequest request;
  final SiteReport report;

  @override
  Widget build(BuildContext context) => SvcResultView(
    title: 'Site report sent to Vikram',
    body: 'He reviews it and sends it to Admin for the stock check.',
    square: true,
    topAligned: true,
    actions: [
      BmsButton(label: 'Back to My jobs', height: 54, radius: 16, onPressed: () => context.go(Routes.seJobs)),
    ],
    children: [
      BmsCard(
        radius: 20,
        child: Column(
          children: [
            SvcKvRow(divider: false, label: 'Site checks', value: '${report.checks.length} of 5 passed'),
            SvcKvRow(
              label: 'Feasible',
              value: '${report.cabinets} cabinets · ${report.batteries} batteries · ${report.chargers} chargers',
            ),
            SvcKvRow(label: 'Photos', value: '${report.photos}'),
            SvcKvRow(
              label: 'Sent',
              value: '${SvcFormat.day(report.sentAt, di<Clock>().now())} · ${BmsFormat.hm(report.sentAt)}',
            ),
          ],
        ),
      ),
    ],
  );
}
