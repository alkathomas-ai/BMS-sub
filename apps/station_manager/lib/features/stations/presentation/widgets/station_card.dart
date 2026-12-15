import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/ui/sm_charts.dart';
import '../../../../core/ui/sm_controls.dart';
import '../../../../core/ui/sm_states.dart';
import '../../../../core/ui/sm_tokens.dart';
import '../../domain/station_health.dart';

/// Status colour of a station (ring, pill): fault / low / ready / offline.
Color stationColor(SmTokens sm, Station s) => switch (StationHealth.of(s)) {
  StationHealth.offline => sm.offline,
  StationHealth.faults => sm.fault,
  StationHealth.lowStock => sm.reserved,
  StationHealth.healthy => sm.ready,
};

/// Status pill of a station in the status palette.
class StationPill extends StatelessWidget {
  const StationPill({super.key, required this.station});
  final Station station;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final sm = context.sm;
    final offline = !station.isOnline;
    final c = stationColor(sm, station);
    return SmTag(
      label: StationHealth.labelFor(station),
      tone: BmsTone.mute,
      radius: 8,
      background: offline ? sm.track : context.smTint(c),
      foreground: offline ? t.mute : (StationHealth.of(station) == StationHealth.healthy ? sm.linkText : c),
    );
  }
}

/// Stations tab card (brief §3.2): ring of bays ready, name, area, status
/// pill, counts, a thin stacked bar and a chevron. No bay grid here.
class StationCard extends StatelessWidget {
  const StationCard({super.key, required this.station, required this.now, required this.onTap});
  final Station station;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final sm = context.sm;
    final s = station;
    final label = StationHealth.labelFor(s);
    final bays = s.bays.length;
    final pct = bays == 0 ? 0 : (s.ready * 100 / bays).round();
    final faults = s.isOnline && s.faulted > 0;
    final reserved = s.countBays(BayState.reserved);
    return Opacity(
      opacity: s.isOnline ? 1 : 0.8,
      child: SmCard(
        onTap: onTap,
        borderColor: faults ? sm.fault : null,
        borderWidth: faults ? 1.5 : 1,
        semanticLabel: '${s.name}, ${s.area}, $label',
        child: Row(
          spacing: 14,
          children: [
            SmRing(
              size: 56,
              thickness: 6,
              total: bays == 0 ? 1 : bays,
              slices: [if (s.isOnline) SmSlice(s.ready, stationColor(sm, s))],
              semanticLabel: '${s.name}: ${s.isOnline ? s.ready : 0} of $bays batteries ready',
              center: s.isOnline
                  ? SmRingCenter('$pct%', 'ready', fontSize: 14)
                  : const SmRingCenter('Off', '', fontSize: 14),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 6,
                children: [
                  Row(
                    spacing: 6,
                    children: [
                      Expanded(
                        child: Text(
                          s.name,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: BmsType.body.copyWith(color: t.text, fontSize: 16, fontWeight: FontWeight.w700),
                        ),
                      ),
                      StationPill(station: s),
                    ],
                  ),
                  Text(
                    s.area,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: BmsType.caption.copyWith(color: t.mute, fontSize: 12),
                  ),
                  if (s.isOnline)
                    Row(
                      spacing: 12,
                      children: [
                        _Count(icon: BmsIcons.battery, color: sm.linkText, value: '${s.ready}', label: 'ready'),
                        _Count(icon: BmsIcons.bolt, color: sm.charging, value: '${s.charging}', label: 'charging'),
                        _Count(
                          icon: BmsIcons.alert,
                          color: s.faulted > 0 ? sm.fault : t.mute,
                          value: '${s.faulted}',
                          label: s.faulted == 1 ? 'fault' : 'faults',
                        ),
                      ],
                    )
                  else
                    _Count(icon: BmsIcons.clock, color: t.mute, value: _lastSeen(s), label: ''),
                  SmStackedBar(
                    height: 6,
                    slices: s.isOnline
                        ? [
                            SmSlice(s.ready, sm.ready),
                            SmSlice(s.charging, sm.charging),
                            SmSlice(reserved, sm.reserved),
                            SmSlice(s.faulted, sm.fault),
                            SmSlice(s.empty, sm.track),
                          ]
                        : [SmSlice(1, sm.track)],
                  ),
                ],
              ),
            ),
            BmsIcon(BmsIcons.chevron, size: 16, color: t.mute, strokeWidth: 2.2),
          ],
        ),
      ),
    );
  }

  String _lastSeen(Station s) {
    final hb = s.lastHeartbeatAt;
    return hb == null ? 'No heartbeat yet' : 'Last seen ${BmsFormat.ago(hb, now)}';
  }
}

class _Count extends StatelessWidget {
  const _Count({required this.icon, required this.color, required this.value, required this.label});
  final String icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Semantics(
      label: '$value $label'.trim(),
      excludeSemantics: true,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 4,
        children: [
          BmsIcon(icon, size: 14, color: color, strokeWidth: 2.2),
          Text(
            value,
            style: BmsType.caption.copyWith(color: t.text, fontSize: 12, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}
