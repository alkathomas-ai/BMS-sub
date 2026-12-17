import 'package:bms_maps/bms_maps.dart';

import '../../features/stations/domain/station_models.dart';

// Every rider map is a Google map. The key is never committed: pass the
// git-ignored config/env/<env>.local.json with --dart-define-from-file, and
// android/app/build.gradle.kts puts its RIDER_GOOGLE_MAPS_API_KEY or
// GOOGLE_MAPS_API_KEY into the manifest. Without a key the maps stay blank.

/// Where the rider is on the Google map. A fixed demo position (Town Hall,
/// Ernakulam North) until device location is wired in.
const riderDemoLocation = LatLng(9.9918, 76.2885);

/// Road path from [riderDemoLocation] to the recommended mock station
/// (Town Hall → Banerji Road → Kaloor junction → Stadium Link Road). Real
/// road routes need the
/// Directions API; until then other stations get a straight line.
const _demoRoutes = <String, List<LatLng>>{
  'kaloor-hub': [
    riderDemoLocation,
    LatLng(9.9921, 76.2903),
    LatLng(9.9930, 76.2925),
    LatLng(9.9946, 76.2946),
    LatLng(9.9958, 76.2968),
    LatLng(9.9968, 76.2988),
    LatLng(9.9975, 76.3005),
  ],
};

/// Route drawn from the rider to [station] on the Google map.
List<LatLng> routeToStation(RiderStation station) =>
    _demoRoutes[station.id] ?? [riderDemoLocation, LatLng(station.lat!, station.lng!)];

/// The station's spot on the Google map (null without coordinates). Kept out
/// of the domain model so it doesn't depend on the maps plugin.
extension RiderStationPosition on RiderStation {
  LatLng? get position => hasLocation ? LatLng(lat!, lng!) : null;
}
