import 'dart:math' as math;

import 'package:bms_maps/bms_maps.dart';
import 'package:flutter/material.dart';

import '../../../../core/config/maps_config.dart';
import '../../../../core/rider_icons.dart';
import '../../../../core/rider_tokens.dart';
import '../../../../core/svg_path.dart';
import '../../../../core/widgets/motion.dart';
import '../../domain/station_models.dart';
import 'kochi_map.dart';

/// The Rider's station map.
///
/// Builds a Google map (through the shared `bms_maps` package) when the build
/// has a Maps key, and the stylised [KochiMap] otherwise, so builds without a
/// key, and widget tests, look and behave exactly as before. Pins, colours,
/// route and map style are Rider's own; the package only supplies plumbing.
class StationsMap extends StatelessWidget {
  const StationsMap({
    super.key,
    required this.stations,
    this.selectedId,
    this.onPinTap,
    this.showTooltip = false,
    this.zoom = 1,
    this.centerRequest = 0,
    this.interactive = false,
    this.mapPadding = EdgeInsets.zero,
    this.designHeight = 476,
    this.scaleY = 1,
    this.offsetY = 0,
    this.useGoogleMaps = riderGoogleMapsEnabled,
  });

  final List<RiderStation> stations;
  final String? selectedId;
  final ValueChanged<RiderStation>? onPinTap;
  final bool showTooltip;

  /// Relative zoom (1 = default view, 2 = one Google zoom level closer).
  final double zoom;

  /// Bump to re-centre the map on the rider (Google map only; the stylised
  /// map is always centred).
  final int centerRequest;

  /// True when the map is the whole screen: it then takes every pan / pinch.
  /// False inside a scroll view, where vertical drags keep scrolling the list.
  final bool interactive;

  /// Space taken by overlaid controls, so Google keeps its logo visible.
  final EdgeInsets mapPadding;

  // Stylised-map geometry, see [KochiMap].
  final double designHeight;
  final double scaleY;
  final double offsetY;

  /// Defaults to whether this build has a Maps key; tests may override it.
  final bool useGoogleMaps;

  @override
  Widget build(BuildContext context) {
    if (!useGoogleMaps) {
      return KochiMap(
        stations: stations,
        designHeight: designHeight,
        scaleY: scaleY,
        offsetY: offsetY,
        zoom: zoom,
        selectedId: selectedId,
        showTooltip: showTooltip,
        onPinTap: onPinTap,
      );
    }
    return _GoogleStationsMap(map: this);
  }
}

class _GoogleStationsMap extends StatefulWidget {
  const _GoogleStationsMap({required this.map});
  final StationsMap map;

  @override
  State<_GoogleStationsMap> createState() => _GoogleStationsMapState();
}

class _GoogleStationsMapState extends State<_GoogleStationsMap> with SingleTickerProviderStateMixin {
  /// Google zoom level for `StationsMap.zoom == 1`: all demo stations around
  /// the rider fit a phone-width map.
  static const _baseZoom = 13.0;

  BmsMapController? _controller;
  _PinIcons? _icons;
  (Brightness, double)? _iconKey;
  String? _shownInfo;
  BitmapDescriptor? _eta;
  String? _etaLabel;

