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
import '../../../../core/ui/sm_controls.dart';
import '../../../../core/ui/sm_scaffold.dart';
import '../../../../core/ui/sm_states.dart';
import '../../../../core/view_status.dart';
import '../../../bay_control/presentation/widgets/bay_cards.dart';
import '../../../bay_control/presentation/widgets/command_sheet.dart';
import '../cubit/station_detail_cubit.dart';
import '../widgets/kpi_tile.dart';
import '../widgets/station_controls_sheet.dart';
import '../widgets/station_views.dart';

/// 04 Station detail — KPIs, Bays / Chargers / Bookings / Activity, station controls.
class StationDetailPage extends StatelessWidget {
  const StationDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    final now = GetIt.I<Clock>().now();
    return BlocBuilder<StationDetailCubit, StationDetailState>(
      builder: (context, s) {
        final cubit = context.read<StationDetailCubit>();
        final st = s.station;
        return SmScrollPage(
          gap: 14,
          children: [
            FadeUp(
              child: SmDetailHeader(
                title: st?.name ?? '',
                backLabel: 'Back to stations',
                onBack: () => context.canPop() ? context.pop() : context.go(Routes.stations),
                subtitleWidget: st == null ? null : _StatusLine(station: st, now: now),
                trailing: st == null
                    ? null
                    : BmsIconButton(
                        icon: SmIcons.sliders,
                        semanticLabel: 'Station controls',
                        onPressed: () => unawaited(_controls(context, cubit, st)),
                      ),
              ),
            ),
            if (st == null)
              s.status == ViewStatus.error
                  ? SmError(message: s.error ?? 'Couldn’t load this station.', onRetry: cubit.retry)
                  : const SmLoading(count: 3, height: 120)
            else ...[
              if (!st.isOnline) OfflineBanner(stationName: st.name),
              FadeUp(index: 1, child: _Kpis(station: st)),
              FadeUp(
                index: 2,
                child: SmSegmented<StationView>(
                  vertical: true,
                  height: 48,
                  value: s.view,
                  onChanged: cubit.setView,
                  segments: const [
                    SmSegment(StationView.bays, 'Bays', icon: BmsIcons.cabinet),
                    SmSegment(StationView.chargers, 'Chargers', icon: BmsIcons.plug),
                    SmSegment(StationView.bookings, 'Bookings', icon: BmsIcons.cal),
                    SmSegment(StationView.activity, 'Activity', icon: BmsIcons.history),
                  ],
                ),
              ),
              FadeUp(index: 3, child: _view(context, cubit, s, st, now)),
            ],
          ],
        );
      },
    );
  }

  Widget _view(BuildContext context, StationDetailCubit cubit, StationDetailState s, Station st, DateTime now) =>
      switch (s.view) {
        StationView.bays when s.cabinet == null => const SmEmpty(
          message: 'No cabinets at this station.',
          icon: BmsIcons.cabinet,
        ),
        StationView.bays => BaysView(
          station: st,
          cabinet: s.cabinet!,
          onCabinet: cubit.setCabinet,
          onBay: (b) => unawaited(context.push(Routes.bay(st.id, b.cabinetId, b.number))),
        ),
        StationView.chargers => ChargersView(
          chargers: st.chargers,
          onReport: () => unawaited(
            context.push(Routes.reportFault(stationId: st.id, chargerId: st.chargers.firstOrNull?.id ?? 'Charger 1')),
          ),
        ),
        StationView.bookings => BookingsView(
          bays: s.bookings,
          now: now,
          enabled: st.isOnline,
          onRelease: (b) => unawaited(_release(context, cubit, st, b)),
        ),
        StationView.activity => ActivityView(
          items: s.activity,
          filter: s.activityFilter,
          onFilter: cubit.setActivityFilter,
        ),
      };

  Future<void> _controls(BuildContext context, StationDetailCubit cubit, Station st) async {
    final c = await showStationControls(context, st.mode);
    if (c == null || !context.mounted) return;
    await showCommandSheet(
      context,
      label: c.label,
      target: '${st.name} · ${st.area}',
      icon: c.icon,
      tone: c.tone,
      run: () => cubit.runStationCommand(c),
    );
  }

  Future<void> _release(BuildContext context, StationDetailCubit cubit, Station st, Bay b) async {
    final r = await cubit.releaseHold(b);
    if (!context.mounted) return;
    showBmsToast(context, r.isOk ? 'Hold released · ${b.label} is free for anyone' : r.failureOrNull!.message);
  }
}

class _StatusLine extends StatelessWidget {
  const _StatusLine({required this.station, required this.now});
  final Station station;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final dot = Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(
        color: switch (station.mode) {
          StationMode.online => t.hRing,
          StationMode.maintenance => t.warn,
          StationMode.offline => t.mute,
        },
        shape: BoxShape.circle,
      ),
    );
    return Row(
      spacing: 6,
      children: [
        Pulse(enabled: station.mode == StationMode.online, color: t.hRing, circle: true, child: dot),
        Flexible(
          child: Text(
            '${heartbeatLabel(station, now)} · ${station.area.split(' · ').first}',
            overflow: TextOverflow.ellipsis,
            style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }
}

class _Kpis extends StatelessWidget {
  const _Kpis({required this.station});
  final Station station;

  @override
  Widget build(BuildContext context) => Row(
    spacing: 8,
    children: [
      Expanded(
        child: KpiTile(
          value: '${station.ready}',
          label: 'Ready',
          icon: BmsIcons.battery,
          tone: BmsTone.ok,
          onTap: () => context.read<StationDetailCubit>().setView(StationView.bays),
        ),
      ),
      Expanded(
        child: KpiTile(
          value: '${station.charging}',
          label: 'Charging',
          icon: BmsIcons.bolt,
          tone: BmsTone.info,
          onTap: () => context.read<StationDetailCubit>().setView(StationView.bays),
        ),
      ),
      Expanded(
        child: KpiTile(
          value: '${station.faulted}',
          label: 'Faulted',
          icon: BmsIcons.alert,
          tone: BmsTone.bad,
          onTap: () => context.go(Routes.alerts),
        ),
      ),
      Expanded(
        child: KpiTile(
          value: '${station.swapsToday}',
          label: 'Swaps today',
          icon: BmsIcons.cycle,
          tone: BmsTone.ok,
          accent: true,
          onTap: () => unawaited(context.push(Routes.swaps(station.id))),
        ),
      ),
    ],
  );
}
