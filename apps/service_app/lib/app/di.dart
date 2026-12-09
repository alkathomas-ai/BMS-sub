import 'package:bms_auth/bms_auth.dart';
import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../features/onboarding/data/onboarding_repository.dart';
import '../features/se_van_stock/data/van_stock_repository.dart';

/// Service locator used by the app. Tests may point it at a fresh instance
/// through [configureDependencies].
GetIt di = GetIt.instance;

const serviceAppId = 'service_app';
const serviceRoles = {UserRole.serviceManager, UserRole.serviceEngineer};

/// Registers shared services ([BmsBootstrap]) plus app-only repositories,
/// then restores the persisted session.
Future<void> configureDependencies({
  GetIt? getIt,
  AppEnvironment? environment,
  bool inMemoryStorage = false,
  Duration mockLatency = const Duration(milliseconds: 350),
  double scenarioPace = 1.0,
  Duration telemetryTick = const Duration(seconds: 2),
}) async {
  final g = getIt ?? GetIt.instance;
  di = g;
  await BmsBootstrap.register(
    g,
    environment ?? AppEnvironment.fromDefines(),
    BootstrapOptions(
      appId: serviceAppId,
      allowedRoles: serviceRoles,
      scenario: ScenarioApp.service,
      seedStage: SeedStage.issueReported,
      inMemoryStorage: inMemoryStorage,
      mockLatency: mockLatency,
      scenarioPace: scenarioPace,
      telemetryTick: telemetryTick,
    ),
  );

  // The Service designs default to the light palette.
  if (g<KeyValueStore>().getString('$serviceAppId.appearance') == null) {
    await g<AppearanceCubit>().set(ThemeMode.light);
  }

  // App-only data the shared backend does not model yet: station onboarding
  // and the engineer's van stock.
  g
    ..registerSingleton<OnboardingRepository>(
      InMemoryOnboardingRepository(clock: g<Clock>(), pace: scenarioPace),
      dispose: (r) => r.dispose(),
    )
    ..registerSingleton<VanStockRepository>(InMemoryVanStockRepository(), dispose: (r) => r.dispose());

  await g<AuthCubit>().restore();
}
