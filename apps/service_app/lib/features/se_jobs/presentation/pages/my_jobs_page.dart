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
import '../../../../core/widgets/widgets.dart';
import '../../../onboarding/data/onboarding_repository.dart';
import '../../../work_orders/presentation/widgets/wo_sheets.dart';
import '../cubit/my_jobs_cubit.dart';
import '../widgets/availability_toggle.dart';
import '../widgets/job_card.dart';

/// SE 01 My jobs (tab).
class MyJobsPage extends StatelessWidget {
  const MyJobsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = di<AuthCubit>().state.user;
    return BlocProvider(
      create: (_) => MyJobsCubit(
        userId: user?.id ?? '',
        workOrders: di<WorkOrderRepository>(),
        engineers: di<EngineerRepository>(),
        notifications: di<NotificationRepository>(),
        onboarding: di.isRegistered<OnboardingRepository>() ? di<OnboardingRepository>() : null,
      ),
      child: FeedbackListener<MyJobsCubit, MyJobsState>(child: _MyJobsView(user: user)),
    );
  }
}

/// Opens a job: repairing / on hold jobs go straight to the repair screen.
String seRouteForJob(WorkOrder wo) => wo.status == WorkOrderStatus.repairing || wo.status == WorkOrderStatus.onHold
    ? Routes.seRepair(wo.id)
    : Routes.seJob(wo.id);

/// Decline flow shared by My jobs and Job detail.
Future<String?> askDeclineReason(BuildContext context) => showReasonSheet(
  context,
  title: 'Decline this job?',
  subtitle: 'It goes back to Vikram as New.',
  hint: 'e.g. Van has no BMS cable today',
  confirmLabel: 'Decline job',
  rows: 3,
  style: ReasonButtonStyle.inverse,
);

class _MyJobsView extends StatefulWidget {
  const _MyJobsView({required this.user});
  final AppUser? user;

  @override
  State<_MyJobsView> createState() => _MyJobsViewState();
}

class _MyJobsViewState extends State<_MyJobsView> {
  String? _sheetFor;

