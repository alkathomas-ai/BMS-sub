import 'dart:math' as math;

import 'package:bms_maps/bms_maps.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/config/maps_config.dart';
import '../../../../core/icons.dart';
import '../../../../core/ui/sm_tokens.dart';
import '../../../../core/ui/sm_type.dart';
import '../../domain/station_health.dart';
import 'station_card.dart';

/// Fleet overview: a Google map of the stations (the same
/// `bms_maps` map the Rider app uses) in the app's own theme (light or dark),
/// with a title on top and the four Ready / Charging / Faults / Offline tiles
/// along the bottom.
class FleetMapCard extends StatelessWidget {
  const FleetMapCard({super.key, required this.stations, required this.kpis, this.onStation, this.onFilter});

  final List<Station> stations;
  final FleetKpis kpis;
  final ValueChanged<Station>? onStation;
  final ValueChanged<StationFilter>? onFilter;

  static const height = 236.0;

  @override
  Widget build(BuildContext context) {
    final sm = context.sm;
    final t = context.bms;
    final pins = [
      for (final s in stations)
        if (s.lat != null && s.lng != null)
          _Pin(
            id: s.id,
            name: s.name,
            at: LatLng(s.lat!, s.lng!),
            color: stationColor(sm, s),
            hot: s.isOnline && s.faulted > 0,
            onTap: onStation == null ? null : () => onStation!(s),
          ),
    ];
    return Semantics(
      container: true,
      label: 'Fleet overview map, ${stations.length} stations',
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: SizedBox(
          height: height,
          child: Stack(
            fit: StackFit.expand,
            children: [
              ColoredBox(
                color: t.map,
                child: _Map(pins: pins),
              ),
              // Soft fade so the title and tiles stay readable over the map.
              IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        t.map.withValues(alpha: 0.92),
                        t.map.withValues(alpha: 0),
                        t.map.withValues(alpha: 0),
                        t.map.withValues(alpha: 0.7),
                      ],
                      stops: const [0, 0.3, 0.58, 1],
                    ),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.all(14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    IgnorePointer(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 2,
                        children: [
                          Text(
                            'Your stations at a glance',
                            style: BmsType.body.copyWith(color: t.text, fontSize: 17, fontWeight: FontWeight.w700),
                          ),
                          // Text(
                          //   'Live battery packs and bay status across your fleet',
                          //   style: BmsType.caption.copyWith(color: t.mute, fontSize: 12),
                          // ),
                        ],
                      ),
                    ),
                    const Spacer(),
                    Row(
                      spacing: 8,
                      children: [
                        Expanded(
                          child: _Tile(
                            icon: BmsIcons.battery,
                            label: 'Ready',
                            value: kpis.ready,
                            color: sm.linkText,
                          ),
                        ),
                        Expanded(
                          child: _Tile(
                            icon: BmsIcons.bolt,
                            label: 'Charging',
                            value: kpis.charging,
                            color: sm.charging,
                          ),
                        ),
                        Expanded(
                          child: _Tile(
                            icon: BmsIcons.alert,
                            label: 'Faults',
                            value: kpis.faulted,
                            color: sm.fault,
                            onTap: onFilter == null ? null : () => onFilter!(StationFilter.faults),
                          ),
                        ),
                        Expanded(
                          child: _Tile(
                            icon: SmIcons.wifiOff,
                            label: 'Offline',
                            value: kpis.offline,
                            color: t.mute,
                            onTap: onFilter == null ? null : () => onFilter!(StationFilter.offline),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({required this.icon, required this.label, required this.value, required this.color, this.onTap});
  final String icon;
  final String label;
  final int value;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final body = Container(
      padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 8),
      decoration: BoxDecoration(
        color: t.surf.withValues(alpha: 0.94),
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: t.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 4,
        children: [
          Row(
            spacing: 4,
            children: [
              BmsIcon(icon, size: 13, color: color, strokeWidth: 2.2),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    label,
                    maxLines: 1,
                    style: BmsType.caption.copyWith(color: t.mute, fontSize: 11),
                  ),
                ),
              ),
            ],
          ),
          Text(
            '$value',
            maxLines: 1,
            style: SmType.metric(20).copyWith(color: color, height: 1),
          ),
        ],
      ),
    );
    return Semantics(
      button: onTap != null,
      label: '$value $label${onTap != null ? ', show ${label.toLowerCase()}' : ''}',
      excludeSemantics: true,
      child: onTap == null ? body : BmsTap(onTap: onTap, radius: 14, child: body),
    );
  }
}

class _Pin {
  const _Pin({
    required this.id,
    required this.name,
    required this.at,
    required this.color,
    this.hot = false,
    this.onTap,
  });
  final String id;
  final String name;
  final LatLng at;
  final Color color;
  final bool hot;
  final VoidCallback? onTap;
}

/// The Google map when the build has a key, a painted dark map otherwise.
class _Map extends StatelessWidget {
  const _Map({required this.pins});
  final List<_Pin> pins;

  @override
  Widget build(BuildContext context) {
    if (stationGoogleMapsEnabled && pins.isNotEmpty) return _GoogleFleetMap(pins: pins);
    return CustomPaint(painter: _PaintedMap(pins, context.bms), child: const SizedBox.expand());
  }
}

class _GoogleFleetMap extends StatefulWidget {
  const _GoogleFleetMap({required this.pins});
  final List<_Pin> pins;

  @override
  State<_GoogleFleetMap> createState() => _GoogleFleetMapState();
}

class _GoogleFleetMapState extends State<_GoogleFleetMap> {
  Map<(int, bool), BitmapDescriptor> _icons = const {};
  Set<int> _iconColors = const {};
  double _iconDpr = 0;
  Brightness? _iconBrightness;

  // Room for the title (top) and the tiles (bottom) so pins stay in the clear.
  static const _pad = EdgeInsets.only(top: 58, bottom: 84);

  List<LatLng> get _points => [for (final p in widget.pins) p.at];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadIcons();
  }

  @override
  void didUpdateWidget(_GoogleFleetMap old) {
    super.didUpdateWidget(old);
    _loadIcons();
  }

  void _loadIcons() {
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final colors = {for (final p in widget.pins) p.color.toARGB32()};
    final brightness = Theme.of(context).brightness;
    if (dpr == _iconDpr && brightness == _iconBrightness && _iconColors.containsAll(colors)) return;
    _iconDpr = dpr;
    _iconBrightness = brightness;
    _iconColors = colors;
    final t = context.bms;
    () async {
      final out = <(int, bool), BitmapDescriptor>{};
      for (final c in colors) {
        for (final hot in [false, true]) {
          out[(c, hot)] = await BmsMarkerIcons.fromPainter(
            const Size.square(48),
            (canvas, size) => paintFleetPin(canvas, size, Color(c), t, hot: hot),
            pixelRatio: dpr,
          );
        }
      }
      if (mounted && _iconDpr == dpr) setState(() => _icons = out);
    }();
  }

  @override
  Widget build(BuildContext context) {
    final b = boundsOf(_points);
    return BmsMap(
      initialTarget: LatLng(
        (b.southwest.latitude + b.northeast.latitude) / 2,
        (b.southwest.longitude + b.northeast.longitude) / 2,
      ),
      initialZoom: 11,
      style: fleetMapStyle(context.bms),
      padding: _pad,
      // Inside the page's scroll view: vertical drags keep scrolling the page.
      captureGestures: false,
      showBuildings: false,
      minZoom: 8,
      maxZoom: 17,
      onMapCreated: (c) {
        if (_points.length > 1) {
          c.fitPoints(_points, padding: 48, animate: false);
        } else {
          c.moveTo(_points.first, zoom: 14, animate: false);
        }
      },
      markers: _icons.isEmpty
          ? const []
          : [
              for (final p in widget.pins)
                BmsMapMarker(
                  id: p.id,
                  position: p.at,
                  icon: _icons[(p.color.toARGB32(), p.hot)],
                  anchor: const Offset(0.5, 0.5),
                  title: p.name,
                  onTap: p.onTap,
                ),
            ],
    );
  }
}

/// A round status pin: a soft halo (stronger for faults), a white disc with a
/// coloured core and a small centre dot, readable on light and dark maps.
void paintFleetPin(Canvas c, Size s, Color color, BmsTokens t, {required bool hot}) {
  final o = s.center(Offset.zero);
  c.drawCircle(o, 21, Paint()..color = color.withValues(alpha: hot ? 0.30 : 0.20));
  c.drawCircle(
    o.translate(0, 1.5),
    14.5,
    Paint()
      ..color = const Color(0x40000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
  );
  c.drawCircle(o, 14.5, Paint()..color = Colors.white);
  c.drawCircle(o, 10.5, Paint()..color = color);
  c.drawCircle(o, 4, Paint()..color = Colors.white);
}

/// Google style JSON in the app palette, so the map follows light / dark.
String fleetMapStyle(BmsTokens t) {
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

/// Stand-in map for builds without a Google key (and tests): faint blocks and
/// roads with the pins placed from the stations' coordinates.
class _PaintedMap extends CustomPainter {
  _PaintedMap(this.pins, this.t);
  final List<_Pin> pins;
  final BmsTokens t;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.drawRect(Offset.zero & size, Paint()..color = t.map);
    // Water along the left edge.
    canvas.drawPath(
      Path()
        ..moveTo(0, size.height * 0.15)
        ..cubicTo(
          size.width * 0.18,
          size.height * 0.3,
          size.width * 0.1,
          size.height * 0.62,
          size.width * 0.26,
          size.height,
        )
        ..lineTo(0, size.height)
        ..close(),
      Paint()..color = t.isDark ? const Color(0xFF16222B) : const Color(0xFFCFE0E8),
    );
    final road = Paint()
      ..color = t.road
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.4
      ..strokeCap = StrokeCap.round;
    final w = size.width;
    final h = size.height;
    for (final l in [
      [0.30, 0.0, 0.42, 1.0],
      [0.55, 0.0, 0.62, 1.0],
      [0.82, 0.0, 0.9, 1.0],
      [0.2, 0.3, 1.0, 0.26],
      [0.15, 0.62, 1.0, 0.7],
      [0.35, 0.9, 1.0, 0.84],
    ]) {
      canvas.drawLine(Offset(w * l[0], h * l[1]), Offset(w * l[2], h * l[3]), road);
    }
    if (pins.isEmpty) return;
    final lats = pins.map((p) => p.at.latitude);
    final lngs = pins.map((p) => p.at.longitude);
    final minLat = lats.reduce(math.min), maxLat = lats.reduce(math.max);
    final minLng = lngs.reduce(math.min), maxLng = lngs.reduce(math.max);
    // Keep pins clear of the title (top) and the tiles (bottom).
    final area = Rect.fromLTRB(36, 66, w - 36, h - 92);
    for (final p in pins) {
      final dx = maxLng == minLng ? 0.5 : (p.at.longitude - minLng) / (maxLng - minLng);
      final dy = maxLat == minLat ? 0.5 : 1 - (p.at.latitude - minLat) / (maxLat - minLat);
      final o = Offset(area.left + dx * area.width, area.top + dy * area.height);
      canvas
        ..save()
        ..translate(o.dx - 24, o.dy - 24);
      paintFleetPin(canvas, const Size.square(48), p.color, t, hot: p.hot);
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_PaintedMap old) => old.pins != pins || old.t != t;
}
