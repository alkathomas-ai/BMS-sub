import 'package:bms_auth/bms_auth.dart';
import 'package:bms_core/bms_core.dart';
import 'package:bms_maps/bms_maps.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:rider_app/app/app.dart';
import 'package:rider_app/app/di.dart';
import 'package:rider_app/core/mock/rider_mock_store.dart';

/// Mock environment (no API URL → mocks).
const testEnv = AppEnvironment(stage: BmsStage.dev, apiBaseUrl: '', realtimeUrl: '', useMocks: true, logLevel: 'error');

/// Rider demo account (6-digit code).
const arjunPhone = '9847012345';
const arjunCode = '123456';

/// Station Manager demo number — must be refused by the rider app.
const snehaPhone = '9847010000';
const staffCode = '1234';

/// Fresh GetIt with zero-latency mocks. [duesInr] defaults to 0 (happy path).
Future<GetIt> makeDi({double duesInr = 0, Clock? clock, bool signedIn = true}) async {
  final g = GetIt.asNewInstance();
  await configureDependencies(
    getIt: g,
    env: testEnv,
    inMemoryStorage: true,
    mockLatency: Duration.zero,
    mockOptions: RiderMockOptions(duesInr: duesInr, chargingTick: Duration.zero),
    clock: clock,
    telemetryTick: const Duration(hours: 1),
  );
  // The simulated realtime client connects after 300 ms; let it finish before
  // a test can reset DI.
  await Future<void>.delayed(const Duration(milliseconds: 350));
  if (signedIn) await signInArjun(g);
  return g;
}

Future<void> signInArjun(GetIt g) => g<AuthCubit>().signedIn(
  Session(
    user: DemoAccounts.arjun.user,
    accessToken: 'test-access',
    refreshToken: 'test-refresh',
    expiresAt: DateTime.now().add(const Duration(hours: 1)),
  ),
);

/// Pumps the app on a 390×844 phone with animations disabled (looping
/// artifact animations stop so frames settle).
Future<void> pumpRiderApp(WidgetTester tester, GetIt g, {String? initialLocation}) async {
  tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
  addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
  tester.view.physicalSize = const Size(390 * 3, 844 * 3);
  tester.view.devicePixelRatio = 3;
  addTearDown(tester.view.reset);
  // The native Google map can't run in widget tests: draw an empty box.
  BmsMap.debugMapBuilder = (_) => const SizedBox.expand();
  addTearDown(() => BmsMap.debugMapBuilder = null);
  await tester.pumpWidget(RiderApp(getIt: g, initialLocation: initialLocation));
  await settle(tester);
}

/// Pumps frames in small steps so mock futures/streams and entry animations run.
Future<void> settle(WidgetTester tester, [Duration d = const Duration(milliseconds: 1500)]) async {
  const step = Duration(milliseconds: 100);
  for (var t = Duration.zero; t < d; t += step) {
    await tester.pump(step);
  }
}

/// Scrolls [finder] into view (first scrollable) and taps it.
Future<void> tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await settle(tester);
}

/// Current router path (without query).
String currentPath(WidgetTester tester) =>
    GoRouter.of(tester.element(find.byType(Navigator).last)).routeInformationProvider.value.uri.path;
