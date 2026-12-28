import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Shared chart painting so every ring and line in the three apps looks the
/// same: soft sweep gradients, round caps, a gentle glow, an end knob on
/// progress rings and smooth (not angular) lines.

/// Hairline stroke for a chart that used to be [s] wide (the light, modern
/// look: thin rings and lines with a ringed knob, not heavy bars).
double bmsThin(double s) => math.max(2.5, s * 0.3);

/// Small white dot with a coloured rim, used as the handle on thin rings,
/// bars and lines.
void paintBmsKnob(Canvas canvas, Offset c, Color color, {double radius = 5, Color? fill}) {
  canvas
    ..drawCircle(
      c.translate(0, 1.2),
      radius + 0.5,
      Paint()
        ..color = const Color(0x26000000)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5),
    )
    ..drawCircle(c, radius, Paint()..color = fill ?? Colors.white)
    ..drawCircle(
      c,
      radius - 0.9,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8
        ..color = color,
    );
}

/// A lighter, slightly warmer tone of [c] used as the start of a gradient.
Color bmsGradientStart(Color c) {
  final h = HSLColor.fromColor(c);
  return h
      .withHue((h.hue - 22) % 360)
      .withLightness((h.lightness + 0.14).clamp(0.0, 0.88))
      .withSaturation((h.saturation * 0.95).clamp(0.0, 1.0))
      .toColor()
      .withValues(alpha: c.a);
}

/// Draws one arc of [sweep] radians from [start] on [rect]: a sweep gradient
/// from a lighter tone to [color], round caps, a soft glow and (optionally) a
/// white knob with a coloured rim at the end, like a slider handle.
void paintBmsArc(
  Canvas canvas,
  Rect rect, {
  required double start,
  required double sweep,
  required Color color,
  required double stroke,
  bool glow = false,
  bool knob = false,
  bool gradient = false,
  Color? knobFill,
}) {
  if (sweep <= 0) return;
  final s = sweep.clamp(0.0, math.pi * 2);
  final p = Paint()
    ..style = PaintingStyle.stroke
    ..strokeWidth = stroke
    ..strokeCap = StrokeCap.round;
  if (glow) {
    canvas.drawArc(
      rect,
      start,
      s,
      false,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke + 5
        ..strokeCap = StrokeCap.round
        ..color = color.withValues(alpha: 0.18)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 6),
    );
  }
  if (gradient && s > 0.12) {
    p.shader = SweepGradient(
      endAngle: s,
      colors: [bmsGradientStart(color), color],
      transform: GradientRotation(start),
    ).createShader(rect);
  } else {
    p.color = color;
  }
  canvas.drawArc(rect, start, s, false, p);
  if (knob && s < math.pi * 2 - 0.02) {
    final a = start + s;
    final c = rect.center + Offset(math.cos(a) * rect.width / 2, math.sin(a) * rect.height / 2);
    paintBmsKnob(canvas, c, color, radius: math.max(4.5, stroke * 1.7), fill: knobFill);
  }
}

/// A faint ring of tick dots inside a ring chart (the dial look).
void paintBmsTicks(Canvas canvas, Offset center, double radius, Color color, {int count = 48}) {
  final p = Paint()..color = color;
  for (var i = 0; i < count; i++) {
    final a = i / count * math.pi * 2;
    final big = i % 4 == 0;
    canvas.drawCircle(center + Offset(math.cos(a), math.sin(a)) * radius, big ? 1.3 : 0.8, p);
  }
}

/// Smooth path through [pts]: cubic segments with horizontal tangents at every
/// point, so the line never overshoots between samples.
Path bmsSmoothPath(List<Offset> pts) {
  final path = Path();
  if (pts.isEmpty) return path;
  path.moveTo(pts.first.dx, pts.first.dy);
  for (var i = 1; i < pts.length; i++) {
    final a = pts[i - 1];
    final b = pts[i];
    final mx = (a.dx + b.dx) / 2;
    path.cubicTo(mx, a.dy, mx, b.dy, b.dx, b.dy);
  }
  return path;
}
