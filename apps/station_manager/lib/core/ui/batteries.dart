import 'package:bms_theme/bms_theme.dart';
import 'package:flutter/material.dart';

import 'motion.dart';

/// Vertical battery glyph: *mini* (14×22, Stations / ReportFault) or
/// *medium* (24×40, Station detail bay tile).
class SmBatteryGlyph extends StatelessWidget {
  const SmBatteryGlyph({
    super.key,
    required this.level,
    required this.color,
    this.capColor,
    this.medium = false,
    this.blink = false,
  });

  /// 0…1 fill height.
  final double level;
  final Color color;

  /// Cap / outline colour (defaults to [color]).
  final Color? capColor;
  final bool medium;
  final bool blink;

  @override
  Widget build(BuildContext context) {
    final cap = capColor ?? color;
    final w = medium ? 24.0 : 14.0;
    final h = medium ? 40.0 : 22.0;
    Widget fill = FractionallySizedBox(
      heightFactor: level.clamp(0, 1),
      widthFactor: 1,
      child: DecoratedBox(
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(medium ? 3 : 1.5)),
      ),
    );
    if (blink) fill = Blink(child: fill);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: medium ? 10 : 6,
          height: medium ? 3 : 2,
          decoration: BoxDecoration(
            color: cap,
            borderRadius: BorderRadius.vertical(top: Radius.circular(medium ? 2 : 1)),
          ),
        ),
        Container(
          width: w,
          height: h,
          padding: EdgeInsets.all(medium ? 2 : 1.5),
          decoration: BoxDecoration(
            border: Border.all(color: cap, width: medium ? 2 : 1.5),
            borderRadius: BorderRadius.circular(medium ? 6 : 4),
          ),
          alignment: Alignment.bottomCenter,
          child: fill,
        ),
      ],
    );
  }
}

/// Horizontal battery (Swaps): 30×16 body, nub on the right, fill by level
/// (< 20 bad, < 50 warn, else hRing). A null [level] draws the "not issued"
/// outline.
class SmBatteryHorizontal extends StatelessWidget {
  const SmBatteryHorizontal({super.key, required this.level});
  final int? level;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final l = level;
    final border = l == null ? t.line2 : t.text;
    final fill = l == null
        ? Colors.transparent
        : l < 20
        ? t.bad
        : l < 50
        ? t.warn
        : t.hRing;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 30,
          height: 16,
          padding: const EdgeInsets.all(1.5),
          decoration: BoxDecoration(
            border: Border.all(color: border, width: 2),
            borderRadius: BorderRadius.circular(4),
          ),
          alignment: Alignment.centerLeft,
          child: FractionallySizedBox(
            widthFactor: ((l ?? 0) / 100).clamp(0, 1),
            heightFactor: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(1.5)),
            ),
          ),
        ),
        Container(
          width: 2,
          height: 6,
          decoration: BoxDecoration(
            color: border,
            borderRadius: const BorderRadius.horizontal(right: Radius.circular(1)),
          ),
        ),
      ],
    );
  }
}

/// Large 5-cell stack (Bay control hero): cap 34×8, body 84×138, SoC label.
class SmCellStack extends StatelessWidget {
  const SmCellStack({super.key, required this.soc, required this.faulted});
  final int soc;
  final bool faulted;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final filled = (soc / 20).round().clamp(0, 5);
    final fillColor = faulted ? t.bad : t.hRing;
    return Semantics(
      label: 'Pack at $soc percent charge',
      excludeSemantics: true,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 34,
            height: 8,
            decoration: BoxDecoration(
              color: t.text,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(4)),
            ),
          ),
          Container(
            width: 84,
            height: 138,
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              border: Border.all(color: t.text, width: 4),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Stack(
              alignment: Alignment.center,
              children: [
                Column(
                  verticalDirection: VerticalDirection.up,
                  spacing: 4,
                  children: [
                    for (var i = 0; i < 5; i++)
                      Expanded(
                        child: Blink(
                          enabled: faulted && i < filled,
                          child: Container(
                            decoration: BoxDecoration(
                              color: i < filled ? fillColor : t.surf2,
                              borderRadius: BorderRadius.circular(4),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                Text(
                  '$soc%',
                  style: BmsType.title.copyWith(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: t.text,
                    shadows: [Shadow(color: t.surf, offset: const Offset(0, 1))],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
