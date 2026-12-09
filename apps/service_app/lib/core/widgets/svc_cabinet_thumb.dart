import 'package:flutter/material.dart';

/// Illustrated cabinet photo thumbnail from the artifacts (76×76 viewBox):
/// dark body, fan circle with a cross, bottom bar in [barColor].
class SvcCabinetThumb extends StatelessWidget {
  const SvcCabinetThumb({super.key, this.barColor = const Color(0xFFFF7A6B), this.radius = 12, this.label});
  final Color barColor;
  final double radius;
  final String? label;

  @override
  Widget build(BuildContext context) => Semantics(
    image: true,
    label: label ?? 'Photo',
    child: ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: AspectRatio(aspectRatio: 1, child: CustomPaint(painter: _ThumbPainter(barColor))),
    ),
  );
}

class _ThumbPainter extends CustomPainter {
  _ThumbPainter(this.bar);
  final Color bar;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 76;
    canvas
      ..drawRect(Offset.zero & size, Paint()..color = const Color(0xFF2A2F37))
      ..drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(14 * s, 10 * s, 48 * s, 58 * s), Radius.circular(5 * s)),
        Paint()..color = const Color(0xFF3A414C),
      );
    final stroke = Paint()
      ..color = const Color(0xFFC9CED3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3 * s;
    canvas
      ..drawCircle(Offset(38 * s, 32 * s), 13 * s, stroke)
      ..drawLine(Offset(38 * s, 19 * s), Offset(38 * s, 45 * s), stroke..strokeWidth = 2 * s)
      ..drawLine(Offset(25 * s, 32 * s), Offset(51 * s, 32 * s), stroke)
      ..drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(20 * s, 52 * s, 36 * s, 8 * s), Radius.circular(2 * s)),
        Paint()..color = bar,
      );
  }

  @override
  bool shouldRepaint(_ThumbPainter old) => old.bar != bar;
}
