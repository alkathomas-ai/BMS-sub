import 'package:bms_maps/bms_maps.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/config/maps_config.dart';
import '../../../../core/widgets/widgets.dart';
import 'station_google_map.dart';
import 'station_status.dart';

/// One marker on the stations map.
class StationMapSite {
  const StationMapSite({
    required this.id,
    required this.name,
    required this.at,
    required this.color,
    this.hot = false,
    this.onTap,
    this.position,
  });
  final String id;
  final String name;

  /// Normalised 0..1 position.
  final Offset at;
  final Color color;
  final bool hot;
  final VoidCallback? onTap;

  /// Real position; sites that have one show on the Google map.
  final LatLng? position;
}

/// Stylised v2 city map (water, parks, blocks, roads) with station pins.
/// [labels] shows the name tag above each pin (full-screen map); [selectedId]
/// outlines a pin in the accent colour.
class StationMap extends StatelessWidget {
  const StationMap({
    super.key,
    required this.sites,
    this.selectedId,
    this.labels = false,
    this.radius = 24,
    this.height,
    this.children = const [],
    this.interactive = false,
    this.mapPadding = EdgeInsets.zero,
  });

  final List<StationMapSite> sites;
  final String? selectedId;
  final bool labels;
  final double radius;
  final double? height;

  /// Overlay widgets (legend, buttons) stacked above the pins.
  final List<Widget> children;

  /// Full-screen map: the Google map takes every pan / pinch.
  final bool interactive;

  /// Space under overlaid controls on the Google map.
  final EdgeInsets mapPadding;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    if (serviceGoogleMapsEnabled && sites.any((s) => s.position != null)) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: SizedBox(
          height: height,
          child: Stack(
            fit: StackFit.expand,
            children: [
              StationGoogleMap(sites: sites, selectedId: selectedId, interactive: interactive, padding: mapPadding),
              ...children,
            ],
          ),
        ),
      );
    }
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        height: height,
        child: LayoutBuilder(
          builder: (context, c) {
            final w = c.maxWidth;
            final h = c.maxHeight.isFinite ? c.maxHeight : (height ?? 220);
            return DecoratedBox(
              decoration: BoxDecoration(color: t.map),
              child: Stack(
                clipBehavior: Clip.hardEdge,
                children: [
                  Positioned.fill(child: CustomPaint(painter: _CityPainter(t))),
                  for (final s in sites)
                    Positioned(
                      left: s.at.dx * (w - 40) + 20 - 60,
                      top: s.at.dy * (h - 110) + 55 - (labels ? 70 : 44),
                      width: 120,
                      height: labels ? 70 : 44,
                      child: _Pin(site: s, selected: s.id == selectedId, label: labels),
                    ),
                  ...children,
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _Pin extends StatelessWidget {
  const _Pin({required this.site, required this.selected, required this.label});
  final StationMapSite site;
  final bool selected;
  final bool label;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final size = label ? 38.0 : 34.0;
    final disc = Container(
      width: size,
      height: size,
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: t.surf,
        shape: BoxShape.circle,
        border: selected ? Border.all(color: t.acc, width: 3) : null,
        boxShadow: [
          BoxShadow(color: site.color.withValues(alpha: 0.45), blurRadius: 14, offset: const Offset(0, 6)),
          const BoxShadow(color: Color(0x1F000000), blurRadius: 4, offset: Offset(0, 2)),
        ],
      ),
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: site.color,
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            stops: const [0, 0.6],
            colors: [Colors.white.withValues(alpha: 0.28), Colors.white.withValues(alpha: 0)],
          ),
        ),
        child: const Center(child: BmsIcon(kStationGlyph, size: 15, color: Colors.white, strokeWidth: 2.2)),
      ),
    );
    return Semantics(
      button: site.onTap != null,
      label: site.name,
      excludeSemantics: true,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: site.onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            if (label) ...[
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: selected ? const Color(0xFF0A0C0F) : t.surf,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: const [BoxShadow(color: Color(0x26000000), blurRadius: 6, offset: Offset(0, 2))],
                ),
                child: Text(
                  site.name,
                  style: SvcText.s(11, color: selected ? t.acc : t.text, weight: FontWeight.w800),
                  maxLines: 1,
                ),
              ),
              const SizedBox(height: 4),
            ],
            Stack(
              alignment: Alignment.center,
              clipBehavior: Clip.none,
              children: [
                if (site.hot)
                  Positioned(
                    left: -6,
                    top: -6,
                    right: -6,
                    bottom: -6,
                    child: DecoratedBox(
                      decoration: BoxDecoration(shape: BoxShape.circle, color: site.color.withValues(alpha: 0.22)),
                    ),
                  ),
                disc,
              ],
            ),
            SizedBox(height: label ? 2 : 4),
          ],
        ),
      ),
    );
  }
}

