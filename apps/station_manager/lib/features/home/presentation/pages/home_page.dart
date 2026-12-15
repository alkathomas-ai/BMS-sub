import 'dart:async';

import 'package:bms_auth/bms_auth.dart';
import 'package:bms_core/bms_core.dart';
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
import '../../../account/domain/team_directory.dart';
import '../../domain/home_metrics.dart';
import '../cubit/home_cubit.dart';
import '../widgets/fleet_cards.dart';
import '../widgets/home_header.dart';
import '../widgets/live_job_card.dart';
import '../widgets/role_card.dart';
import '../widgets/station_strip.dart';

/// Home dashboard (brief §3.1): the first screen after sign-in.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final now = GetIt.I<Clock>().now();
    final user = context.select((AuthCubit c) => c.state.user);
    final s = context.watch<HomeCubit>().state;
    final sm = GetIt.I<TeamDirectory>().serviceManager;
    final header = FadeUp(
      child: HomeHeader(name: user?.name ?? '', now: now, unread: s.unread),
    );

    if (s.status == ViewStatus.loading && s.stations.isEmpty) {
      return SmScrollPage(
        bottomPadding: SmScrollPage.navPadding,
        children: [header, const SmLoading(count: 4, height: 120)],
      );
    }
    if (s.status == ViewStatus.error && s.stations.isEmpty) {
      return SmScrollPage(
        bottomPadding: SmScrollPage.navPadding,
        children: [
          header,
          SmError(message: s.error ?? 'Couldn’t load your stations.', onRetry: context.read<HomeCubit>().retry),
        ],
      );
    }

    final fleet = HomeMetrics.fleetLine(
      organisation: user?.organisation,
      // No region on the profile yet: use the Service Manager's region.
      region: user?.region ?? sm.region?.replaceAll(RegExp(r'\s+region$', caseSensitive: false), ''),
      stations: s.stations,
    );
    final job = HomeMetrics.featured(s.liveWorkOrders, s.stations.map((st) => st.id));

    return SmScrollPage(
      bottomPadding: SmScrollPage.navPadding,
      children: [
        header,
        FadeUp(
          index: 1,
          child: RoleCard(stations: s.stations, fleetLine: fleet),
        ),
        FadeUp(
          index: 2,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 10,
              children: [
                Expanded(child: BatteriesCard(state: s)),
                Expanded(
                  child: SwapsTodayCard(state: s, now: now),
                ),
              ],
            ),
          ),
        ),
        FadeUp(
          index: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              SmSectionLabel(
                'Work orders',
                actionLabel: 'View all',
                onAction: () => context.go(Routes.alertsWorkOrders),
              ),
              if (job == null)
                const SmEmpty(message: 'No live work orders. Faults you report show up here.', icon: BmsIcons.wo)
              else
                LiveJobCard(workOrder: job, serviceManagerName: sm.name, myName: user?.name),
            ],
          ),
        ),
        FadeUp(
          index: 4,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              SmSectionLabel('My stations', actionLabel: 'View details', onAction: () => context.go(Routes.stations)),
              if (s.stations.isEmpty)
                const SmEmpty(message: 'No stations are assigned to you yet.', icon: BmsIcons.cabinet)
              else
                StationStrip(stations: s.stations),
            ],
          ),
        ),
        FadeUp(
          index: 5,
          child: Row(
            spacing: 10,
            children: [
              Expanded(
                child: SmPrimaryButton(
                  label: 'Report fault',
                  icon: BmsIcons.plus,
                  onPressed: () => unawaited(context.push(Routes.reportFault())),
                ),
              ),
              Expanded(
                child: SmSecondaryButton(
                  label: 'Request packs',
                  icon: BmsIcons.box,
                  onPressed: () => context.go(Routes.inventory),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
