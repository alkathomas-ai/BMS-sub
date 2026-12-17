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
import '../../../../core/widgets/widgets.dart';
import '../cubit/history_cubit.dart';

/// SE 05 History (tab).
class HistoryPage extends StatelessWidget {
  const HistoryPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => HistoryCubit(di<WorkOrderRepository>(), userId: di<AuthCubit>().state.user?.id ?? ''),
    child: const _HistoryView(),
  );
}

/// (label, tone) of a past job's status chip.
(String, BmsTone) historyChip(WorkOrder w) {
  if (w.kind == WorkOrderKind.maintenance) return ('Preventive', BmsTone.info);
  return switch (w.status) {
    WorkOrderStatus.resolved => ('Awaiting verify', BmsTone.ok),
    WorkOrderStatus.reopened => ('Reopened', BmsTone.warn),
    _ => ('Closed', BmsTone.mute),
  };
}

class _HistoryView extends StatelessWidget {
  const _HistoryView();

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return BlocBuilder<HistoryCubit, HistoryState>(
      builder: (context, s) {
        final c = context.read<HistoryCubit>();
        final now = di<Clock>().now();
        final avg = s.avgMinutes;
        final bars = s.perDay(now);
        return SvcScreen(
          tab: true,
          children: [
            const SvcLargeTitle(overline: 'Last 30 days', title: 'History'),
            BmsHeroCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _Stat(value: '${s.completed}', label: 'Completed', color: t.hAcc),
                      ),
                      Expanded(
                        child: _Stat(
                          value: avg == 0 ? '—' : (avg >= 60 ? '${avg ~/ 60} h ${avg % 60}' : '$avg m'),
                          label: 'Avg repair',
                        ),
                      ),
                      Expanded(
                        child: _Stat(value: '${s.reopened}', label: 'Reopened'),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Semantics(
                    label: 'Jobs resolved per day, last ${bars.length} days',
                    child: SizedBox(
                      height: 56,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          for (final (i, n) in bars.indexed) ...[
                            if (i > 0) const SizedBox(width: 5),
                            Expanded(
                              child: Container(
                                height: (8 + n * 15).clamp(8, 56).toDouble(),
                                decoration: BoxDecoration(
                                  color: i == bars.length - 1 ? t.hRing : t.hBar,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SvcSection(label: 'Past jobs'),
            SvcAsync(
              status: s.status,
              error: s.error,
              onRetry: c.retry,
              builder: (_) {
                final past = s.past;
                if (past.isEmpty) {
                  return const BmsEmptyState(
                    title: 'No past jobs yet',
                    message: 'Jobs you resolve show up here.',
                    icon: BmsIcons.history,
                  );
                }
                return BmsCard(
                  radius: 20,
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      for (final (i, w) in past.indexed)
                        _PastRow(
                          job: w,
                          now: now,
                          last: i == past.length - 1,
                          onTap: () => context.push(Routes.seJob(w.id)),
                        ),
                    ],
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, this.color});
  final String value;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(value, style: SvcText.h1(26, color ?? t.hText)),
        Text(label, style: SvcText.s(12, color: t.hMute)),
      ],
    );
  }
}

class _PastRow extends StatelessWidget {
  const _PastRow({required this.job, required this.now, required this.last, required this.onTap});
  final WorkOrder job;
  final DateTime now;
  final bool last;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final (label, tone) = historyChip(job);
    final mins = job.resolution?.minutes;
    return BmsPressable(
      pressedScale: 0.98,
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          border: last ? null : Border(bottom: BorderSide(color: t.line)),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(job.title, style: SvcText.strong(15, t.text), overflow: TextOverflow.ellipsis),
                  Text(
                    '${job.id} · ${job.asset.stationName} · ${SvcFormat.day(HistoryState.finishedAt(job), now)}',
                    style: SvcText.s(12, color: t.mute),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                SvcStatusChip(label: label, tone: tone),
                if (mins != null) ...[
                  const SizedBox(height: 4),
                  Text(
                    SvcFormat.hm(Duration(minutes: mins)),
                    style: SvcText.s(12, color: t.mute),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}