  /// Draws the route in from the rider to the best station, like the
  /// stylised map (1.6 s, ease-in-out; instant under reduce motion).
  late final AnimationController _route = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  )..addListener(() => setState(() {}));
  final _routeCurve = CurveTween(curve: Curves.easeInOut);

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      reduceMotion(context) ? _route.value = 1 : _route.forward();
    });
  }

  @override
  void dispose() {
    _route.dispose();
    super.dispose();
  }

  void _loadEta(String label) {
    if (label == _etaLabel) return;
    _etaLabel = label;
    final font = DefaultTextStyle.of(context).style.fontFamily;
    _EtaBubble.load(label, font, MediaQuery.devicePixelRatioOf(context)).then((b) {
      if (mounted && _etaLabel == label) setState(() => _eta = b);
    });
  }

  StationsMap get _m => widget.map;

  double get _googleZoom => BmsMapController.zoomForScale(_baseZoom, _m.zoom);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final key = (Theme.of(context).brightness, MediaQuery.devicePixelRatioOf(context));
    if (key == _iconKey) return;
    _iconKey = key;
    _etaLabel = null;
    _PinIcons.load(context.rider, key.$2).then((icons) {
      if (mounted && _iconKey == key) setState(() => _icons = icons);
    });
  }

  @override
  void didUpdateWidget(_GoogleStationsMap old) {
    super.didUpdateWidget(old);
    final o = old.map;
    if (o.zoom != _m.zoom || o.centerRequest != _m.centerRequest) {
      _controller?.moveTo(riderDemoLocation, zoom: _googleZoom);
    }
    if (o.selectedId != _m.selectedId || o.showTooltip != _m.showTooltip) _syncInfo();
  }

  /// Opens the selected station's info window (the stylised map's tooltip).
  void _syncInfo() {
    final c = _controller;
    if (c == null) return;
    final want = _m.showTooltip ? _m.selectedId : null;
    if (want == _shownInfo) return;
    if (_shownInfo != null) c.hideInfo(_shownInfo!);
    if (want != null && _m.stations.any((s) => s.id == want && s.hasLocation)) c.showInfo(want);
    _shownInfo = want;
  }

  @override
  Widget build(BuildContext context) {
    final r = context.rider;
    final icons = _icons;
    final located = _m.stations.where((s) => s.hasLocation).toList();
    final best = located.where((s) => s.isBest).firstOrNull;
    final route = best == null ? const <LatLng>[] : routeToStation(best);
    final drawn = _partial(route, _routeCurve.transform(_route.value));
    if (best != null) _loadEta('${best.etaMin} min');
    final eta = _eta;
    return ColoredBox(
      color: r.map,
      child: BmsMap(
        initialTarget: riderDemoLocation,
        initialZoom: _googleZoom,
        style: riderMapStyle(r),
        padding: _m.mapPadding,
        captureGestures: _m.interactive,
        showBuildings: false,
        minZoom: 10,
        maxZoom: 18,
        onMapCreated: (c) {
          _controller = c;
          _syncInfo();
        },
        // Markers wait for the Rider pin artwork (a frame or two) rather than
        // flashing the platform's red pins first.
        markers: icons == null
            ? const []
            : [
                BmsMapMarker(
                  id: 'rider',
                  position: riderDemoLocation,
                  icon: icons.user,
                  anchor: const Offset(0.5, 0.5),
                  title: 'Your location',
                  zIndex: 4,
                  consumeTapEvents: true,
                ),
                for (final s in located)
                  BmsMapMarker(
                    id: s.id,
                    position: LatLng(s.lat!, s.lng!),
                    icon: s.isBest ? icons.best : (s.hasSwap ? icons.swap : icons.charge),
                    anchor: const Offset(0.5, 0.5),
                    title: s.name,
                    snippet: _subtitle(s),
                    zIndex: s.isBest ? 3 : (s.id == _m.selectedId ? 2 : 0),
                    onTap: _m.onPinTap == null ? null : () => _m.onPinTap!(s),
                  ),
                // ETA bubble beside the middle of the route, popping in once it is drawn.
                if (eta != null && route.length > 1 && _route.value > 0.5)
                  BmsMapMarker(
                    id: 'eta',
                    position: _partial(route, 0.5).last,
                    icon: eta,
                    anchor: const Offset(0, 0.5),
                    zIndex: 5,
                    consumeTapEvents: true,
                  ),
              ],
        polylines: [
          if (drawn.length > 1)
            BmsMapPolyline(id: 'to-best', points: drawn, color: RiderColors.lime, width: 5, zIndex: 1),
        ],
      ),
    );
  }

  /// The first [t] (0–1) of [path], by distance.
  static List<LatLng> _partial(List<LatLng> path, double t) {
    if (path.length < 2 || t >= 1) return path;
    double d(LatLng a, LatLng b) {
      final dy = a.latitude - b.latitude, dx = a.longitude - b.longitude;
      return dy * dy + dx * dx == 0 ? 0 : math.sqrt(dy * dy + dx * dx);
    }

    final total = [for (var i = 1; i < path.length; i++) d(path[i - 1], path[i])].fold(0.0, (a, b) => a + b);
    var left = total * t;
    final out = [path.first];
    for (var i = 1; i < path.length; i++) {
      final seg = d(path[i - 1], path[i]);
      if (left >= seg) {
        out.add(path[i]);
        left -= seg;
        continue;
      }
      final f = seg == 0 ? 0.0 : left / seg;
      final a = path[i - 1], b = path[i];
      out.add(LatLng(a.latitude + (b.latitude - a.latitude) * f, a.longitude + (b.longitude - a.longitude) * f));
      break;
    }
    return out;
  }

  static String _subtitle(RiderStation s) {
    final avail = s.hasSwap
        ? '${s.packsReady} ${s.packsReady == 1 ? 'pack' : 'packs'} ready'
        : '${s.chargersFree} chargers free';
    return '$avail · ${s.distanceLabel}';
  }
}

