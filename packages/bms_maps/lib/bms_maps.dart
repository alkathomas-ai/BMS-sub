/// Shared Google Maps building blocks for the BMS apps.
///
/// Only plumbing lives here: a chrome-free map widget, marker / polyline
/// value types, a controller wrapper, marker-icon rendering and the build-time
/// key check. Screens, colours, pin artwork, map styles, station models and
/// controls stay in each app. See docs/maps.md.
library;

export 'package:google_maps_flutter/google_maps_flutter.dart'
    show BitmapDescriptor, CameraPosition, LatLng, LatLngBounds, MapType;

export 'src/bms_map.dart';
export 'src/bms_map_controller.dart';
export 'src/directions.dart';
export 'src/map_types.dart';
export 'src/maps_config.dart';
export 'src/marker_icons.dart';
