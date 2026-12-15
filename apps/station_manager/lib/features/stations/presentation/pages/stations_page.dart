import 'dart:async';

import 'package:bms_auth/bms_auth.dart';
import 'package:bms_core/bms_core.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/format.dart';
import '../../../../core/ui/motion.dart';
import '../../../../core/ui/sm_controls.dart';
import '../../../../core/ui/sm_scaffold.dart';
import '../../../../core/ui/sm_states.dart';
import '../../../../core/view_status.dart';
import '../../../notifications/presentation/cubit/notifications_cubit.dart';
import '../../domain/station_health.dart';
import '../cubit/stations_cubit.dart';
import '../widgets/kpi_tile.dart';
import '../widgets/station_card.dart';

/// 03 Stations (home) — greeting, alert banner, fleet KPIs, stations, quick actions.
class StationsPage extends StatelessWidget {
  const StationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final now = GetIt.I<Clock>().now();
    return BlocBuilder<StationsCubit, StationsState>(
      builder: (context, s) {
        final cubit = context.read<StationsCubit>();
        return SmScrollPage(
          bottomPadding: SmScrollPage.navPadding,
          children: [
            FadeUp(child: _Greeting(now: now)),
            if (s.alerts.isNotEmpty) FadeUp(index: 1, child: _AlertBanner(state: s)),
            const FadeUp(index: 2, child: _StationWorkflowGuide()),
            if (s.status == ViewStatus.ready) FadeUp(index: 2, child: _FleetKpis(kpis: FleetKpis.of(s.stations))),
            FadeUp(
              index: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 10,
                children: [
                  SmSectionLabel(
                    'My stations',
                    note: s.status == ViewStatus.ready ? _stationsNote(context, s.stations.length) : null,
                  ),
                  ...switch (s.status) {
                    ViewStatus.loading => [const SmLoading(count: 3, height: 150)],
                    ViewStatus.error => [
                      SmError(message: s.error ?? 'Couldn’t load your stations.', onRetry: cubit.retry),
                    ],
                    ViewStatus.ready when s.stations.isEmpty => [
                      const SmEmpty(message: 'No stations are assigned to you yet.', icon: BmsIcons.cabinet),
                    ],
                    ViewStatus.ready => [
                      for (final st in s.stations)
                        StationCard(station: st, now: now, onTap: () => unawaited(context.push(Routes.station(st.id)))),
                    ],
                  },
                ],
              ),
            ),
            const FadeUp(index: 4, child: _QuickActions()),
          ],
        );
      },
    );
  }

  String _stationsNote(BuildContext context, int n) {
    final org = context.read<AuthCubit>().state.user?.organisation;
    return org == null ? '$n' : '$n · $org';
  }
}

class _StationWorkflowGuide extends StatelessWidget {
  const _StationWorkflowGuide();

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return BmsCard(
      radius: 20,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'YOUR ROLE · STATION MANAGER',
            style: BmsType.meta.copyWith(color: t.accText, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 5),
          Text(
            'Report the fault and confirm the station is safe',
            style: BmsType.body.copyWith(color: t.text, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 11),
          const _StationFlowStep(
            number: '1',
            title: 'Report fault',
            detail: 'Add what happened; the affected bay locks',
          ),
          const SizedBox(height: 8),
          const _StationFlowStep(
            number: '2',
            title: 'Support the repair',
            detail: 'Reply to the manager and open the cabinet when asked',
          ),
          const SizedBox(height: 8),
          const _StationFlowStep(
            number: '3',
            title: 'Confirm the fix',
            detail: 'Check the repair before the bay returns to service',
          ),
        ],
      ),
    );
  }
}