/// Rider pin artwork rendered to marker bitmaps (mirrors the stylised map's pins).
class _PinIcons {
  const _PinIcons({required this.best, required this.swap, required this.charge, required this.user});

  final BitmapDescriptor best;
  final BitmapDescriptor swap;
  final BitmapDescriptor charge;
  final BitmapDescriptor user;

  static final _cache = <(RiderTokens, double), Future<_PinIcons>>{};

  static Future<_PinIcons> load(RiderTokens r, double dpr) => _cache.putIfAbsent((r, dpr), () async {
    Future<BitmapDescriptor> icon(double size, BmsMarkerPainter p) =>
        BmsMarkerIcons.fromPainter(Size.square(size), p, pixelRatio: dpr);
    final icons = await Future.wait([
      icon(60, _paintBest),
      icon(40, (c, s) => _paintStation(c, s, r, charge: false)),
      icon(40, (c, s) => _paintStation(c, s, r, charge: true)),
      icon(44, _paintUser),
    ]);
    return _PinIcons(best: icons[0], swap: icons[1], charge: icons[2], user: icons[3]);
  });

  static final _shadow = Paint()
    ..color = const Color(0x2E0A0C0F)
    ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4);

  static void _paintBest(Canvas c, Size s) {
    final o = s.center(Offset.zero);
    c
      ..drawCircle(o, 26, Paint()..color = const Color(0x73C8F560))
      ..drawCircle(o.translate(0, 3), 17, _shadow)
      ..drawCircle(o, 17, Paint()..color = RiderColors.white)
      ..drawCircle(o, 13, Paint()..color = RiderColors.lime);
    _bolt(c, o, 11);
  }

  static void _paintStation(Canvas c, Size s, RiderTokens r, {required bool charge}) {
    final o = s.center(Offset.zero);
    c
      ..drawCircle(o.translate(0, 2), 16, _shadow)
      ..drawCircle(o, 16, Paint()..color = r.mkBg)
      ..drawRRect(
        RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: 20, height: 20), const Radius.circular(6)),
        Paint()..color = charge ? RiderColors.amber : RiderColors.lime,
      );
    charge ? _plug(c, o, 11) : _bolt(c, o, 11);
  }

  static void _paintUser(Canvas c, Size s) {
    final o = s.center(Offset.zero);
    c
      ..drawCircle(o, 22, Paint()..color = const Color(0x55C8F560))
      ..drawCircle(o, 8, Paint()..color = RiderColors.cabinetBar)
      ..drawCircle(o, 4, Paint()..color = RiderColors.white);
  }

  /// Draws a 24-unit icon path centred on [o] at [size] logical pixels.
  static void _glyph(Canvas c, Offset o, double size, Path path, Paint paint) {
    final k = size / 24;
    c
      ..save()
      ..translate(o.dx - size / 2, o.dy - size / 2)
      ..scale(k)
      ..drawPath(path, paint)
      ..restore();
  }

  static void _bolt(Canvas c, Offset o, double size) =>
      _glyph(c, o, size, SvgPathParser.parse(RiderIcons.bolt), Paint()..color = RiderColors.ink);

  /// `RiderIcons.plug` by hand: the stylised map's parser has no arc command.
  static void _plug(Canvas c, Offset o, double size) {
    final path = Path()
      ..moveTo(7, 3)
      ..lineTo(7, 8)
      ..moveTo(17, 3)
      ..lineTo(17, 8)
      ..moveTo(5, 8)
      ..lineTo(19, 8)
      ..lineTo(19, 11)
      ..arcToPoint(const Offset(5, 11), radius: const Radius.circular(7))
      ..close()
      ..moveTo(12, 18)
      ..lineTo(12, 21);
    _glyph(
      c,
      o,
      size,
      path,
      Paint()
        ..color = RiderColors.ink
        ..style = PaintingStyle.stroke
        ..strokeWidth =
            2.6 // 24-unit space, like BmsIcon
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
  }
}

