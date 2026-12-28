import 'dart:math' as math;

import 'package:bms_theme/bms_theme.dart';
import 'package:flutter/material.dart';

import 'bms_charts.dart';

/// Thin rounded progress bar.
class BmsProgressBar extends StatelessWidget {
  const BmsProgressBar({super.key, required this.value, this.color, this.track, this.height = 6, this.semanticLabel});
  final double value;
  final Color? color;
  final Color? track;
  final double height;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Semantics(
      label: semanticLabel,
      value: '${(value * 100).round()}%',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(height),
        child: SizedBox(
          height: height,
          child: Stack(
            children: [
              Positioned.fill(child: ColoredBox(color: track ?? t.surf2)),
              FractionallySizedBox(
                widthFactor: value.clamp(0, 1),
                child: DecoratedBox(
                  decoration: BoxDecoration(color: color ?? t.accText, borderRadius: BorderRadius.circular(height)),
                  child: const SizedBox.expand(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Circular ring (SoC, timers, SLA) with centered child.
class BmsRing extends StatelessWidget {
  const BmsRing({
    super.key,
    required this.value,
    this.size = 100,
    this.stroke = 8,
    this.color,
    this.track,
    this.child,
  });

  final double value;
  final double size;
  final double stroke;
  final Color? color;
  final Color? track;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return SizedBox.square(
      dimension: size,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: value.clamp(0, 1)),
        duration: const Duration(milliseconds: 1200),
        curve: BmsMotion.emphasized,
        builder: (_, v, c) => CustomPaint(
          painter: _RingPainter(v, stroke, color ?? t.hRing, track ?? t.hTint),
          child: Center(child: c),
        ),
        child: child,
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.v, this.stroke, this.color, this.track);
  final double v;
  final double stroke;
  final Color color;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final r = rect.deflate(stroke / 2);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = bmsThin(stroke)
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(r, 0, math.pi * 2, false, p..color = track);
    if (v > 0) {
      paintBmsArc(
        canvas,
        r,
        start: -math.pi / 2,
        sweep: math.pi * 2 * v,
        color: color,
        stroke: stroke,
        knob: stroke >= 7,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter o) => o.v != v || o.color != color || o.track != track;
}

/// Mini battery cell glyph used in station rows (14×22 casing + cap + fill).
class BmsBatteryCell extends StatelessWidget {
  const BmsBatteryCell({super.key, required this.level, this.color, this.outline, this.width = 14, this.height = 22});
  final double level;
  final Color? color;
  final Color? outline;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final cap = outline ?? t.line2;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: width * 0.43,
          height: 2,
          decoration: BoxDecoration(
            color: cap,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(1)),
          ),
        ),
        Container(
          width: width,
          height: height,
          padding: const EdgeInsets.all(1.5),
          decoration: BoxDecoration(
            border: Border.all(color: cap, width: 1.5),
            borderRadius: BorderRadius.circular(4),
          ),
          alignment: Alignment.bottomCenter,
          child: FractionallySizedBox(
            heightFactor: level.clamp(0, 1),
            widthFactor: 1,
            child: DecoratedBox(
              decoration: BoxDecoration(color: color ?? t.hRing, borderRadius: BorderRadius.circular(1.5)),
            ),
          ),
        ),
      ],
    );
  }
}
