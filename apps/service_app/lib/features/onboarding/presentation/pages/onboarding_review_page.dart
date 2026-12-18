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
import 'onboarding_assign_page.dart';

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
  int? _packs;

  Future<void> _reject(OnboardingCubit c, OnboardingRequest r) async {
    final reason = await showReasonSheet(
      context,
      title: 'Reject ${onboardingStationLabel(r.stationName)}?',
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
        final assign = assignStageOf(r) != null;
        final live = r.stage == OnboardingStage.live;
        final packs = _packs ?? r.siteReport?.batteries ?? r.batteries;
        final nowStep = onboardingNowStep(r);
        final info = _nowInfo(r);
        return SvcScreen(
          bottomBar: reviewing
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    BmsActionButton(
                      key: const Key('onboarding-approve'),
                      label: 'Request $packs packs from Inventory',
                      successLabel: 'Sent to Inventory',
                      icon: SvcIcons.arrowRight,
                      height: 54,
                      radius: 16,
                      onPressed: s.busy ? null : c.approve,
                      onSuccess: () => setState(() => _done = _Done.approved),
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
              : assign
              ? BmsButton(
                  key: const Key('onboarding-pick-engineer'),
                  label: assignStageOf(r) == OnboardingAssignStage.install
                      ? 'Assign installation'
                      : 'Send an engineer to inspect',
                  icon: SvcIcons.arrowRight,
                  height: 54,
                  radius: 16,
                  onPressed: () => context.pushReplacement(Routes.smOnboardingAssign),
                )
              : live
              ? BmsButton(
                  label: 'Done · back to home',
                  height: 54,
                  radius: 16,
                  onPressed: () => context.go(Routes.smHome),
                )
              : r.rejected
              ? null
              : Container(
                  height: 54,
                  decoration: BoxDecoration(color: t.surf2, borderRadius: BorderRadius.circular(16)),
                  alignment: Alignment.center,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SvcDot(color: info.color(t)),
                      const SizedBox(width: 8),
                      Text(info.wait, style: SvcText.strong(15, t.mute)),
                    ],
                  ),
                ),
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
                  Text(onboardingStepNo(r), style: SvcText.strong(12, t.mute)),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${onboardingStationLabel(r.stationName)} · ${r.area}', style: SvcText.h1(26, t.text)),
                const SizedBox(height: 4),
                Text(
                  'Requested by ${r.applicant} on the BMS website · handed over by Super Admin, ${SvcFormat.day(r.appliedAt, now)}',
                  style: SvcText.s(14, color: t.mute),
                ),
              ],
            ),
            if (r.rejected)
              SvcStatusStrip(
                title: 'Site rejected',
                subtitle: r.rejectedReason,
                icon: BmsIcons.close,
                tone: BmsTone.bad,
              ),
            OnboardingTracker(request: r),
            if (!r.rejected) ...[
              _Overline(info.tag),
              BmsCard(
                radius: 20,
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Text(info.title, style: SvcText.strong(16, t.text)),
                    const SizedBox(height: 4),
                    Text(info.desc, style: SvcText.s(13, color: t.mute, height: 1.45)),
                    if (reviewing) ...[
                      const SizedBox(height: 12),
                      _ReportPills(report: r.siteReport),
                      const SizedBox(height: 10),
                      _KitTiles(request: r),
                      const SizedBox(height: 10),
                      _PackStepper(
                        asked: r.siteReport?.batteries ?? r.batteries,
                        engineer: SvcFormat.first(r.siteEngineerName),
                        cabinets: r.cabinets,
                        packs: packs,
                        onChanged: (v) => setState(() => _packs = v),
                      ),
                    ] else if (info.rows.isNotEmpty) ...[
                      const SizedBox(height: 12),
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
                        decoration: BoxDecoration(color: t.bg, borderRadius: BorderRadius.circular(16)),
                        child: Column(
                          children: [
                            for (final (i, row) in info.rows.indexed)
                              SvcKvRow(divider: i > 0, label: row.$1, value: row.$2),
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ],
            const _Overline('Station specs'),
            Row(
              children: [
                Expanded(
                  child: _SpecTile(value: '${r.cabinets}', label: 'Cabinets'),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _SpecTile(value: '${r.cabinets * 6}', label: 'Bays'),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _SpecTile(value: '${r.batteries}', label: 'Packs'),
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
                  SvcKvRow(label: 'Ticket', value: '${r.id} · approved ${SvcFormat.day(r.appliedAt, now)}'),
                  SvcKvRow(
                    label: 'Station manager',
                    value: nowStep >= 10 ? r.handoverTo : 'Login after install',
                  ),
                  if (r.notes.isNotEmpty) SvcKvRow(label: 'Notes', value: r.notes),
                ],
              ),
            ),
            if (r.siteReport != null) ...[
              const _Overline('Step records'),
              _SiteReportCard(report: r.siteReport!, now: now),
              if (nowStep >= 7) _StockCard(request: r),
            ],
          ],
        );
      },
    );
  }
}

