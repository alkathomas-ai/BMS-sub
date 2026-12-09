import 'dart:ui' as ui;

import 'package:bms_theme/bms_theme.dart';
import 'package:flutter/material.dart';

/// Polyline in map coordinates.
class MapLine {
  const MapLine(this.points, this.width);
  final List<Offset> points;
  final double width;
}

/// Stylised map (artifact maps): `t.map` background, `t.road` roads, an
/// optional dashed route in `t.accText`. Coordinates are in [canvas] units
/// and scaled to the widget size.
class SvcMap extends StatelessWidget {
  const SvcMap({
    super.key,
    required this.roads,
    this.route,
    this.height = 150,
    this.canvas = const Size(350, 150),
    this.children = const [],
    this.radius = 24,
  });

  final List<MapLine> roads;
  final List<Offset>? route;
  final double height;
  final Size canvas;

  /// Pins positioned in canvas coordinates via [MapPin].
  final List<MapPin> children;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        height: height,
        child: LayoutBuilder(
          builder: (context, c) {
            final sx = c.maxWidth / canvas.width;
            final sy = height / canvas.height;
            return Stack(
              children: [
                Positioned.fill(
                  child: CustomPaint(painter: _MapPainter(t, roads, route, sx, sy)),
                ),
                for (final p in children)
                  Positioned(
                    left: p.at.dx * sx - p.size.width / 2,
                    top: p.at.dy * sy - p.size.height / 2,
                    width: p.size.width,
                    height: p.size.height,
                    child: p.child,
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// A widget placed on [SvcMap] centred at [at].
class MapPin {
  const MapPin({required this.at, required this.child, this.size = const Size(40, 40)});
  final Offset at;
  final Widget child;
  final Size size;
}

class _MapPainter extends CustomPainter {
  _MapPainter(this.t, this.roads, this.route, this.sx, this.sy);
  final BmsTokens t;
  final List<MapLine> roads;
  final List<Offset>? route;
  final double sx;
  final double sy;

  Path _path(List<Offset> pts) {
    final p = Path()..moveTo(pts.first.dx * sx, pts.first.dy * sy);
    for (final o in pts.skip(1)) {
      p.lineTo(o.dx * sx, o.dy * sy);
    }
    return p;
  }

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = t.map);
    final road = Paint()
      ..color = t.road
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    for (final r in roads) {
      canvas.drawPath(_path(r.points), road..strokeWidth = r.width);
    }
    final rt = route;
    if (rt != null && rt.length > 1) {
      final full = _path(rt);
      final dashed = Path();
      for (final m in full.computeMetrics()) {
        var d = 0.0;
        while (d < m.length) {
          dashed.addPath(m.extractPath(d, (d + 6).clamp(0, m.length)), ui.Offset.zero);
          d += 12;
        }
      }
      canvas.drawPath(
        dashed,
        Paint()
          ..color = t.accText
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3
          ..strokeCap = StrokeCap.round,
      );
    }
  }

  @override
  bool shouldRepaint(_MapPainter old) => old.t != t || old.route != route || old.sx != sx;
}
