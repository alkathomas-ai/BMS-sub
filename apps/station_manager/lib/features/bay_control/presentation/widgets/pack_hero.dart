import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/format.dart';
import '../../../../core/ui/batteries.dart';
import '../../../../core/ui/motion.dart';
import '../../../../core/ui/sm_states.dart';
import '../../domain/bay_view.dart';

/// Pack hero: large cell stack + pack id, health and temperature bars.
class PackHero extends StatelessWidget {
  const PackHero({super.key, required this.bay});
  final Bay bay;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final p = bay.pack;
    if (p == null) {
      return SmHero(
        radius: 26,
        padding: const EdgeInsets.all(18),
        child: Row(
          spacing: 14,
          children: [
            BmsIcon(BmsIcons.battery, size: 28, color: t.mute, strokeWidth: 1.9),
            Expanded(
              child: Text('No pack in this bay', style: BmsType.subtitle.copyWith(color: t.text)),
            ),
          ],
        ),
      );
    }
    final faulted = bay.state == BayState.faulted;
    final hot = p.tempC > 45;
    final label = BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500);
    final value = label.copyWith(color: t.text, fontWeight: FontWeight.w700);
    return SmHero(
      radius: 26,
      padding: const EdgeInsets.all(18),
      child: Row(
        spacing: 18,
        children: [
          SizedBox(
            width: 96,
            child: Center(
              child: SmCellStack(soc: p.soc, faulted: faulted),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 12,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text('${p.id} · ${p.make}', style: BmsType.subtitle.copyWith(color: t.text)),
                    Text('${p.cycles} cycles · ${p.voltage.toStringAsFixed(1)} V', style: label),
                  ],
                ),
                Column(
                  spacing: 6,
                  children: [
                    Row(
                      children: [
                        Expanded(child: Text('Health (SOH)', style: label)),
                        Text('${p.soh}%', style: value),
                      ],
                    ),
                    _Bar(
                      child: GrowX(
                        child: FractionallySizedBox(
                          alignment: Alignment.centerLeft,
                          widthFactor: (p.soh / 100).clamp(0, 1),
                          child: Container(color: t.hRing),
                        ),
                      ),
                    ),
                  ],
                ),
                Column(
                  spacing: 6,
                  children: [
                    Row(
                      children: [
                        BmsIcon(BmsIcons.temp, size: 13, color: t.mute, strokeWidth: 2.2),
                        const SizedBox(width: 4),
                        Expanded(child: Text('Temperature', style: label)),
                        Text(SmFormat.celsius(p.tempC), style: value.copyWith(color: hot ? t.bad : t.text)),
                      ],
                    ),
                    _TempBar(position: BayView.tempPosition(p.tempC)),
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

class _Bar extends StatelessWidget {
  const _Bar({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => ClipRRect(
    borderRadius: BorderRadius.circular(3),
    child: Container(height: 6, color: context.bms.surf2, child: child),
  );
}

class _TempBar extends StatelessWidget {
  const _TempBar({required this.position});
  final double position;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return SizedBox(
      height: 14,
      child: LayoutBuilder(
        builder: (context, box) => Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.centerLeft,
          children: [
            Container(
              height: 6,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(3),
                gradient: LinearGradient(colors: [t.hRing, t.warn, t.bad]),
              ),
            ),
            Positioned(
              left: (box.maxWidth * position - 2).clamp(0, box.maxWidth - 4),
              top: 0,
              child: Container(
                width: 4,
                height: 14,
                decoration: BoxDecoration(color: t.text, borderRadius: BorderRadius.circular(2)),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
