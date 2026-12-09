import 'package:flutter/widgets.dart';
import 'package:path_drawing/path_drawing.dart';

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
    final icon = CustomPaint(size: Size.square(size), painter: _IconPainter(path, c, strokeWidth));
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
