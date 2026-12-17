import 'dart:async';

import 'package:bms_core/bms_core.dart';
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
import '../../../../core/view_status.dart';
import '../../../account/domain/team_directory.dart';
import '../../domain/wo_display.dart';
import '../cubit/alerts_cubit.dart';
import '../widgets/alert_cards.dart';
import '../widgets/work_order_card.dart';

/// 07 Alerts — open alerts and the read-only work orders at your stations.
class AlertsPage extends StatefulWidget {
  const AlertsPage({super.key, this.initialTab});

  /// `work-orders` opens the Work orders tab.
  final String? initialTab;

  /// Query value that selects the Work orders view.
  static const workOrdersTab = 'work-orders';

  @override
  State<AlertsPage> createState() => _AlertsPageState();
}

class _AlertsPageState extends State<AlertsPage> {
  @override
  void initState() {
    super.initState();
    _applyTab();
  }

  @override
  void didUpdateWidget(AlertsPage old) {
    super.didUpdateWidget(old);
    // The cubit outlives tab switches, so a new `?tab=` must be applied here.
    if (old.initialTab != widget.initialTab) _applyTab();
  }

  void _applyTab() {
    if (widget.initialTab == AlertsPage.workOrdersTab) context.read<AlertsCubit>().setView(AlertsView.workOrders);
  }

  @override
  Widget build(BuildContext context) {
    final now = GetIt.I<Clock>().now();
    return BlocBuilder<AlertsCubit, AlertsState>(
      builder: (context, s) {
        final cubit = context.read<AlertsCubit>();
        final ready = s.status == ViewStatus.ready;
        return SmScrollPage(
          bottomPadding: SmScrollPage.navPadding,
          children: [
            FadeUp(
              child: SmRootTitle(
                // overline: ready ? '${s.stationCount} ${s.stationCount == 1 ? 'station' : 'stations'} · live' : 'Live',
                title: 'Alerts',
                subtitle: ready ? '${s.stationCount} ${s.stationCount == 1 ? 'station' : 'stations'} · live' : 'Live',

                trailing: SmPrimaryButton.compact(
                  label: 'New work order',
                  icon: BmsIcons.plus,
                  height: 44,
                  expand: false,
                  onPressed: () => unawaited(context.push(Routes.reportFault())),
                ),
              ),
            ),
            FadeUp(
              index: 1,
              child: SmSegmented<AlertsView>(
                semanticLabel: 'Alerts views',
                value: s.view,
                onChanged: cubit.setView,
                segments: [
                  SmSegment(
                    AlertsView.alerts,
                    'Open alerts',
                    icon: BmsIcons.alert,
                    count: ready ? s.alerts.length : null,
                  ),
                  SmSegment(
                    AlertsView.workOrders,
                    'Work orders',
                    icon: BmsIcons.wo,
                    count: ready ? s.workOrders.length : null,
                  ),
                ],
              ),
            ),
            ...switch (s.status) {
              ViewStatus.loading => [const SmLoading(count: 3, height: 170)],
              ViewStatus.error => [SmError(message: s.error ?? 'Couldn’t load alerts.', onRetry: cubit.retry)],
              ViewStatus.ready when s.view == AlertsView.alerts => _alerts(context, s, now),
              ViewStatus.ready => _workOrders(context, s, now),
            },
          ],
        );
      },
    );
  }

  List<Widget> _alerts(BuildContext context, AlertsState s, DateTime now) => [
    if (s.alerts.isEmpty)
      const SmEmpty(message: 'No open alerts · all your stations are healthy.', icon: BmsIcons.shield),
    for (final (i, a) in s.alerts.indexed)
      FadeUp(
        index: 2 + i,
        child: AlertCard(
          alert: a,
          now: now,
          workOrder: s.workOrderFor(a),
          issue: s.issueFor(a),
          onTrack: () {
            final wo = s.workOrderFor(a);
            final issue = s.issueFor(a);
            final target = wo != null ? Routes.workOrder(wo.id) : Routes.issue(issue!.id);
            unawaited(context.push(target));
          },
          onRaise: () => unawaited(
            context.push(
              Routes.reportFault(stationId: a.stationId, cabinetId: a.cabinetId, bay: a.bayNumber, alertId: a.id),
            ),
          ),
          onView: () => unawaited(
            context.push(
              a.cabinetId != null && a.bayNumber != null
                  ? Routes.bay(a.stationId, a.cabinetId!, a.bayNumber!)
                  : Routes.station(a.stationId),
            ),
          ),
        ),
      ),
  ];

  List<Widget> _workOrders(BuildContext context, AlertsState s, DateTime now) {
    final t = context.bms;
    final sm = context.sm;
    final stats = s.woStats;
    final list = s.filteredWorkOrders;
    final serviceManager = GetIt.I<TeamDirectory>().serviceManager.name;
    return [
      FadeUp(
        index: 2,
        child: Semantics(
          container: true,
          label: 'Work order summary',
          child: Column(
            spacing: 8,
            children: [
              Row(
                spacing: 8,
                children: [
                  Expanded(
                    child: SmStatTile(
                      value: '${stats.open}',
                      label: 'Open',
                      icon: BmsIcons.wo,
                      color: sm.charging,
                      tinted: true,
                    ),
                  ),
                  Expanded(
                    child: SmStatTile(
                      value: '${stats.escalated}',
                      label: 'Escalated',
                      icon: SmIcons.arrowUp,
                      color: sm.fault,
                      tinted: true,
                    ),
                  ),
                ],
              ),
              Row(
                spacing: 8,
                children: [
                  Expanded(
                    child: SmStatTile(
                      value: '${stats.closed}',
                      label: 'Closed',
                      icon: BmsIcons.check,
                      color: sm.ready,
                      tinted: true,
                    ),
                  ),
                  Expanded(
                    child: SmStatTile(
                      value: stats.avgFixLabel,
                      label: 'Avg fix time',
                      icon: BmsIcons.clock,
                      color: sm.reserved,
                      tinted: true,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
      FadeUp(
        index: 3,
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
      Row(
        spacing: 6,
        children: [
          BmsIcon(BmsIcons.eye, size: 14, color: t.mute, strokeWidth: 1.9),
          Flexible(
            child: Text(
              'Read only · your Service Manager runs these',
              style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
            ),
          ),
        ],
      ),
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
          index: 4 + i,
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
          ),
        ),
    ];
  }
}
