import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Segmented donut (r50, stroke 8, starts at 12 o'clock, 4-unit gaps).
class Donut extends StatelessWidget {
  const Donut({super.key, required this.segments, required this.track, this.size = 112, this.child});
  final List<(int, Color)> segments;
  final Color track;
  final double size;
  final Widget? child;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(
      painter: _DonutPainter(segments, track),
      child: Center(child: child),
    ),
  );
}

class _DonutPainter extends CustomPainter {
  _DonutPainter(this.segments, this.track);
  final List<(int, Color)> segments;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 8.0;
    final rect = (Offset.zero & size).deflate(stroke / 2 + 2);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    canvas.drawArc(rect, 0, math.pi * 2, false, p..color = track);
    final total = segments.fold<int>(0, (n, s) => n + s.$1);
    if (total == 0) return;
    final gap = segments.where((s) => s.$1 > 0).length > 1 ? 0.06 : 0.0;
    var start = -math.pi / 2;
    for (final (v, c) in segments) {
      if (v == 0) continue;
      final sweep = math.pi * 2 * v / total;
      canvas.drawArc(rect, start, math.max(0.01, sweep - gap), false, p..color = c);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_DonutPainter old) => old.segments != segments || old.track != track;
}
