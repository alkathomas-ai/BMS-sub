/// Compile-time feature flags (`--dart-define=SHOW_VAN_STOCK=true`).
abstract final class FeatureFlags {
  /// Adds the engineer's "Van stock" tab (SE 06) as the 2nd tab.
  static const bool showVanStock = bool.fromEnvironment('SHOW_VAN_STOCK');
}
