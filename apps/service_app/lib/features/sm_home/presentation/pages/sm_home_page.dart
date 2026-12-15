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
import '../../../onboarding/presentation/widgets/onboarding_card.dart';
import '../../../stations/presentation/widgets/station_widgets.dart';
import '../../../work_orders/presentation/pages/work_orders_page.dart';
import '../cubit/sm_home_cubit.dart';
import '../widgets/donut.dart';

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
                child: GestureDetector(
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
              const _ManagerWorkflowGuide(),
              _OpenHero(state: s),
              _StationHealth(state: s),
              _NeedsYou(state: s, now: now),
              const OnboardingHomeCard(),
              _Engineers(engineers: s.engineers),
            ],
          ],
        );
      },
    );
  }
}

/// Makes the Service Manager's decisions and handoffs visible before the
/// operational dashboard, so the role is distinct from the engineer's work.
class _ManagerWorkflowGuide extends StatelessWidget {
  const _ManagerWorkflowGuide();

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    const stages = [
      ('1', 'Review report', 'Ask for details or create a work order'),
      ('2', 'Assign engineer', 'Choose who will travel and repair'),
      ('3', 'Verify repair', 'Check evidence, then close the work order'),
      ('4', 'Station confirms', 'The station manager returns the bay to service'),
    ];
    return BmsCard(
      radius: 20,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'YOUR ROLE · SERVICE MANAGER',
            style: SvcText.s(11, color: t.accText, weight: FontWeight.w700),
          ),
          const SizedBox(height: 5),
          Text('Coordinate the repair and verify the work', style: SvcText.strong(16, t.text)),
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
          const SizedBox(height: 12),
          BmsButton(
            label: 'Open work queue',
            icon: BmsIcons.wo,
            height: 44,
            radius: 14,
            onPressed: () => context.go(Routes.smWorkOrders),
          ),
        ],
      ),
    );
  }
}