class _StationFlowStep extends StatelessWidget {
  const _StationFlowStep({required this.number, required this.title, required this.detail});
  final String number;
  final String title;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          width: 22,
          height: 22,
          alignment: Alignment.center,
          decoration: BoxDecoration(color: t.chip, borderRadius: BorderRadius.circular(8)),
          child: Text(
            number,
            style: BmsType.caption.copyWith(color: t.accText, fontWeight: FontWeight.w700),
          ),
        ),
        const SizedBox(width: 9),
        Expanded(
          child: Text.rich(
            TextSpan(
              children: [
                TextSpan(
                  text: '$title · ',
                  style: BmsType.bodySm.copyWith(color: t.text, fontWeight: FontWeight.w700),
                ),
                TextSpan(
                  text: detail,
                  style: BmsType.caption.copyWith(color: t.mute),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting({required this.now});
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final user = context.select((AuthCubit c) => c.state.user);
    final unread = context.select((NotificationsCubit c) => c.state.unread);
    return Row(
      spacing: 12,
      children: [
        Semantics(
          button: true,
          label: 'Your account',
          excludeSemantics: true,
          child: GestureDetector(
            onTap: () => context.go(Routes.account),
            child: SmAvatar(SmFormat.initials(user?.name ?? ''), accent: true, fontSize: 15),
          ),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(
                SmFormat.greeting(now),
                style: BmsType.meta.copyWith(color: t.mute, fontWeight: FontWeight.w500),
              ),
              Text(user?.firstName ?? '', style: BmsType.subtitle.copyWith(color: t.text, fontSize: 17)),
            ],
          ),
        ),
        BmsIconButton(
          icon: BmsIcons.bell,
          semanticLabel: 'Notifications',
          badge: unread,
          onPressed: () => unawaited(context.push(Routes.notifications)),
        ),
      ],
    );
  }
}

class _AlertBanner extends StatelessWidget {
  const _AlertBanner({required this.state});
  final StationsState state;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final n = state.alerts.length;
    final title = '$n open ${n == 1 ? 'alert' : 'alerts'}';
    final sub = alertSummary(state.alerts, state.stationNames);
    return BmsTap(
      onTap: () => context.go(Routes.alerts),
      radius: 18,
      color: t.badBg,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      semanticLabel: '$title. $sub',
      child: Row(
        spacing: 12,
        children: [
          Pulse(
            color: t.bad,
            radius: 13,
            child: SmIconTile(
              icon: BmsIcons.alert,
              size: 40,
              radius: 13,
              iconSize: 20,
              stroke: 2.2,
              background: t.bad,
              foreground: t.onBad,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  title,
                  style: BmsType.body.copyWith(color: t.text, fontWeight: FontWeight.w700),
                ),
                if (sub.isNotEmpty)
                  Text(
                    sub,
                    style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
                  ),
              ],
            ),
          ),
          BmsIcon(BmsIcons.chevron, size: 18, color: t.text, strokeWidth: 2.2),
        ],
      ),
    );
  }
}

class _FleetKpis extends StatelessWidget {
  const _FleetKpis({required this.kpis});
  final FleetKpis kpis;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 8,
    children: [
      Expanded(
        child: KpiTile(value: '${kpis.ready}', label: 'Ready', icon: BmsIcons.battery, tone: BmsTone.ok),
      ),
      Expanded(
        child: KpiTile(value: '${kpis.charging}', label: 'Charging', icon: BmsIcons.bolt, tone: BmsTone.info),
      ),
      Expanded(
        child: KpiTile(value: '${kpis.faulted}', label: 'Faulted', icon: BmsIcons.alert, tone: BmsTone.bad),
      ),
      Expanded(
        child: KpiTile(value: '${kpis.swaps}', label: 'Swaps today', icon: BmsIcons.cycle, tone: BmsTone.warn),
      ),
    ],
  );
}

class _QuickActions extends StatelessWidget {
  const _QuickActions();

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        const SmSectionLabel('Quick actions'),
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              Expanded(
                child: BmsTap(
                  onTap: () => unawaited(context.push(Routes.report)),
                  radius: 22,
                  color: t.acc,
                  padding: const EdgeInsets.all(14),
                  semanticLabel: 'New work order. Report a fault, lock the bay',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 12,
                    children: [
                      SmIconTile(
                        icon: BmsIcons.plus,
                        size: 40,
                        radius: 13,
                        iconSize: 20,
                        stroke: 2.4,
                        background: const Color(0x1A0A0C0F),
                        foreground: t.onAcc,
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 2,
                        children: [
                          Text(
                            'New work order',
                            style: BmsType.body.copyWith(color: t.onAcc, fontWeight: FontWeight.w700),
                          ),
                          Text(
                            'Report a fault, lock the bay',
                            style: BmsType.caption.copyWith(
                              color: t.onAcc.withValues(alpha: 0.75),
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              Expanded(
                child: SmCard(
                  onTap: () => context.go(Routes.inventory),
                  semanticLabel: 'Request packs. From the Inventory Manager',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 12,
                    children: [
                      const SmIconTile(
                        icon: BmsIcons.box,
                        tone: BmsTone.info,
                        size: 40,
                        radius: 13,
                        iconSize: 20,
                        stroke: 2,
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 2,
                        children: [
                          Text(
                            'Request packs',
                            style: BmsType.body.copyWith(color: t.text, fontWeight: FontWeight.w700),
                          ),
                          Text(
                            'From the Inventory Manager',
                            style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
