import 'package:bms_auth/bms_auth.dart';
import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_network/bms_network.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:get_it/get_it.dart';

import '../core/mock/mock_control.dart';
import '../core/mock/rider_mock_store.dart';
import '../features/account/data/mock_rider_profile_repository.dart';
import '../features/account/data/remote_rider_profile_repository.dart';
import '../features/account/domain/rider_profile_repository.dart';
import '../features/activity/data/mock_activity_repository.dart';
import '../features/activity/data/remote_activity_repository.dart';
import '../features/activity/domain/activity_repository.dart';
import '../features/charging/data/mock_charging_repository.dart';
import '../features/charging/data/remote_charging_repository.dart';
import '../features/charging/domain/charging_repository.dart';
import '../features/stations/data/mock_rider_station_repository.dart';
import '../features/stations/data/remote_rider_station_repository.dart';
import '../features/stations/domain/rider_station_repository.dart';
import '../features/support/data/mock_support_repository.dart';
import '../features/support/data/remote_support_repository.dart';
import '../features/support/domain/support_repository.dart';
import '../features/swap/data/mock_swap_repository.dart';
import '../features/swap/data/remote_swap_repository.dart';
import '../features/swap/domain/swap_repository.dart';
import '../features/wallet/data/mock_wallet_repository.dart';
import '../features/wallet/data/remote_wallet_repository.dart';
import '../features/wallet/domain/wallet_repository.dart';

/// Global service locator for the app.
final GetIt di = GetIt.instance;

const riderAppId = 'rider_app';
const riderRoles = {UserRole.rider};

/// Registers shared services (env, storage, auth, appearance, realtime) and the
/// rider-only repositories. Tests pass a fresh [GetIt] with
/// `inMemoryStorage: true, mockLatency: Duration.zero`.
Future<void> configureDependencies({
  GetIt? getIt,
  AppEnvironment? env,
  bool inMemoryStorage = false,
  Duration mockLatency = const Duration(milliseconds: 450),
  RiderMockOptions mockOptions = const RiderMockOptions(),
  Clock? clock,
  Duration telemetryTick = const Duration(seconds: 2),
}) async {
  final g = getIt ?? di;
  final environment = env ?? AppEnvironment.fromDefines();
  await BmsBootstrap.register(
    g,
    environment,
    BootstrapOptions(
      appId: riderAppId,
      allowedRoles: riderRoles,
      inMemoryStorage: inMemoryStorage,
      mockLatency: mockLatency,
      telemetryTick: telemetryTick,
    ),
  );
  if (environment.useMocks) {
    final store = RiderMockStore(clock: clock ?? g<Clock>(), options: mockOptions);
    final ctl = MockControl(latency: mockLatency);
    g
      ..registerSingleton<RiderMockStore>(store, dispose: (s) => s.dispose())
      ..registerSingleton<MockControl>(ctl)
      ..registerSingleton<RiderProfileRepository>(MockRiderProfileRepository(store, ctl))
      ..registerSingleton<RiderStationRepository>(MockRiderStationRepository(store, ctl))
      ..registerSingleton<ChargingRepository>(MockChargingRepository(store, ctl))
      ..registerSingleton<SwapRepository>(MockSwapRepository(store, ctl))
      ..registerSingleton<WalletRepository>(MockWalletRepository(store, ctl))
      ..registerSingleton<ActivityRepository>(MockActivityRepository(store, ctl))
      ..registerSingleton<SupportRepository>(MockSupportRepository(store, ctl));
  } else {
    final api = g<ApiClient>();
    g
      ..registerSingleton<RiderProfileRepository>(RemoteRiderProfileRepository(api))
      ..registerSingleton<RiderStationRepository>(RemoteRiderStationRepository(api))
      ..registerSingleton<ChargingRepository>(RemoteChargingRepository(api))
      ..registerSingleton<SwapRepository>(RemoteSwapRepository(api))
      ..registerSingleton<WalletRepository>(RemoteWalletRepository(api))
      ..registerSingleton<ActivityRepository>(RemoteActivityRepository(api))
      ..registerSingleton<SupportRepository>(RemoteSupportRepository(api));
  }
  if (clock != null) {
    g
      ..unregister<Clock>()
      ..registerSingleton<Clock>(clock);
  }
  await g<AuthCubit>().restore();
}
