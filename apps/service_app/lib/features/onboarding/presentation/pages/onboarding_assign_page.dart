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
                      'Requested by ${r.applicant} on the BMS website · ${r.id}',
                      style: SvcText.s(14, color: t.mute),
                    ),
                  ],
                ),
                OnboardingTracker(request: r),
                if (stage == null)
                  SvcStatusStrip(
                    title: r.rejected ? 'Site rejected' : 'No engineer to assign right now',
                    subtitle: r.rejected ? r.rejectedReason : 'This request is at “${r.stage.label}”.',
                    icon: BmsIcons.alert,
                    tone: r.rejected ? BmsTone.bad : BmsTone.info,
                  )
                else ...[
                  Text(
                    'YOUR TURN',
                    style: SvcText.s(11, color: t.accText, weight: FontWeight.w600).copyWith(letterSpacing: 0.66),
                  ),
                  BmsCard(
                    radius: 20,
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          install
                              ? 'Kit is at ${onboardingStationLabel(r.stationName)} · assign the installer'
                              : 'Send an engineer to inspect the site',
                          style: SvcText.strong(16, t.text),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          install
                              ? '${r.batteries} packs, ${r.cabinets} cabinets and ${r.chargers} chargers are on site. Pick the engineer who installs and tests every bay.'
                              : 'Nothing is ordered until an engineer checks power, space and network at ${r.area} and says the site is OK.',
                          style: SvcText.s(13, color: t.mute, height: 1.45),
                        ),
                        const SizedBox(height: 12),
                        if (snap.hasError)
                          BmsErrorState(
                            message: 'Couldn’t load your team.',
                            onRetry: () => setState(() => _engineers = di<EngineerRepository>().watchEngineers()),
                          )
                        else if (!snap.hasData)
                          const BmsLoadingList(count: 3)
                        else if (engineers.isEmpty)
                          const BmsEmptyState(
                            title: 'No engineers in your region',
                            icon: BmsIcons.users,
                            tone: BmsTone.mute,
                          )
                        else
                          for (final (i, e) in engineers.indexed) ...[
                            if (i > 0) const SizedBox(height: 6),
                            _EngineerRadioRow(
                              engineer: e,
                              selected: selected?.id == e.id,
                              sub: _sub(e, r, install),
                              onTap: () => setState(() => _selectedId = e.id),
                            ),
                          ],
                      ],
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

class _EngineerRadioRow extends StatelessWidget {
  const _EngineerRadioRow({required this.engineer, required this.selected, required this.sub, required this.onTap});
  final Engineer engineer;
  final bool selected;
  final String sub;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final e = engineer;
    final (_, _, fg) = availabilityColors(t, e.availability);
    final tag = switch (e.availability) {
      EngineerAvailability.available => 'Free',
      EngineerAvailability.busy => 'Busy',
      EngineerAvailability.offline => 'Off shift',
    };
    return Semantics(
      inMutuallyExclusiveGroup: true,
      checked: selected,
      button: true,
      label: '${e.name}, $tag',
      child: BmsPressable(
        key: ValueKey('eng-${e.id}'),
        onTap: onTap,
        pressedScale: 0.98,
        borderRadius: BorderRadius.circular(14),
        decoration: BoxDecoration(
          color: t.bg,
          border: Border.all(color: selected ? t.accText : t.line, width: 1.5),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          child: Row(
            children: [
              SvcAvatar(initials: SvcFormat.initials(e.name), size: 32, background: t.surf2, fontSize: 11),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(e.name, style: SvcText.strong(13, t.text)),
                    Text(
                      sub,
                      style: SvcText.s(11, color: t.mute),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SvcDot(color: fg, size: 6),
                      const SizedBox(width: 4),
                      Text(
                        tag,
                        style: SvcText.s(11, color: fg, weight: FontWeight.w700),
                      ),
                    ],
                  ),
                  if (e.distanceKm != null) Text(BmsFormat.km(e.distanceKm!), style: SvcText.s(11, color: t.mute)),
                ],
              ),
            ],
          ),
        ),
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
