import 'dart:async';

import 'package:bms_core/bms_core.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/ui/motion.dart';
import '../../../../core/ui/sm_controls.dart';
import '../../../../core/ui/sm_scaffold.dart';
import '../../../../core/ui/sm_states.dart';
import '../../../../core/view_status.dart';
import '../cubit/alerts_cubit.dart';
import '../widgets/alert_cards.dart';

<<<<<<< Updated upstream
/// 07 Alerts — open alerts and the read-only work orders at your stations.
=======
/// 07 Alerts: what needs the Station Manager's attention now. The read-only
/// work order list is its own page ([Routes.workOrders]), one tap away.
>>>>>>> Stashed changes
class AlertsPage extends StatelessWidget {
  const AlertsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final now = GetIt.I<Clock>().now();
    return BlocBuilder<AlertsCubit, AlertsState>(
      builder: (context, s) {
        final cubit = context.read<AlertsCubit>();
        final ready = s.status == ViewStatus.ready;
        return SmScrollPage(
          bottomPadding: SmScrollPage.navPadding,
<<<<<<< Updated upstream
          children: [
            FadeUp(
              child: SmRootTitle(
                overline: ready ? '${s.stationCount} ${s.stationCount == 1 ? 'station' : 'stations'} · live' : 'Live',
                title: 'Alerts',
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
=======
          header: FadeUp(
            child: SmRootTitle(
              title: 'Alerts',
              subtitleWidget: _LiveSubtitle(stations: ready ? s.stationCount : null),
              trailing: SmPrimaryButton.compact(
                label: 'New work order',
                icon: BmsIcons.plus,
                height: 44,
                expand: false,
                onPressed: () => unawaited(context.push(Routes.reportFault())),
              ),
            ),
          ),
          children: [
            if (ready)
              FadeUp(
                index: 1,
                child: _WorkOrdersLink(
                  open: s.woStats.open,
                  escalated: s.woStats.escalated,
                  onTap: () => unawaited(context.push(Routes.workOrders)),
                ),
>>>>>>> Stashed changes
              ),
            ...switch (s.status) {
              ViewStatus.loading => [const SmLoading(count: 3, height: 170)],
              ViewStatus.error => [SmError(message: s.error ?? 'Couldn’t load alerts.', onRetry: cubit.retry)],
<<<<<<< Updated upstream
              ViewStatus.ready when s.view == AlertsView.alerts => [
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
                          Routes.reportFault(
                            stationId: a.stationId,
                            cabinetId: a.cabinetId,
                            bay: a.bayNumber,
                            alertId: a.id,
                          ),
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
              ],
              ViewStatus.ready => [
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
                if (s.workOrders.isEmpty) const SmEmpty(message: 'No work orders at your stations.', icon: BmsIcons.wo),
                for (final w in s.sortedWorkOrders)
                  WorkOrderCard(workOrder: w, onTap: () => unawaited(context.push(Routes.workOrder(w.id)))),
              ],
=======
              ViewStatus.ready => _alerts(context, s, now),
>>>>>>> Stashed changes
            },
          ],
        );
      },
    );
  }
<<<<<<< Updated upstream
=======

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
}

/// "4 stations · ● Live" under the page title.
class _LiveSubtitle extends StatelessWidget {
  const _LiveSubtitle({required this.stations});
  final int? stations;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final sm = context.sm;
    final style = BmsType.caption.copyWith(color: t.mute, fontSize: 13);
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 5,
      children: [
        if (stations != null)
          Flexible(
            child: Text(
              '$stations ${stations == 1 ? 'station' : 'stations'} ·',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style,
            ),
          ),
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: sm.ready, shape: BoxShape.circle),
        ),
        Text(
          'Live',
          style: style.copyWith(color: sm.ready, fontWeight: FontWeight.w600),
        ),
      ],
    );
  }
}

/// Shortcut to the Work orders page with the open / escalated counts.
class _WorkOrdersLink extends StatelessWidget {
  const _WorkOrdersLink({required this.open, required this.escalated, required this.onTap});
  final int open;
  final int escalated;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final sm = context.sm;
    final sub = ['$open open', if (escalated > 0) '$escalated escalated'].join(' · ');
    return SmCard(
      onTap: onTap,
      semanticLabel: 'Active work orders, $sub',
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        spacing: 12,
        children: [
          Stack(
            clipBehavior: Clip.none,
            children: [
              SmIconTile(
                icon: BmsIcons.wo,
                size: 48,
                radius: 15,
                iconSize: 22,
                background: context.smTint(sm.charging),
                foreground: sm.charging,
              ),
              Positioned(
                top: -2,
                right: -2,
                child: Container(
                  width: 11,
                  height: 11,
                  decoration: BoxDecoration(
                    color: sm.charging,
                    shape: BoxShape.circle,
                    border: Border.all(color: t.surf, width: 2),
                  ),
                ),
              ),
            ],
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  'Active work orders',
                  style: BmsType.body.copyWith(color: t.text, fontSize: 16, fontWeight: FontWeight.w700),
                ),
                Text.rich(
                  TextSpan(
                    children: [
                      TextSpan(
                        text: '$open open',
                        style: TextStyle(color: sm.charging),
                      ),
                      if (escalated > 0) ...[
                        TextSpan(
                          text: ' · ',
                          style: TextStyle(color: t.mute),
                        ),
                        TextSpan(
                          text: '$escalated escalated',
                          style: TextStyle(color: sm.fault),
                        ),
                      ],
                    ],
                  ),
                  style: BmsType.caption.copyWith(fontSize: 13, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(color: t.surf2, borderRadius: BorderRadius.circular(10)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: [
                Text(
                  'View list',
                  style: BmsType.caption.copyWith(color: t.text, fontSize: 12, fontWeight: FontWeight.w600),
                ),
                BmsIcon(BmsIcons.arrowRight, size: 13, color: t.text, strokeWidth: 2.2),
              ],
            ),
          ),
          BmsIcon(BmsIcons.chevron, size: 16, color: t.mute, strokeWidth: 2.2),
        ],
      ),
    );
  }
>>>>>>> Stashed changes
}
