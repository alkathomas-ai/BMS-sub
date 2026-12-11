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
import '../../../work_orders/presentation/widgets/engineer_option.dart';
import '../../data/onboarding_repository.dart';
import '../cubit/onboarding_cubit.dart';
import '../widgets/onboarding_tracker.dart';

/// Which engineer step the request is waiting for, if any.
enum OnboardingAssignStage { site, install }

OnboardingAssignStage? assignStageOf(OnboardingRequest r) {
  if (r.rejected) return null;
  if (r.stage == OnboardingStage.siteInspection && r.siteEngineerId == null) return OnboardingAssignStage.site;
  if (r.stage == OnboardingStage.hardwareDelivered && r.installEngineerId == null) {
    return OnboardingAssignStage.install;
  }
  return null;
}

/// Free first, then nearest.
List<Engineer> rankEngineers(List<Engineer> list) {
  int rank(EngineerAvailability a) => switch (a) {
    EngineerAvailability.available => 0,
    EngineerAvailability.busy => 1,
    EngineerAvailability.offline => 2,
  };
  return [...list]..sort((a, b) {
    final r = rank(a.availability).compareTo(rank(b.availability));
    return r != 0 ? r : (a.distanceKm ?? 99).compareTo(b.distanceKm ?? 99);
  });
}

/// SM 05b Onboarding · assign engineer (site inspection or installation,
/// chosen from the live request stage).
class OnboardingAssignPage extends StatelessWidget {
  const OnboardingAssignPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => OnboardingCubit(di<OnboardingRepository>()),
    child: const FeedbackListener<OnboardingCubit, OnboardingState>(child: _AssignView()),
  );
}

class _AssignView extends StatefulWidget {
  const _AssignView();

  @override
  State<_AssignView> createState() => _AssignViewState();
}

class _AssignViewState extends State<_AssignView> {
  late Stream<List<Engineer>> _engineers;
  String? _selectedId;
  ({Engineer engineer, OnboardingAssignStage stage})? _done;

  @override
  void initState() {
    super.initState();
    _engineers = di<EngineerRepository>().watchEngineers();
  }

  Future<bool> _assign(OnboardingCubit c, Engineer e, OnboardingAssignStage stage) =>
      stage == OnboardingAssignStage.site ? c.assignSite(e.id, e.name) : c.assignInstall(e.id, e.name);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<OnboardingCubit, OnboardingState>(
      builder: (context, s) {
        final c = context.read<OnboardingCubit>();
        final r = s.request;
        if (s.status != LoadStatus.ready || r == null) {
          return SvcStatusPage(status: s.status, error: s.error, onRetry: c.retry);
        }
        final done = _done;
        if (done != null) return _Done(request: r, engineer: done.engineer, stage: done.stage);
        final t = context.bms;
        final now = di<Clock>().now();
        final stage = assignStageOf(r);
        final install = stage == OnboardingAssignStage.install;
        return StreamBuilder<List<Engineer>>(
          stream: _engineers,
          builder: (context, snap) {
            final engineers = rankEngineers(snap.data ?? const []);
            final best = engineers.where((e) => e.availability == EngineerAvailability.available).firstOrNull;
            final preferred = install ? engineers.where((e) => e.id == r.siteEngineerId).firstOrNull : null;
            final selected =
                engineers.where((e) => e.id == _selectedId).firstOrNull ??
                (preferred?.availability == EngineerAvailability.available ? preferred : best);
            final bestId = (preferred?.availability == EngineerAvailability.available ? preferred : best)?.id;
            final first = SvcFormat.first(selected?.name);
            return SvcScreen(
              bottomBar: stage == null
                  ? BmsButton(
                      label: 'Open onboarding review',
                      height: 54,
                      radius: 16,
                      onPressed: () => context.pushReplacement(Routes.smOnboarding),
                    )
                  : BmsActionButton(
                      key: const Key('onboarding-assign'),
                      label: selected == null
                          ? 'Pick an engineer'
                          : (install ? 'Assign installation to $first' : 'Send $first to inspect'),
                      icon: SvcIcons.arrowRight,
                      height: 54,
                      radius: 16,
                      successLabel: 'Assigned',
                      onPressed: selected == null || s.busy ? null : () => _assign(c, selected, stage),
                      onSuccess: () => setState(() => _done = (engineer: selected!, stage: stage)),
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
                      Text('Step ${r.stage.step} of 8', style: SvcText.strong(12, t.mute)),
                    ],
                  ),
                ),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(r.title, style: SvcText.h1(26, t.text)),
                    Text('${r.id} · ${r.applicant} · via tenant website', style: SvcText.s(13, color: t.mute)),
                  ],
                ),
                _StatusNote(request: r, install: install, now: now),
                OnboardingTracker(request: r),
                if (stage == null)
                  SvcStatusStrip(
                    title: r.rejected ? 'Site rejected' : 'No engineer to assign right now',
                    subtitle: r.rejected ? r.rejectedReason : 'This request is at “${r.stage.label}”.',
                    icon: BmsIcons.alert,
                    tone: r.rejected ? BmsTone.bad : BmsTone.info,
                  )
                else ...[
                  SvcSection(label: install ? 'Assign installation' : 'Assign site inspection'),
                  if (snap.hasError)
                    BmsErrorState(
                      message: 'Couldn’t load your team.',
                      onRetry: () => setState(() => _engineers = di<EngineerRepository>().watchEngineers()),
                    )
                  else if (!snap.hasData)
                    const BmsLoadingList(count: 3)
                  else if (engineers.isEmpty)
                    const BmsEmptyState(title: 'No engineers in your region', icon: BmsIcons.users, tone: BmsTone.mute)
                  else
                    for (final e in engineers)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: EngineerOption(
                          engineer: e,
                          selected: selected?.id == e.id,
                          bestFit: e.id == bestId,
                          sub: _sub(e, r, install),
                          onTap: () => setState(() => _selectedId = e.id),
                        ),
                      ),
                ],
              ],
            );
          },
        );
      },
    );
  }

  String _sub(Engineer e, OnboardingRequest r, bool install) {
    final km = e.distanceKm == null ? '' : ' · ${BmsFormat.km(e.distanceKm!)}';
    if (e.availability == EngineerAvailability.offline) return 'Off shift · ${e.base ?? 'depot'}';
    if (e.availability == EngineerAvailability.busy) {
      return 'On ${e.activeJobs} ${e.activeJobs == 1 ? 'job' : 'jobs'} · ${e.base ?? 'depot'}';
    }
    if (install && e.id == r.siteEngineerId) return 'Did the site inspection$km';
    return '${e.base ?? 'Depot'}$km';
  }
}

