import 'package:bms_core/bms_core.dart';

/// HTTP configuration derived from [AppEnvironment].
class ApiConfig {
  const ApiConfig({
    required this.baseUrl,
    this.connectTimeout = const Duration(seconds: 10),
    this.receiveTimeout = const Duration(seconds: 20),
    this.appId = 'bms',
  });

  factory ApiConfig.fromEnvironment(AppEnvironment env, {required String appId}) =>
      ApiConfig(baseUrl: env.apiBaseUrl, appId: appId);

  final String baseUrl;
  final Duration connectTimeout;
  final Duration receiveTimeout;

  /// Sent as `X-BMS-App` so the backend can tell which client called it.
  final String appId;
}
