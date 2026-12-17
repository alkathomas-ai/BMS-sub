import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/rider_icons.dart';
import '../../../../core/rider_tokens.dart';
import '../../../../core/ui_state.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/rider_widgets.dart';
import '../../domain/station_models.dart';
import '../cubit/station_detail_cubit.dart';
import '../widgets/bay_grid.dart';
import '../widgets/station_widgets.dart';

/// 05 Station detail: trip stats, cabinet bays, chargers, Charge / Reserve.
class StationDetailPage extends StatelessWidget {
  const StationDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<StationDetailCubit>();
    void back() => popOr(context, () => context.go(Routes.stations));
    return Scaffold(
      body: SafeArea(
        child: BlocBuilder<StationDetailCubit, StationDetailState>(
          builder: (context, s) => switch (s.status) {
            LoadStatus.loading => Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RiderBackButton(onTap: back),
                  const SizedBox(height: 16),
                  const BmsSkeleton(height: 62, radius: 18),
                  const SizedBox(height: 16),
                  const BmsLoadingList(count: 2, itemHeight: 160),
                ],
              ),
            ),
            LoadStatus.failure => Padding(
              padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  RiderBackButton(onTap: back),
                  Expanded(
                    child: Center(
                      child: BmsErrorState(message: s.error ?? '', onRetry: cubit.load),
                    ),
                  ),
                ],
              ),
            ),
            LoadStatus.ready => _Content(state: s, onBack: back),
          },
        ),
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.state, required this.onBack});
  final StationDetailState state;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final s = state.station!;
    final canReserve = s.hasSwap && s.packsReady > 0;
    return Column(
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
            children: [
              FadeUp(
                child: Row(
                  children: [
                    RiderBackButton(onTap: onBack),
                    Expanded(
                      child: Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Semantics(
                              header: true,
                              child: Text(
                                s.name,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(
                                  fontSize: 20,
                                  height: 1.15,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.4,
                                  color: t.text,
                                ),
                              ),
                            ),
                            const SizedBox(height: 1),
                            Text(
                              s.address,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(fontSize: 12, color: t.mute),
                            ),
                          ],
                        ),
                      ),
                    ),
                    RiderPill(
                      label: s.isOpen ? 'Open now' : 'Closed',
                      dot: true,
                      blink: s.isOpen,
                      background: s.isOpen ? t.chip : t.surf2,
                      foreground: s.isOpen ? t.accText : t.mute,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              FadeUp(
                step: 2,
                child: Row(
                  children: [
                    for (final (i, (v, l)) in [
                      ('${s.distanceKm.toStringAsFixed(1)} km', 'distance'),
                      ('${s.etaMin} min', 'ride time'),
                      ('~${s.batteryNeededPct}%', 'battery needed'),
                    ].indexed) ...[
                      if (i > 0) const SizedBox(width: 8),
                      Expanded(
                        child: _Stat(value: v, label: l),
                      ),
                    ],
                  ],
                ),
              ),
              if (s.cabinets.isNotEmpty) ...[
                const SizedBox(height: 16),
                FadeUp(step: 3, child: _BaysCard(state: state)),
              ],
              if (s.chargers.isNotEmpty) ...[
                const SizedBox(height: 16),
                FadeUp(
                  step: 4,
                  child: Column(
                    children: [
                      for (final (i, c) in s.chargers.indexed) ...[
                        if (i > 0) const SizedBox(height: 8),
                        _ChargerRow(charger: c),
                      ],
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
        FadeUp(
          step: 5,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
            child: Row(
              children: [
                Expanded(
                  flex: 10,
                  child: SizedBox(
                    height: 56,
                    child: BmsTap(
                      onTap: s.chargers.isEmpty
                          ? null
                          : () => context.go(Routes.chargeStart(stationId: s.id, from: Routes.station(s.id))),
                      radius: 18,
                      color: t.surf,
                      border: Border.all(color: t.line),
                      semanticLabel: 'Charge here',
                      child: Center(
                        child: Text(
                          'Charge here',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: t.text),
                        ),
                      ),
                    ),
                  ),
                ),
                if (canReserve) ...[
                  const SizedBox(width: 10),
                  Expanded(
                    flex: 14,
                    child: BmsButton(
                      label: 'Reserve a pack',
                      trailingIcon: RiderIcons.arrowRight,
                      height: 56,
                      radius: 18,
                      onPressed: () => context.push(Routes.reserve(s.id)),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return RiderCard(
      radius: 18,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: t.text),
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 12, color: t.mute),
          ),
        ],
      ),
    );
  }
}

class _BaysCard extends StatelessWidget {
  const _BaysCard({required this.state});
  final StationDetailState state;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final s = state.station!;
    final selected = state.selectedCabinet;
    return RiderCard(
      radius: 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Text(
                'Battery bays',
                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: t.text),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  '${s.cabinets.length} ${s.cabinets.length == 1 ? 'cabinet' : 'cabinets'} · ${s.bayCount} bays',
                  textAlign: TextAlign.right,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 12, color: t.mute),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          if (s.cabinets.length > 1) ...[
            RiderSegmented<int>(
              semanticLabel: 'Cabinets',
              track: t.surf2,
              selectedColor: context.rider.pill,
              height: 40,
              radius: 14,
              innerRadius: 10,
              padding: 4,
              gap: 4,
              labelPadding: 12,
              flexByLabel: true,
              value: selected,
              onChanged: context.read<StationDetailCubit>().selectCabinet,
              segments: [
                for (final (i, c) in s.cabinets.indexed)
                  RiderSegment(
                    i,
                    '${c.id} · ${c.readyCount} ready'
                    '${c.bays.any((b) => b.state == BayState.reserved) && i == selected ? ' · your pack' : ''}',
                  ),
              ],
            ),
            const SizedBox(height: 14),
          ],
          BayGrid(key: ValueKey(selected), bays: s.cabinets[selected.clamp(0, s.cabinets.length - 1)].bays),
          const SizedBox(height: 14),
          BayLegend(station: s),
        ],
      ),
    );
  }
}

class _ChargerRow extends StatelessWidget {
  const _ChargerRow({required this.charger});
  final Charger charger;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final c = charger;
    final free = c.status == ChargerStatus.free;
    return RiderCard(
      radius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      semanticLabel: '${c.title}, ${c.name}, ${c.status.label}',
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: c.fast ? t.chip : t.surf2, borderRadius: BorderRadius.circular(12)),
            alignment: Alignment.center,
            child: Text(
              c.badge,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: c.fast ? t.accText : t.text),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  c.title,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: t.text),
                ),
                Text(c.name, style: TextStyle(fontSize: 12, color: t.mute)),
              ],
            ),
          ),
          Text(
            c.status.label,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: free ? t.accText : t.warn),
          ),
        ],
      ),
    );
  }
}
