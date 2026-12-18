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
import '../../../issues/presentation/pages/issue_review_page.dart';
import '../../../onboarding/data/onboarding_repository.dart';
import '../../../onboarding/presentation/cubit/onboarding_cubit.dart';
import '../../../onboarding/presentation/widgets/onboarding_card.dart';
import '../../../work_orders/domain/wo_filters.dart';
import '../../../work_orders/presentation/pages/work_orders_page.dart';
import '../cubit/sm_home_cubit.dart';

/// SM 01 Home (tab).
class SmHomePage extends StatelessWidget {
  const SmHomePage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => SmHomeCubit(
      workOrders: di<WorkOrderRepository>(),
      issues: di<IssueRepository>(),
      stations: di<StationRepository>(),
      engineers: di<EngineerRepository>(),
      notifications: di<NotificationRepository>(),
    ),
    child: const _HomeView(),
  );
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SmHomeCubit, SmHomeState>(
      builder: (context, s) {
        final c = context.read<SmHomeCubit>();
        final user = di<AuthCubit>().state.user;
        final now = di<Clock>().now();
        return SvcScreen(
          tab: true,
          children: [
            BmsGreetingHeader(
              greeting: SvcFormat.greeting(now),
              name: user?.firstName ?? '',
              avatar: Semantics(
                button: true,
                label: 'Account',
                child: BmsPressable(
                  onTap: () => context.go(Routes.smAccount),
                  child: SvcAvatar(initials: user?.initials ?? '', size: 44, highlighted: true, fontSize: 15),
                ),
              ),
              trailing: [
                BmsIconButton(
                  icon: BmsIcons.bell,
                  semanticLabel: 'Notifications',
                  badge: s.unread,
                  onPressed: () => context.push(Routes.smNotifications),
                ),
              ],
            ),
            if (s.status != LoadStatus.ready)
              SvcAsync(status: s.status, error: s.error, onRetry: c.retry, builder: (_) => const SizedBox.shrink())
            else ...[
              _HeroCard(state: s),
              _OpenJobs(state: s, now: now),
              _NeedsYou(state: s, now: now),
              const _OnboardingProgress(),
              _Engineers(engineers: s.engineers),
              const _BottomCtas(),
            ],
          ],
        );
      },
    );
  }
}

