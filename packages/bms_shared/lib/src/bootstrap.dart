import 'dart:async';

import 'package:bms_auth/bms_auth.dart';
import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_network/bms_network.dart';
import 'package:bms_realtime/bms_realtime.dart';
import 'package:get_it/get_it.dart';

import 'data/mock/fixtures.dart';
import 'data/mock/mock_backend.dart';
import 'data/mock/scenario_director.dart';
import 'data/remote/remote_repositories.dart';
import 'domain/repositories.dart';
import 'presentation/appearance_cubit.dart';

/// Per-app knobs for [BmsBootstrap.register].
class BootstrapOptions {
  const BootstrapOptions({
    required this.appId,
    required this.allowedRoles,
    this.scenario,
    this.seedStage = SeedStage.beforeReport,
    this.inMemoryStorage = false,
    this.mockLatency = const Duration(milliseconds: 350),
    this.scenarioPace = 1.0,
    this.telemetryTick = const Duration(seconds: 2),
  });

  /// Sent as `X-BMS-App` and used for storage keys.
  final String appId;

  /// Roles this app accepts at sign-in.
  final Set<UserRole> allowedRoles;

  /// Mock mode only: which counterparts to simulate (null = none).
  final ScenarioApp? scenario;
  final SeedStage seedStage;

  /// Tests: no platform channels.
  final bool inMemoryStorage;
  final Duration mockLatency;
  final double scenarioPace;
  final Duration telemetryTick;
}

/// Registers the shared services every BMS app needs in [GetIt]:
/// environment, storage, auth, appearance, realtime and the operations
/// repositories (mock backend or REST, chosen by `BMS_USE_MOCKS`).
///
/// Apps add their own feature cubits / app-only repositories on top.
abstract final class BmsBootstrap {
  static Future<void> register(GetIt di, AppEnvironment env, BootstrapOptions o) async {
    final log = BmsLogger.forLevel(o.appId, env.logLevel);
    di
      ..registerSingleton<AppEnvironment>(env)
      ..registerSingleton<BmsLogger>(log)
      ..registerSingleton<Clock>(const SystemClock());

    final KeyValueStore kv = o.inMemoryStorage ? InMemoryKeyValueStore() : await SharedPrefsKeyValueStore.create();
    final SecureStore secure = o.inMemoryStorage ? InMemorySecureStore() : FlutterSecureStore();
    di
      ..registerSingleton<KeyValueStore>(kv)
      ..registerSingleton<SecureStore>(secure)
      ..registerSingleton<JsonCacheStore>(JsonCacheStore(kv))
      ..registerSingleton<AppearanceCubit>(AppearanceCubit(kv, key: '${o.appId}.appearance'));

    // AuthCubit is the token provider for ApiClient, and ApiClient backs the
    // remote AuthRepository; a lazy provider breaks the cycle.
    final tokens = _LazyTokens(() => di<AuthCubit>());
    final api = ApiClient(
      config: ApiConfig.fromEnvironment(env, appId: o.appId),
      tokens: tokens,
      logger: log,
    );
    di.registerSingleton<ApiClient>(api);

    final AuthRepository authRepo = env.useMocks ? MockAuthRepository() : RemoteAuthRepository(api);
    final auth = AuthCubit(
      repository: authRepo,
      store: SessionStore(secure, key: '${o.appId}.session'),
      allowedRoles: o.allowedRoles,
    );
    di
      ..registerSingleton<AuthRepository>(authRepo)
      ..registerSingleton<AuthCubit>(auth);

    if (env.useMocks) {
      _registerMocks(di, o, auth);
    } else {
      _registerRemote(di, api, auth);
    }
    log.info('Bootstrapped $env');
  }

