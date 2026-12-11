/// Build-time Google Maps configuration.
///
/// The API key itself never lives in Dart or in git. It is passed as a
/// dart-define (normally from the git-ignored `config/env/<env>.local.json`)
/// and each app's Android Gradle build copies it into the manifest
/// (`com.google.android.geo.API_KEY`). Dart only needs to know *whether* a key
/// was supplied, so an app can fall back to its own non-Google map instead of
/// opening a map view that the Maps SDK would refuse to start.
///
/// Every app may use its own key: Gradle and Dart both look for
/// `<APP>_GOOGLE_MAPS_API_KEY` first (for example `RIDER_GOOGLE_MAPS_API_KEY`)
/// and then the shared [sharedKeyName]. The per-app check has to be a `const`
/// in the app itself, because `String.fromEnvironment` only accepts literal
/// names:
///
/// ```dart
/// const mapsEnabled =
///     String.fromEnvironment('RIDER_GOOGLE_MAPS_API_KEY') != '' || BmsMapsConfig.sharedKeyPresent;
/// ```
abstract final class BmsMapsConfig {
  /// The dart-define every app falls back to when it has no key of its own.
  static const sharedKeyName = 'GOOGLE_MAPS_API_KEY';

  /// True when [sharedKeyName] was supplied at build time. The comparison is a
  /// compile-time constant, so only the boolean ends up in the Dart binary.
  static const sharedKeyPresent = String.fromEnvironment(sharedKeyName) != '';
}
