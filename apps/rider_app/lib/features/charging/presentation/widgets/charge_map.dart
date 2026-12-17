import 'dart:async';

import 'package:bms_maps/bms_maps.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:flutter/material.dart';

import '../../../../core/config/maps_config.dart';
import '../../../../core/rider_tokens.dart';
import '../../../stations/presentation/widgets/stations_map.dart' show riderMapStyle;

/// A pin on the [ChargeMap]: a label pill over a plug circle, lime when a
/// charger is free there.
@immutable
class ChargeMapPin {
  const ChargeMapPin({
    required this.id,
    required this.position,
    required this.label,
    required this.available,
    this.selected = false,
    this.big = false,
    this.glow = false,
    this.onTap,
  });

  final String id;
  final LatLng position;
  final String label;
  final bool available;
  final bool selected;

  /// The larger pin of 13a2 / 13b (a single destination).
  final bool big;

  /// A soft lime halo under the pin ("you're here", 13a2).
  final bool glow;
  final VoidCallback? onTap;
}

/// The Google map of the charge flow (13a, 13a2, 13b), styled in the rider
/// map palette for light and dark. Draws [pins], the rider's position and an
/// optional dashed [route]; the camera frames [frame] (or the pins).
class ChargeMap extends StatefulWidget {
  const ChargeMap({
    super.key,
    required this.pins,
    this.route,
    this.user = riderDemoLocation,
    this.frame,
    this.focus,
    this.padding = EdgeInsets.zero,
    this.semanticLabel,
  });

  final List<ChargeMapPin> pins;
  final List<LatLng>? route;

  /// Where the rider is; null hides the dot.
  final LatLng? user;

  /// Points the camera keeps in view (defaults to the pins and the rider).
  final List<LatLng>? frame;

  /// When this changes the camera moves to it (the selected 13a row).
  final LatLng? focus;

  /// Space covered by the page's own chrome (top bar, sheet).
  final EdgeInsets padding;
  final String? semanticLabel;

  /// Turn-by-turn blue of the 13b route.
  static const routeBlue = Color(0xFF2F7BC4);

  @override
  State<ChargeMap> createState() => _ChargeMapState();
}

class _ChargeMapState extends State<ChargeMap> {
  BmsMapController? _map;
  final _icons = <_PinKey, (BitmapDescriptor, Offset)>{};
  BitmapDescriptor? _userIcon;
  BitmapDescriptor? _glowIcon;
  (RiderTokens, double, String?)? _loadedFor;

  List<LatLng> get _frame => widget.frame ?? [for (final p in widget.pins) p.position, ?widget.user, ...?widget.route];

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _loadIcons();
  }

  @override
  void didUpdateWidget(ChargeMap old) {
    super.didUpdateWidget(old);
    _loadIcons();
    final focus = widget.focus;
    if (focus != null && focus != old.focus) unawaited(_map?.moveTo(focus));
  }

  /// Renders any pin bitmaps not drawn yet for this theme / pixel ratio.
  void _loadIcons() {
    final r = context.rider;
    final t = context.bms;
    final dpr = MediaQuery.devicePixelRatioOf(context);
    final font = DefaultTextStyle.of(context).style.fontFamily;
    final env = (r, dpr, font);
    if (env != _loadedFor) {
      _loadedFor = env;
      _icons.clear();
      _userIcon = _glowIcon = null;
      unawaited(
        BmsMarkerIcons.fromPainter(
          const Size.square(44),
          _paintUser,
          pixelRatio: dpr,
        ).then((i) => _set(env, () => _userIcon = i)),
      );
      unawaited(
        BmsMarkerIcons.fromPainter(
          const Size.square(140),
          _paintGlow,
          pixelRatio: dpr,
        ).then((i) => _set(env, () => _glowIcon = i)),
      );
    }
    for (final p in widget.pins) {
      final key = _PinKey(p.label, p.available, p.selected, p.big);
      if (_icons.containsKey(key)) continue;
      final pin = _PinArt(key, t, font);
      unawaited(
        BmsMarkerIcons.fromPainter(
          pin.size,
          pin.paint,
          pixelRatio: dpr,
        ).then((i) => _set(env, () => _icons[key] = (i, pin.anchor))),
      );
    }
  }

  void _set((RiderTokens, double, String?) env, VoidCallback f) {
    if (mounted && env == _loadedFor) setState(f);
  }

  @override
  Widget build(BuildContext context) {
    final r = context.rider;
    final markers = <BmsMapMarker>[
      for (final p in widget.pins)
        if (p.glow && _glowIcon != null)
          BmsMapMarker(id: '${p.id}-glow', position: p.position, icon: _glowIcon, anchor: const Offset(0.5, 0.5)),
      if (widget.user case final u? when _userIcon != null)
        BmsMapMarker(id: 'me', position: u, icon: _userIcon, anchor: const Offset(0.5, 0.5), zIndex: 1),
      for (final p in widget.pins)
        if (_icons[_PinKey(p.label, p.available, p.selected, p.big)] case (final icon, final anchor))
          BmsMapMarker(
            id: p.id,
            position: p.position,
            icon: icon,
            anchor: anchor,
            zIndex: p.selected ? 3 : 2,
            consumeTapEvents: true,
            onTap: p.onTap,
          ),
    ];
    return Semantics(
      label: widget.semanticLabel,
      container: true,
      child: BmsMap(
        initialTarget: widget.focus ?? widget.pins.firstOrNull?.position ?? widget.user ?? riderDemoLocation,
        initialZoom: 14,
        style: riderMapStyle(r),
        padding: widget.padding,
        captureGestures: true,
        markers: markers,
        polylines: [
          if (widget.route case final route? when route.length > 1) ...[
            BmsMapPolyline(id: 'route-casing', points: route, color: const Color(0xCCFFFFFF), width: 9),
            BmsMapPolyline(id: 'route', points: route, color: ChargeMap.routeBlue, width: 5, dashed: true, zIndex: 1),
          ],
        ],
        onMapCreated: (c) {
          _map = c;
          // Let the platform view lay out before framing.
          Future<void>.delayed(const Duration(milliseconds: 250), () {
            if (mounted) unawaited(c.fitPoints(_frame, padding: 56, animate: false));
          });
        },
      ),
    );
  }

  static void _paintUser(Canvas c, Size s) {
    final o = s.center(Offset.zero);
    c
      ..drawCircle(o, 20, Paint()..color = const Color(0x332F7BC4))
      ..drawCircle(o, 9, Paint()..color = RiderColors.white)
      ..drawCircle(o, 6.5, Paint()..color = ChargeMap.routeBlue);
  }

  static void _paintGlow(Canvas c, Size s) {
    final o = s.center(Offset.zero);
    c.drawCircle(
      o,
      s.width / 2,
      Paint()
        ..shader = const RadialGradient(
          colors: [Color(0x73C8F560), Color(0x00C8F560)],
        ).createShader(Rect.fromCircle(center: o, radius: s.width / 2)),
    );
  }
}

