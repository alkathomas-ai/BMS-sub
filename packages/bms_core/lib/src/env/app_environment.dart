/// Deployment stage.
enum BmsStage { dev, staging, prod }

/// Environment configuration injected at build time with
/// `--dart-define-from-file=config/env/<stage>.json`.
///
/// No secrets or production URLs are hard-coded here: every value comes from
/// the define file (which is environment specific and kept out of source for
/// staging/prod).
class AppEnvironment {
  const AppEnvironment({
    required this.stage,
    required this.apiBaseUrl,
    required this.realtimeUrl,
    required this.useMocks,
    required this.logLevel,
  });

  /// Reads compile-time defines. Defaults to a safe local dev setup that uses
  /// mock repositories.
  factory AppEnvironment.fromDefines() {
    const env = String.fromEnvironment('BMS_ENV', defaultValue: 'dev');
    const api = String.fromEnvironment('BMS_API_BASE_URL');
    const rt = String.fromEnvironment('BMS_REALTIME_URL');
    const mocks = String.fromEnvironment('BMS_USE_MOCKS', defaultValue: 'true');
    const log = String.fromEnvironment('BMS_LOG_LEVEL', defaultValue: 'debug');
    return AppEnvironment(
      stage: BmsStage.values.firstWhere((s) => s.name == env, orElse: () => BmsStage.dev),
      apiBaseUrl: api,
      realtimeUrl: rt,
      // Without an API URL there is nothing to talk to, so fall back to mocks.
      useMocks: mocks == 'true' || api.isEmpty,
      logLevel: log,
    );
  }

  final BmsStage stage;
  final String apiBaseUrl;
  final String realtimeUrl;
  final bool useMocks;
  final String logLevel;

  bool get isProd => stage == BmsStage.prod;

  @override
  String toString() => 'AppEnvironment(${stage.name}, mocks=$useMocks, api=${apiBaseUrl.isEmpty ? '-' : apiBaseUrl})';
}
