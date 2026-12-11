import 'dart:math' as math;

import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'map_types.dart';

/// Thin, app-agnostic helpers over [GoogleMapController]. Handed out by
/// `BmsMap.onMapCreated`; [raw] is there for anything not wrapped here.
class BmsMapController {
  BmsMapController(this.raw);

  final GoogleMapController raw;

  /// Moves the camera to [target], optionally changing the zoom level.
  Future<void> moveTo(LatLng target, {double? zoom, bool animate = true}) => _go(
    zoom == null ? CameraUpdate.newLatLng(target) : CameraUpdate.newLatLngZoom(target, zoom),
    animate,
  );

  /// Zooms to an absolute level (2 = world … 21 = building).
  Future<void> zoomTo(double zoom, {bool animate = true}) => _go(CameraUpdate.zoomTo(zoom), animate);

  /// Zooms in (positive) or out (negative) by [delta] levels.
  Future<void> zoomBy(double delta, {bool animate = true}) => _go(CameraUpdate.zoomBy(delta), animate);

  /// Frames every point, keeping [padding] logical pixels clear on each side.
  /// A single point is centred at [singlePointZoom].
  Future<void> fitPoints(
    Iterable<LatLng> points, {
    double padding = 48,
    double singlePointZoom = 15,
    bool animate = true,
  }) {
    final list = points.toList();
    if (list.isEmpty) return Future.value();
    if (list.length == 1) return moveTo(list.first, zoom: singlePointZoom, animate: animate);
    return _go(CameraUpdate.newLatLngBounds(boundsOf(list), padding), animate);
  }

  Future<double> zoomLevel() => raw.getZoomLevel();

  Future<void> showInfo(String markerId) => raw.showMarkerInfoWindow(MarkerId(markerId));
  Future<void> hideInfo(String markerId) => raw.hideMarkerInfoWindow(MarkerId(markerId));

  Future<void> _go(CameraUpdate u, bool animate) => animate ? raw.animateCamera(u) : raw.moveCamera(u);

  /// Google zoom level for a relative [scale] around [base]
  /// (`scale` 2 = one level closer, 0.5 = one level further).
  static double zoomForScale(double base, double scale) => base + math.log(scale) / math.ln2;
}
