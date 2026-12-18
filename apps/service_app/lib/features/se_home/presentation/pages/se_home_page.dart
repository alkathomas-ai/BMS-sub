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
import '../../../../core/feature_flags.dart';
import '../../../../core/format.dart';
import '../../../../core/svc_icons.dart';
import '../../../../core/tone.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../onboarding/data/onboarding_repository.dart';
import '../../../se_jobs/presentation/cubit/job_detail_cubit.dart';
import '../../../se_jobs/presentation/cubit/my_jobs_cubit.dart';
import '../../../se_jobs/presentation/pages/my_jobs_page.dart' show seAcceptJob, seDeclineJob, seRouteForJob;
import '../../../se_jobs/presentation/widgets/job_card.dart';
import '../se_icons.dart';

/// SE Home (tab): greeting, role hero with quick actions, today's works
/// overview, the current work and today's jobs.
class SeHomePage extends StatelessWidget {
  const SeHomePage({super.key, this.showVanStock = FeatureFlags.showVanStock});

  /// Adds the Van stock quick action (same flag as the Van tab).
  final bool showVanStock;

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
      child: FeedbackListener<MyJobsCubit, MyJobsState>(
        child: _SeHomeView(user: user, showVanStock: showVanStock),
      ),
    );
  }
}

/// Success-green used for the "On shift" dot (the artifacts' `ok`).
Color _ok(BmsTokens t) => t.isDark ? const Color(0xFF9ACD3C) : const Color(0xFF5E8A12);