  Future<void> _showNewJob(BuildContext context, WorkOrder wo) async {
    if (_sheetFor != null) return;
    _sheetFor = wo.id;
    final c = context.read<MyJobsCubit>();
    final action = await showSvcSheet<String>(context, builder: (_) => _NewJobSheet(workOrder: wo));
    _sheetFor = null;
    if (!context.mounted) return;
    c.dismissNewJob(wo.id);
    if (action == 'decline') {
      await context.push(Routes.seJob(wo.id));
    } else if (action == 'accept') {
      final ok = await c.accept(wo.id);
      if (ok != null && context.mounted) await context.push(Routes.seJob(wo.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return BlocConsumer<MyJobsCubit, MyJobsState>(
      listenWhen: (a, b) => a.newJob?.id != b.newJob?.id && b.newJob != null,
      listener: (context, s) => _showNewJob(context, s.newJob!),
      builder: (context, s) {
        final c = context.read<MyJobsCubit>();
        final now = di<Clock>().now();
        final name = widget.user?.name ?? 'Engineer';
        final jobs = s.today;
        final onb = s.onboarding;
        return SvcScreen(
          tab: true,
          children: [
            BmsGreetingHeader(
              greeting: SvcFormat.greeting(now),
              name: SvcFormat.first(name),
              avatar: Semantics(
                button: true,
                label: 'Account',
                child: GestureDetector(
                  onTap: () => context.go(Routes.seAccount),
                  child: SvcAvatar(initials: SvcFormat.initials(name), size: 44, fontSize: 15),
                ),
              ),
              trailing: [
                BmsIconButton(
                  icon: BmsIcons.bell,
                  semanticLabel: 'Notifications',
                  badge: s.unread,
                  onPressed: () => context.go(Routes.seAccount),
                ),
              ],
            ),
            const _EngineerWorkflowGuide(),
            _StatusHero(state: s, onChanged: c.setAvailability),
            Row(
              children: [
                Expanded(
                  child: _Counter(value: '${s.assignedCount}', label: 'Assigned'),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _Counter(
                    value: '${s.awaitingVerify}',
                    label: 'Awaiting verify',
                    color: t.accText,
                    onTap: () => context.go(Routes.seHistory),
                  ),
                ),
              ],
            ),
            const SvcSection(label: 'Today’s jobs'),
            SvcAsync(
              status: s.status,
              error: s.error,
              onRetry: c.retry,
              builder: (_) {
                final cards = <Widget>[
                  if (s.hasSiteVisit && onb != null)
                    SeOnboardingJobCard(
                      id: onb.siteJobId,
                      title: 'Site visit · ${onb.stationName}',
                      where: onb.location,
                      chip: 'In progress',
                      onOpen: () => context.push(Routes.seSiteVisit),
                    ),
                  if (s.hasInstall && onb != null)
                    SeOnboardingJobCard(
                      id: onb.installJobId,
                      title: 'Install ${onb.stationName}',
                      where: onb.location,
                      chip: 'Installing',
                      onOpen: () => context.push(Routes.seInstall),
                    ),
                  for (final wo in jobs)
                    SeJobCard(
                      workOrder: wo,
                      now: now,
                      distanceKm: s.me?.distanceKm,
                      busy: s.busy,
                      onView: () => context.push(seRouteForJob(wo)),
                      onMain: () async {
                        if (wo.status == WorkOrderStatus.assigned || wo.status == WorkOrderStatus.reopened) {
                          final ok = await c.accept(wo.id);
                          if (ok != null && context.mounted) await context.push(Routes.seJob(wo.id));
                        } else {
                          await context.push(seRouteForJob(wo));
                        }
                      },
                    ),
                ];
                if (cards.isEmpty) {
                  return const BmsEmptyState(
                    title: 'No jobs right now',
                    message: 'New jobs from Vikram show up here.',
                    icon: BmsIcons.brief,
                  );
                }
                return Column(
                  children: [
                    for (final (i, w) in cards.indexed) ...[if (i > 0) const SizedBox(height: 10), w],
                  ],
                );
              },
            ),
            BmsCard(
              radius: 20,
              onTap: () => context.push(Routes.seInspect),
              semanticLabel: 'Inspect a battery',
              child: Row(
                children: [
                  BmsIconTile(
                    icon: BmsIcons.scan,
                    size: 44,
                    radius: 14,
                    iconSize: 22,
                    background: t.chip,
                    foreground: t.accText,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Inspect a battery', style: SvcText.strong(15, t.text)),
                        Text('Scan a pack and record a verdict', style: SvcText.s(12, color: t.mute)),
                      ],
                    ),
                  ),
                  BmsIcon(BmsIcons.chevron, size: 18, color: t.mute),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Shows the engineer's part in the handoff and keeps this home focused on
/// execution rather than manager decisions.
class _EngineerWorkflowGuide extends StatelessWidget {
  const _EngineerWorkflowGuide();

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    const stages = [
      ('1', 'Accept job', 'Check the fault and assignment from Vikram'),
      ('2', 'Travel and repair', 'Update arrival, follow the checklist, record parts'),
      ('3', 'Submit evidence', 'Add photos and root cause for manager verification'),
      ('4', 'Manager verifies', 'Your job is complete when the work is approved'),
    ];
    return BmsCard(
      radius: 20,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'YOUR ROLE · SERVICE ENGINEER',
            style: SvcText.s(11, color: t.accText, weight: FontWeight.w700),
          ),
          const SizedBox(height: 5),
          Text('Carry out the repair and document the result', style: SvcText.strong(16, t.text)),
          const SizedBox(height: 12),
          for (final (i, stage) in stages.indexed) ...[
            if (i > 0) const SizedBox(height: 9),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 22,
                  height: 22,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: t.chip, borderRadius: BorderRadius.circular(8)),
                  child: Text(stage.$1, style: SvcText.strong(12, t.accText)),
                ),
                const SizedBox(width: 9),
                Expanded(
                  child: Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: '${stage.$2} · ', style: SvcText.strong(13, t.text)),
                        TextSpan(
                          text: stage.$3,
                          style: SvcText.s(12, color: t.mute),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _StatusHero extends StatelessWidget {
  const _StatusHero({required this.state, required this.onChanged});
  final MyJobsState state;
  final ValueChanged<EngineerAvailability> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return BmsHeroCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text(
                'YOUR STATUS',
                style: BmsType.overline.copyWith(color: t.hAcc, fontWeight: FontWeight.w600),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  state.availability == EngineerAvailability.busy ? '“On job” is set for you' : '“On job” is automatic',
                  style: SvcText.s(12, color: t.hMute),
                  textAlign: TextAlign.right,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          AvailabilityToggle(value: state.availability, onChanged: onChanged),
          const SizedBox(height: 12),
          Text.rich(
            TextSpan(
              children: [
                const TextSpan(text: 'Reports to '),
                TextSpan(text: 'Vikram', style: SvcText.strong(13, t.hText)),
                const TextSpan(text: ' · Kochi region\nStations Station1 – Station5'),
              ],
            ),
            style: SvcText.s(13, color: t.hSub, height: 1.45),
          ),
        ],
      ),
    );
  }
}

class _Counter extends StatelessWidget {
  const _Counter({required this.value, required this.label, this.color, this.onTap});
  final String value;
  final String label;
  final Color? color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return BmsCard(
      radius: 18,
      onTap: onTap,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      semanticLabel: '$value $label',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: SvcText.h1(24, color ?? t.text)),
          Text(label, style: SvcText.s(12, color: t.mute)),
        ],
      ),
    );
  }
}

class _NewJobSheet extends StatelessWidget {
  const _NewJobSheet({required this.workOrder});
  final WorkOrder workOrder;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final wo = workOrder;
    final assignedAt = wo.events.where((e) => e.title.contains('ssigned to')).lastOrNull?.at ?? wo.createdAt;
    Widget info(String icon, String text) => Row(
      children: [
        BmsIcon(icon, size: 15, color: t.mute),
        const SizedBox(width: 8),
        Expanded(
          child: Text(text, style: SvcText.s(13, color: t.text)),
        ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            SvcDot(color: t.bad),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                'New job from Vikram · ${BmsFormat.hm(assignedAt)}',
                style: SvcText.strong(12, t.mute),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            BmsIconTile(icon: SvcIcons.fault(wo.title), size: 52, radius: 16, iconSize: 26, tone: BmsTone.bad),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(wo.title, style: SvcText.strong(18, t.text)),
                  Text(
                    '${wo.id} · ${wo.priority.label} · due ${BmsFormat.hm(wo.dueAt)}',
                    style: SvcText.s(13, color: t.mute),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(color: t.bg, borderRadius: BorderRadius.circular(16)),
          child: Column(
            children: [
              info(BmsIcons.pin, wo.asset.label),
              if (wo.description != null) ...[const SizedBox(height: 8), info(BmsIcons.wo, '“${wo.description}”')],
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              flex: 10,
              child: BmsButton.secondary(
                label: 'Decline…',
                height: 54,
                radius: 16,
                onPressed: () => Navigator.pop(context, 'decline'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 14,
              child: BmsButton(
                label: 'View and accept',
                icon: BmsIcons.check,
                height: 54,
                radius: 16,
                onPressed: () => Navigator.pop(context, 'accept'),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
