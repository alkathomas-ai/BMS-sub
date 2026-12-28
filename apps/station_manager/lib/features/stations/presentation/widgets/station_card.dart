import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

<<<<<<< Updated upstream
import '../../../../core/icons.dart';
import '../../../../core/ui/batteries.dart';
import '../../../../core/ui/motion.dart';
=======
>>>>>>> Stashed changes
import '../../../../core/ui/sm_controls.dart';
import '../../../../core/ui/sm_states.dart';
import '../../domain/station_health.dart';

<<<<<<< Updated upstream
/// "My stations" card: status tile + chip, live bay strip, footer counts.
=======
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

/// Stations tab card: name and status pill, area, and one pill of counts
/// ("8 Ready · 3 Charging · 2 Faults") with a chevron. An offline station is
/// a dark card with its last heartbeat.
>>>>>>> Stashed changes
class StationCard extends StatelessWidget {
  const StationCard({super.key, required this.station, required this.now, required this.onTap});
  final Station station;
  final DateTime now;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final s = station;
    final health = StationHealth.of(s);
    final label = StationHealth.labelFor(s);
<<<<<<< Updated upstream
    return Opacity(
      opacity: s.isOnline ? 1 : 0.75,
      child: SmCard(
        onTap: onTap,
        semanticLabel: '${s.name}, ${s.area}, $label',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 12,
          children: [
            Row(
              spacing: 12,
              children: [
                SmIconTile(icon: health.icon, tone: health.tone, size: 44, radius: 14, iconSize: 22),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(s.name, style: BmsType.subtitle.copyWith(color: t.text)),
                      Text(
                        s.area,
                        style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
                SmTag(
                  label: label,
                  tone: health.tone,
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  radius: 9,
                ),
              ],
            ),
            ExcludeSemantics(
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [for (final c in s.cabinets.take(2)) _BayStrip(bays: c.bays, online: s.isOnline)],
              ),
            ),
            if (s.isOnline)
              Wrap(
                spacing: 14,
                runSpacing: 4,
                children: [
                  _Count(icon: BmsIcons.battery, color: t.accText, value: '${s.ready}', label: 'ready'),
                  _Count(icon: BmsIcons.bolt, color: t.info, value: '${s.charging}', label: 'charging'),
                  _Count(icon: BmsIcons.plug, color: t.mute, value: '${s.chargers.length}', label: 'chargers'),
                ],
              )
            else
              Row(
                spacing: 6,
                children: [
                  BmsIcon(SmIcons.wifiOff, size: 15, color: t.mute, strokeWidth: 2.2),
                  Flexible(
                    child: Text(
                      'No heartbeat · last seen ${s.lastHeartbeatAt == null ? 'a while ago' : BmsFormat.ago(s.lastHeartbeatAt!, now)}',
                      style: BmsType.caption.copyWith(color: t.mute),
                    ),
                  ),
                ],
              ),
          ],
        ),
=======
    final online = s.isOnline;
    final title = online ? t.text : t.mute;
    final sub = t.mute;
    return SmCard(
      onTap: onTap,
      // Offline: a flat inset card, so it reads as inactive but stays in theme.
      color: online ? null : t.bg,
      borderColor: online ? null : t.line2,
      semanticLabel: '${s.name}, ${s.area}, $label',
      child: Row(
        spacing: 10,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: 8,
              children: [
                Row(
                  spacing: 8,
                  children: [
                    Expanded(
                      child: Text(
                        s.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: BmsType.body.copyWith(color: title, fontSize: 17, fontWeight: FontWeight.w700),
                      ),
                    ),
                    StationPill(station: s),
                  ],
                ),
                Text(
                  s.area,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: BmsType.caption.copyWith(color: sub, fontSize: 13),
                ),
                if (online)
                  _CountsPill(station: s)
                else
                  Row(
                    spacing: 6,
                    children: [
                      BmsIcon(BmsIcons.clock, size: 14, color: sub, strokeWidth: 2.2),
                      Flexible(
                        child: Text(
                          _lastSeen(s),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: BmsType.caption.copyWith(color: sub, fontSize: 12, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
              ],
            ),
          ),
          BmsIcon(BmsIcons.chevron, size: 16, color: sub, strokeWidth: 2.2),
        ],
>>>>>>> Stashed changes
      ),
    );
  }
}

class _BayStrip extends StatelessWidget {
  const _BayStrip({required this.bays, required this.online});
  final List<Bay> bays;
  final bool online;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        for (final b in bays)
          if (!online)
            SmBatteryGlyph(level: 0.6, color: t.line2)
          else
            switch (b.state) {
              BayState.ready => SmBatteryGlyph(level: 1, color: t.hRing),
              BayState.reserved => SmBatteryGlyph(level: 1, color: t.warn),
              BayState.charging => SmBatteryGlyph(level: 0.55, color: t.info, blink: true),
              BayState.faulted => Pulse(
                color: t.bad,
                radius: 4,
                child: SmBatteryGlyph(level: 1, color: t.bad),
              ),
              BayState.empty => SmBatteryGlyph(level: 0, color: Colors.transparent, capColor: t.line2),
            },
      ],
    );
  }
}

/// `▮ 8 Ready · ⚡ 3 Charging · ⚠ 2 Faults` in one bordered pill.
class _CountsPill extends StatelessWidget {
  const _CountsPill({required this.station});
  final Station station;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
<<<<<<< Updated upstream
    final style = BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500);
    return Row(
=======
    final sm = context.sm;
    final s = station;
    Widget item(String icon, Color color, int n, String label) => Row(
>>>>>>> Stashed changes
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        BmsIcon(icon, size: 14, color: color, strokeWidth: 2.2),
<<<<<<< Updated upstream
        Text.rich(
          TextSpan(
            children: [
              TextSpan(
                text: value,
                style: style.copyWith(color: t.text, fontWeight: FontWeight.w700),
              ),
              TextSpan(text: ' $label'),
            ],
          ),
          style: style,
        ),
      ],
=======
        Text(
          '$n $label',
          maxLines: 1,
          style: BmsType.caption.copyWith(color: t.text, fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ],
    );
    Widget dot() => Text('·', style: BmsType.caption.copyWith(color: t.mute, fontSize: 14));
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: t.bg,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: t.line),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Row(
            spacing: 6,
            children: [
              item(BmsIcons.battery, sm.linkText, s.ready, 'Ready'),
              dot(),
              item(BmsIcons.bolt, sm.charging, s.charging, 'Charging'),
              dot(),
              item(BmsIcons.alert, s.faulted > 0 ? sm.fault : t.mute, s.faulted, s.faulted == 1 ? 'Fault' : 'Faults'),
            ],
          ),
        ),
      ),
>>>>>>> Stashed changes
    );
  }
}
