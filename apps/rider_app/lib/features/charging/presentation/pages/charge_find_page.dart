import 'package:bms_theme/bms_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/routes.dart';
import '../../../../core/config/maps_config.dart';
import '../../../../core/rider_icons.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/rider_widgets.dart';
import '../../domain/charge_spots.dart';
import '../cubit/charge_flow_cubit.dart';
import '../widgets/charge_chrome.dart';
import '../widgets/charge_flow_scope.dart';
import '../widgets/charge_map.dart';

/// 13a Charge · Find a charger: map of nearby chargers, AC / DC tabs, the
/// list and "Navigate to …".
class ChargeFindPage extends StatelessWidget {
  const ChargeFindPage({super.key});

  static const _mapHeight = 430.0;
  static const _sheetTop = 390.0;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final cubit = context.read<ChargeFlowCubit>();
    final s = context.watch<ChargeFlowCubit>().state;
    final now = cubit.now;
    final spots = s.spots;
    final sel = s.spot;
    final near = spots.map((x) => x.station.id).toSet().length;
    // One pin per station: the selected row's station shows that row.
    final pins = <String, ChargeSpot>{};
    for (final x in spots) {
      if (x.station.id == sel?.station.id) {
        pins[x.station.id] = sel!;
      } else {
        pins.putIfAbsent(x.station.id, () => x);
      }
    }
    return Scaffold(
      body: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: _mapHeight,
            child: ChargeMap(
              semanticLabel: 'Map of chargers near you',
              padding: EdgeInsets.only(
                top: MediaQuery.paddingOf(context).top + 64,
                bottom: _mapHeight - _sheetTop,
              ),
              focus: sel?.station.position,
              pins: [
                for (final p in pins.values)
                  if (p.station.position case final at?)
                    ChargeMapPin(
                      id: p.station.id,
                      position: at,
                      label: p.best.priceLabel,
                      available: p.available,
                      selected: p.station.id == sel?.station.id,
                      onTap: () => cubit.selectSpot(p.key),
                    ),
              ],
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            top: MediaQuery.paddingOf(context).top + 8,
            child: ChargeMapTopBar(
              onBack: () => ChargeFlowScope.back(context),
              child: Row(
                children: [
                  const Expanded(
                    child: Text('Chargers near you', maxLines: 1, overflow: TextOverflow.ellipsis),
                  ),
                  Text(
                    near == 1 ? '1 station' : '$near stations',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: t.mute),
                  ),
                ],
              ),
            ),
          ),
          Positioned.fill(
            top: _sheetTop,
            child: FadeUp(
              child: Container(
                decoration: BoxDecoration(
                  color: t.bg,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                  boxShadow: const [BoxShadow(color: Color(0x1F000000), offset: Offset(0, -12), blurRadius: 30)],
                ),
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const ChargeSheetHandle(),
                    const SizedBox(height: 12),
                    RiderSegmented<ChargerKind>(
                      semanticLabel: 'Charger type',
                      value: s.kind,
                      onChanged: cubit.setKind,
                      segments: [for (final k in ChargerKind.values) RiderSegment(k, k.label)],
                    ),
                    const SizedBox(height: 12),
                    Expanded(
                      child: spots.isEmpty
                          ? Center(
                              child: Text(
                                'No ${s.kind.label} chargers nearby.',
                                style: TextStyle(fontSize: 14, color: t.mute),
                              ),
                            )
                          : ListView.separated(
                              padding: const EdgeInsets.only(bottom: 150),
                              itemCount: spots.length,
                              separatorBuilder: (_, _) => const SizedBox(height: 8),
                              itemBuilder: (context, i) => _SpotTile(
                                spot: spots[i],
                                now: now,
                                selected: spots[i].key == sel?.key,
                                onTap: () => cubit.selectSpot(spots[i].key),
                              ),
                            ),
                    ),
                  ],
                ),
              ),
            ),
          ),
          if (sel != null)
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: ChargeBottomBar(
                top: 10,
                children: [
                  ChargeButton(
                    label: 'Navigate to ${sel.station.name} · ${sel.station.etaMin} min',
                    icon: RiderIcons.navigate,
                    onPressed: () {
                      cubit.headTo(sel);
                      ChargeFlowScope.go(context, Routes.chargeNav);
                    },
                  ),
                  Center(
                    child: TextButton(
                      onPressed: () {
                        cubit
                          ..headTo(sel)
                          ..arriveAt(sel.station.id);
                        ChargeFlowScope.go(context, Routes.chargeHere);
                      },
                      style: TextButton.styleFrom(foregroundColor: t.mute, minimumSize: const Size(0, 32)),
                      child: Text(
                        'I’m already at ${sel.station.name}',
                        style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

class _SpotTile extends StatelessWidget {
  const _SpotTile({required this.spot, required this.now, required this.selected, required this.onTap});
  final ChargeSpot spot;
  final DateTime now;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final free = spot.availability(now);
    return ChargeOptionTile(
      title: spot.station.name,
      sub: '${spot.distance} · ${spot.plug}',
      selected: selected,
      onTap: onTap,
      semanticLabel: '${spot.station.name}, ${spot.fast ? 'fast DC' : 'normal AC'}, ${spot.distance}, $free',
      leading: ChargeIconTile(
        icon: RiderIcons.plug,
        label: spot.badge,
        size: 44,
        background: spot.fast ? t.infoBg : t.chip,
        foreground: spot.fast ? t.info : t.accText,
      ),
      trailing: ChargePriceTag(
        price: spot.best.priceLabel,
        status: free,
        statusColor: spot.available ? t.accText : t.warn,
      ),
    );
  }
}
