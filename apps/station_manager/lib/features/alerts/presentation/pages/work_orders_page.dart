import 'dart:async';

import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/icons.dart';
import '../../../../core/ui/motion.dart';
import '../../../../core/ui/sm_charts.dart';
import '../../../../core/ui/sm_controls.dart';
import '../../../../core/ui/sm_scaffold.dart';
import '../../../../core/ui/sm_states.dart';
import '../../../../core/ui/sm_tokens.dart';
import '../../../../core/ui/sm_type.dart';
import '../../../../core/view_status.dart';
import '../../../account/domain/team_directory.dart';
import '../../domain/wo_display.dart';
import '../cubit/alerts_cubit.dart';
import '../widgets/work_order_card.dart';

/// Work orders at your stations: a page of its own (not a tab of Alerts).
/// Read only; the Service Manager runs them. Reached from Home, a station,
/// a bay's history and the Alerts page.
class WorkOrdersPage extends StatelessWidget {
  const WorkOrdersPage({super.key});

  @override
  Widget build(BuildContext context) {
    final now = GetIt.I<Clock>().now();
    return BlocBuilder<AlertsCubit, AlertsState>(
      builder: (context, s) {
        final cubit = context.read<AlertsCubit>();
        return SmScrollPage(
          header: FadeUp(
            child: SmDetailHeader(
              title: 'Work orders',
              subtitleWidget: s.status == ViewStatus.ready ? _Subtitle(stations: s.stationCount) : null,
              backLabel: 'Back',
              onBack: () => context.canPop() ? context.pop() : context.go(Routes.home),
              trailing: BmsIconButton(
                icon: BmsIcons.plus,
                semanticLabel: 'New work order',
                onPressed: () => unawaited(context.push(Routes.reportFault())),
              ),
            ),
          ),
          children: [
            ...switch (s.status) {
              ViewStatus.loading => [const SmLoading(count: 3, height: 170)],
              ViewStatus.error => [SmError(message: s.error ?? 'Couldn’t load work orders.', onRetry: cubit.retry)],
              ViewStatus.ready => _body(context, s, now),
            },
          ],
        );
      },
    );
  }

  List<Widget> _body(BuildContext context, AlertsState s, DateTime now) {
    final t = context.bms;
    final stats = s.woStats;
    final list = s.filteredWorkOrders;
    final serviceManager = GetIt.I<TeamDirectory>().serviceManager.name;
    return [
      FadeUp(
        index: 1,
        child: _Summary(stats: stats, total: s.workOrders.length, orders: s.workOrders, now: now),
      ),
      FadeUp(
        index: 2,
        child: SmSegmented<WoFilter>(
          semanticLabel: 'Filter work orders',
          value: s.woFilter,
          onChanged: context.read<AlertsCubit>().setWoFilter,
          segments: [
            SmSegment(WoFilter.all, 'All', count: s.workOrders.length),
            SmSegment(WoFilter.open, 'Open', icon: BmsIcons.clock, count: stats.open),
            SmSegment(WoFilter.closed, 'Closed', icon: BmsIcons.check, count: stats.closed),
          ],
        ),
      ),
      // Row(
        // spacing: 6,
        // children: [
          // BmsIcon(BmsIcons.eye, size: 14, color: t.mute, strokeWidth: 1.9),
          // Flexible(
            // child: Text(
            //   'Read only · Service Manager view',
            //   style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
            // ),
          // ),
        // ],
      // ),
      if (list.isEmpty)
        SmEmpty(
          message: switch (s.woFilter) {
            WoFilter.all => 'No work orders at your stations.',
            WoFilter.open => 'No open work orders.',
            WoFilter.closed => 'No closed work orders yet.',
          },
          icon: BmsIcons.wo,
        ),
      for (final (i, w) in list.indexed)
        FadeUp(
          index: 3 + i,
          child: WorkOrderCard(
            key: ValueKey(w.id),
            workOrder: w,
            issue: s.issueForWorkOrder(w),
            now: now,
            people: WoPeople(
              serviceManager: serviceManager,
              reporter: s.issueForWorkOrder(w)?.reportedByName,
              engineer: w.assigneeName,
            ),
            onOpen: () => unawaited(context.push(Routes.workOrder(w.id))),
            onMessage: () => unawaited(context.push(Routes.workOrderMessages(w.id))),
          ),
        ),
    ];
  }
}

