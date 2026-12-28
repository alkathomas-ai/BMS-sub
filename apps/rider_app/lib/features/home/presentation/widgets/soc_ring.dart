import 'dart:math' as math;

import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/rider_tokens.dart';
import '../../../../core/widgets/motion.dart';

/// Lime progress ring that draws in from 0 (`ring` animation, 1.8 s).
class SocRing extends StatelessWidget {
  const SocRing({
    super.key,
    required this.value,
    required this.size,
    required this.stroke,
    required this.track,
    this.child,
    this.color = RiderColors.lime,
    this.duration = const Duration(milliseconds: 1800),
  });

  final double value;
  final double size;
  final double stroke;
  final Color track;
  final Color color;
  final Widget? child;
  final Duration duration;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: reduceMotion(context) ? value : 0, end: value),
    duration: duration,
    curve: Curves.easeOutCubic,
    builder: (_, v, c) => CustomPaint(
      size: Size.square(size),
      painter: RingPainter(value: v, stroke: stroke, track: track, color: color),
      child: SizedBox.square(
        dimension: size,
        child: Center(child: c),
      ),
    ),
    child: child,
  );
}

class RingPainter extends CustomPainter {
  RingPainter({required this.value, required this.stroke, required this.track, required this.color});
  final double value;
  final double stroke;
  final Color track;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(center: size.center(Offset.zero), radius: (size.width - stroke) / 2);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = bmsThin(stroke)
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, 2 * math.pi, false, p..color = track);
    if (value > 0) {
      paintBmsArc(
        canvas,
        rect,
        start: -math.pi / 2,
        sweep: 2 * math.pi * value.clamp(0, 1),
        color: color,
        stroke: bmsThin(stroke),
        knob: stroke >= 7,
      );
    }
  }

  @override
  bool shouldRepaint(RingPainter old) => old.value != value || old.track != track || old.color != color;
}