/// v2 hero: surface card with role pill, headline, cabinet illustration and
/// four quick actions (Review / Assign / Verify / Onboard).
class _HeroCard extends StatelessWidget {
  const _HeroCard({required this.state});
  final SmHomeState state;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final firstIssue = state.openIssues.isEmpty ? null : state.openIssues.first;
    final unassigned = state.workOrders.where((w) => w.status == WorkOrderStatus.unassigned).toList();
    final onShift = state.engineers.where((e) => e.availability != EngineerAvailability.offline).length;
    final actions = [
      (
        'Review',
        'M12 9v4M12 17h.01M10.3 3.9L2 18a2 2 0 0 0 1.7 3h16.6a2 2 0 0 0 1.7-3L13.7 3.9a2 2 0 0 0-3.4 0z',
        t.bad,
        t.badBg,
        () => firstIssue == null ? context.go(Routes.smWorkOrders) : context.push(Routes.smIssue(firstIssue.id)),
      ),
      (
        'Assign',
        'M16 21v-1a4 4 0 0 0-4-4H6a4 4 0 0 0-4 4v1M9 12a4 4 0 1 0 0-8 4 4 0 0 0 0 8zM19 8v6M22 11h-6',
        t.info,
        t.infoBg,
        () => unassigned.isEmpty
            ? context.go(Routes.smWorkOrdersFiltered('Unassigned'))
            : context.push(Routes.smAssign(unassigned.first.id)),
      ),
      (
        'Verify',
        'M12 3l8 3v6c0 5-3.5 8-8 9-4.5-1-8-4-8-9V6zM9 12l2 2 4-4',
        t.accText,
        t.chip,
        () => state.toVerify.length == 1
            ? context.push(Routes.smVerify(state.toVerify.first.id))
            : context.go(Routes.smWorkOrdersFiltered('To verify')),
      ),
      ('Onboard', 'M4 20V8l8-5 8 5v12M12 11v6M9 14h6', t.warn, t.warnBg, () => context.push(Routes.smOnboarding)),
    ];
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
                      child: Text(
                        'Service manager',
                        style: SvcText.s(12, color: t.onAcc, weight: FontWeight.w700),
                      ),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'You get faulty bays fixed',
                      style: SvcText.s(24, color: t.text, weight: FontWeight.w700).copyWith(height: 28 / 24),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      '${state.stations.length} stations · $onShift engineers on shift',
                      style: SvcText.s(13, color: t.mute),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Semantics(
                label: 'Swap cabinet with one faulty bay and an engineer on the way',
                image: true,
                child: SizedBox.square(
                  dimension: 112,
                  child: CustomPaint(painter: _CabinetPainter(t)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              for (final (i, (label, icon, fg, bg, onTap)) in actions.indexed) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: Semantics(
                    button: true,
                    label: label,
                    excludeSemantics: true,
                    child: BmsPressable(
                      key: ValueKey('quick-$label'),
                      onTap: onTap,
                      borderRadius: BorderRadius.circular(16),
                      decoration: BoxDecoration(color: t.bg),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 4),
                        child: Column(
                          children: [
                            BmsIconTile(icon: icon, size: 36, radius: 12, iconSize: 18, background: bg, foreground: fg),
                            const SizedBox(height: 6),
                            Text(
                              label,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: SvcText.s(12, color: t.text, weight: FontWeight.w600),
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

/// The 112px hero illustration: a swap cabinet with one faulty bay and an
/// engineer badge.
class _CabinetPainter extends CustomPainter {
  _CabinetPainter(this.t);
  final BmsTokens t;

  @override
  void paint(Canvas canvas, Size size) {
    final ill = t.line2;
    Paint stroke(Color c, [double w = 1.5]) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..color = c;
    Paint fill(Color c) => Paint()..color = c;
    RRect r(double x, double y, double w, double h, double rad) =>
        RRect.fromRectAndRadius(Rect.fromLTWH(x, y, w, h), Radius.circular(rad));

    canvas.drawRRect(r(14, 8, 66, 96, 10), fill(t.surf2));
    canvas.drawRRect(r(14, 8, 66, 96, 10), stroke(ill));
    canvas.drawRRect(r(24, 16, 46, 6, 3), fill(t.accText));
    for (final (x, y) in [(22.0, 30.0), (50.0, 30.0), (22.0, 52.0), (22.0, 74.0), (50.0, 74.0)]) {
      canvas.drawRRect(r(x, y, 22, 16, 3), stroke(ill));
    }
    canvas.drawRRect(r(50, 52, 22, 16, 3), fill(t.badBg));
    canvas.drawRRect(r(50, 52, 22, 16, 3), stroke(t.bad));
    canvas.drawRRect(r(26, 34, 14, 8, 1.5), fill(t.accText));
    canvas.drawRRect(r(54, 34, 14, 8, 1.5), fill(t.info));
    canvas.drawRRect(r(26, 56, 14, 8, 1.5), fill(t.accText));
    canvas.drawRRect(r(26, 78, 14, 8, 1.5), fill(t.accText));
    canvas.drawRRect(r(54, 78, 14, 8, 1.5), fill(t.accText));
    final x = stroke(t.bad, 2)..strokeCap = StrokeCap.round;
    canvas.drawLine(const Offset(58, 56), const Offset(62, 60), x);
    canvas.drawLine(const Offset(62, 56), const Offset(58, 60), x);
    canvas.drawLine(const Offset(4, 104), const Offset(108, 104), stroke(ill));
    canvas.drawCircle(const Offset(88, 76), 16, fill(t.info));
    canvas.drawCircle(const Offset(88, 76), 16, stroke(t.surf, 3));
    final w = Path()
      ..moveTo(93, 70.5)
      ..arcToPoint(const Offset(86.8, 76.7), radius: const Radius.circular(4.6), clockwise: false)
      ..lineTo(80, 83.5)
      ..lineTo(82.5, 86)
      ..lineTo(89.3, 79.2)
      ..arcToPoint(const Offset(95.5, 73), radius: const Radius.circular(4.6), clockwise: false)
      ..lineTo(92.5, 76)
      ..lineTo(89.8, 75.4)
      ..lineTo(89.2, 72.7)
      ..close();
    canvas.drawPath(w, stroke(t.bg, 1.6)..strokeJoin = StrokeJoin.round);
  }

  @override
  bool shouldRepaint(_CabinetPainter old) => old.t != t;
}

/// v2 "Open jobs" card: 2x2 owner-tagged tiles and the oldest-waiting strip.
class _OpenJobs extends StatelessWidget {
  const _OpenJobs({required this.state, required this.now});
  final SmHomeState state;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final g = state.groups;
    final verify = state.toVerify.length;
    // (label, count, owner, colour, bg, icon, filter)
    final jobs = [
      (
        'New',
        g['Unassigned']!,
        'You',
        t.bad,
        t.badBg,
        t.accText,
        'M12 9v4M12 17h.01M10.3 3.9L2 18a2 2 0 0 0 1.7 3h16.6a2 2 0 0 0 1.7-3L13.7 3.9a2 2 0 0 0-3.4 0z',
        'Unassigned',
      ),
      (
        'In repair',
        g['Assigned']! + g['Repairing']!,
        'Engineer',
        t.info,
        t.infoBg,
        t.info,
        'M14.7 6.3a4 4 0 0 0-5.4 5.4L3 18l3 3 6.3-6.3a4 4 0 0 0 5.4-5.4l-2.6 2.6-2.4-.6-.6-2.4z',
        'Repairing',
      ),
      (
        'To verify',
        verify,
        'You',
        t.accText,
        t.chip,
        t.accText,
        'M12 3l8 3v6c0 5-3.5 8-8 9-4.5-1-8-4-8-9V6zM9 12l2 2 4-4',
        'To verify',
      ),
      ('Escalated', g['Escalated']!, 'Admin', t.warn, t.warnBg, t.warn, 'M12 19V5M5 12l7-7 7 7', 'Escalated'),
    ];
    final total = jobs.fold<int>(0, (a, j) => a + j.$2);
    final open = state.workOrders.where((w) => WoTab.open.includes(w.status)).toList()
      ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
    final oldest = open.isEmpty ? null : open.first;
    return BmsCard(
      radius: 24,
      padding: const EdgeInsets.all(16),
      onTap: () => context.go(Routes.smWorkOrders),
      semanticLabel: '$total open jobs',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Flexible(
                child: Text('Open jobs', maxLines: 1, overflow: TextOverflow.ellipsis, style: SvcText.strong(16, t.text)),
              ),
              const SizedBox(width: 8),
              Text('$total', style: SvcText.strong(16, t.mute)),
              const Spacer(),
              Text(
                'Board',
                style: SvcText.s(13, color: t.accText, weight: FontWeight.w700),
              ),
              BmsIcon(BmsIcons.chevron, size: 14, color: t.accText, strokeWidth: 2.4),
            ],
          ),
          const SizedBox(height: 12),
          SvcGrid(
            gap: 8,
            children: [
              for (final (l, n, own, c, bg, oc, icon, filter) in jobs)
                BmsPressable(
                  key: ValueKey(filter),
                  onTap: () => context.go(Routes.smWorkOrdersFiltered(filter)),
                  borderRadius: BorderRadius.circular(16),
                  decoration: BoxDecoration(color: bg),
                  child: Padding(
                    padding: const EdgeInsets.all(10),
                    child: Row(
                      children: [
                        BmsIconTile(
                          icon: icon,
                          size: 36,
                          radius: 11,
                          iconSize: 18,
                          strokeWidth: 2.2,
                          background: t.surf,
                          foreground: c,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                crossAxisAlignment: CrossAxisAlignment.baseline,
                                textBaseline: TextBaseline.alphabetic,
                                children: [
                                  Text('$n', style: SvcText.strong(22, c).copyWith(height: 1)),
                                  const Spacer(),
                                  Flexible(
                                    child: Text(
                                      own,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: SvcText.s(10, color: oc, weight: FontWeight.w800),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 3),
                              Text(
                                l,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: SvcText.s(12, color: t.text, weight: FontWeight.w700),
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
          if (oldest != null) ...[
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(color: t.bg, borderRadius: BorderRadius.circular(14)),
              child: Row(
                children: [
                  BmsIcon(BmsIcons.clock, size: 16, color: t.bad),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        text: 'Oldest waiting: ',
                        children: [
                          TextSpan(
                            text: '${oldest.id} · ${oldest.asset.label}',
                            style: SvcText.strong(12, t.text),
                          ),
                        ],
                      ),
                      style: SvcText.s(12, color: t.mute),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text(_age(now.difference(oldest.createdAt)), style: SvcText.strong(12, t.bad)),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  static String _age(Duration d) {
    if (d.inDays >= 1) return '${d.inDays} day${d.inDays == 1 ? '' : 's'}';
    return SvcFormat.hm(d);
  }
}

class _NeedsYou extends StatelessWidget {
  const _NeedsYou({required this.state, required this.now});
  final SmHomeState state;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final items = state.needsYou.take(6).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SecHead(title: 'Needs your decision', action: 'View all', onTap: () => context.go(Routes.smWorkOrders)),
        const SizedBox(height: 10),
        if (items.isEmpty)
          const BmsEmptyState(title: 'All clear', message: 'Nothing needs you right now.')
        else
          for (final (i, item) in items.indexed) ...[
            if (i > 0) const SizedBox(height: 10),
            if (item.issue != null) _IssueRow(issue: item.issue!) else _WoRow(workOrder: item.workOrder!, now: now),
          ],
      ],
    );
  }
}

/// v2 section heading: bold 16px title with a lime "View all ›" link.
class _SecHead extends StatelessWidget {
  const _SecHead({required this.title, required this.action, required this.onTap});
  final String title;
  final String action;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Row(
      children: [
        Expanded(
          child: Semantics(header: true, child: Text(title, style: SvcText.strong(16, t.text))),
        ),
        BmsPressable(
          onTap: onTap,
          borderRadius: BorderRadius.circular(8),
          child: SizedBox(
            height: 32,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  action,
                  style: SvcText.s(13, color: t.accText, weight: FontWeight.w700),
                ),
                const SizedBox(width: 4),
                BmsIcon(BmsIcons.chevron, size: 14, color: t.accText, strokeWidth: 2.4),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _AttentionRow extends StatelessWidget {
  const _AttentionRow({
    required this.icon,
    required this.tone,
    required this.chip,
    required this.id,
    required this.title,
    required this.where,
    required this.due,
    required this.dueColor,
    required this.action,
    required this.primary,
    required this.onTap,
    this.who = '',
    this.urgent = false,
  });

  final String icon;
  final BmsTone tone;
  final String chip;
  final String id;
  final String title;
  final String where;
  final String due;
  final Color dueColor;
  final String action;
  final bool primary;
  final VoidCallback onTap;
  final String who;
  final bool urgent;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return BmsCard(
      radius: 20,
      padding: const EdgeInsets.all(10),
      borderColor: urgent ? t.bad : null,
      onTap: onTap,
      semanticLabel: '$id, $chip, $title, $action',
      child: Row(
        children: [
          BmsIconTile(icon: icon, tone: tone, size: 46, radius: 15, iconSize: 22, strokeWidth: 1.9),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: SvcText.s(15, color: t.text, weight: FontWeight.w700),
                ),
                const SizedBox(height: 2),
                Row(
                  children: [
                    if (who.isNotEmpty) ...[
                      Container(
                        width: 18,
                        height: 18,
                        decoration: BoxDecoration(color: t.surf2, shape: BoxShape.circle),
                        alignment: Alignment.center,
                        child: Text(
                          who,
                          style: SvcText.s(8, color: t.text, weight: FontWeight.w800),
                        ),
                      ),
                      const SizedBox(width: 5),
                    ],
                    Expanded(
                      child: Text(
                        '$where · $due',
                        style: SvcText.s(12, color: dueColor),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          Container(
            height: 34,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            alignment: Alignment.center,
            decoration: BoxDecoration(color: primary ? t.acc : t.surf2, borderRadius: BorderRadius.circular(11)),
            child: Text(action, style: SvcText.strong(13, primary ? t.onAcc : t.text)),
          ),
        ],
      ),
    );
  }
}

class _IssueRow extends StatelessWidget {
  const _IssueRow({required this.issue});
  final Issue issue;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final (chip, tone) = issueChip(issue.status);
    return _AttentionRow(
      icon: SvcIcons.fault(issue.faultType),
      tone: tone,
      chip: '$chip issue',
      id: issue.id,
      title: issue.faultType,
      where: issue.asset.label,
      due: 'from ${SvcFormat.first(issue.reportedByName)} · ${BmsFormat.hm(issue.createdAt)}',
      dueColor: t.mute,
      action: 'Review',
      primary: true,
      who: SvcFormat.initials(issue.reportedByName),
      urgent: issue.priority == Priority.high,
      onTap: () => context.push(Routes.smIssue(issue.id)),
    );
  }
}

class _WoRow extends StatelessWidget {
  const _WoRow({required this.workOrder, required this.now});
  final WorkOrder workOrder;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final wo = workOrder;
    final (action, primary, route) = switch (wo.status) {
      WorkOrderStatus.unassigned => ('Assign', true, Routes.smAssign(wo.id)),
      WorkOrderStatus.onHold => ('Review', false, Routes.smWorkOrder(wo.id)),
      WorkOrderStatus.resolved => ('Verify', false, smRouteForWorkOrder(wo)),
      _ => ('Open', false, Routes.smWorkOrder(wo.id)),
    };
    final (due, dueColor) = switch (wo.status) {
      WorkOrderStatus.onHold => (
        '${SvcFormat.first(wo.assigneeName)} ${(wo.holdReason ?? 'on hold').toLowerCase()}',
        t.warn,
      ),
      WorkOrderStatus.resolved => (
        '${SvcFormat.hm(wo.dueAt.difference(now))}${wo.isOverdue(now) ? ' overdue' : ' left'}',
        t.mute,
      ),
      _ => (SvcFormat.dueShort(wo, now), SvcFormat.dueColor(t, wo, now)),
    };
    final tone = wo.status == WorkOrderStatus.resolved ? BmsTone.ok : statusTone(wo.status);
    return _AttentionRow(
      icon: SvcIcons.fault(wo.title),
      tone: tone,
      chip: wo.status.label,
      id: wo.id,
      title: wo.title,
      where: wo.asset.label,
      due: due,
      dueColor: dueColor,
      action: action,
      primary: primary,
      who: wo.assigneeName == null ? 'SM' : SvcFormat.initials(wo.assigneeName!),
      urgent: wo.status == WorkOrderStatus.unassigned && wo.priority == Priority.high,
      onTap: () => context.push(route),
    );
  }
}

/// v2 "Station onboarding" card: 10-segment bar and next step.
class _OnboardingProgress extends StatelessWidget {
  const _OnboardingProgress();

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => OnboardingCubit(di<OnboardingRepository>()),
    child: BlocBuilder<OnboardingCubit, OnboardingState>(
      builder: (context, s) {
        final r = s.request;
        if (r == null || r.stage == OnboardingStage.live) return const SizedBox.shrink();
        final t = context.bms;
        final step = r.stage.step;
        const total = 8;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _SecHead(title: 'Station onboarding', action: 'View all', onTap: () => context.go(Routes.smWorkOrders)),
            const SizedBox(height: 10),
            BmsCard(
              radius: 20,
              padding: const EdgeInsets.all(12),
              onTap: () => context.push(onboardingRouteFor(r)),
              semanticLabel: 'New station ${r.stationName}, ${onboardingCaption(r)}',
              child: Row(
                children: [
                  BmsIconTile(
                    icon: 'M4 20V8l8-5 8 5v12M12 11v6M9 14h6',
                    size: 46,
                    radius: 15,
                    iconSize: 22,
                    strokeWidth: 1.9,
                    background: t.warnBg,
                    foreground: t.warn,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                r.title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: SvcText.s(15, color: t.text, weight: FontWeight.w700),
                              ),
                            ),
                            Text(
                              '$step/$total',
                              style: SvcText.s(11, color: t.mute, weight: FontWeight.w800),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Row(
                          children: [
                            for (var i = 1; i <= total; i++) ...[
                              if (i > 1) const SizedBox(width: 2),
                              Expanded(
                                child: Container(
                                  height: 4,
                                  decoration: BoxDecoration(
                                    color: i < step ? t.accText : (i == step ? t.warn : t.surf2),
                                    borderRadius: BorderRadius.circular(2),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          onboardingCaption(r),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: SvcText.s(12, color: t.mute),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  BmsIcon(BmsIcons.chevron, size: 16, color: t.mute, strokeWidth: 2.4),
                ],
              ),
            ),
          ],
        );
      },
    ),
  );
}

/// v2 "My engineers" carousel: 150px cards with status chip and load bar.
class _Engineers extends StatelessWidget {
  const _Engineers({required this.engineers});
  final List<Engineer> engineers;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        _SecHead(title: 'My engineers', action: 'View team', onTap: () => context.go(Routes.smTeam)),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final e in engineers) ...[
                  _EngineerCard(engineer: e),
                  const SizedBox(width: 10),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _EngineerCard extends StatelessWidget {
  const _EngineerCard({required this.engineer});
  final Engineer engineer;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final e = engineer;
    final off = e.availability == EngineerAvailability.offline;
    final (c, bg) = switch (e.availability) {
      EngineerAvailability.available => (t.accText, t.chip),
      EngineerAvailability.busy => (t.info, t.infoBg),
      EngineerAvailability.offline => (t.mute, t.surf2),
    };
    final pct = (e.activeJobs / 3).clamp(0.0, 1.0);
    return SizedBox(
      width: 150,
      child: Opacity(
        opacity: off ? 0.75 : 1,
        child: BmsCard(
          key: ValueKey(e.id),
          radius: 20,
          padding: const EdgeInsets.all(12),
          onTap: () => context.go(Routes.smTeam),
          semanticLabel: '${e.name}, ${e.availability.label}',
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(color: off ? t.surf2 : t.info, shape: BoxShape.circle),
                    alignment: Alignment.center,
                    child: Text(
                      SvcFormat.initials(e.name),
                      style: SvcText.s(12, color: off ? t.mute : t.bg, weight: FontWeight.w800),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      e.name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SvcText.strong(14, t.text),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(8)),
                child: Text(
                  e.availability.label,
                  style: SvcText.s(11, color: c, weight: FontWeight.w700),
                ),
              ),
              const SizedBox(height: 10),
              ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: LinearProgressIndicator(
                  value: pct,
                  minHeight: 6,
                  backgroundColor: t.surf2,
                  valueColor: AlwaysStoppedAnimation(c),
                ),
              ),
              const SizedBox(height: 10),
              Text(
                off ? 'Off shift' : '${e.base == null ? '' : '${e.base} · '}${e.activeJobs} active',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: SvcText.s(11, color: t.mute),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Two CTAs at the foot of Home: New work order / Stations map.
class _BottomCtas extends StatelessWidget {
  const _BottomCtas();

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    Widget cta(
      String label,
      String icon,
      Color bg,
      Color fg,
      Color tileBg,
      Color tileFg,
      VoidCallback onTap, {
      bool border = false,
    }) {
      return Expanded(
        child: BmsPressable(
          onTap: onTap,
          borderRadius: BorderRadius.circular(22),
          decoration: BoxDecoration(
            color: bg,
            border: border ? Border.all(color: t.line) : null,
          ),
          child: SizedBox(
            height: 60,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                BmsIconTile(icon: icon, size: 34, radius: 11, iconSize: 20, background: tileBg, foreground: tileFg),
                const SizedBox(width: 8),
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: SvcText.s(14, color: fg, weight: FontWeight.w700),
                  ),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return Row(
      children: [
        cta(
          'New work order',
          BmsIcons.plus,
          t.acc,
          t.onAcc,
          t.onAcc.withValues(alpha: 0.10),
          t.onAcc,
          () => context.push(Routes.smNewWorkOrder),
        ),
        const SizedBox(width: 10),
        cta(
          'Stations map',
          'M9 4L3 6v14l6-2 6 2 6-2V4l-6 2zM9 4v14M15 6v14',
          t.surf,
          t.text,
          t.infoBg,
          t.info,
          () => context.go(Routes.smStations),
          border: true,
        ),
      ],
    );
  }
}

/// 52px ring avatar with a status badge, first name and status (Home strip).
class EngineerBadgeAvatar extends StatelessWidget {
  const EngineerBadgeAvatar({super.key, required this.engineer});
  final Engineer engineer;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final e = engineer;
    final (ring, _, label) = availabilityColors(t, e.availability);
    final icon = switch (e.availability) {
      EngineerAvailability.available => BmsIcons.check,
      EngineerAvailability.busy => BmsIcons.wrench,
      EngineerAvailability.offline => BmsIcons.clock,
    };
    return Semantics(
      label: '${e.name}, ${e.availability.label}',
      excludeSemantics: true,
      child: Column(
        children: [
          SizedBox.square(
            dimension: 56,
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                SvcAvatar(initials: SvcFormat.initials(e.name), size: 52, ring: ring, fontSize: 13),
                Positioned(
                  right: -3,
                  bottom: -3,
                  child: Container(
                    width: 20,
                    height: 20,
                    decoration: BoxDecoration(
                      color: ring,
                      shape: BoxShape.circle,
                      border: Border.all(color: t.surf, width: 2),
                    ),
                    child: Center(
                      child: BmsIcon(
                        icon,
                        size: 11,
                        strokeWidth: 2.6,
                        color: e.availability == EngineerAvailability.offline ? t.surf : t.onAcc,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 6),
          Text(SvcFormat.first(e.name), style: SvcText.strong(12, t.text), overflow: TextOverflow.ellipsis),
          Text(
            e.availability.label,
            style: SvcText.s(11, color: label, weight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}