/// `4 stations · ● Read-only view`
class _Subtitle extends StatelessWidget {
  const _Subtitle({required this.stations});
  final int stations;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(text: '$stations ${stations == 1 ? 'station' : 'stations'} · '),
          WidgetSpan(
            alignment: PlaceholderAlignment.middle,
            child: Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(color: context.sm.ready, shape: BoxShape.circle),
            ),
          ),
          const TextSpan(text: ' Read-only view'),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
    );
  }
}

/// Four separate stat cards in a 2×2 grid: icon, big number, label and a small
/// tinted badge in the corner.
class _Summary extends StatelessWidget {
  const _Summary({required this.stats, required this.total, required this.orders, required this.now});
  final WoStats stats;
  final int total;
  final List<WorkOrder> orders;
  final DateTime now;

  static bool _sameDay(DateTime a, DateTime b) => a.year == b.year && a.month == b.month && a.day == b.day;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final sm = context.sm;
    final open = total == 0 ? 0.0 : stats.open / total;
    final openToday = orders.where((w) => w.status.isOpen && _sameDay(w.createdAt, now)).length;
    final closedToday = orders.where((w) => !w.status.isOpen && w.events.any((e) => _sameDay(e.at, now))).length;
    Widget disc(String icon, Color color) => Container(
      width: 32,
      height: 32,
      alignment: Alignment.center,
      decoration: BoxDecoration(shape: BoxShape.circle, color: context.smTint(color)),
      child: BmsIcon(icon, size: 16, color: color, strokeWidth: 2.2),
    );
    Widget card({
      required Widget badge,
      required String value,
      required String label,
      String? chip,
      Color chipColor = const Color(0x00000000),
      Color? valueColor,
    }) => Container(
      padding: const EdgeInsets.fromLTRB(10, 9, 8, 9),
      decoration: BoxDecoration(
        color: t.surf,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: t.line),
      ),
      child: Stack(
        children: [
          Row(
            spacing: 10,
            children: [
              badge,
              Flexible(
                child: Padding(
                  padding: const EdgeInsets.only(top: 14),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 1,
                    children: [
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(value, style: SmType.metric(22).copyWith(color: valueColor ?? t.text, height: 1.1)),
                      ),
                      Text(
                        label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: BmsType.caption.copyWith(color: t.mute, fontSize: 12),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (chip != null)
            Positioned(
              top: 0,
              right: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: context.smTint(chipColor), borderRadius: BorderRadius.circular(8)),
                child: Text(
                  chip,
                  style: BmsType.caption.copyWith(color: chipColor, fontSize: 10, fontWeight: FontWeight.w700),
                ),
              ),
            ),
        ],
      ),
    );
    final cards = [
      card(
        badge: SizedBox(
          width: 32,
          height: 32,
          child: SmRing(
            size: 32,
            thickness: 5,
            total: 1,
            slices: [SmSlice(open, t.accText)],
            semanticLabel: '${stats.open} of $total open',
          ),
        ),
        value: '${stats.open}',
        label: 'Active tickets',
        chip: openToday > 0 ? '+$openToday today' : null,
        chipColor: sm.charging,
      ),
      card(
        badge: disc(SmIcons.alertTriangle, sm.fault),
        value: '${stats.escalated}',
        label: 'Escalated',
        valueColor: stats.escalated > 0 ? sm.fault : null,
        chip: stats.escalated > 0 ? 'Needs attention' : null,
        chipColor: sm.fault,
      ),
      card(
        badge: disc(BmsIcons.check, sm.ready),
        value: '${stats.closed}',
        label: closedToday > 0 ? '+$closedToday today' : 'Closed so far',
        chip: 'Resolved',
        chipColor: sm.ready,
      ),
      card(
        badge: disc(BmsIcons.clock, t.mute),
        value: stats.avgFixLabel,
        label: 'Avg fix time',
        chip: 'Target: <60m',
        chipColor: t.mute,
      ),
    ];
    return Semantics(
      container: true,
      label: 'Work order summary',
      child: Column(
        spacing: 8,
        children: [
          Row(
            spacing: 8,
            children: [
              Expanded(child: cards[0]),
              Expanded(child: cards[1]),
            ],
          ),
          Row(
            spacing: 8,
            children: [
              Expanded(child: cards[2]),
              Expanded(child: cards[3]),
            ],
          ),
        ],
      ),
    );
  }
}
