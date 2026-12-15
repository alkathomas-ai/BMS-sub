import 'package:bms_auth/bms_auth.dart';
import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_realtime/bms_realtime.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';

import '../core/dialer.dart';
import '../features/account/data/static_team_directory.dart';
import '../features/account/domain/team_directory.dart';
import '../features/account/presentation/cubit/connection_cubit.dart';
import '../features/account/presentation/cubit/notification_prefs_cubit.dart';
import '../features/alerts/presentation/cubit/alerts_cubit.dart';
import '../features/bay_control/data/command_log.dart';
import '../features/bay_control/presentation/cubit/bay_control_cubit.dart';
import '../features/home/presentation/cubit/home_cubit.dart';
import '../features/inventory/presentation/cubit/inventory_cubit.dart';
import '../features/messages/presentation/cubit/thread_cubit.dart';
import '../features/notifications/presentation/cubit/notifications_cubit.dart';
import '../features/report_fault/presentation/cubit/report_fault_cubit.dart';
import '../features/stations/presentation/cubit/station_detail_cubit.dart';
import '../features/stations/presentation/cubit/stations_cubit.dart';
import '../features/swaps/presentation/cubit/swaps_cubit.dart';
import '../features/work_orders/presentation/cubit/case_cubit.dart';

/// Service locator used by the app.
GetIt get di => GetIt.instance;

const stationManagerAppId = 'station_manager';
const stationManagerRoles = {UserRole.stationManager};

/// Bay address used by [BayControlCubit] factories.
typedef BayAddress = ({String stationId, String cabinetId, int bayNumber});

/// Report-fault pre-fill used by [ReportFaultCubit] factories.
typedef ReportPrefill = ({String? stationId, String? cabinetId, int? bay, String? chargerId});

/// Case to open: an issue (before conversion) or a work order.
typedef CaseRef = ({String? issueId, String? workOrderId});

/// Registers shared services ([BmsBootstrap]), app-only services and cubit
/// factories, then restores the persisted session.
///
/// Tests pass `inMemoryStorage: true, mockLatency: Duration.zero,
/// scenarioPace: 0` after `GetIt.I.reset()`.
Future<void> configureDependencies(
  AppEnvironment env, {
  bool inMemoryStorage = false,
  Duration mockLatency = const Duration(milliseconds: 350),
  double scenarioPace = 1.0,
  Duration telemetryTick = const Duration(seconds: 2),
}) async {
  final g = GetIt.instance;
  await BmsBootstrap.register(
    g,
    env,
    BootstrapOptions(
      appId: stationManagerAppId,
      allowedRoles: stationManagerRoles,
      scenario: ScenarioApp.stationManager,
      inMemoryStorage: inMemoryStorage,
      mockLatency: mockLatency,
      scenarioPace: scenarioPace,
      telemetryTick: telemetryTick,
    ),
  );

  // The Station Manager designs default to the light palette.
  if (g<KeyValueStore>().getString('$stationManagerAppId.appearance') == null) {
    await g<AppearanceCubit>().set(ThemeMode.light);
  }

  // App-only services the shared packages do not provide yet.
  g
    ..registerSingleton<TeamDirectory>(const StaticTeamDirectory())
    ..registerSingleton<PhoneDialer>(const ClipboardPhoneDialer())
    ..registerSingleton<CommandLog>(CommandLog(), dispose: (l) => l.dispose());

  String serviceManager() => g<TeamDirectory>().serviceManager.firstName;

  // Cubit factories (one instance per screen).
  g
    ..registerFactory<HomeCubit>(() => HomeCubit(stations: g(), workOrders: g(), issues: g(), notifications: g()))
    ..registerFactory<StationsCubit>(() => StationsCubit(g(), g()))
    ..registerFactory<NotificationsCubit>(() => NotificationsCubit(g()))
    ..registerFactory<AlertsCubit>(
      () => AlertsCubit(alerts: g(), workOrders: g(), issues: g(), stations: g()),
    )
    ..registerFactory<InventoryCubit>(() => InventoryCubit(g()))
    ..registerFactory<ConnectionCubit>(() => ConnectionCubit(g<RealtimeClient>()))
    ..registerFactory<NotificationPrefsCubit>(() => NotificationPrefsCubit(g()))
    ..registerFactoryParam<StationDetailCubit, String, void>(
      (id, _) => StationDetailCubit(stationId: id, stations: g(), alerts: g(), workOrders: g(), log: g()),
    )
    ..registerFactoryParam<SwapsCubit, String, void>((id, _) => SwapsCubit(stationId: id, stations: g()))
    ..registerFactoryParam<BayControlCubit, BayAddress, void>(
      (a, _) => BayControlCubit(
        stationId: a.stationId,
        cabinetId: a.cabinetId,
        bayNumber: a.bayNumber,
        stations: g(),
        workOrders: g(),
        issues: g(),
        log: g(),
        // Full name so the tracker shows "VK"; labels use the first name.
        serviceManager: g<TeamDirectory>().serviceManager.name,
        clock: g(),
      ),
    )
    ..registerFactoryParam<ReportFaultCubit, ReportPrefill, void>(
      (p, _) => ReportFaultCubit(
        stations: g(),
        alerts: g(),
        issues: g(),
        initialStationId: p.stationId,
        initialCabinetId: p.cabinetId,
        initialBay: p.bay,
        initialChargerId: p.chargerId,
      ),
    )
    ..registerFactoryParam<CaseCubit, CaseRef, void>(
      (r, _) => CaseCubit(
        issueId: r.issueId,
        workOrderId: r.workOrderId,
        issues: g(),
        workOrders: g(),
        alerts: g(),
        messages: g(),
        serviceManager: serviceManager(),
        myUserId: g<AuthCubit>().state.user?.id ?? '',
        clock: g(),
      ),
    )
    ..registerFactoryParam<ThreadCubit, CaseRef, void>(
      (r, _) => ThreadCubit(
        issueId: r.issueId,
        workOrderId: r.workOrderId,
        issues: g(),
        workOrders: g(),
        messages: g(),
      ),
    )
    ..registerFactory<OtpSignInCubit>(() => OtpSignInCubit(g(), allowedRoles: stationManagerRoles));

  await g<AuthCubit>().restore();
}