class _NowInfo {
  const _NowInfo({
    required this.tag,
    required this.title,
    required this.desc,
    required this.wait,
    this.rows = const [],
    this.tone = BmsTone.info,
  });
  final String tag;
  final String title;
  final String desc;
  final String wait;
  final List<(String, String)> rows;
  final BmsTone tone;

  Color color(BmsTokens t) => t.tone(tone).$2;
}

_NowInfo _nowInfo(OnboardingRequest r) {
  final siteEng = SvcFormat.first(r.siteEngineerName);
  final installEng = SvcFormat.first(r.installEngineerName);
  final station = onboardingStationLabel(r.stationName);
  final id = r.id.split('-').last;
  return switch (r.stage) {
    OnboardingStage.requested || OnboardingStage.approved => const _NowInfo(
      tag: 'YOUR TURN',
      title: 'Send an engineer to inspect the site',
      desc: 'Nothing is ordered until an engineer checks power, space and network and says the site is OK.',
      wait: 'Waiting for Admin',
      tone: BmsTone.ok,
    ),
    OnboardingStage.siteInspection when r.siteEngineerId == null => _NowInfo(
      tag: 'YOUR TURN',
      title: 'Send an engineer to inspect the site',
      desc:
          'Nothing is ordered until an engineer checks power, space and network at ${r.area} and says the site is OK.',
      wait: 'Pick an engineer',
      tone: BmsTone.ok,
    ),
    OnboardingStage.siteInspection => _NowInfo(
      tag: 'WITH ENGINEER',
      title: '$siteEng is inspecting the site',
      desc: 'Visit booked · 5 site checks. You get the report and photos here when the engineer files it.',
      wait: 'Waiting for $siteEng',
      rows: [
        ('Engineer', r.siteEngineerName ?? ''),
        ('Checks', 'Power · space · network · access · safety'),
        ('Job', 'Site visit · ${r.siteJobId}'),
      ],
    ),
    OnboardingStage.siteReview => _NowInfo(
      tag: 'YOUR TURN',
      title: '$siteEng says the site is OK',
      desc:
          'Ask the Inventory manager for the packs and kit the engineer listed. Change the pack count if you need more or fewer.',
      wait: '',
      tone: BmsTone.ok,
    ),
    OnboardingStage.adminStockCheck => _NowInfo(
      tag: 'WITH INVENTORY MANAGER',
      title: 'Inventory manager is picking the packs',
      desc: 'Request IR-$id sent. Every pack is logged by its ID before it leaves the warehouse.',
      wait: 'Waiting for Inventory manager',
      rows: [
        ('Request', 'IR-$id'),
        ('Packs', '${r.batteries} · ${r.cabinets} cabinets · ${r.chargers} chargers'),
        ('Ships from', 'Kochi warehouse'),
      ],
    ),
    OnboardingStage.hardwareDelivered when r.installEngineerId == null => _NowInfo(
      tag: 'YOUR TURN',
      title: 'Kit is at $station · assign the installer',
      desc:
          '${r.batteries} packs, ${r.cabinets} cabinets and ${r.chargers} chargers are on site. Pick the engineer who installs and tests every bay.',
      wait: 'Pick an engineer',
      tone: BmsTone.ok,
    ),
    OnboardingStage.hardwareDelivered || OnboardingStage.installation => _NowInfo(
      tag: 'WITH ENGINEER',
      title: '$installEng is installing $station',
      desc:
          'Cabinets are mounted. The engineer tests all ${r.cabinets * 6} bays with a test swap before marking it complete.',
      wait: 'Waiting for $installEng',
      rows: [
        ('Engineer', r.installEngineerName ?? ''),
        ('Bays to test', '${r.cabinets * 6}'),
        ('Job', 'Install and hand over · ${r.installJobId}'),
      ],
    ),
    OnboardingStage.live => _NowInfo(
      tag: 'STATION LIVE',
      title: '$station is live',
      desc: '${r.handoverTo} got their login. Riders can now swap at ${r.area}.',
      wait: '',
      tone: BmsTone.ok,
      rows: [('Station manager', r.handoverTo), ('Phone', r.handoverPhone), ('App', 'Station Manager app')],
    ),
  };
}

class _Overline extends StatelessWidget {
  const _Overline(this.text);
  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    style: SvcText.s(11, color: context.bms.accText, weight: FontWeight.w600).copyWith(letterSpacing: 0.66),
  );
}

class _SpecTile extends StatelessWidget {
  const _SpecTile({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return BmsCard(
      radius: 18,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: SvcText.strong(22, t.text)),
          Text(label, style: SvcText.s(12, color: t.mute)),
        ],
      ),
    );
  }
}

class _ReportPills extends StatelessWidget {
  const _ReportPills({required this.report});
  final SiteReport? report;

