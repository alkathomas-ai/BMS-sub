import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/icons.dart';
import '../../../../core/ui/sm_battery.dart';
import '../../../../core/ui/sm_charts.dart';
import '../../../../core/ui/sm_states.dart';
import '../../../../core/ui/sm_tokens.dart';
import '../../domain/bay_series.dart';
import '../../domain/bay_view.dart';

/// Safe cell temperature (°C); the temperature meter and chart mark it.
const bayTempLimit = 45.0;

/// Status pill for a bay screen: (label, colour, icon).
(String, Color, String) bayPill(BuildContext context, BayView v) {
  final sm = context.sm;
  final b = v.bay;
  return switch (v.screen) {
    BayScreen.faultNew => ('Fault detected', sm.fault, SmIcons.alertTriangle),
    BayScreen.fixInProgress => ('Locked · fault', sm.fault, SmIcons.lockClosed),
    BayScreen.charging => ('Charging', sm.charging, BmsIcons.bolt),
    BayScreen.reserved => (
      b.holdUntil == null ? 'Reserved' : 'Reserved · until ${BmsFormat.hm(b.holdUntil!)}',
      sm.reserved,
      BmsIcons.clock,
    ),
    BayScreen.empty => ('Empty', context.bms.mute, BmsIcons.battery),
    BayScreen.ready when b.lockedOut => ('Locked', sm.reserved, SmIcons.lockClosed),
    BayScreen.ready => ('Ready to swap', sm.ready, SmIcons.tick),
  };
}

/// Bay hero (brief §3.4): the large battery, the status pill, one big
/// reading and a meter.
class BayHero extends StatelessWidget {
  const BayHero({super.key, required this.view});
  final BayView view;

  @override
  Widget build(BuildContext context) {
    final sm = context.sm;
    final v = view;
    final p = v.bay.pack;
    final screen = v.screen;
    final faulty = screen == BayScreen.faultNew || screen == BayScreen.fixInProgress;
    final (pill, pillColor, pillIcon) = bayPill(context, v);
    final battery = switch (screen) {
      BayScreen.faultNew || BayScreen.fixInProgress => SmBattery.large(
        status: SmPackStatus.fault,
        level: p?.soc,
        glyph: SmBatteryGlyph.alert,
        locked: v.bay.lockedOut || screen == BayScreen.fixInProgress,
      ),
      BayScreen.charging => SmBattery.large(
        status: SmPackStatus.charging,
        level: p?.soc,
        glyph: SmBatteryGlyph.bolt,
        locked: v.bay.lockedOut,
      ),
      BayScreen.reserved => SmBattery.large(status: SmPackStatus.reserved, level: p?.soc, locked: v.bay.lockedOut),
      BayScreen.empty => const SmBattery.large(status: SmPackStatus.empty),
      BayScreen.ready => SmBattery.large(
        status: v.bay.lockedOut ? SmPackStatus.reserved : SmPackStatus.ready,
        level: p?.soc,
        glyph: SmBatteryGlyph.tick,
        locked: v.bay.lockedOut,
      ),
    };
    return SmCard(
      radius: 24,
      padding: const EdgeInsets.all(16),
      borderColor: faulty ? sm.fault : null,
      borderWidth: faulty ? 1.5 : 1,
      child: Row(
        spacing: 16,
        children: [
          battery,
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 10,
              children: [
                BayPill(label: pill, color: pillColor, icon: pillIcon),
                ..._reading(context, p, screen, faulty),
              ],
            ),
          ),
        ],
      ),
    );
  }

  List<Widget> _reading(BuildContext context, Pack? p, BayScreen screen, bool faulty) {
    final t = context.bms;
    final sm = context.sm;
    final caption = BmsType.caption.copyWith(color: t.mute, fontSize: 11);
    if (p == null) {
      return [
        Text('No pack', style: BmsType.title.copyWith(color: t.text, fontSize: 24)),
        Text('Waiting for a rider to drop a pack', style: caption.copyWith(fontSize: 12)),
      ];
    }
    Widget labels(String a, String b) => Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Flexible(child: Text(a, style: caption)),
        Text(b, style: caption),
      ],
    );
    if (faulty) {
      final hot = p.tempC > bayTempLimit;
      return [
        _BigValue(value: '${p.tempC.round()}°', unit: 'C', color: hot ? sm.fault : t.text),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 4,
          children: [
            // 20…70 °C scale with the 45° limit marked.
            SmMeter(
              value: (p.tempC - 20) / 50,
              marker: (bayTempLimit - 20) / 50,
              color: hot ? sm.fault : sm.ready,
              semanticLabel: 'Temperature ${p.tempC.round()} degrees, safe limit ${bayTempLimit.round()}',
            ),
            labels('Safe up to ${bayTempLimit.round()}°', 'Now'),
          ],
        ),
      ];
    }
    if (screen == BayScreen.charging) {
      final plan = chargePlan(p, view.now);
      return [
        _BigValue(value: '${p.soc}%', unit: 'charged', color: t.text),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 4,
          children: [
            SmMeter(
              value: p.soc / 100,
              marker: ChargePlan.swapReady / 100,
              color: sm.charging,
              semanticLabel: '${p.soc}% charged, swap-ready at ${ChargePlan.swapReady}%',
            ),
            labels(
              'Swap-ready at ${ChargePlan.swapReady}%',
              plan.minutesToReady == 0 ? 'Ready now' : '~${plan.minutesToReady} min',
            ),
          ],
        ),
      ];
    }
    final color = screen == BayScreen.reserved || view.bay.lockedOut ? sm.reserved : sm.ready;
    return [
      _BigValue(value: '${p.soc}%', unit: 'charged', color: t.text),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 4,
        children: [
          labels('Battery health', '${p.soh}%'),
          SmMeter(value: p.soh / 100, color: color, semanticLabel: 'Battery health ${p.soh}%'),
        ],
      ),
    ];
  }
}

class _BigValue extends StatelessWidget {
  const _BigValue({required this.value, required this.unit, required this.color});
  final String value;
  final String unit;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      spacing: 4,
      children: [
        Text(
          value,
          style: BmsType.title.copyWith(color: color, fontSize: 40, height: 1, fontWeight: FontWeight.w700),
        ),
        Text(unit, style: BmsType.meta.copyWith(color: t.mute, fontSize: 14)),
      ],
    );
  }
}

/// Tinted status pill (radius 999) with a small icon.
class BayPill extends StatelessWidget {
  const BayPill({super.key, required this.label, required this.color, required this.icon});
  final String label;
  final Color color;
  final String icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(color: context.smTint(color), borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        spacing: 6,
        children: [
          BmsIcon(icon, size: 13, color: color, strokeWidth: 2.4),
          Flexible(
            child: Text(
              label,
              overflow: TextOverflow.ellipsis,
              style: BmsType.caption.copyWith(color: color, fontSize: 12, fontWeight: FontWeight.w700),
            ),
          ),
        ],
      ),
    );
  }
}
