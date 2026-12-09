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
import '../../../../core/tone.dart';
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
        return SvcScreen(
          tab: true,
          children: [
            SvcLargeTitle(overline: '${s.engineers.length} engineers · Kochi region', title: 'Team'),
            SvcAsync(
              status: s.status,
              error: s.error,
              onRetry: c.retry,
              builder: (_) => s.engineers.isEmpty
                  ? const BmsEmptyState(
                      title: 'No engineers yet',
                      message: 'Engineers in your region show up here.',
                      icon: BmsIcons.users,
                      tone: BmsTone.mute,
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: SvcFactTile(
                                label: 'Free',
                                value: '${s.count(EngineerAvailability.available)}',
                                valueColor: t.accText,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: SvcFactTile(
                                label: 'Busy',
                                value: '${s.count(EngineerAvailability.busy)}',
                                valueColor: t.warn,
                              ),
                            ),
                            const SizedBox(width: 10),
                            Expanded(
                              child: SvcFactTile(
                                label: 'Off shift',
                                value: '${s.count(EngineerAvailability.offline)}',
                                valueColor: t.mute,
                              ),
                            ),
                          ],
                        ),
                        for (final e in s.engineers) ...[
                          const SizedBox(height: 16),
                          _EngineerCard(
                            engineer: e,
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

String _avg(int? minutes) {
  if (minutes == null) return '—';
  if (minutes < 60) return '$minutes m';
  return '${minutes ~/ 60} h ${(minutes % 60).toString().padLeft(2, '0')} m';
}

class _EngineerCard extends StatelessWidget {
  const _EngineerCard({required this.engineer, required this.stats, required this.expanded, required this.onToggle});
  final Engineer engineer;
  final EngineerStats stats;
  final bool expanded;
  final VoidCallback onToggle;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final e = engineer;
    final (_, chipBg, chipFg) = availabilityColors(t, e.availability);
    final job = stats.currentJob;
    return AnimatedContainer(
      duration: const Duration(milliseconds: 180),
      decoration: BoxDecoration(
        color: t.surf,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: expanded ? t.accText : t.line, width: expanded ? 1.5 : 1),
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
              child: InkWell(
                onTap: onToggle,
                child: Padding(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          SvcAvatar(initials: SvcFormat.initials(e.name), size: 44, background: t.surf2),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(e.name, style: SvcText.strong(16, t.text)),
                                Text(
                                  '${e.base ?? 'Depot'} · ${e.phone}',
                                  style: SvcText.s(12, color: t.mute),
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
                            decoration: BoxDecoration(color: chipBg, borderRadius: BorderRadius.circular(9)),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                SvcDot(color: chipFg, size: 6),
                                const SizedBox(width: 5),
                                Text(e.availability.label, style: SvcText.strong(12, chipFg)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          _Stat(value: '${stats.open}', label: 'open'),
                          _Stat(value: '${stats.closed30d}', label: 'closed · 30 d'),
                          _Stat(value: _avg(stats.avgRepairMinutes), label: 'avg repair'),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (job != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                child: Material(
                  color: t.surf2,
                  borderRadius: BorderRadius.circular(14),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(14),
                    onTap: () => context.push(Routes.smWorkOrder(job.id)),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                      child: Row(
                        children: [
                          BmsIcon(BmsIcons.wrench, size: 16, color: t.warn),
                          const SizedBox(width: 8),
                          Expanded(
                            child: Text.rich(
                              TextSpan(
                                children: [
                                  TextSpan(text: job.id, style: SvcText.strong(13, t.text)),
                                  TextSpan(text: ' · ${job.title} · ${job.asset.stationName}'),
                                ],
                              ),
                              style: SvcText.s(13, color: t.mute),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          BmsIcon(BmsIcons.chevron, size: 16, color: t.mute),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            if (expanded)
              Padding(
                padding: const EdgeInsets.fromLTRB(14, 0, 14, 14),
                child: Row(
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
                    const SizedBox(width: 10),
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
              ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: SvcText.strong(15, t.text)),
          Text(label, style: SvcText.s(11, color: t.mute)),
        ],
      ),
    );
  }
}
