import 'package:flutter/foundation.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

/// How the route should be planned in the maps app.
enum BmsTravelMode {
  twoWheeler('two-wheeler'),
  driving('driving'),
  walking('walking')
  ;

  const BmsTravelMode(this.value);
  final String value;
}

/// Opens turn-by-turn directions in Google Maps.
///
/// Uses a universal Google Maps URL, so it opens the Google Maps app when it
/// is installed and falls back to the browser otherwise (for example on
/// phones without Google Play services). No API key is involved.
abstract final class BmsDirections {
  /// Directions URL to [destination] (or to [query] when there are no
  /// coordinates), optionally through [waypoints].
  static Uri uri({
    LatLng? destination,
    String? query,
    List<LatLng> waypoints = const [],
    BmsTravelMode mode = BmsTravelMode.twoWheeler,
  }) {
    assert(destination != null || (query != null && query.isNotEmpty), 'Need a destination or a query');
    String point(LatLng p) => '${p.latitude},${p.longitude}';
    return Uri.https('www.google.com', '/maps/dir/', {
      'api': '1',
      'destination': destination != null ? point(destination) : query!,
      if (waypoints.isNotEmpty) 'waypoints': waypoints.map(point).join('|'),
      'travelmode': mode.value,
    });
  }

  /// Opens [uri] outside the app. Returns false when nothing could open it.
  static Future<bool> open({
    LatLng? destination,
    String? query,
    List<LatLng> waypoints = const [],
    BmsTravelMode mode = BmsTravelMode.twoWheeler,
  }) async {
    final target = uri(destination: destination, query: query, waypoints: waypoints, mode: mode);
    try {
      return await launcher(target);
    } on Exception {
      return false;
    }
  }

  /// Tests only: replaces the platform launcher.
  @visibleForTesting
  static Future<bool> Function(Uri uri) launcher = _launch;

  static Future<bool> _launch(Uri uri) => launchUrl(uri, mode: LaunchMode.externalApplication);
}
