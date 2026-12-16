import 'dart:async';

import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/ui/motion.dart';
import '../../../../core/ui/sm_battery.dart';
import '../../../../core/ui/sm_tokens.dart';
import '../../../stations/domain/station_health.dart';

/// Horizontal strip of station cards: name, status dot, the first 8 bays as
/// upright batteries and a status line. Tap opens the station.
class StationStrip extends StatelessWidget {
  const StationStrip({super.key, required this.stations});
  final List<Station> stations;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [for (final s in stations) _StationTile(station: s)],
          ),
        ),
        const SmBatteryKey(
          statuses: [SmPackStatus.ready, SmPackStatus.charging, SmPackStatus.fault, SmPackStatus.empty],
        ),
      ],
    );
  }
}

class _StationTile extends StatelessWidget {
  const _StationTile({required this.station});
  final Station station;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final sm = context.sm;
    final st = station;
    final health = StationHealth.of(st);
    final color = switch (health) {
      StationHealth.offline => t.mute,
      StationHealth.faults => sm.fault,
      StationHealth.lowStock => sm.reserved,
      StationHealth.healthy => sm.linkText,
    };
    final dot = switch (health) {
      StationHealth.offline => sm.offline,
      StationHealth.faults => sm.fault,
      StationHealth.lowStock => sm.reserved,
      StationHealth.healthy => sm.ready,
    };
    final status = StationHealth.labelFor(st);
    final bays = st.bays.take(8).toList();
    return Semantics(
      button: true,
      label: '${st.name}, ${st.area}, $status',
      excludeSemantics: true,
      child: SizedBox(
        width: 150,
        child: BmsTap(
          onTap: () => unawaited(context.push(Routes.station(st.id))),
          radius: 20,
          color: t.surf,
          border: Border.all(
            color: health == StationHealth.faults ? sm.fault : t.line,
            width: health == StationHealth.faults ? 1.5 : 1,
          ),
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 10,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          st.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: BmsType.body.copyWith(color: t.text, fontSize: 15, fontWeight: FontWeight.w700),
                        ),
                        Text(
                          st.area,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: BmsType.caption.copyWith(color: t.mute, fontSize: 11),
                        ),
                      ],
                    ),
                  ),
                  Pulse(
                    color: dot.withValues(alpha: 0.5),
                    circle: true,
                    enabled: health == StationHealth.faults,
                    child: Container(
                      width: 10,
                      height: 10,
                      decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
                    ),
                  ),
                ],
              ),
              GridView.count(
                crossAxisCount: 4,
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding: EdgeInsets.zero,
                mainAxisSpacing: 4,
                crossAxisSpacing: 4,
                childAspectRatio: 0.9,
                children: [
                  for (final b in bays)
                    Center(
                      child: SmBattery.upright(
                        mini: true,
                        status: st.isOnline ? SmPackStatus.ofBay(b.state) : SmPackStatus.offline,
                        level: b.pack?.soc,
                        locked: b.lockedOut,
                      ),
                    ),
                ],
              ),
              Text(
                status,
                style: BmsType.caption.copyWith(color: color, fontSize: 12, fontWeight: FontWeight.w700),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
