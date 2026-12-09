import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:flutter/material.dart';

import '../../../../core/format.dart';
import '../../../../core/ui/batteries.dart';
import '../../../../core/ui/motion.dart';
import '../../../../core/ui/sm_controls.dart';

/// Colours for a bay state: (chip bg, chip fg, battery colour).
(Color, Color, Color) bayStateColors(BmsTokens t, BayState s) => switch (s) {
  BayState.ready => (t.chip, t.accText, t.hRing),
  BayState.charging => (t.infoBg, t.info, t.info),
  BayState.reserved => (t.warnBg, t.warn, t.warn),
  BayState.faulted => (t.badBg, t.bad, t.bad),
  BayState.empty => (t.surf2, t.mute, t.line2),
};

/// Station detail bay tile: medium battery, SoC, temperature, state chip.
class BayTile extends StatelessWidget {
  const BayTile({super.key, required this.bay, required this.onTap});
  final Bay bay;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final (chipBg, chipFg, battery) = bayStateColors(t, bay.state);
    final p = bay.pack;
    final empty = bay.state == BayState.empty || p == null;
    final faulted = bay.state == BayState.faulted;
    final label = bay.lockedOut && !faulted ? 'Locked' : bay.state.label;
    final tile = Material(
      color: t.surf,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: faulted ? t.bad : t.line, width: 1.5),
      ),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Padding(
          padding: const EdgeInsets.all(10),
          child: Row(
            spacing: 10,
            children: [
              SmBatteryGlyph(
                medium: true,
                level: empty ? 0 : p.soc / 100,
                color: empty ? Colors.transparent : battery,
                capColor: empty ? t.line2 : battery,
                blink: bay.state == BayState.charging,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 3,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Expanded(
                          child: Text(
                            'Bay ${bay.number}',
                            style: BmsType.meta.copyWith(color: t.text, fontWeight: FontWeight.w700),
                          ),
                        ),
                        Text(
                          empty ? '—' : '${p.soc}%',
                          style: BmsType.meta.copyWith(
                            color: !empty && p.soc < 50 ? t.warn : t.text,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      empty ? 'No pack' : SmFormat.celsius(p.tempC),
                      style: BmsType.caption.copyWith(
                        fontSize: 11,
                        color: !empty && p.tempC > 45 ? t.bad : t.mute,
                      ),
                    ),
                    SmTag(
                      label: label,
                      tone: BmsTone.mute,
                      background: chipBg,
                      foreground: chipFg,
                      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                      radius: 6,
                      fontSize: 10,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return Semantics(
      button: true,
      label: 'Bay ${bay.number}, $label${empty ? '' : ', ${p.soc} percent'}',
      excludeSemantics: true,
      child: Pulse(enabled: faulted, color: t.bad, radius: 16, child: tile),
    );
  }
}

/// Legend under the cabinet frame.
class BayLegend extends StatelessWidget {
  const BayLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Wrap(
      spacing: 12,
      runSpacing: 6,
      children: [
        for (final s in BayState.values)
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: bayStateColors(t, s).$3, borderRadius: BorderRadius.circular(2)),
              ),
              Text(
                s.label,
                style: BmsType.caption.copyWith(fontSize: 11, color: t.mute, fontWeight: FontWeight.w500),
              ),
            ],
          ),
      ],
    );
  }
}
