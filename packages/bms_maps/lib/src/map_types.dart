import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

/// A pin on a [BmsMap]. Purely data: the app decides what it looks like
/// through [icon] (see `BmsMarkerIcons`) and what a tap does.
@immutable
class BmsMapMarker {
  const BmsMapMarker({
    required this.id,
    required this.position,
    this.icon,
    this.anchor = const Offset(0.5, 1),
    this.title,
    this.snippet,
    this.zIndex = 0,
    this.onTap,
    this.consumeTapEvents = false,
    this.flat = false,
    this.visible = true,
  });

  /// Stable id; also used with `BmsMapController.showInfo`.
  final String id;
  final LatLng position;

  /// `null` uses the platform's default red pin.
  final BitmapDescriptor? icon;

  /// Point of the icon placed on [position], as a fraction of its size
  /// (`(0.5, 0.5)` for round markers, `(0.5, 1)` for drop pins).
  final Offset anchor;

  /// Info-window text; no info window when [title] is null.
  final String? title;
  final String? snippet;
  final int zIndex;
  final VoidCallback? onTap;

  /// True stops the map from centring on the marker / opening its info window.
  final bool consumeTapEvents;
  final bool flat;
  final bool visible;

  Marker toMarker() => Marker(
    markerId: MarkerId(id),
    position: position,
    icon: icon ?? BitmapDescriptor.defaultMarker,
    anchor: anchor,
    infoWindow: title == null ? InfoWindow.noText : InfoWindow(title: title, snippet: snippet),
    zIndexInt: zIndex,
    onTap: onTap,
    consumeTapEvents: consumeTapEvents,
    flat: flat,
    visible: visible,
  );
}

/// A line on a [BmsMap] (a route, a geofence edge, …).
@immutable
class BmsMapPolyline {
  const BmsMapPolyline({
    required this.id,
    required this.points,
    required this.color,
    this.width = 5,
    this.dashed = false,
    this.geodesic = false,
    this.zIndex = 0,
    this.onTap,
  });

  final String id;
  final List<LatLng> points;
  final Color color;

  /// Logical pixels.
  final int width;

  /// Dashed lines suit "as the crow flies" links that are not real roads.
  final bool dashed;
  final bool geodesic;
  final int zIndex;
  final VoidCallback? onTap;

  Polyline toPolyline() => Polyline(
    polylineId: PolylineId(id),
    points: points,
    color: color,
    width: width,
    patterns: dashed ? [PatternItem.dash(18), PatternItem.gap(10)] : const [],
    startCap: Cap.roundCap,
    endCap: Cap.roundCap,
    jointType: JointType.round,
    geodesic: geodesic,
    zIndex: zIndex,
    consumeTapEvents: onTap != null,
    onTap: onTap,
  );
}

/// Smallest [LatLngBounds] containing every point. Throws on an empty list.
LatLngBounds boundsOf(Iterable<LatLng> points) {
  final it = points.iterator;
  if (!it.moveNext()) throw ArgumentError.value(points, 'points', 'must not be empty');
  var s = it.current.latitude, n = s;
  var w = it.current.longitude, e = w;
  while (it.moveNext()) {
    final p = it.current;
    if (p.latitude < s) s = p.latitude;
    if (p.latitude > n) n = p.latitude;
    if (p.longitude < w) w = p.longitude;
    if (p.longitude > e) e = p.longitude;
  }
  return LatLngBounds(southwest: LatLng(s, w), northeast: LatLng(n, e));
}
