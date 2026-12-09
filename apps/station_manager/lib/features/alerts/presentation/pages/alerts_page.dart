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

/// 07 Alerts — open alerts and the read-only work orders at your stations.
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
              ),
            ),
            ...switch (s.status) {
              ViewStatus.loading => [const SmLoading(count: 3, height: 170)],
              ViewStatus.error => [SmError(message: s.error ?? 'Couldn’t load alerts.', onRetry: cubit.retry)],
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
            },
          ],
        );
      },
    );
  }
}