class _OpenHero extends StatelessWidget {
  const _OpenHero({required this.state});
  final SmHomeState state;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final g = state.groups;
    final legend = [
      ('Unassigned', t.bad),
      ('Assigned', t.info),
      ('Repairing', t.hRing),
      ('Escalated', t.warn),
    ];
    final verify = state.toVerify;
    return BmsHeroCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Semantics(
                label:
                    '${state.openCount} open work orders: ${legend.map((l) => '${g[l.$1]} ${l.$1.toLowerCase()}').join(', ')}',
                excludeSemantics: true,
                child: Donut(
                  track: t.hTint,
                  segments: [for (final (k, col) in legend) (g[k]!, col)],
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      BmsIcon(BmsIcons.wo, size: 18, color: t.hAcc),
                      Text('${state.openCount}', style: SvcText.h1(30, t.hText).copyWith(height: 1)),
                      Text('open', style: SvcText.s(11, color: t.hMute)),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: SvcGrid(
                  gap: 8,
                  children: [
                    for (final (k, col) in legend)
                      Material(
                        color: t.hTint,
                        borderRadius: BorderRadius.circular(14),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(14),
                          onTap: () => context.go(Routes.smWorkOrdersFiltered(k)),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 9),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    SvcSwatch(color: col),
                                    const SizedBox(width: 6),
                                    Text('${g[k]}', style: SvcText.strong(18, t.hText).copyWith(height: 1.1)),
                                  ],
                                ),
                                Text(k, style: SvcText.s(11, color: t.hMute)),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Material(
            color: t.hTint,
            borderRadius: BorderRadius.circular(16),
            child: InkWell(
              borderRadius: BorderRadius.circular(16),
              onTap: () => verify.length == 1
                  ? context.push(Routes.smVerify(verify.first.id))
                  : context.go(Routes.smWorkOrdersFiltered('To verify')),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                child: Row(
                  children: [
                    BmsIconTile(
                      icon: BmsIcons.shield,
                      size: 34,
                      radius: 11,
                      iconSize: 17,
                      background: t.chip,
                      foreground: t.hAcc,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('${verify.length} resolved, waiting for you', style: SvcText.strong(14, t.hText)),
                          Text(
                            'Not in the ${state.openCount} open · check and close',
                            style: SvcText.s(11, color: t.hMute),
                          ),
                        ],
                      ),
                    ),
                    BmsIcon(BmsIcons.chevron, size: 16, color: t.hMute),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _StationHealth extends StatelessWidget {
  const _StationHealth({required this.state});
  final SmHomeState state;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final stations = state.health;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SvcSection(label: 'Station health'),
                  const SizedBox(height: 2),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: '${state.stationsNeedingAttention}', style: SvcText.strong(13, t.bad)),
                        TextSpan(text: ' need attention · ${stations.length} stations'),
                      ],
                    ),
                    style: SvcText.s(13, color: t.mute),
                  ),
                ],
              ),
            ),
            InkWell(
              onTap: () => context.go(Routes.smStations),
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                height: 32,
                child: Center(
                  widthFactor: 1,
                  child: Text(
                    'See all ›',
                    style: SvcText.s(12, color: t.mute, weight: FontWeight.w600),
                  ),
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        // Sized by its content (no fixed height) so larger text never clips.
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                for (final st in stations) ...[
                  StationHealthCard(station: st, onTap: () => context.go(Routes.smWorkOrders)),
                  const SizedBox(width: 10),
                ],
                _AllStationsCard(count: stations.length),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _AllStationsCard extends StatelessWidget {
  const _AllStationsCard({required this.count});
  final int count;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return SizedBox(
      width: 122,
      child: CustomPaint(
        foregroundPainter: DashedBorderPainter(color: t.line2, width: 1.5),
        child: Material(
          color: t.surf,
          borderRadius: BorderRadius.circular(20),
          child: InkWell(
            borderRadius: BorderRadius.circular(20),
            onTap: () => context.go(Routes.smStations),
            child: Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  BmsIconTile(
                    icon: SvcIcons.grid,
                    size: 40,
                    radius: 13,
                    iconSize: 20,
                    background: t.chip,
                    foreground: t.accText,
                  ),
                  const Spacer(),
                  Text('All $count stations', style: SvcText.strong(14, t.text)),
                  Text('Search and filter', style: SvcText.s(12, color: t.mute)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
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
        SvcSection(label: 'Needs you now', trailing: 'All', onTrailing: () => context.go(Routes.smWorkOrders)),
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
  final bool urgent;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Stack(
      children: [
        BmsCard(
          onTap: onTap,
          semanticLabel: '$id, $chip, $title, $action',
          child: Row(
            children: [
              BmsIconTile(icon: icon, tone: tone, size: 52, radius: 16, iconSize: 26, strokeWidth: 1.8),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: SvcStatusChip(label: chip, tone: tone, compact: true),
                        ),
                        const SizedBox(width: 6),
                        Text(id, style: SvcText.s(12, color: t.mute), maxLines: 1),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      title,
                      style: SvcText.s(16, color: t.text, weight: FontWeight.w600),
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 10,
                      runSpacing: 2,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            BmsIcon(BmsIcons.pin, size: 13, color: t.mute),
                            const SizedBox(width: 3),
                            Flexible(
                              child: Text(
                                where,
                                style: SvcText.s(12, color: t.mute),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            BmsIcon(BmsIcons.clock, size: 13, color: t.mute),
                            const SizedBox(width: 3),
                            Flexible(
                              child: Text(
                                due,
                                style: SvcText.s(12, color: dueColor, weight: FontWeight.w600),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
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
                decoration: BoxDecoration(color: primary ? t.acc : t.surf2, borderRadius: BorderRadius.circular(12)),
                constraints: const BoxConstraints(maxWidth: 104),
                child: Text(
                  action,
                  style: SvcText.strong(13, primary ? t.onAcc : t.text),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
        if (urgent)
          Positioned(
            top: 0,
            left: 22,
            child: Container(
              width: 60,
              height: 2,
              decoration: BoxDecoration(color: t.bad, borderRadius: BorderRadius.circular(1)),
            ),
          ),
      ],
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
      urgent: wo.status == WorkOrderStatus.unassigned && wo.priority == Priority.high,
      onTap: () => context.push(route),
    );
  }
}

class _Engineers extends StatelessWidget {
  const _Engineers({required this.engineers});
  final List<Engineer> engineers;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SvcSection(label: 'Engineers', trailing: 'See team', onTrailing: () => context.go(Routes.smTeam)),
        const SizedBox(height: 10),
        BmsCard(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 14),
          child: Row(
            children: [
              for (final e in engineers.take(4))
                Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => context.go(Routes.smTeam),
                    child: EngineerBadgeAvatar(engineer: e),
                  ),
                ),
            ],
          ),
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
