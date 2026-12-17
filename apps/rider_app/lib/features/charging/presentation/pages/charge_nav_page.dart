import 'package:bms_core/bms_core.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/routes.dart';
import '../../../../core/config/maps_config.dart';
import '../../../../core/rider_icons.dart';
import '../../../../core/rider_tokens.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/rider_widgets.dart';
import '../cubit/charge_flow_cubit.dart';
import '../widgets/charge_chrome.dart';
import '../widgets/charge_flow_scope.dart';
import '../widgets/charge_map.dart';

/// 13b Charge · Navigate: the route to the chosen charger, the ETA and
/// "I’ve arrived".
class ChargeNavPage extends StatelessWidget {
  const ChargeNavPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final cubit = context.read<ChargeFlowCubit>();
    final s = context.watch<ChargeFlowCubit>().state;
    final station = s.station;
    final charger = s.charger;
    if (station == null || charger == null) return const SizedBox.shrink();
    final arrive = cubit.now.add(Duration(minutes: station.etaMin));
    final free = station.chargers.where((c) => c.isFree && c.fast == charger.fast).length;
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: ChargeMap(
              semanticLabel: 'Route to ${station.name}',
              padding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top + 150, bottom: 260),
              route: station.hasLocation ? routeToStation(station) : null,
              pins: [
                if (station.position case final at?)
                  ChargeMapPin(
                    id: station.id,
                    position: at,
                    label: '${station.name} · ${charger.name}',
                    available: charger.isFree,
                    selected: true,
                    big: true,
                  ),
              ],
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            top: MediaQuery.paddingOf(context).top + 8,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 8,
              children: [
                FadeUp(
                  child: Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: t.surf,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: t.line),
                      boxShadow: const [BoxShadow(color: Color(0x29000000), offset: Offset(0, 12), blurRadius: 28)],
                    ),
                    child: Row(
                      children: [
                        Container(
                          width: 44,
                          height: 44,
                          decoration: BoxDecoration(color: RiderColors.lime, borderRadius: BorderRadius.circular(14)),
                          child: const Center(
                            child: BmsIcon(RiderIcons.turnRight, size: 24, color: RiderColors.ink, strokeWidth: 2.4),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 2,
                            children: [
                              Text(
                                'Head to ${station.name}',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: t.text),
                              ),
                              Text(
                                station.address,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: TextStyle(fontSize: 13, color: t.mute),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                BmsTap(
                  onTap: () => ChargeFlowScope.back(context),
                  radius: 12,
                  color: t.surf,
                  shadow: const [BoxShadow(color: Color(0x24000000), offset: Offset(0, 4), blurRadius: 12)],
                  semanticLabel: 'Change charger',
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 6,
                    children: [
                      BmsIcon(RiderIcons.chevronLeft, size: 14, color: t.text, strokeWidth: 2.4),
                      Text(
                        'Change charger',
                        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: t.text),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 16 + MediaQuery.paddingOf(context).bottom,
            child: FadeUp(
              step: 1,
              child: Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: t.surf,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: const [BoxShadow(color: Color(0x40000000), offset: Offset(0, 18), blurRadius: 40)],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 14,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 2,
                            children: [
                              Text(
                                '${station.etaMin} min',
                                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: t.text),
                              ),
                              Text(
                                '${station.distanceKm} km · arrive ${BmsFormat.hm(arrive)}',
                                style: TextStyle(fontSize: 13, color: t.mute),
                              ),
                            ],
                          ),
                        ),
                        RiderPill(
                          label: free == 1 ? '1 free now' : '$free free now',
                          dot: true,
                          blink: true,
                          weight: FontWeight.w700,
                          background: free > 0 ? null : t.warnBg,
                          foreground: free > 0 ? null : t.warn,
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                        ),
                      ],
                    ),
                    Row(
                      spacing: 8,
                      children: [
                        _Fact(value: charger.connector, label: 'plug'),
                        _Fact(value: charger.powerLabel, label: charger.kindLabel.toLowerCase()),
                        _Fact(value: charger.priceLabel, label: 'price'),
                      ],
                    ),
                    Row(
                      children: [
                        Expanded(
                          flex: 10,
                          child: ChargeGhostButton(
                            label: 'Cancel',
                            height: 52,
                            onPressed: () => ChargeFlowScope.back(context),
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          flex: 16,
                          child: BmsButton(
                            label: 'I’ve arrived',
                            icon: RiderIcons.arrowRight,
                            height: 52,
                            radius: 16,
                            onPressed: () {
                              cubit.arriveAt(station.id);
                              ChargeFlowScope.go(context, Routes.chargeHow);
                            },
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Expanded(
      child: MergeSemantics(
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: chargeSoft(context), borderRadius: BorderRadius.circular(14)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(
                value,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: t.text),
              ),
              Text(label, style: TextStyle(fontSize: 11, color: t.mute)),
            ],
          ),
        ),
      ),
    );
  }
}
