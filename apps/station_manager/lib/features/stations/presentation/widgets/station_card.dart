import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/icons.dart';
import '../../../../core/ui/batteries.dart';
import '../../../../core/ui/motion.dart';
import '../../../../core/ui/sm_controls.dart';
import '../../../../core/ui/sm_states.dart';
import '../../domain/station_health.dart';

/// "My stations" card: status tile + chip, live bay strip, footer counts.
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

class _Count extends StatelessWidget {
  const _Count({required this.icon, required this.color, required this.value, required this.label});
  final String icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final style = BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500);
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 4,
      children: [
        BmsIcon(icon, size: 14, color: color, strokeWidth: 2.2),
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
    );
  }
}