  static void _registerMocks(GetIt di, BootstrapOptions o, AuthCubit auth) {
    final backend = BmsMockBackend(stage: o.seedStage, latency: o.mockLatency);
    di.registerSingleton<BmsMockBackend>(backend, dispose: (b) => b.dispose());
    _registerRepos(
      di,
      stations: backend,
      alerts: backend,
      issues: backend,
      workOrders: backend,
      messages: backend,
      engineers: backend,
      inventory: backend,
      notifications: backend,
    );

    // Backend sees who is signed in (role-based visibility + actor).
    backend.currentUser = auth.state.user;
    auth.stream.listen((s) => backend.currentUser = s.user);

    if (o.scenario != null) {
      final director = ScenarioDirector(backend, o.scenario!, pace: o.scenarioPace)..start();
      di.registerSingleton<ScenarioDirector>(director, dispose: (d) => d.stop());
    }

    // Simulated telemetry for every occupied bay that is charging or hot;
    // readings are written back into the backend so screens agree.
    final packs = [
      for (final s in backend.stationsSnapshot.where((s) => s.isOnline))
        for (final c in s.cabinets)
          for (final b in c.bays)
            if (b.pack != null && (b.state == BayState.charging || b.state == BayState.faulted))
              SimulatedPack(
                packId: b.pack!.id,
                stationId: s.id,
                cabinetId: c.id,
                bayNumber: b.number,
                soc: b.pack!.soc.toDouble(),
                tempC: b.pack!.tempC,
                charging: b.state == BayState.charging,
                soh: b.pack!.soh,
                faultCode: b.faultCode,
              ),
    ];
    final rt = SimulatedRealtimeClient(packs: packs, tick: o.telemetryTick);
    di.registerSingleton<RealtimeClient>(rt, dispose: (c) => (c as SimulatedRealtimeClient).dispose());
    for (final s in {for (final p in packs) p.stationId}) {
      rt.subscribe(RealtimeTopic.stationTelemetry(s)).listen((e) {
        if (e is TelemetryEvent) {
          final t = e.telemetry;
          if (t.cabinetId != null && t.bayNumber != null) {
            backend.applyPackReading(s, t.cabinetId!, t.bayNumber!, soc: t.soc, tempC: t.tempC);
          }
        }
      });
    }
    unawaited(rt.connect());
  }

  static void _registerRemote(GetIt di, ApiClient api, AuthCubit auth) {
    // The MQTT transport binding waits for the broker contract (see
    // docs/architecture.md §Realtime); until then lists refresh by polling.
    final RealtimeClient rt = _DisconnectedRealtimeClient();
    di.registerSingleton<RealtimeClient>(rt);
    final b = RemoteBackend(api, rt, userId: () => auth.state.user?.id);
    _registerRepos(
      di,
      stations: RemoteStationRepository(b),
      alerts: RemoteAlertRepository(b),
      issues: RemoteIssueRepository(b),
      workOrders: RemoteWorkOrderRepository(b),
      messages: RemoteMessageRepository(b),
      engineers: RemoteEngineerRepository(b),
      inventory: RemoteInventoryRepository(b),
      notifications: RemoteNotificationRepository(b),
    );
  }

  static void _registerRepos(
    GetIt di, {
    required StationRepository stations,
    required AlertRepository alerts,
    required IssueRepository issues,
    required WorkOrderRepository workOrders,
    required MessageRepository messages,
    required EngineerRepository engineers,
    required InventoryRepository inventory,
    required NotificationRepository notifications,
  }) {
    di
      ..registerSingleton<StationRepository>(stations)
      ..registerSingleton<AlertRepository>(alerts)
      ..registerSingleton<IssueRepository>(issues)
      ..registerSingleton<WorkOrderRepository>(workOrders)
      ..registerSingleton<MessageRepository>(messages)
      ..registerSingleton<EngineerRepository>(engineers)
      ..registerSingleton<InventoryRepository>(inventory)
      ..registerSingleton<NotificationRepository>(notifications);
  }
}

class _LazyTokens implements AuthTokenProvider {
  _LazyTokens(this._get);
  final AuthTokenProvider Function() _get;
  @override
  Future<String?> accessToken() => _get().accessToken();
  @override
  Future<String?> refresh() => _get().refresh();
  @override
  Future<void> onSessionExpired() => _get().onSessionExpired();
}

class _DisconnectedRealtimeClient implements RealtimeClient {
  @override
  Stream<RealtimeConnection> get connection => const Stream.empty();
  @override
  RealtimeConnection get currentConnection => RealtimeConnection.disconnected;
  @override
  Future<void> connect() async {}
  @override
  Future<void> disconnect() async {}
  @override
  Stream<RealtimeEvent> subscribe(RealtimeTopic topic) => const Stream.empty();
}