class _SeHomeView extends StatelessWidget {
  const _SeHomeView({required this.user, required this.showVanStock});
  final AppUser? user;
  final bool showVanStock;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return BlocBuilder<MyJobsCubit, MyJobsState>(
      builder: (context, s) {
        final c = context.read<MyJobsCubit>();
        final now = di<Clock>().now();
        final name = user?.name ?? 'Engineer';
        final cur = s.current;
        final onb = s.onboarding;
        final jobs = s.today.where((w) => w.id != cur?.id).take(3).toList();
        final offShift = s.availability == EngineerAvailability.offline;
        final toDo = s.todoCount;
        final overview = [
          (s.inProgressCount, 'In progress', SeIcons.fix, t.accText, 'today'),
          (toDo, 'To do', SeIcons.works, t.text, 'today'),
          (s.waiting.length, 'Waiting', SeIcons.hourglass, t.text, 'waiting'),
          (s.doneThisWeek(now), 'Done · 7 days', SeIcons.done, t.text, 'done'),
        ];
        final actions = [
          (
            'Repair',
            SeIcons.fix,
            () => context.go(cur == null ? Routes.seJobs : seRouteForJob(cur)),
          ),
          ('Inspect', SeIcons.battery, () => context.push(Routes.seInspect)),
          ('Site visit', SeIcons.pinDrop, () => context.push(Routes.seSiteVisit)),
          if (showVanStock) ('Van stock', SeIcons.van, () => context.go(Routes.seVanStock)),
        ];
        final total = s.inProgressCount + toDo + s.waiting.length;
        return SvcScreen(
          tab: true,
          children: [
            Row(
              children: [
                Semantics(
                  button: true,
                  label: 'Your account',
                  child: BmsPressable(
                    onTap: () => context.go(Routes.seAccount),
                    child: SvcAvatar(initials: SvcFormat.initials(name), size: 44, fontSize: 15, highlighted: true),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Flexible(
                            child: Text(
                              SvcFormat.greeting(now),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: SvcText.s(13, color: t.mute),
                            ),
                          ),
                          const SizedBox(width: 8),
                          SvcDot(color: offShift ? t.mute : _ok(t), size: 7),
                          const SizedBox(width: 5),
                          Text(
                            offShift ? 'Off shift' : 'On shift',
                            maxLines: 1,
                            style: SvcText.s(12, color: offShift ? t.mute : _ok(t), weight: FontWeight.w700),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                      Text(name, style: SvcText.strong(17, t.text), overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
                BmsIconButton(
                  icon: BmsIcons.bell,
                  semanticLabel: 'Notifications',
                  badge: s.unread,
                  onPressed: () => context.push(Routes.seNotifications),
                ),
              ],
            ),
            _Hero(actions: actions),
            BmsCard(
              radius: 24,
              padding: const EdgeInsets.all(16),
              onTap: () => context.go(Routes.seJobs),
              semanticLabel:
                  'Today’s works: ${s.inProgressCount} in progress, $toDo to do, ${s.waiting.length} waiting; '
                  '${s.doneThisWeek(now)} done this week',
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          'My Works',
                          style: SvcText.strong(16, t.text),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text('- $total', style: SvcText.strong(16, t.mute)),
                      const Spacer(),
                      Text('All works', style: SvcText.strong(13, t.accText)),
                      const SizedBox(width: 4),
                      BmsIcon(BmsIcons.chevron, size: 14, color: t.accText, strokeWidth: 2.4),
                    ],
                  ),
                  const SizedBox(height: 12),
                  SvcGrid(
                    gap: 8,
                    children: [
                      for (final o in overview)
                        BmsPressable(
                          onTap: () => context.go('${Routes.seJobs}?tab=${o.$5}'),
                          borderRadius: BorderRadius.circular(16),
                          child: Container(
                            padding: const EdgeInsets.all(10),
                            decoration: BoxDecoration(color: seSoft(t), borderRadius: BorderRadius.circular(16)),
                            child: Row(
                              children: [
                                BmsIconTile(
                                  icon: o.$3,
                                  size: 36,
                                  radius: 11,
                                  iconSize: 18,
                                  background: t.surf,
                                  foreground: o.$4,
                                ),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text('${o.$1}', style: SvcText.h1(22, o.$4).copyWith(height: 1)),
                                      const SizedBox(height: 3),
                                      Text(
                                        o.$2,
                                        style: SvcText.strong(12, t.text),
                                        maxLines: 1,
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            SvcAsync(
              status: s.status,
              error: s.error,
              onRetry: c.retry,
              builder: (_) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  if (cur != null) ...[
                    _CurrentWork(workOrder: cur, now: now),
                    const SizedBox(height: 16),
                  ],
                  Row(
                    children: [
                      Expanded(
                        child: Semantics(header: true, child: Text('Today’s jobs', style: SvcText.strong(16, t.text))),
                      ),
                      BmsPressable(
                        onTap: () => context.go(Routes.seJobs),
                        borderRadius: BorderRadius.circular(8),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(minHeight: 32),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text('View all', style: SvcText.strong(13, t.accText)),
                              const SizedBox(width: 4),
                              BmsIcon(BmsIcons.chevron, size: 14, color: t.accText, strokeWidth: 2.4),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  if (jobs.isEmpty && !s.hasSiteVisit && !s.hasInstall)
                    const BmsEmptyState(
                      title: 'No jobs right now',
                      message: 'New jobs from the Service Manager show up here.',
                      icon: BmsIcons.brief,
                    )
                  else
                    Column(
                      children: [
                        if (s.hasSiteVisit && onb != null) ...[
                          SeOnboardingJobCard(
                            id: onb.siteJobId,
                            title: 'Site visit · ${onb.stationName}',
                            where: onb.location,
                            chip: 'In progress',
                            onOpen: () => context.push(Routes.seSiteVisit),
                          ),
                          const SizedBox(height: 10),
                        ],
                        if (s.hasInstall && onb != null) ...[
                          SeOnboardingJobCard(
                            id: onb.installJobId,
                            title: 'Install ${onb.stationName}',
                            where: onb.location,
                            chip: 'Installing',
                            onOpen: () => context.push(Routes.seInstall),
                          ),
                          const SizedBox(height: 10),
                        ],
                        for (final (i, wo) in jobs.indexed) ...[
                          if (i > 0) const SizedBox(height: 10),
                          SeJobCard(
                            workOrder: wo,
                            now: now,
                            distanceKm: s.me?.distanceKm,
                            busy: s.busy,
                            onView: () => context.push(seRouteForJob(wo)),
                            onDecline: () => seDeclineJob(context, c, wo),
                            onMain: () async {
                              if (wo.status == WorkOrderStatus.assigned || wo.status == WorkOrderStatus.reopened) {
                                await seAcceptJob(context, c, wo);
                              } else {
                                await context.push(seRouteForJob(wo));
                              }
                            },
                          ),
                        ],
                      ],
                    ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Hero extends StatelessWidget {
  const _Hero({required this.actions});
  final List<(String, String, VoidCallback)> actions;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: t.surf,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: t.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(color: t.acc, borderRadius: BorderRadius.circular(999)),
                      child: Text('Service engineer', style: SvcText.strong(12, t.onAcc)),
                    ),
                    const SizedBox(height: 8),
                    Text('You fix bays on site', style: SvcText.strong(24, t.text).copyWith(height: 28 / 24)),
                    const SizedBox(height: 8),
                    Text('08:00–17:00 · Kochi field team', style: SvcText.s(13, color: t.mute)),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Semantics(
                label: 'Engineer fixing a faulty bay',
                image: true,
                child: SizedBox(width: 104, height: 104, child: CustomPaint(painter: _FixBayPainter(t))),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              for (final (i, a) in actions.indexed) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: Semantics(
                    button: true,
                    label: a.$1,
                    excludeSemantics: true,
                    child: BmsPressable(
                      onTap: a.$3,
                      borderRadius: BorderRadius.circular(16),
                      decoration: BoxDecoration(color: t.bg),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                        child: Column(
                          children: [
                            BmsIconTile(
                              icon: a.$2,
                              size: 36,
                              radius: 12,
                              iconSize: 18,
                              background: t.surf2,
                              foreground: t.text,
                            ),
                            const SizedBox(height: 6),
                            Text(
                              a.$1,
                              style: SvcText.s(12, color: t.text, weight: FontWeight.w600),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _CurrentWork extends StatelessWidget {
  const _CurrentWork({required this.workOrder, required this.now});
  final WorkOrder workOrder;
  final DateTime now;

  static const _labels = ['Accept', 'Travel', 'Open bay', 'Repair', 'Resolve'];

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final wo = workOrder;
    final step = seStepOf(wo.status);
    final working = wo.status == WorkOrderStatus.repairing;
    final started = wo.events.where((e) => e.title == 'Repair started').firstOrNull?.at;
    final pc = priorityColor(t, wo.priority);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(child: Text('Current work', style: SvcText.strong(16, t.text))),
            if (working) ...[
              SvcDot(color: t.accText, size: 7),
              const SizedBox(width: 6),
              Text(
                started == null ? 'In progress' : 'In progress · since ${BmsFormat.hm(started)}',
                style: SvcText.strong(12, t.accText),
              ),
            ] else
              Text(seLabel(wo.status), style: SvcText.strong(12, t.mute)),
          ],
        ),
        const SizedBox(height: 10),
        BmsCard(
          radius: 24,
          padding: const EdgeInsets.all(14),
          onTap: () => context.push(seRouteForJob(wo)),
          semanticLabel: 'Current work ${wo.id}, ${wo.title}',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  BmsIconTile(
                    icon: SvcIcons.fault(wo.title),
                    size: 46,
                    radius: 15,
                    iconSize: 22,
                    background: t.surf2,
                    foreground: t.bad,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(wo.title, style: SvcText.strong(16, t.text), overflow: TextOverflow.ellipsis),
                        Text(
                          '${wo.id} · ${wo.asset.label}',
                          style: SvcText.s(12, color: t.mute),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: wo.priority == Priority.high ? t.badBg : t.surf2,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Text(wo.priority.label, style: SvcText.strong(11, pc)),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  for (final (i, l) in _labels.indexed) ...[
                    if (i > 0) const SizedBox(width: 4),
                    Expanded(
                      child: Column(
                        children: [
                          Container(
                            height: 6,
                            decoration: BoxDecoration(
                              color: i < step ? t.accText : (i == step ? t.mute : t.surf2),
                              borderRadius: BorderRadius.circular(3),
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            l,
                            style: SvcText.s(
                              11,
                              color: i > step ? t.mute : t.text,
                              weight: i == step ? FontWeight.w800 : FontWeight.w600,
                            ),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      wo.events.firstOrNull?.actorName == null
                          ? 'Assigned by Service Manager'
                          : '${wo.events.first.actorName} reported · Service Manager assigned',
                      style: SvcText.s(12, color: t.mute),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    height: 38,
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: t.acc, borderRadius: BorderRadius.circular(12)),
                    child: Text(
                      'Continue',
                      style: SvcText.s(13, color: t.onAcc, weight: FontWeight.w800),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Hero illustration: a faulty cabinet bay with a wrench badge.
class _FixBayPainter extends CustomPainter {
  _FixBayPainter(this.t);
  final BmsTokens t;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 112, size.height / 112);
    final ill = t.isDark ? const Color(0xFF3A414C) : const Color(0xFFC4C9C0);
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.5
      ..color = ill;
    final body = RRect.fromRectAndRadius(const Rect.fromLTWH(14, 8, 66, 96), const Radius.circular(10));
    canvas
      ..drawRRect(body, Paint()..color = seSoft(t))
      ..drawRRect(body, stroke)
      ..drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(24, 16, 46, 6), const Radius.circular(3)),
        Paint()..color = t.accText,
      );
    final fill = Paint()..color = t.accText;
    for (final (x, y) in const [(22.0, 30.0), (50.0, 30.0), (22.0, 52.0), (50.0, 52.0), (22.0, 74.0), (50.0, 74.0)]) {
      final bad = x == 50 && y == 52;
      final r = RRect.fromRectAndRadius(Rect.fromLTWH(x, y, 22, 16), const Radius.circular(3));
      if (bad) {
        canvas
          ..drawRRect(r, Paint()..color = t.chip)
          ..drawRRect(
            r,
            Paint()
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.5
              ..color = t.accText,
          );
      } else {
        canvas.drawRRect(r, stroke);
        canvas.drawRRect(
          RRect.fromRectAndRadius(Rect.fromLTWH(x + 4, y + 4, 14, 8), const Radius.circular(1.5)),
          fill,
        );
      }
    }
    canvas
      ..drawLine(const Offset(4, 104), const Offset(108, 104), stroke)
      ..drawCircle(const Offset(88, 70), 18, Paint()..color = t.acc)
      ..drawCircle(
        const Offset(88, 70),
        18,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..color = t.surf,
      );
    // Wrench glyph (24-unit icon path scaled into the badge).
    canvas
      ..save()
      ..translate(88 - 9, 70 - 9)
      ..scale(18 / 24);
    final wrench = _wrench;
    canvas
      ..drawPath(
        wrench,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2
          ..strokeJoin = StrokeJoin.round
          ..strokeCap = StrokeCap.round
          ..color = t.onAcc,
      )
      ..restore();
  }

  static final Path _wrench = Path()
    ..moveTo(14.7, 6.3)
    ..arcToPoint(const Offset(9.3, 11.7), radius: const Radius.circular(4), clockwise: false)
    ..lineTo(3, 18)
    ..lineTo(6, 21)
    ..lineTo(12.3, 14.7)
    ..arcToPoint(const Offset(17.7, 9.3), radius: const Radius.circular(4), clockwise: false)
    ..lineTo(15.1, 11.9)
    ..lineTo(12.7, 11.3)
    ..lineTo(12.1, 8.9)
    ..close();

  @override
  bool shouldRepaint(_FixBayPainter old) => old.t != t;
}
