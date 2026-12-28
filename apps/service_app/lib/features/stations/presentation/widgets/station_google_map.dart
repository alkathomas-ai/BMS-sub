import 'package:bms_maps/bms_maps.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:flutter/material.dart';

import 'station_map.dart';

/// Station pins on a real Google map (through the shared `bms_maps` package):
/// round status-coloured pins with a cabinet glyph, a ring on the selected
/// one, and a map style in the app palette (light / dark).
///
/// [StationMap] picks this when the build has a key and the sites carry
/// coordinates, and keeps its stylised map otherwise.
class StationGoogleMap extends StatefulWidget {
  const StationGoogleMap({
    super.key,
    required this.sites,
    this.selectedId,
    this.interactive = false,
    this.padding = EdgeInsets.zero,
  });

  final List<StationMapSite> sites;
  final String? selectedId;

  /// True for the full-screen map (takes every pan / pinch); false inside a
  /// scroll view, where vertical drags keep scrolling the page.
  final bool interactive;

  /// Space taken by overlaid controls, so Google keeps its logo visible.
  final EdgeInsets padding;

  @override
  State<StationGoogleMap> createState() => _StationGoogleMapState();
}

class _StationGoogleMapState extends State<StationGoogleMap> {
  BmsMapController? _controller;
  Map<(int, bool, bool), BitmapDescriptor> _icons = const {};
  (Brightness, double, Set<int>)? _iconKey;

  List<StationMapSite> get _located => [
    for (final s in widget.sites)
      if (s.position != null) s,
  ];

  LatLng get _centre {
    final pts = _located.map((s) => s.position!).toList();
    final b = boundsOf(pts);
    return LatLng(
      (b.southwest.latitude + b.northeast.latitude) / 2,
      (b.southwest.longitude + b.northeast.longitude) / 2,
    );
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadIcons();
  }

  @override
  void didUpdateWidget(StationGoogleMap old) {
    super.didUpdateWidget(old);
    _loadIcons();
    final c = _controller;
    if (c == null) return;
    if (old.selectedId != widget.selectedId) {
      final s = _located.where((x) => x.id == widget.selectedId).firstOrNull;
      if (s != null) c.moveTo(s.position!, animate: true);
    } else if (_sitesChanged(old.sites)) {
      c.fitPoints([for (final s in _located) s.position!], padding: 64);
    }
  }

  bool _sitesChanged(List<StationMapSite> old) {
    final a = {for (final s in old) s.id};
    final b = {for (final s in widget.sites) s.id};
    return a.length != b.length || !a.containsAll(b);
  }

  /// Renders the pin art for every status colour in use (and each pin's
  /// selected / hot variants) once per theme and pixel density.
  void _loadIcons() {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final colors = {for (final s in widget.sites) s.color.toARGB32()};
    final key = (Theme.of(context).brightness, dpr, colors);
    final prev = _iconKey;
    if (prev != null && prev.$1 == key.$1 && prev.$2 == key.$2 && prev.$3.containsAll(colors)) return;
    _iconKey = key;
    final t = context.bms;
    () async {
      final out = <(int, bool, bool), BitmapDescriptor>{};
      for (final c in colors) {
        for (final selected in [false, true]) {
          for (final hot in [false, true]) {
            out[(c, selected, hot)] = await BmsMarkerIcons.fromPainter(
              const Size.square(64),
              (canvas, size) => _paintPin(canvas, size, Color(c), t, selected: selected, hot: hot),
              pixelRatio: dpr,
            );
          }
        }
      }
      if (mounted && _iconKey == key) setState(() => _icons = out);
    }();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final located = _located;
    return ColoredBox(
      color: t.map,
      child: BmsMap(
        initialTarget: located.isEmpty ? const LatLng(9.9816, 76.2999) : _centre,
        initialZoom: 11,
        style: stationMapStyle(t),
        padding: widget.padding,
        captureGestures: widget.interactive,
        showBuildings: false,
        minZoom: 8,
        maxZoom: 18,
        onMapCreated: (c) {
          _controller = c;
          if (located.length > 1) {
            c.fitPoints([for (final s in located) s.position!], padding: 64, animate: false);
          } else if (located.length == 1) {
            c.moveTo(located.first.position!, zoom: 14, animate: false);
          }
        },
        markers: _icons.isEmpty
            ? const []
            : [
                for (final s in located)
                  BmsMapMarker(
                    id: s.id,
                    position: s.position!,
                    icon: _icons[(s.color.toARGB32(), s.id == widget.selectedId, s.hot)],
                    anchor: const Offset(0.5, 0.5),
                    title: s.name,
                    zIndex: s.id == widget.selectedId ? 2 : 1,
                    onTap: s.onTap,
                  ),
              ],
      ),
    );
  }
}

/// A round status pin: white disc, coloured core, cabinet glyph; a soft halo
/// when [hot] (faults) and an accent ring when [selected].
void _paintPin(Canvas c, Size s, Color color, BmsTokens t, {required bool selected, required bool hot}) {
  final o = s.center(Offset.zero);
  if (hot) c.drawCircle(o, 30, Paint()..color = color.withValues(alpha: 0.22));
  c.drawCircle(
    o.translate(0, 2),
    19,
    Paint()
      ..color = const Color(0x40000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
  );
  c.drawCircle(o, 19, Paint()..color = Colors.white);
  if (selected) {
    c.drawCircle(
      o,
      19,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4
        ..color = t.acc,
    );
  }
  c.drawCircle(o, 15, Paint()..color = color);
  final body = RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: 12, height: 16), const Radius.circular(3.5));
  c.drawRRect(
    body,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..color = Colors.white,
  );
  final bolt = Path()
    ..moveTo(o.dx + 1, o.dy - 4.5)
    ..lineTo(o.dx - 2, o.dy + 0.5)
    ..lineTo(o.dx + 2, o.dy + 0.5)
    ..lineTo(o.dx - 1, o.dy + 5);
  c.drawPath(
    bolt,
    Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = Colors.white,
  );
}

/// Google style JSON in the app palette so the map follows light / dark.
String stationMapStyle(BmsTokens t) {
  String hex(Color c) => '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
  String rule(String feature, String element, String styler) =>
      '{"featureType":"$feature","elementType":"$element","stylers":[$styler]}';
  String color(Color c) => '{"color":"${hex(c)}"}';
  const off = '{"visibility":"off"}';
  final water = t.isDark ? const Color(0xFF16222B) : const Color(0xFFCFE0E8);
  final park = t.isDark ? const Color(0xFF16201A) : const Color(0xFFD8E6CF);
  return '[${[
    rule('all', 'geometry', color(t.map)),
    rule('all', 'labels.text.stroke', '${color(t.map)},{"weight":3}'),
    rule('all', 'labels.text.fill', color(t.mute)),
    rule('poi', 'labels.icon', off),
    for (final f in ['poi.business', 'poi.attraction', 'poi.government', 'poi.medical', 'poi.place_of_worship', 'poi.school']) rule(f, 'all', off),
    rule('poi.park', 'geometry', color(park)),
    rule('administrative', 'geometry', off),
    rule('road', 'geometry.fill', color(t.road)),
    rule('road', 'geometry.stroke', color(t.line2)),
    rule('road', 'labels.icon', off),
    rule('transit', 'all', off),
    rule('water', 'geometry', color(water)),
  ].join(',')}]';
}
