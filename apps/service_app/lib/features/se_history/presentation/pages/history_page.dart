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
import '../../../se_home/presentation/se_icons.dart';
import '../cubit/history_cubit.dart';

/// SE History (tab) · "My week".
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
    WorkOrderStatus.resolved => ('Service Manager checking', BmsTone.mute),
    WorkOrderStatus.reopened => ('Reopened', BmsTone.warn),
    _ => ('Verified by Service Manager', BmsTone.ok),
  };
}

const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

class _HistoryView extends StatelessWidget {
  const _HistoryView();

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final name = di<AuthCubit>().state.user?.name ?? 'Engineer';
    return BlocBuilder<HistoryCubit, HistoryState>(
      builder: (context, s) {
        final c = context.read<HistoryCubit>();
        final now = di<Clock>().now();
        final avg = s.avgMinutes;
        const dayCount = 6;
        final bars = s.perDay(now, days: dayCount);
        final peak = bars.fold<int>(3, (m, n) => n > m ? n : m);
        final stats = [
          ('${s.fixed}', 'jobs fixed'),
          (avg == 0 ? '—' : (avg >= 60 ? '${avg ~/ 60} h ${avg % 60}' : '$avg m'), 'avg fix time'),
          (s.fixed == 0 ? '—' : '${s.firstTimePercent}%', 'fixed first time'),
        ];
        return SvcScreen(
          tab: true,
          gap: 14,
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'SERVICE ENGINEER · ${name.toUpperCase()}',
                  style: SvcText.s(12, color: t.accText, weight: FontWeight.w700),
                ),
                Semantics(
                  header: true,
                  child: Text(
                    'My week',
                    style: SvcText.s(22, color: t.text, weight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            Semantics(
              label: 'Jobs fixed per day, last $dayCount days',
              child: Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: t.surf,
                  borderRadius: BorderRadius.circular(24),
                  border: Border.all(color: t.line),
                ),
                child: Column(
                  children: [
                    SizedBox(
                      height: 120,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          for (final (i, n) in bars.indexed) ...[
                            if (i > 0) const SizedBox(width: 10),
                            Expanded(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.end,
                                children: [
                                  Text('$n', style: SvcText.strong(13, t.text)),
                                  const SizedBox(height: 6),
                                  Container(
                                    height: (n / peak * 88).clamp(6, 88).toDouble(),
                                    decoration: BoxDecoration(
                                      color: i == bars.length - 1 ? t.acc : t.surf2,
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        for (var i = 0; i < dayCount; i++) ...[
                          if (i > 0) const SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              _weekdays[now.subtract(Duration(days: dayCount - 1 - i)).weekday - 1],
                              textAlign: TextAlign.center,
                              style: SvcText.strong(11, t.mute),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
            Row(
              children: [
                for (final (i, st) in stats.indexed) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(12),
                      decoration: BoxDecoration(
                        color: t.surf,
                        borderRadius: BorderRadius.circular(18),
                        border: Border.all(color: t.line),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            st.$1,
                            style: SvcText.s(22, color: t.text, weight: FontWeight.w800),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            st.$2,
                            style: SvcText.s(12, color: t.mute),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ],
            ),
            Semantics(header: true, child: Text('Finished jobs', style: SvcText.strong(16, t.text))),
            SvcAsync(
              status: s.status,
              error: s.error,
              onRetry: c.retry,
              builder: (_) {
                final past = s.past;
                if (past.isEmpty) {
                  return const BmsEmptyState(
                    title: 'No finished jobs yet',
                    message: 'Jobs you fix show up here.',
                    icon: BmsIcons.history,
                  );
                }
                return Column(
                  children: [
                    for (final (i, w) in past.indexed) ...[
                      if (i > 0) const SizedBox(height: 8),
                      _PastRow(job: w, now: now, onTap: () => context.push(Routes.seJob(w.id))),
                    ],
                  ],
                );
              },
            ),
          ],
        );
      },
    );
  }
}

class _PastRow extends StatelessWidget {
  const _PastRow({required this.job, required this.now, required this.onTap});
  final WorkOrder job;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final (label, tone) = historyChip(job);
    final at = HistoryState.finishedAt(job);
    final (chipBg, chipFg) = t.tone(tone);
    return BmsCard(
      radius: 20,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      onTap: onTap,
      semanticLabel: '${job.id}, ${job.title}, $label',
      child: Row(
        children: [
          BmsIconTile(
            icon: SvcIcons.fault(job.title),
            size: 40,
            radius: 13,
            iconSize: 19,
            background: seSoft(t),
            foreground: t.text,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(job.title, style: SvcText.strong(14, t.text), overflow: TextOverflow.ellipsis),
                Text(
                  '${job.asset.label} · ${SvcFormat.day(at, now)} ${BmsFormat.hm(at)}',
                  style: SvcText.s(12, color: t.mute),
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 108),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(color: chipBg, borderRadius: BorderRadius.circular(9)),
              child: Text(label, style: SvcText.strong(11, chipFg), maxLines: 2, overflow: TextOverflow.ellipsis),
            ),
          ),
        ],
      ),
    );
  }
}
