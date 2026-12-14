import 'package:bms_auth/bms_auth.dart';
import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:station_manager/app/app.dart';
import 'package:station_manager/app/di.dart';

/// Mock environment (no API URL → mocks).
const testEnv = AppEnvironment(stage: BmsStage.dev, apiBaseUrl: '', realtimeUrl: '', useMocks: true, logLevel: 'error');

const snehaPhone = '+919847011111';
const riyaPhone = '+919847011234';
const demoCode = '4444';

/// Riya (Service Engineer) keeps the other staff code.
const riyaCode = '4821';

/// Fresh GetIt + zero-latency mock backend with the scenario director paused
/// at pace 0 (steps fire immediately as time advances).
Future<void> setUpDi({double scenarioPace = 0}) async {
  await GetIt.I.reset();
  await configureDependencies(
    testEnv,
    inMemoryStorage: true,
    mockLatency: Duration.zero,
    scenarioPace: scenarioPace,
    telemetryTick: const Duration(hours: 1),
  );
  // Let the simulated realtime client finish connecting (300 ms) so it is
  // never torn down mid-connect.
  await Future<void>.delayed(const Duration(milliseconds: 350));
}

/// Signs Sneha in directly (no OTP round-trip).
Future<void> signInSneha() => GetIt.I<AuthCubit>().signedIn(
  Session(
    user: People.sneha,
    accessToken: 'test-access',
    refreshToken: 'test-refresh',
    expiresAt: DateTime.now().add(const Duration(hours: 1)),
  ),
);

AppUser get currentUser => GetIt.I<AuthCubit>().state.user!;

/// Pumps the app with animations disabled (infinite pulses stop).
Future<void> pumpApp(WidgetTester tester, {String initialLocation = '/stations'}) async {
  tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  tester.view.physicalSize = const Size(480 * 3, 1000 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(StationManagerApp(initialLocation: initialLocation));
  await settle(tester);
}

/// Pumps frames for [d] in small steps (mock streams and timers advance).
Future<void> settle(WidgetTester tester, [Duration d = const Duration(milliseconds: 800)]) async {
  const step = Duration(milliseconds: 100);
  for (var t = Duration.zero; t < d; t += step) {
    await tester.pump(step);
  }
}

/// Tears down DI (stops realtime timers and the scenario director).
Future<void> tearDownDi() => GetIt.I.reset();

/// Keeps [AppearanceCubit] referenced for tests that flip the theme.
AppearanceCubit get appearance => GetIt.I<AppearanceCubit>();
