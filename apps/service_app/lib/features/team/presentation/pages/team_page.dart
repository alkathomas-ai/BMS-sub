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
import '../../../../core/widgets/widgets.dart';
import '../../../work_orders/presentation/pages/work_order_detail_page.dart';
import '../cubit/team_cubit.dart';

/// SM 07 Team (tab).
class TeamPage extends StatelessWidget {
  const TeamPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => TeamCubit(di<EngineerRepository>(), di<WorkOrderRepository>()),
    child: const _TeamView(),
  );
}

class _TeamView extends StatelessWidget {
  const _TeamView();

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return BlocBuilder<TeamCubit, TeamState>(
      builder: (context, s) {
        final c = context.read<TeamCubit>();
        final now = di<Clock>().now();
        final shown = s.visible;
        return SvcScreen(
          tab: true,
          gap: 12,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'SERVICE MANAGER · ${s.engineers.length} ENGINEERS',
                        style: SvcText.s(12, color: t.accText, weight: FontWeight.w700).copyWith(letterSpacing: 0.24),
                      ),
                      const SizedBox(height: 2),
                      Text('Team', style: SvcText.h1(26, t.text).copyWith(fontWeight: FontWeight.w800)),
                    ],
                  ),
                ),
                BmsPressable(
                  key: const Key('team-assign'),
                  onTap: () => context.go(Routes.smWorkOrdersFiltered('Unassigned')),
                  borderRadius: BorderRadius.circular(14),
                  decoration: BoxDecoration(color: t.acc),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 14),
                    child: SizedBox(
                      height: 44,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          BmsIcon(BmsIcons.plus, size: 16, color: t.onAcc, strokeWidth: 2.4),
                          const SizedBox(width: 6),
                          Text('Assign', style: SvcText.strong(14, t.onAcc)),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),
            _FilterTabs(state: s, onPick: c.setFilter),
            SvcAsync(
              status: s.status,
              error: s.error,
              onRetry: c.retry,
              builder: (_) => shown.isEmpty
                  ? BmsEmptyState(
                      title: s.engineers.isEmpty ? 'No engineers yet' : 'No engineers here',
                      message: s.engineers.isEmpty ? 'Engineers in your region show up here.' : null,
                      icon: BmsIcons.users,
                      tone: BmsTone.mute,
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final (i, e) in shown.indexed) ...[
                          if (i > 0) const SizedBox(height: 10),
                          _EngineerCard(
                            engineer: e,
                            group: s.groupOf(e),
                            stats: s.statsFor(e.id, now),
                            expanded: s.expanded == e.id,
                            onToggle: () => c.toggle(e.id),
                          ),
                        ],
                      ],
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _FilterTabs extends StatelessWidget {
  const _FilterTabs({required this.state, required this.onPick});
  final TeamState state;
  final ValueChanged<TeamFilter> onPick;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    Color dot(TeamFilter f) => switch (f) {
      TeamFilter.all => t.text,
      TeamFilter.working => t.info,
      TeamFilter.hold => t.warn,
      TeamFilter.off => t.mute,
    };
    String icon(TeamFilter f) => switch (f) {
      TeamFilter.all => BmsIcons.users,
      TeamFilter.working => BmsIcons.wrench,
      TeamFilter.hold => 'M10 4H6v16h4zM18 4h-4v16h4z',
      TeamFilter.off => 'M21 12.8A9 9 0 1 1 11.2 3a7 7 0 0 0 9.8 9.8z',
    };
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: t.surf,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: t.line),
      ),
      child: Row(
        children: [
          for (final (i, f) in TeamFilter.values.indexed) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(
              child: Semantics(
                button: true,
                selected: state.filter == f,
                label: f.label,
                child: BmsPressable(
                  key: ValueKey('team-filter-${f.name}'),
                  onTap: () => onPick(f),
                  borderRadius: BorderRadius.circular(16),
                  decoration: BoxDecoration(
                    color: state.filter == f ? t.acc : Colors.transparent,
                    boxShadow: state.filter == f
                        ? const [BoxShadow(color: Color(0x404A6A00), blurRadius: 8, offset: Offset(0, 2))]
                        : null,
                  ),
                  child: SizedBox(
                    height: 58,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            BmsIcon(
                              icon(f),
                              size: 13,
                              color: state.filter == f ? t.onAcc : dot(f),
                              strokeWidth: 2.4,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              '${state.countFilter(f)}',
                              style: SvcText.s(
                                18,
                                color: state.filter == f ? t.onAcc : t.text,
                                weight: FontWeight.w800,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          f.label,
                          maxLines: 1,
                          style: SvcText.s(11, color: state.filter == f ? t.onAcc : t.mute, weight: FontWeight.w700),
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
    );
  }
}

String _avg(int? minutes) {
  if (minutes == null) return '—';
  if (minutes < 60) return '$minutes min';
  return '${minutes ~/ 60} h ${(minutes % 60).toString().padLeft(2, '0')}';
}

class _EngineerCard extends StatelessWidget {
  const _EngineerCard({
    required this.engineer,
    required this.group,
    required this.stats,
    required this.expanded,
    required this.onToggle,
  });
  final Engineer engineer;
  final TeamFilter group;
  final EngineerStats stats;
  final bool expanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final e = engineer;
    final job = stats.currentJob ?? stats.holdJob;
    final (state, color, tint) = switch (group) {
      TeamFilter.off => ('Off today', t.mute, t.surf2),
      TeamFilter.hold => ('On hold', t.warn, t.warnBg),
      _ when e.availability == EngineerAvailability.available && job == null => ('Free', t.accText, t.chip),
      _ when job?.status == WorkOrderStatus.enRoute => ('Travelling', t.info, t.infoBg),
      _ => ('On a job', t.info, t.infoBg),
    };
    final off = group == TeamFilter.off;
    final jobs = stats.jobsToday;
    final done = stats.doneToday;
    return Opacity(
      opacity: off && !expanded ? 0.8 : 1,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        decoration: BoxDecoration(
          color: t.surf,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: expanded ? t.accText : t.line, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: Material(
          type: MaterialType.transparency,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                button: true,
                expanded: expanded,
                label: '${e.name}, ${e.availability.label}',
                child: BmsPressable(
                  pressedScale: 0.98,
                  onTap: onToggle,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(14, 14, 14, 12),
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Stack(
                              clipBehavior: Clip.none,
                              children: [
                                SvcAvatar(initials: SvcFormat.initials(e.name), size: 44, background: t.surf2),
                                Positioned(
                                  right: 0,
                                  bottom: 0,
                                  child: Container(
                                    width: 12,
                                    height: 12,
                                    decoration: BoxDecoration(
                                      color: color,
                                      shape: BoxShape.circle,
                                      border: Border.all(color: t.surf, width: 2),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(e.name, style: SvcText.strong(16, t.text)),
                                  const SizedBox(height: 3),
                                  Text(
                                    '${e.base ?? 'Depot'} · ${e.phone}',
                                    style: SvcText.s(12, color: t.mute),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            Container(
                              height: 26,
                              padding: const EdgeInsets.symmetric(horizontal: 10),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(color: tint, borderRadius: BorderRadius.circular(999)),
                              child: Text(
                                state,
                                style: SvcText.s(11, color: color, weight: FontWeight.w800),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        IntrinsicHeight(
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              Expanded(
                                child: _Stat(
                                  label: 'JOBS TODAY',
                                  child: Row(
                                    children: [
                                      Text('$done/$jobs', style: SvcText.strong(14, t.text)),
                                      const SizedBox(width: 6),
                                      //   Expanded(
                                      //     child: Row(
                                      //       children: [
                                      //         for (var k = 0; k < 4; k++) ...[
                                      //           if (k > 0) const SizedBox(width: 2),
                                      //           Expanded(
                                      //             child: Container(
                                      //               height: 6,
                                      //               decoration: BoxDecoration(
                                      //                 color: k < done ? t.accText : (k < jobs ? t.info : t.surf2),
                                      //                 borderRadius: BorderRadius.circular(3),
                                      //               ),
                                      //             ),
                                      //           ),
                                      //         ],
                                      //       ],
                                      //     ),
                                      //   ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: _Stat(
                                  label: 'AVG FIX',
                                  child: Text(_avg(stats.avgRepairMinutes), style: SvcText.strong(14, t.text)),
                                ),
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: _Stat(
                                  label: 'NOW AT',
                                  child: Text(
                                    job?.asset.stationName ?? (off ? '—' : (e.base ?? '—')),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: SvcText.strong(14, t.text),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              if (expanded)
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (job != null) ...[
                        BmsPressable(
                          onTap: () => context.push(Routes.smWorkOrder(job.id)),
                          borderRadius: BorderRadius.circular(14),
                          decoration: BoxDecoration(color: tint),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                            child: Row(
                              children: [
                                BmsIcon(BmsIcons.wrench, size: 16, color: color),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Text.rich(
                                    TextSpan(
                                      children: [
                                        TextSpan(text: job.id, style: SvcText.strong(13, t.text)),
                                        TextSpan(text: ' · ${job.title} · ${job.asset.stationName}'),
                                      ],
                                    ),
                                    style: SvcText.s(13, color: t.text),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ),
                                BmsIcon(BmsIcons.chevron, size: 16, color: t.mute),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 8),
                      ],
                      Row(
                        children: [
                          Expanded(
                            child: BmsButton(
                              label: 'Call',
                              icon: BmsIcons.phone,
                              height: 46,
                              radius: 14,
                              onPressed: () => callOrMessage(context, e.phone),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: SvcSoftButton(
                              label: 'Message',
                              icon: BmsIcons.msg,
                              height: 46,
                              radius: 14,
                              background: t.surf2,
                              onPressed: () => callOrMessage(context, e.phone, message: true),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.child});
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Container(
      constraints: const BoxConstraints(minHeight: 54),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(color: t.bg, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            maxLines: 1,
            style: SvcText.s(10, color: t.mute, weight: FontWeight.w700).copyWith(letterSpacing: 0.4),
          ),
          child,
        ],
      ),
    );
  }
}
