import 'package:bms_maps/bms_maps.dart';

/// True when this build was given a Google Maps key, either the Station-only
/// `STATION_GOOGLE_MAPS_API_KEY` or the shared `GOOGLE_MAPS_API_KEY`
/// (normally from the git-ignored `config/env/<env>.local.json`).
///
/// `android/app/build.gradle.kts` resolves the same two names, in the same
/// order, into the manifest, so Dart and Android always agree. Without a key
/// the fleet card keeps a painted map.
const stationGoogleMapsEnabled =
    String.fromEnvironment('STATION_GOOGLE_MAPS_API_KEY') != '' || BmsMapsConfig.sharedKeyPresent;
