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
      radius: 28,
      padding: const EdgeInsets.all(18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 16,
        children: [
          Row(
            spacing: 12,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 8,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(color: t.acc, borderRadius: BorderRadius.circular(999)),
                      child: Text(
                        'Station manager',
                        style: BmsType.caption.copyWith(color: t.onAcc, fontSize: 12, fontWeight: FontWeight.w700),
                      ),
                    ),
                    Text(
                      'You keep $n ${n == 1 ? 'station' : 'stations'} running',
                      style: BmsType.title.copyWith(color: t.text, fontSize: 24, height: 28 / 24),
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
                icon: BmsIcons.eye,
                label: 'Watch',
                semantics: 'Watch your stations',
                color: sm.linkText,
                onTap: () => context.go(Routes.stations),
              ),
              _TaskTile(
                icon: BmsIcons.alert,
                label: 'Report',
                semantics: 'Report fault. Add what happened; the affected bay locks',
                color: sm.fault,
                onTap: () => unawaited(context.push(Routes.reportFault())),
              ),
              _TaskTile(
                icon: SmIcons.package,
                label: 'Restock',
                semantics: 'Restock. Request packs for your stations',
                color: sm.charging,
                onTap: () => context.go(Routes.inventory),
              ),
              _TaskTile(
                icon: SmIcons.shieldCheck,
                label: 'Confirm',
                semantics: 'Confirm the fix. Check the repair before the bay returns to service',
                color: sm.linkText,
                onTap: () => context.go(Routes.alertsWorkOrders),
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
        button: true,
        label: semantics,
        excludeSemantics: true,
        child: BmsTap(
          onTap: onTap,
          radius: 16,
          color: t.bg,
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
          child: Column(
            spacing: 6,
            children: [
              SmIconTile(
                icon: icon,
                size: 36,
                radius: 12,
                iconSize: 18,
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
      width: 28,
      height: 17,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        border: Border.all(color: sm.track, width: 1.5),
        borderRadius: BorderRadius.circular(4),
      ),
      child: SmBattery.sideways(status: statuses[i], level: levels[i], scale: 1.3),
    );
    return Semantics(
      label: 'Swap cabinet with ${bays.isEmpty ? 6 : bays.length} bays',
      excludeSemantics: true,
      child: SizedBox(
        width: 96,
        height: 108,
        child: Column(
          children: [
            Container(
              width: 76,
              height: 96,
              padding: const EdgeInsets.fromLTRB(7, 7, 7, 6),
              decoration: BoxDecoration(
                color: sm.soft,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(color: sm.track, width: 1.5),
              ),
              child: Column(
                spacing: 3,
                children: [
                  Container(
                    height: 5,
                    margin: const EdgeInsets.symmetric(horizontal: 4),
                    decoration: BoxDecoration(color: sm.ready, borderRadius: BorderRadius.circular(3)),
                  ),
                  for (var r = 0; r < 3; r++)
                    Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [slot(r * 2), slot(r * 2 + 1)]),
                  const Spacer(),
                  Container(
                    height: 5,
                    margin: const EdgeInsets.symmetric(horizontal: 10),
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