@immutable
class _PinKey {
  const _PinKey(this.label, this.available, this.selected, this.big);
  final String label;
  final bool available;
  final bool selected;
  final bool big;

  @override
  bool operator ==(Object o) =>
      o is _PinKey && o.label == label && o.available == available && o.selected == selected && o.big == big;

  @override
  int get hashCode => Object.hash(label, available, selected, big);
}

/// The charge pin artwork, painted to a marker bitmap:
/// label pill, then the plug circle whose bottom sits on the position.
class _PinArt {
  _PinArt(this.key, this.t, String? font)
    : _text = TextPainter(
        text: TextSpan(
          text: key.label,
          style: TextStyle(
            fontFamily: font,
            fontSize: 11,
            fontWeight: FontWeight.w800,
            color: key.selected ? RiderColors.lime : t.text,
          ),
        ),
        textDirection: TextDirection.ltr,
        maxLines: 1,
      )..layout(maxWidth: 220);

  final _PinKey key;
  final BmsTokens t;
  final TextPainter _text;

  static const _margin = 8.0, _gap = 3.0, _padH = 8.0, _padV = 3.0;
  double get _circle => key.big ? 40 : 36;
  Size get _pill => Size(_text.width + _padH * 2, _text.height + _padV * 2);
  Size get size => Size(
    (_pill.width > _circle ? _pill.width : _circle) + _margin * 2,
    _margin + _pill.height + _gap + _circle + _margin,
  );

  /// The anchor (fractions of the bitmap) at the bottom of the circle.
  Offset get anchor => Offset(0.5, (size.height - _margin) / size.height);

  void paint(Canvas c, Size s) {
    final cx = s.width / 2;
    final shadow = Paint()
      ..color = const Color(0x2E000000)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3);
    // Label pill.
    final pill = RRect.fromRectAndRadius(
      Rect.fromLTWH(cx - _pill.width / 2, _margin, _pill.width, _pill.height),
      const Radius.circular(8),
    );
    c
      ..drawRRect(pill.shift(const Offset(0, 2)), shadow)
      ..drawRRect(pill, Paint()..color = key.selected ? RiderColors.ink : t.surf);
    _text.paint(c, Offset(cx - _text.width / 2, _margin + _padV));
    // Plug circle.
    final r = _circle / 2;
    final o = Offset(cx, _margin + _pill.height + _gap + r);
    c
      ..drawCircle(o.translate(0, 3), r, shadow)
      ..drawCircle(o, r, Paint()..color = t.surf);
    if (key.selected) {
      c.drawCircle(
        o,
        r - 1.5,
        Paint()
          ..color = t.accText
          ..style = PaintingStyle.stroke
          ..strokeWidth = 3,
      );
    }
    c.drawCircle(o, r - 3 - (key.selected ? 1.5 : 0), Paint()..color = key.available ? RiderColors.lime : t.surf2);
    _plug(c, o, _circle * 0.44, key.available ? RiderColors.ink : t.mute);
  }

  /// `RiderIcons.plug` (24-unit stroke icon) drawn at [size] around [o].
  static void _plug(Canvas c, Offset o, double size, Color color) {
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
    final k = size / 24;
    c
      ..save()
      ..translate(o.dx - size / 2, o.dy - size / 2)
      ..scale(k)
      ..drawPath(
        path,
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      )
      ..restore();
  }
}
