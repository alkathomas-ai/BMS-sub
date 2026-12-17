import 'package:bms_core/bms_core.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/routes.dart';
import '../../../../core/config/maps_config.dart';
import '../../../../core/rider_icons.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/rider_widgets.dart';
import '../../../stations/domain/station_models.dart';
import '../../domain/charge_spots.dart';
import '../cubit/charge_flow_cubit.dart';
import '../widgets/charge_chrome.dart';
import '../widgets/charge_flow_scope.dart';
import '../widgets/charge_map.dart';

/// 13a2 Charge · At the station: "Charge here now" with the station's
/// chargers to pick from.
class ChargeHerePage extends StatelessWidget {
  const ChargeHerePage({super.key});

  static const _mapHeight = 360.0;
  static const _sheetTop = 320.0;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final cubit = context.read<ChargeFlowCubit>();
    final s = context.watch<ChargeFlowCubit>().state;
    final station = s.station;
    if (station == null) return const SizedBox.shrink();
    final chargers = s.chargers;
    final sel = s.charger;
    final free = chargers.where((c) => c.isFree).length;
    return Scaffold(
      body: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: _mapHeight,
            child: ChargeMap(
              semanticLabel: 'Map: you’re at ${station.name}',
              padding: EdgeInsets.only(
                top: MediaQuery.paddingOf(context).top + 64,
                bottom: _mapHeight - _sheetTop,
              ),
              // At the station: the rider's dot is the station itself.
              user: null,
              pins: [
                if (station.position case final at?)
                  ChargeMapPin(
                    id: station.id,
                    position: at,
                    label: station.name,
                    available: free > 0,
                    selected: true,
                    big: true,
                    glow: true,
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
                  BlinkDot(color: t.accText, size: 8),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text('You’re at ${station.name}', maxLines: 1, overflow: TextOverflow.ellipsis),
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
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 170),
                  children: [
                    const ChargeSheetHandle(),
                    const SizedBox(height: 12),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 2,
                            children: [
                              Semantics(
                                header: true,
                                child: Text(
                                  'Charge here now',
                                  style: TextStyle(
                                    fontSize: 24,
                                    height: 1.15,
                                    fontWeight: FontWeight.w800,
                                    letterSpacing: -0.48,
                                    color: t.text,
                                  ),
                                ),
                              ),
                              Text(
                                '$free of ${chargers.length} chargers free',
                                style: TextStyle(fontSize: 13, color: t.mute),
                              ),
                            ],
                          ),
                        ),
                        if (s.batteryPct > 0)
                          RiderPill(
                            label: 'Battery ${s.batteryPct}%',
                            weight: FontWeight.w700,
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                          ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Semantics(
                      label: 'Pick a charger',
                      container: true,
                      child: Column(
                        spacing: 8,
                        children: [
                          for (final c in chargers)
                            _ChargerTile(
                              charger: c,
                              now: cubit.now,
                              selected: c.id == sel?.id,
                              onTap: () => cubit.pickCharger(c),
                            ),
                        ],
                      ),
                    ),
                    if (sel != null) ...[
                      const SizedBox(height: 12),
                      _ToFull(charger: sel, soc: s.batteryPct.toDouble()),
                    ],
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: ChargeBottomBar(
              children: [
                ChargeButton(
                  label: sel == null ? 'No charger free' : 'Charge now on ${sel.name}',
                  icon: RiderIcons.bolt,
                  onPressed: sel == null || !sel.isFree ? null : () => ChargeFlowScope.go(context, Routes.chargeScan),
                ),
                Row(
                  spacing: 8,
                  children: [
                    Expanded(
                      child: ChargeGhostButton(
                        label: 'First time? How it works',
                        height: 44,
                        radius: 14,
                        fontSize: 13,
                        onPressed: sel == null ? null : () => ChargeFlowScope.go(context, Routes.chargeHow),
                      ),
                    ),
                    Expanded(
                      child: ChargeGhostButton(
                        label: 'Other stations',
                        height: 44,
                        radius: 14,
                        fontSize: 13,
                        onPressed: () => ChargeFlowScope.go(context, Routes.charge),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ChargerTile extends StatelessWidget {
  const _ChargerTile({required this.charger, required this.now, required this.selected, required this.onTap});
  final Charger charger;
  final DateTime now;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final c = charger;
    final status = c.isFree
        ? 'Free'
        : c.freeAt == null
        ? 'In use'
        : 'In use · free ${BmsFormat.hm(c.freeAt!)}';
    return ChargeOptionTile(
      title: c.name,
      sub: '${c.kindLabel} · ${c.connector} · ${c.powerLabel}',
      selected: selected,
      enabled: c.isFree,
      onTap: onTap,
      semanticLabel: '${c.name}, ${c.kindLabel}, ${c.priceLabel}, $status',
      leading: ChargeIconTile(
        icon: c.fast ? RiderIcons.bolt : RiderIcons.plug,
        background: c.fast ? t.infoBg : t.chip,
        foreground: c.fast ? t.info : t.accText,
      ),
      trailing: ChargePriceTag(price: c.priceLabel, status: status, statusColor: c.isFree ? t.accText : t.warn),
    );
  }
}

/// "To 100% on Charger 2 · about 1 h 05 m · ₹163".
class _ToFull extends StatelessWidget {
  const _ToFull({required this.charger, required this.soc});
  final Charger charger;
  final double soc;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final e = estimateToFull(charger, soc);
    return MergeSemantics(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(color: chargeSoft(context), borderRadius: BorderRadius.circular(16)),
        child: Row(
          children: [
            Expanded(
              child: Text(
                'To 100% on ${charger.name}',
                style: TextStyle(fontSize: 13, color: t.mute),
              ),
            ),
            Text(
              'about ${chargeDuration(e.time)} · ${BmsFormat.inr(e.cost)}',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: t.text),
            ),
          ],
        ),
      ),
    );
  }
}