  @override
  Widget build(BuildContext context) {
    final n = report?.checks.length ?? 5;
    Widget pill(String text) {
      final t = context.bms;
      return Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          decoration: BoxDecoration(color: t.chip, borderRadius: BorderRadius.circular(12)),
          child: Row(
            children: [
              BmsIcon(BmsIcons.check, size: 14, color: t.accText, strokeWidth: 2.6),
              const SizedBox(width: 8),
              Expanded(
                child: Text(text, style: SvcText.strong(12, t.accText), maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
        ),
      );
    }

    return Row(children: [pill('$n of $n site checks'), const SizedBox(width: 8), pill('OK to set up')]);
  }
}

class _KitTiles extends StatelessWidget {
  const _KitTiles({required this.request});
  final OnboardingRequest request;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final r = request;
    Widget tile(String icon, int n, String label) => Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 6),
        decoration: BoxDecoration(color: t.bg, borderRadius: BorderRadius.circular(16)),
        child: Column(
          children: [
            BmsIcon(icon, size: 18, color: t.accText),
            const SizedBox(height: 4),
            Text(
              '$n',
              style: SvcText.s(20, color: t.text, weight: FontWeight.w800),
            ),
            Text(
              label,
              style: SvcText.s(11, color: t.mute, weight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
    return Row(
      children: [
        tile('M5 3h14v18H5zM5 9h14M5 15h14M9 6h1M9 12h1M9 18h1', r.cabinets, 'cabinets'),
        const SizedBox(width: 8),
        tile(SvcIcons.grid, r.cabinets * 6, 'bays'),
        const SizedBox(width: 8),
        tile('M9 2v6M15 2v6M6 8h12v4a6 6 0 0 1-12 0zM12 18v4', r.chargers, 'chargers'),
      ],
    );
  }
}

class _PackStepper extends StatelessWidget {
  const _PackStepper({
    required this.asked,
    required this.engineer,
    required this.cabinets,
    required this.packs,
    required this.onChanged,
  });
  final int asked;
  final String engineer;
  final int cabinets;
  final int packs;
  final ValueChanged<int> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    Widget step(String label, String glyph, VoidCallback? onTap) => Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: BmsPressable(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        decoration: BoxDecoration(
          color: t.surf,
          border: Border.all(color: t.line),
        ),
        child: SizedBox(
          width: 36,
          height: 36,
          child: Center(child: Text(glyph, style: SvcText.strong(18, t.text))),
        ),
      ),
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(color: t.bg, borderRadius: BorderRadius.circular(16)),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Packs to request', style: SvcText.strong(14, t.text)),
                Text(
                  '${engineer.isEmpty ? 'Engineer' : engineer} asked for $asked · ${(asked / cabinets / 6).round()} per bay',
                  style: SvcText.s(11, color: t.mute),
                ),
              ],
            ),
          ),
          step('One less', '−', packs > 12 ? () => onChanged(packs - 1) : null),
          SizedBox(
            width: 34,
            child: Text('$packs', textAlign: TextAlign.center, style: SvcText.strong(20, t.text)),
          ),
          step('One more', '+', () => onChanged(packs + 1)),
        ],
      ),
    );
  }
}

class _StockCard extends StatelessWidget {
  const _StockCard({required this.request});
  final OnboardingRequest request;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final r = request;
    return BmsCard(
      radius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text('Packs from Inventory', style: SvcText.strong(15, t.text))),
              Text('IR-${r.id.split('-').last}', style: SvcText.s(12, color: t.mute)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text('Packs delivered', style: SvcText.s(13, color: t.mute)),
              ),
              Text('${r.batteries} of ${r.batteries}', style: SvcText.strong(13, t.text)),
            ],
          ),
          const SizedBox(height: 6),
          Container(
            height: 6,
            decoration: BoxDecoration(color: t.acc, borderRadius: BorderRadius.circular(3)),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: Text('Cabinets and chargers', style: SvcText.s(13, color: t.mute)),
              ),
              Text('${r.cabinets} + ${r.chargers} matched', style: SvcText.strong(13, t.text)),
            ],
          ),
        ],
      ),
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
              Expanded(child: Text('Site inspection report', style: SvcText.strong(15, t.text))),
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
                  const SizedBox(width: 10),
                  Expanded(
                    child: Text(check, style: SvcText.s(13, color: t.text)),
                  ),
                ],
              ),
            ),
          if (report.photos > 0) ...[
            const SizedBox(height: 8),
            Row(
              children: [
                for (var i = 0; i < report.photos.clamp(1, 3); i++) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      height: 52,
                      decoration: BoxDecoration(color: t.surf2, borderRadius: BorderRadius.circular(14)),
                      child: Center(child: BmsIcon(SvcIcons.image, size: 20, color: t.mute)),
                    ),
                  ),
                ],
              ],
            ),
          ],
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
      title: approved ? 'Packs requested' : '${onboardingStationLabel(request.stationName)} rejected',
      body: approved
          ? 'The Inventory manager picks the packs next. You’ll be told when the kit reaches ${onboardingStationLabel(request.stationName)}.'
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
