import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/rider_icons.dart';
import '../../../../core/rider_tokens.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/pack_glyph.dart';
import '../../../../core/widgets/rider_widgets.dart';
import '../../domain/station_models.dart';

/// 4-column cabinet bay grid (spec §3.05 bay states).
class BayGrid extends StatelessWidget {
  const BayGrid({super.key, required this.bays});
  final List<Bay> bays;

  @override
  Widget build(BuildContext context) {
    final rows = <List<Bay>>[
      for (var i = 0; i < bays.length; i += 4) bays.sublist(i, (i + 4).clamp(0, bays.length)),
    ];
    return Column(
      children: [
        for (var r = 0; r < rows.length; r++) ...[
          if (r > 0) const SizedBox(height: 14),
          Row(
            children: [
              for (var c = 0; c < 4; c++) ...[
                if (c > 0) const SizedBox(width: 10),
                Expanded(
                  child: c < rows[r].length ? BayTile(bay: rows[r][c], index: r * 4 + c) : const SizedBox(),
                ),
              ],
            ],
          ),
        ],
      ],
    );
  }
}

class BayTile extends StatelessWidget {
  const BayTile({super.key, required this.bay, this.index = 0});
  final Bay bay;
  final int index;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final r = context.rider;
    final glyph = switch (bay.state) {
      BayState.ready => PackGlyph(segments: List.filled(5, t.acc), gloss: true),
      BayState.charging => LoopAnimation(
        duration: const Duration(seconds: 3),
        still: 1,
        builder: (_, v, _) => PackGlyph(
          segments: List.filled(5, t.acc),
          gloss: true,
          segmentOpacity: [for (var i = 0; i < 5; i++) v >= (i + 1) / 6 ? 1.0 : 0.0],
        ),
      ),
      BayState.empty => PackGlyph(segments: List.filled(5, null), casing: r.emptyLine, dashedEmpty: r.emptySlot),
      BayState.reserved => PackGlyph(segments: List.filled(5, r.resv), casing: r.resv, gloss: true),
      BayState.fault => PackGlyph(segments: List.filled(5, r.critSoft), casing: r.fault, gloss: true),
    };
    final badge = switch (bay.state) {
      BayState.reserved => _CornerBadge(color: r.resv, icon: RiderIcons.lock, iconColor: r.resvInk),
      BayState.fault => _CornerBadge(color: r.fault, icon: RiderIcons.alertMark, iconColor: RiderColors.white),
      _ => null,
    };
    return Semantics(
      label: bay.semantics,
      excludeSemantics: true,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: reduceMotion(context) ? 1 : 0.7, end: 1),
        duration: Duration(milliseconds: 600 + 50 * index),
        curve: Curves.easeOutBack,
        builder: (_, v, child) => Transform.scale(scale: v, child: child),
        child: Column(
          children: [
            SizedBox(
              width: 56,
              child: Stack(
                clipBehavior: Clip.none,
                alignment: Alignment.center,
                children: [
                  glyph,
                  if (bay.state == BayState.charging) const Positioned(top: 38, child: _ChargingBolt()),
                  if (badge != null) Positioned(right: -1, top: 0, child: badge),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Text(
              bay.label,
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w900,
                letterSpacing: 0.4,
                color: bay.state == BayState.empty ? t.mute : t.text,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChargingBolt extends StatelessWidget {
  const _ChargingBolt();

  @override
  Widget build(BuildContext context) => LoopAnimation(
    duration: const Duration(milliseconds: 600),
    reverse: true,
    builder: (_, v, child) => Transform.scale(scale: 1 + 0.18 * v, child: child),
    child: const RiderFilledIcon.bolt(size: 20, color: RiderColors.ink, outline: RiderColors.white, outlineWidth: 1.6),
  );
}

class _CornerBadge extends StatelessWidget {
  const _CornerBadge({required this.color, required this.icon, required this.iconColor});
  final Color color;
  final String icon;
  final Color iconColor;

  @override
  Widget build(BuildContext context) => Container(
    width: 18,
    height: 18,
    decoration: BoxDecoration(
      color: color,
      shape: BoxShape.circle,
      border: Border.all(color: context.bms.surf, width: 2),
    ),
    alignment: Alignment.center,
    child: BmsIcon(icon, size: 9, color: iconColor, strokeWidth: 3.2),
  );
}

/// Station totals legend.
class BayLegend extends StatelessWidget {
  const BayLegend({super.key, required this.station});
  final RiderStation station;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final r = context.rider;
    Widget swatch(Color? fill, {Color? dashed}) => Container(
      width: 10,
      height: 10,
      decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(3)),
      child: dashed == null
          ? null
          : CustomPaint(painter: DashedRRectPainter(color: dashed, radius: 3, strokeWidth: 1.5, dash: 2, gap: 2)),
    );
    final items = [
      (swatch(t.acc), 'Ready', station.countBays(BayState.ready)),
      (swatch(r.chargeFill), 'Charging', station.countBays(BayState.charging)),
      (swatch(r.resv), 'Reserved', station.countBays(BayState.reserved)),
      (swatch(null, dashed: r.emptyLine), 'Empty', station.countBays(BayState.empty)),
      (swatch(r.fault), 'Fault', station.countBays(BayState.fault)),
    ];
    final style = TextStyle(fontSize: 11, color: t.mute);
    return Wrap(
      spacing: 12,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text(
          'Station total',
          style: style.copyWith(fontWeight: FontWeight.w800, color: t.text),
        ),
        for (final (sw, label, n) in items)
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              sw,
              const SizedBox(width: 5),
              Text('$label $n', style: style),
            ],
          ),
      ],
    );
  }
}