/// Paints the ETA bubble ("6 min") as a marker: lime pill, ink text, soft
/// lime shadow, drawn a little to the right of its anchor on the route.
abstract final class _EtaBubble {
  static final _cache = <(String, String?, double), Future<BitmapDescriptor>>{};

  static Future<BitmapDescriptor> load(String label, String? font, double dpr) =>
      _cache.putIfAbsent((label, font, dpr), () {
        final tp = TextPainter(
          text: TextSpan(
            text: label,
            style: TextStyle(fontFamily: font, fontSize: 12, fontWeight: FontWeight.w800, color: RiderColors.ink),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        const gap = 14.0, padH = 10.0, padV = 5.0, shadow = 10.0;
        final pill = Size(tp.width + padH * 2, tp.height + padV * 2);
        final size = Size(gap + pill.width + shadow, pill.height + shadow * 2);
        return BmsMarkerIcons.fromPainter(size, (c, s) {
          final rect = RRect.fromRectAndRadius(
            Rect.fromLTWH(gap, shadow, pill.width, pill.height),
            const Radius.circular(12),
          );
          c
            ..drawRRect(
              rect.shift(const Offset(0, 4)),
              Paint()
                ..color = const Color(0x4D78AA00)
                ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
            )
            ..drawRRect(rect, Paint()..color = RiderColors.lime);
          tp.paint(c, const Offset(gap + padH, shadow + padV));
        }, pixelRatio: dpr);
      });
}

/// Google style JSON in the stylised map's palette, built from the same
/// [RiderTokens] so light and dark always match `KochiMap`.
String riderMapStyle(RiderTokens r) {
  String hex(Color c) => '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';
  String rule(String feature, String element, String styler) =>
      '{"featureType":"$feature","elementType":"$element","stylers":[$styler]}';
  String color(Color c) => '{"color":"${hex(c)}"}';
  const off = '{"visibility":"off"}';
  const bold = '{"weight":3}';
  return '[${[
    rule('all', 'geometry', color(r.map)),
    rule('all', 'labels.text.stroke', '${color(r.map)},$bold'),
    rule('all', 'labels.text.fill', color(r.areaLabel)),
    rule('landscape.man_made', 'geometry', color(r.block)),
    rule('landscape.natural', 'geometry', color(r.map)),
    // Only parks, the stadium and metro stations as places, like the design.
    for (final f in ['poi.business', 'poi.attraction', 'poi.government', 'poi.medical', 'poi.place_of_worship', 'poi.school']) rule(f, 'all', off),
    rule('poi', 'labels.icon', off),
    rule('poi.park', 'geometry', color(r.park)),
    rule('poi.sports_complex', 'geometry', color(r.park)),
    rule('poi.park', 'labels.text.fill', color(r.poiLabel)),
    rule('poi.sports_complex', 'labels.text.fill', color(r.poiLabel)),
    rule('administrative', 'geometry', off),
    rule('administrative.neighborhood', 'labels.text.fill', color(r.areaLabel)),
    rule('administrative.locality', 'labels.text.fill', color(r.areaLabel)),
    rule('road', 'geometry.fill', color(r.roadMajor)),
    rule('road', 'geometry.stroke', color(r.roadCase)),
    rule('road', 'labels.text.fill', color(r.roadLabel)),
    rule('road', 'labels.icon', off),
    rule('transit.line', 'all', off),
    rule('transit.station.bus', 'all', off),
    rule('transit.station.rail', 'labels.text.fill', color(r.metroLabel)),
    rule('water', 'geometry', color(r.water)),
    rule('water', 'labels.text.fill', color(r.waterLabel)),
  ].join(',')}]';
}