class _StatusNote extends StatelessWidget {
  const _StatusNote({required this.request, required this.install, required this.now});
  final OnboardingRequest request;
  final bool install;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final r = request;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: t.chip, borderRadius: BorderRadius.circular(20)),
      child: Row(
        children: [
          BmsIconTile(
            icon: install ? SvcIcons.truckAlt : SvcIcons.shieldPlain,
            size: 40,
            radius: 13,
            iconSize: 19,
            background: t.surf,
            foreground: t.accText,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  install ? 'Hardware delivered to ${r.stationName}' : 'Approved by Kiran Das · Admin',
                  style: SvcText.strong(14, t.text),
                ),
                Text(
                  install
                      ? '${r.cabinets} cabinets, ${r.batteries} batteries, ${r.chargers} chargers'
                      : 'Send an engineer to inspect the site',
                  style: SvcText.s(12, color: t.mute),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Done extends StatelessWidget {
  const _Done({required this.request, required this.engineer, required this.stage});
  final OnboardingRequest request;
  final Engineer engineer;
  final OnboardingAssignStage stage;

  @override
  Widget build(BuildContext context) {
    final r = request;
    final first = SvcFormat.first(engineer.name);
    final site = stage == OnboardingAssignStage.site;
    return SvcResultView(
      title: site ? '$first has the site inspection' : '$first has the installation',
      body: site
          ? 'A Site visit job is now in $first’s list. The report comes back to you.'
          : 'An Installation job is now in $first’s list. The station is handed over when it’s tested.',
      icon: SvcIcons.pinPlus,
      square: true,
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
            children: site
                ? [
                    SvcKvRow(divider: false, label: 'Job', value: 'Site visit · ${r.siteJobId}'),
                    SvcKvRow(label: 'Site', value: r.location),
                    SvcKvRow(label: 'Applicant', value: r.applicant),
                  ]
                : [
                    SvcKvRow(divider: false, label: 'Job', value: 'Install and hand over · ${r.installJobId}'),
                    SvcKvRow(
                      label: 'Hardware',
                      value: '${r.cabinets} cabinets · ${r.batteries} packs · ${r.chargers} chargers',
                    ),
                    SvcKvRow(label: 'Handover to', value: '${r.handoverTo} · Station Manager'),
                  ],
          ),
        ),
      ],
    );
  }
}
