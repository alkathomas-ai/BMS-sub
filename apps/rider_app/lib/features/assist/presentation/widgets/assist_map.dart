import 'dart:async';

import 'package:bms_maps/bms_maps.dart';
import 'package:flutter/material.dart';

import '../../../../core/rider_tokens.dart';
import '../../../stations/presentation/widgets/stations_map.dart' show riderMapStyle;
import '../../domain/assist_models.dart';

/// The Google map of road assistance: the rider's spot and, once help is
/// coming, the engineer's van driving in.
class AssistMap extends StatefulWidget {
  const AssistMap({
    super.key,
    this.here = assistHere,
    this.van,
    this.padding = EdgeInsets.zero,
    this.interactive = false,
    this.semanticLabel,
  });

  /// Where the rider is.
  final LatLng here;

  /// Where the van is; null hides it.
  final LatLng? van;
  final EdgeInsets padding;
  final bool interactive;
  final String? semanticLabel;

  @override
  State<AssistMap> createState() => _AssistMapState();
}

class _AssistMapState extends State<AssistMap> {
  BmsMapController? _map;
  BitmapDescriptor? _me;
  BitmapDescriptor? _van;
  double? _loadedDpr;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final dpr = MediaQuery.devicePixelRatioOf(context);
    if (dpr == _loadedDpr) return;
    _loadedDpr = dpr;
    unawaited(
      BmsMarkerIcons.fromPainter(const Size.square(44), _paintMe, pixelRatio: dpr).then((i) {
        if (mounted) setState(() => _me = i);
      }),
    );
    unawaited(
      BmsMarkerIcons.fromPainter(const Size.square(44), _paintVan, pixelRatio: dpr).then((i) {
        if (mounted) setState(() => _van = i);
      }),
    );
  }

  @override
  void didUpdateWidget(AssistMap old) {
    super.didUpdateWidget(old);
    if ((widget.van != old.van && widget.van != null) || widget.here != old.here) _frame(animate: true);
  }

  void _frame({bool animate = false}) {
    final points = [widget.here, ?widget.van];
    unawaited(_map?.fitPoints(points, padding: 70, animate: animate));
  }

  @override
  Widget build(BuildContext context) {
    final r = context.rider;
    return Semantics(
      label: widget.semanticLabel,
      container: true,
      child: BmsMap(
        initialTarget: widget.here,
        initialZoom: 14,
        style: riderMapStyle(r),
        padding: widget.padding,
        captureGestures: widget.interactive,
        markers: [
          if (_me != null)
            BmsMapMarker(id: 'me', position: widget.here, icon: _me, anchor: const Offset(0.5, 0.5), zIndex: 1),
          if (_van != null && widget.van != null)
            BmsMapMarker(id: 'van', position: widget.van!, icon: _van, anchor: const Offset(0.5, 0.5), zIndex: 2),
        ],
        polylines: [
          if (widget.van != null) ...[
            BmsMapPolyline(
              id: 'van-route',
              points: [widget.van!, widget.here],
              color: RiderColors.lime,
              width: 4,
              dashed: true,
            ),
          ],
        ],
        onMapCreated: (c) {
          _map = c;
          Future<void>.delayed(const Duration(milliseconds: 250), () {
            if (mounted) _frame();
          });
        },
      ),
    );
  }

  static void _paintMe(Canvas c, Size s) {
    final o = s.center(Offset.zero);
    c
      ..drawCircle(o, 20, Paint()..color = const Color(0x332F7BC4))
      ..drawCircle(o, 9, Paint()..color = RiderColors.white)
      ..drawCircle(o, 6.5, Paint()..color = const Color(0xFF2F7BC4));
  }

  static void _paintVan(Canvas c, Size s) {
    final o = s.center(Offset.zero);
    final box = RRect.fromRectAndRadius(Rect.fromCenter(center: o, width: 36, height: 36), const Radius.circular(12));
    c
      ..drawRRect(box.shift(const Offset(0, 2)), Paint()..color = const Color(0x40000000))
      ..drawRRect(box, Paint()..color = RiderColors.lime);
    final p = Paint()
      ..color = RiderColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    // A van: body, cab, wheels (scaled from a 24-unit icon).
    const k = 20 / 24;
    c
      ..save()
      ..translate(o.dx - 10, o.dy - 10)
      ..scale(k)
      ..drawPath(
        Path()
          ..moveTo(2, 7)
          ..lineTo(13, 7)
          ..lineTo(13, 16)
          ..lineTo(2, 16)
          ..close()
          ..moveTo(13, 10)
          ..lineTo(18, 10)
          ..lineTo(22, 13)
          ..lineTo(22, 16)
          ..lineTo(13, 16),
        p,
      )
      ..drawCircle(const Offset(6, 18), 2, p)
      ..drawCircle(const Offset(18, 18), 2, p)
      ..restore();
  }
}