class _CityPainter extends CustomPainter {
  _CityPainter(this.t);
  final BmsTokens t;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width, h = size.height;
    final water = Paint()..color = t.isDark ? const Color(0xFF0D1A24) : const Color(0xFFCFE5F2);
    final park = Paint()..color = t.isDark ? const Color(0xFF12201A) : const Color(0xFFD3EFD8);
    final block = Paint()..color = t.isDark ? const Color(0xFF171B21) : const Color(0xFFE4E7EA);
    final roadCase = Paint()
      ..color = t.isDark ? const Color(0xFF1A1E24) : const Color(0xFFDDE1E5)
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;
    final road = Paint()
      ..color = t.road
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    // Water along the left edge.
    final river = Path()
      ..moveTo(0, 0)
      ..lineTo(w * 0.13, 0)
      ..cubicTo(w * 0.10, h * 0.25, w * 0.15, h * 0.5, w * 0.11, h * 0.75)
      ..cubicTo(w * 0.09, h * 0.9, w * 0.13, h * 0.97, w * 0.12, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(river, water);

    RRect rr(double x, double y, double rw, double rh) =>
        RRect.fromRectAndRadius(Rect.fromLTWH(w * x, h * y, w * rw, h * rh), const Radius.circular(6));
    canvas.drawRRect(rr(0.22, 0.12, 0.16, 0.14), block);
    canvas.drawRRect(rr(0.60, 0.62, 0.22, 0.16), block);
    canvas.drawRRect(rr(0.70, 0.10, 0.14, 0.12), park);
    canvas.drawRRect(rr(0.24, 0.62, 0.12, 0.18), park);
    canvas.drawOval(Rect.fromLTWH(w * 0.52, h * 0.34, w * 0.1, h * 0.1), park);

    void line(List<Offset> pts, double width) {
      final p = Path()..moveTo(pts.first.dx * w, pts.first.dy * h);
      for (final o in pts.skip(1)) {
        p.lineTo(o.dx * w, o.dy * h);
      }
      canvas.drawPath(p, roadCase..strokeWidth = width + 3);
      canvas.drawPath(p, road..strokeWidth = width);
    }

    line(const [Offset(0.15, 0.05), Offset(0.45, 0.30), Offset(1.0, 0.45)], 8);
    line(const [Offset(0.18, 0.95), Offset(0.50, 0.60), Offset(0.92, 0.0)], 7);
    line(const [Offset(0.2, 0.5), Offset(0.6, 0.5), Offset(1.0, 0.75)], 5);
    line(const [Offset(0.4, 0.0), Offset(0.42, 1.0)], 4);
    line(const [Offset(0.75, 0.0), Offset(0.8, 1.0)], 4);
  }

  @override
  bool shouldRepaint(_CityPainter old) => old.t != t;
}

/// Colour-dot legend card shown on the small map.
class StationMapLegend extends StatelessWidget {
  const StationMapLegend({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    Widget row(Color c, String label) => Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvcDot(color: c),
          const SizedBox(width: 6),
          Text(
            label,
            style: SvcText.s(11, color: t.text, weight: FontWeight.w700),
          ),
        ],
      ),
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: t.surf, borderRadius: BorderRadius.circular(12)),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          row(stationOk(t), 'All bays fine'),
          row(t.warn, 'Needs attention'),
          row(t.bad, 'Fault'),
          row(t.info, 'Being built'),
        ],
      ),
    );
  }
}
