import 'dart:async';

import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/icons.dart';
import '../../../../core/ui/sm_battery.dart';
import '../../../../core/ui/sm_controls.dart';
import '../../../../core/ui/sm_states.dart';
import '../../../../core/ui/sm_tokens.dart';
import '../../../../core/ui/sm_type.dart';

/// White role card (brief §3.1): "Station manager" pill, "You keep N
/// stations running", the fleet line, a cabinet drawing and the four task
/// tiles. Replaces the old dark "Report the fault and confirm the station is
/// safe" guide. The SM never opens a bay door (brief §4), so no task says so.
class RoleCard extends StatelessWidget {
  const RoleCard({super.key, required this.stations, required this.fleetLine});
  final List<Station> stations;
  final String fleetLine;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final sm = context.sm;
    final n = stations.length;
    return SmCard(
      radius: 24,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                      decoration: BoxDecoration(color: t.acc, borderRadius: BorderRadius.circular(999)),
                      child: Text(
                        'Station manager',
                        style: BmsType.caption.copyWith(color: t.onAcc, fontSize: 12, fontWeight: FontWeight.w700),
                      ),
                    ),
                    Text(
                      'You keep $n ${n == 1 ? 'station' : 'stations'} running',
                      style: SmType.header.copyWith(
                        color: t.text,
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        height: 24 / 20,
                      ),
                    ),
                    if (fleetLine.isNotEmpty)
                      Text(fleetLine, style: BmsType.meta.copyWith(color: t.mute, fontSize: 13)),
                  ],
                ),
              ),
              _CabinetArt(bays: stations.isEmpty ? const [] : stations.first.bays.take(6).toList()),
            ],
          ),
          Row(
            spacing: 8,
            children: [
              _TaskTile(
                icon: BmsIcons.cabinet,
                label: 'Stations',
                semantics: 'Stations. Open your stations',
                color: sm.linkText,
                onTap: () => context.go(Routes.stations),
              ),
              _TaskTile(
                icon: BmsIcons.alert,
                label: 'Report fault',
                semantics: 'Report fault. Add what happened; the affected bay locks',
                color: sm.fault,
                onTap: () => unawaited(context.push(Routes.reportFault())),
              ),
              _TaskTile(
                icon: SmIcons.package,
                label: 'Request packs',
                semantics: 'Request packs for your stations',
                color: sm.charging,
                onTap: () => context.go(Routes.inventory),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _TaskTile extends StatelessWidget {
  const _TaskTile({
    required this.icon,
    required this.label,
    required this.semantics,
    required this.color,
    required this.onTap,
  });
  final String icon;
  final String label;
  final String semantics;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Expanded(
      child: Semantics(
        label: semantics,
        button: true,
        excludeSemantics: true,
        child: BmsPressable(
          onTap: onTap,
          borderRadius: BorderRadius.circular(16),
          decoration: BoxDecoration(color: t.bg, borderRadius: BorderRadius.circular(16)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 7),
            child: Column(
              spacing: 4,
              children: [
                SmIconTile(
                  icon: icon,
                  size: 28,
                  radius: 9,
                  iconSize: 15,
                  stroke: 2,
                  background: context.smTint(color),
                  foreground: color,
                ),
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: BmsType.caption.copyWith(color: t.text, fontSize: 12, fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A small swap cabinet: frame, status strip, six slots with sideways
/// batteries (the first station's first bays), and a plinth.
class _CabinetArt extends StatelessWidget {
  const _CabinetArt({required this.bays});
  final List<Bay> bays;

  static const _fallback = [
    SmPackStatus.ready,
    SmPackStatus.charging,
    SmPackStatus.ready,
    SmPackStatus.fault,
    SmPackStatus.charging,
    SmPackStatus.ready,
  ];

  @override
  Widget build(BuildContext context) {
    final sm = context.sm;
    final statuses = [
      for (var i = 0; i < 6; i++) i < bays.length ? SmPackStatus.ofBay(bays[i].state) : _fallback[i],
    ];
    final levels = [for (var i = 0; i < 6; i++) i < bays.length ? bays[i].pack?.soc : null];
    Widget slot(int i) => Container(
      width: 22,
      height: 13,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        border: Border.all(color: sm.track, width: 1.5),
        borderRadius: BorderRadius.circular(4),
      ),
      child: SmBattery.sideways(status: statuses[i], level: levels[i]),
    );
    return Semantics(
      label: 'Swap cabinet with ${bays.isEmpty ? 6 : bays.length} bays',
      excludeSemantics: true,
      child: SizedBox(
        width: 72,
        height: 84,
        child: Column(
          children: [
            Container(
              width: 60,
              height: 76,
              padding: const EdgeInsets.fromLTRB(6, 6, 6, 5),
              decoration: BoxDecoration(
                color: sm.soft,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: sm.track, width: 1.5),
              ),
              child: Column(
                spacing: 3,
                children: [
                  Container(
                    height: 4,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(color: sm.ready, borderRadius: BorderRadius.circular(3)),
                  ),
                  for (var r = 0; r < 3; r++)
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [slot(r * 2), slot(r * 2 + 1)]),
                  const Spacer(),
                  Container(
                    height: 4,
                    margin: const EdgeInsets.symmetric(horizontal: 8),
                    decoration: BoxDecoration(color: sm.track, borderRadius: BorderRadius.circular(3)),
                  ),
                ],
              ),
            ),
            const Spacer(),
            Container(height: 1.5, color: sm.track),
          ],
        ),
      ),
    );
  }
}
