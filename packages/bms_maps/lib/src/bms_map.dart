import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/widgets.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';

import 'bms_map_controller.dart';
import 'map_types.dart';

/// A Google map with neutral defaults and no chrome of its own.
///
/// It deliberately draws no buttons, search, cards or theme: the platform's
/// zoom controls, toolbar and my-location button are off by default, so each
/// app overlays its own controls (in a `Stack`) and passes its own [style]
/// JSON. Only create it when the app has a Maps key (see `BmsMapsConfig`);
/// without one the Android SDK refuses to start the view.
class BmsMap extends StatelessWidget {
  const BmsMap({
    super.key,
    required this.initialTarget,
    this.initialZoom = 14,
    this.markers = const [],
    this.polylines = const [],
    this.style,
    this.padding = EdgeInsets.zero,
    this.onMapCreated,
    this.onTap,
    this.onCameraIdle,
    this.onCameraMove,
    this.captureGestures = false,
    this.interactive = true,
    this.rotateGestures = false,
    this.tiltGestures = false,
    this.showBuildings = true,
    this.showMyLocation = false,
    this.minZoom,
    this.maxZoom,
    this.liteMode = false,
  });

  final LatLng initialTarget;
  final double initialZoom;
  final List<BmsMapMarker> markers;
  final List<BmsMapPolyline> polylines;

  /// Google map style JSON (https://mapstyle.withgoogle.com). Apps usually
  /// pass a different one for light and dark themes.
  final String? style;

  /// Keeps overlaid app UI from hiding the camera target / Google logo.
  final EdgeInsets padding;
  final ValueChanged<BmsMapController>? onMapCreated;
  final ValueChanged<LatLng>? onTap;
  final VoidCallback? onCameraIdle;

  /// Camera centre while the map moves (location pickers with a centre pin).
  final ValueChanged<LatLng>? onCameraMove;

  /// True claims every drag/pinch that starts on the map, which a map inside
  /// a scroll view needs in order to pan. False (default) lets an enclosing
  /// scroll view keep vertical drags; taps still reach the markers.
  final bool captureGestures;

  /// False turns off panning and zooming (a static preview).
  final bool interactive;
  final bool rotateGestures;
  final bool tiltGestures;
  final bool showBuildings;

  /// Shows the platform blue dot. Needs the location permission, which the
  /// app must request itself; the platform button stays hidden.
  final bool showMyLocation;
  final double? minZoom;
  final double? maxZoom;

  /// Android lite mode: a cheap bitmap map for lists. Ignores gestures.
  final bool liteMode;

  @visibleForTesting
  Set<Marker> get googleMarkers => {for (final m in markers) m.toMarker()};

  @visibleForTesting
  Set<Polyline> get googlePolylines => {for (final p in polylines) p.toPolyline()};

  /// Tests only: replaces the native map view (which cannot run in widget
  /// tests) with whatever this returns. Reset it to null in `tearDown`.
  @visibleForTesting
  static Widget Function(BmsMap map)? debugMapBuilder;

  static const _eager = <Factory<OneSequenceGestureRecognizer>>{
    Factory<OneSequenceGestureRecognizer>(EagerGestureRecognizer.new),
  };

  @override
  Widget build(BuildContext context) {
    final w = this;
    final override = debugMapBuilder;
    if (override != null) return override(w);
    return GoogleMap(
      initialCameraPosition: CameraPosition(target: w.initialTarget, zoom: w.initialZoom),
      style: w.style,
      markers: w.googleMarkers,
      polylines: w.googlePolylines,
      padding: w.padding,
      onMapCreated: w.onMapCreated == null ? null : (c) => w.onMapCreated!(BmsMapController(c)),
      onTap: w.onTap,
      onCameraIdle: w.onCameraIdle,
      onCameraMove: w.onCameraMove == null ? null : (p) => w.onCameraMove!(p.target),
      gestureRecognizers: w.captureGestures ? _eager : const {},
      scrollGesturesEnabled: w.interactive,
      zoomGesturesEnabled: w.interactive,
      rotateGesturesEnabled: w.interactive && w.rotateGestures,
      tiltGesturesEnabled: w.interactive && w.tiltGestures,
      buildingsEnabled: w.showBuildings,
      myLocationEnabled: w.showMyLocation,
      minMaxZoomPreference: MinMaxZoomPreference(w.minZoom, w.maxZoom),
      liteModeEnabled: w.liteMode,
      // No platform chrome: apps draw their own controls.
      zoomControlsEnabled: false,
      mapToolbarEnabled: false,
      myLocationButtonEnabled: false,
      compassEnabled: false,
      indoorViewEnabled: false,
    );
  }
}
