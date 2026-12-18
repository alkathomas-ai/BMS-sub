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
import '../../../onboarding/data/onboarding_repository.dart';
import '../../../se_history/presentation/cubit/history_cubit.dart' show HistoryState;
import '../../../se_home/presentation/se_icons.dart';
import '../../../work_orders/presentation/widgets/wo_sheets.dart';
import '../cubit/my_jobs_cubit.dart';
import '../widgets/job_card.dart';

/// SE Works (tab): Today / Waiting / Upcoming / Done.
class MyJobsPage extends StatelessWidget {
  const MyJobsPage({super.key, this.initialFilter = 0});

  /// Index of the filter shown first (see [worksFilterIndex]).
  final int initialFilter;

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
        child: _MyJobsView(user: user, initialFilter: initialFilter),
      ),
    );
  }
}

/// Works filter index for a `?tab=` value (today / waiting / upcoming / done).
int worksFilterIndex(String? tab) => switch (tab) {
  'waiting' => 1,
  'upcoming' => 2,
  'done' => 3,
  _ => 0,
};

/// Opens a job: repairing / on hold jobs go straight to the repair screen.
String seRouteForJob(WorkOrder wo) => wo.status == WorkOrderStatus.repairing || wo.status == WorkOrderStatus.onHold
    ? Routes.seRepair(wo.id)
    : Routes.seJob(wo.id);

/// Decline flow shared by My jobs and Job detail.
Future<String?> askDeclineReason(BuildContext context) => showReasonSheet(
  context,
  title: 'Decline this job?',
  subtitle: 'It goes back to the Service Manager as New.',
  hint: 'e.g. Van has no BMS cable today',
  confirmLabel: 'Decline job',
  rows: 3,
  style: ReasonButtonStyle.inverse,
);

/// Accepts [wo] and opens it (shared by Home and Works).
Future<void> seAcceptJob(BuildContext context, MyJobsCubit c, WorkOrder wo) async {
  final ok = await c.accept(wo.id);
  if (ok != null && context.mounted) await context.push(Routes.seJob(wo.id));
}

/// Asks for a reason, then sends [wo] back to the Service Manager.
Future<void> seDeclineJob(BuildContext context, MyJobsCubit c, WorkOrder wo) async {
  final reason = await askDeclineReason(context);
  if (reason != null) await c.decline(wo.id, reason);
}

class _MyJobsView extends StatefulWidget {
  const _MyJobsView({required this.user, this.initialFilter = 0});
  final AppUser? user;
  final int initialFilter;

  @override
  State<_MyJobsView> createState() => _MyJobsViewState();
}

class _MyJobsViewState extends State<_MyJobsView> {
  late int _filter = widget.initialFilter;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return BlocBuilder<MyJobsCubit, MyJobsState>(
      builder: (context, s) {
        final c = context.read<MyJobsCubit>();
        final now = di<Clock>().now();
        final name = widget.user?.name ?? 'Engineer';
        final onb = s.onboarding;
        final onbCards = <Widget>[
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
        ];
        final waiting = s.waiting;
        final waitingIds = waiting.map((w) => w.id).toSet();
        final today = s.worksToday(now).where((w) => !waitingIds.contains(w.id)).toList();
        final upcoming = s.upcoming(now);
        final done = s.done;
        final lists = [today, waiting, upcoming, done];
        final counts = [today.length + onbCards.length, waiting.length, upcoming.length, done.length];
        const filters = [
          ('Today', SeIcons.clockFace),
          ('Waiting', SeIcons.hourglass),
          ('Upcoming', SeIcons.calendar),
          ('Done', SeIcons.done),
        ];

        String when(WorkOrder wo) => switch (wo.status) {
          WorkOrderStatus.resolved => 'Service Manager reviewing',
          WorkOrderStatus.onHold => 'On hold · Service Manager',
          WorkOrderStatus.closed || WorkOrderStatus.confirmed || WorkOrderStatus.cancelled =>
            '${SvcFormat.day(HistoryState.finishedAt(wo), now)} ${BmsFormat.hm(HistoryState.finishedAt(wo))}',
          _ =>
            wo.dueAt.difference(now).isNegative || wo.dueAt.day == now.day
                ? SvcFormat.dueShort(wo, now)
                : '${SvcFormat.day(wo.dueAt, now)} ${BmsFormat.hm(wo.dueAt)}',
        };

        Widget filterTab(int i) {
          final on = i == _filter;
          final fg = on ? t.onAcc : t.text;
          return Expanded(
            child: Semantics(
              button: true,
              selected: on,
              label: '${filters[i].$1}, ${counts[i]}',
              excludeSemantics: true,
              child: BmsPressable(
                key: ValueKey('works-filter-$i'),
                onTap: () => setState(() => _filter = i),
                borderRadius: BorderRadius.circular(16),
                decoration: BoxDecoration(
                  color: on ? t.acc : Colors.transparent,
                  boxShadow: on && !t.isDark
                      ? const [BoxShadow(color: Color(0x404A6A00), blurRadius: 8, offset: Offset(0, 2))]
                      : null,
                ),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 56),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          BmsIcon(
                            filters[i].$2,
                            size: 13,
                            strokeWidth: 2.4,
                            color: on ? t.onAcc : (i == 3 ? t.accText : t.text),
                          ),
                          const SizedBox(width: 5),
                          Text('${counts[i]}', style: SvcText.strong(18, fg).copyWith(height: 1)),
                        ],
                      ),
                      const SizedBox(height: 3),
                      Text(
                        filters[i].$1,
                        style: SvcText.s(11, color: on ? t.onAcc : t.mute, weight: FontWeight.w600),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          );
        }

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
                    'Works',
                    style: SvcText.s(22, color: t.text, weight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: t.surf,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: t.line),
              ),
              child: Row(
                children: [
                  for (var i = 0; i < 4; i++) ...[if (i > 0) const SizedBox(width: 4), filterTab(i)],
                ],
              ),
            ),
            SvcAsync(
              status: s.status,
              error: s.error,
              onRetry: c.retry,
              builder: (_) {
                final cards = <Widget>[
                  if (_filter == 0) ...onbCards,
                  for (final wo in lists[_filter])
                    SeWorkCard(
                      workOrder: wo,
                      when: when(wo),
                      onTap: () => context.push(seRouteForJob(wo)),
                    ),
                ];
                if (cards.isEmpty) {
                  return BmsEmptyState(
                    title: switch (_filter) {
                      0 => 'No works today',
                      1 => 'Nothing waiting',
                      2 => 'Nothing scheduled',
                      _ => 'No finished works yet',
                    },
                    message: switch (_filter) {
                      0 => 'New jobs from the Service Manager show up here.',
                      1 => 'Jobs on hold, or resolved and waiting for the Service Manager to verify, show up here.',
                      2 => 'Jobs planned for later show up here.',
                      _ => 'Jobs you finish show up here.',
                    },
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
          ],
        );
      },
    );
  }
}
