import 'package:flutter/widgets.dart';
import 'package:path_drawing/path_drawing.dart';

import 'bms_tap.dart';

/// Renders a 24×24 stroke icon from SVG path data, exactly like the artifacts'
/// `<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-linecap="round" stroke-linejoin="round">`.
class BmsIcon extends StatelessWidget {
  const BmsIcon(this.pathData, {super.key, this.size = 20, this.color, this.strokeWidth = 2, this.semanticLabel});

  /// SVG `d` attribute — normally a [BmsIcons] constant.
  final String pathData;
  final double size;
  final Color? color;

  /// Stroke width in the 24-unit viewBox (artifacts use 1.9–2.4).
  final double strokeWidth;
  final String? semanticLabel;

  static final Map<String, Path> _cache = {};

  @override
  Widget build(BuildContext context) {
    final c = color ?? DefaultTextStyle.of(context).style.color ?? const Color(0xFF000000);
    final path = _cache.putIfAbsent(pathData, () => parseSvgPathData(pathData));
    Widget icon = CustomPaint(size: Size.square(size), painter: _IconPainter(path, c, strokeWidth));
    // Inside a pressable: dip 1.5px and shrink a touch while pressed.
    final motion = BmsPressMotion.maybeOf(context);
    if (motion != null && !motion.reduceMotion) {
      final press = motion.animation;
      final hover = motion.hover;
      final still = icon;
      icon = motion.style == BmsPressStyle.filter
          // Filter options: dip 1.5 px and shrink 10% while pressed.
          ? AnimatedBuilder(
              animation: press,
              child: still,
              builder: (_, child) => Transform.translate(
                offset: Offset(0, 1.5 * press.value),
                child: Transform.scale(scale: 1 - 0.1 * press.value, child: child),
              ),
            )
          // Standard: 0.88 while pressed (springing back with a slight
          // overshoot), 1.08 on hover.
          : AnimatedBuilder(
              animation: Listenable.merge([press, ?hover]),
              child: still,
              builder: (_, child) {
                final p = press.value;
                final h = hover == null ? 0.0 : BmsPressable.easeOutCurve.transform(hover.value);
                final s = 1 - 0.12 * p + 0.08 * h * (1 - p.clamp(0.0, 1.0));
                return Transform.scale(scale: s, child: child);
              },
            );
    }
    return semanticLabel == null
        ? ExcludeSemantics(child: icon)
        : Semantics(label: semanticLabel, image: true, child: icon);
  }
}

class _IconPainter extends CustomPainter {
  _IconPainter(this.path, this.color, this.strokeWidth);
  final Path path;
  final Color color;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 24;
    canvas.scale(scale);
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..isAntiAlias = true,
    );
  }

  @override
  bool shouldRepaint(_IconPainter old) => old.path != path || old.color != color || old.strokeWidth != strokeWidth;
}
