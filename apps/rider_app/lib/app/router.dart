import 'package:bms_auth/bms_auth.dart';
import 'package:bms_core/bms_core.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../core/listenable.dart';
import '../core/rider_icons.dart';
import '../features/account/domain/rider_profile_repository.dart';
import '../features/account/presentation/cubit/account_cubit.dart';
import '../features/account/presentation/pages/account_page.dart';
import '../features/activity/domain/activity_repository.dart';
import '../features/activity/presentation/cubit/activity_cubit.dart';
import '../features/activity/presentation/pages/activity_page.dart';
import '../features/assist/presentation/pages/assist_home_page.dart';
import '../features/assist/presentation/pages/assist_request_page.dart';
import '../features/assist/presentation/pages/assist_track_page.dart';
import '../features/assist/presentation/widgets/assist_flow_scope.dart';
import '../features/auth/presentation/pages/sign_in_page.dart';
import '../features/auth/presentation/pages/splash_page.dart';
import '../features/auth/presentation/pages/welcome_page.dart';
import '../features/charging/presentation/pages/charge_find_page.dart';
import '../features/charging/presentation/pages/charge_here_page.dart';
import '../features/charging/presentation/pages/charge_how_page.dart';
import '../features/charging/presentation/pages/charge_nav_page.dart';
import '../features/charging/presentation/pages/charge_pay_page.dart';
import '../features/charging/presentation/pages/charge_plug_page.dart';
import '../features/charging/presentation/pages/charge_receipt_page.dart';
import '../features/charging/presentation/pages/charge_scan_page.dart';
import '../features/charging/presentation/pages/charge_session_page.dart';
import '../features/charging/presentation/pages/charge_unplug_page.dart';
import '../features/charging/presentation/widgets/charge_flow_scope.dart';
import '../features/home/presentation/cubit/home_cubit.dart';
import '../features/home/presentation/pages/home_page.dart';
import '../features/reservation/presentation/cubit/reservation_cubit.dart';
import '../features/reservation/presentation/pages/reservation_page.dart';
import '../features/stations/domain/rider_station_repository.dart';
import '../features/stations/presentation/cubit/station_detail_cubit.dart';
import '../features/stations/presentation/cubit/stations_cubit.dart';
import '../features/stations/presentation/pages/station_detail_page.dart';
import '../features/stations/presentation/pages/stations_map_page.dart';
import '../features/stations/presentation/pages/stations_page.dart';
import '../features/support/domain/support_repository.dart';
import '../features/support/presentation/cubit/support_cubit.dart';
import '../features/support/presentation/pages/support_page.dart';
import '../features/swap/presentation/pages/swap_checks_page.dart';
import '../features/swap/presentation/pages/swap_fit_page.dart';
import '../features/swap/presentation/pages/swap_intro_page.dart';
import '../features/swap/presentation/pages/swap_pack_check_page.dart';
import '../features/swap/presentation/pages/swap_pickup_page.dart';
import '../features/swap/presentation/pages/swap_receipt_page.dart';
import '../features/swap/presentation/pages/swap_return_page.dart';
import '../features/swap/presentation/pages/swap_scan_page.dart';
import '../features/swap/presentation/widgets/swap_flow_scope.dart';
import '../features/trip/presentation/pages/trip_plan_page.dart';
import '../features/trip/presentation/pages/trip_ready_page.dart';
import '../features/trip/presentation/pages/trip_route_page.dart';
import '../features/trip/presentation/widgets/trip_flow_scope.dart';
import '../features/wallet/domain/wallet_repository.dart';
import '../features/wallet/presentation/cubit/wallet_cubit.dart';
import '../features/wallet/presentation/pages/wallet_page.dart';
import 'routes.dart';

/// Bottom-nav tabs (spec §2.1): Home / Stations / Activity / Wallet / Support.
const riderTabs = [
  BmsNavItem(label: 'Home', icon: RiderIcons.home),
  BmsNavItem(label: 'Stations', icon: RiderIcons.pin),
  BmsNavItem(label: 'Activity', icon: RiderIcons.activity),
  BmsNavItem(label: 'Wallet', icon: RiderIcons.wallet),
  BmsNavItem(label: 'Support', icon: RiderIcons.headset),
];

final _rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');

GoRouter buildRouter(GetIt g, {String? initialLocation}) {
  final auth = g<AuthCubit>();
  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: initialLocation ?? Routes.home,
    refreshListenable: StreamListenable(auth.stream),
    redirect: (context, state) => authRedirect(auth.state.status, state.matchedLocation),
    routes: [
      GoRoute(path: Routes.splash, builder: (_, _) => const SplashPage()),
      GoRoute(path: Routes.welcome, builder: (_, _) => const WelcomePage()),
      GoRoute(
        path: Routes.signIn,
        builder: (_, _) => SignInPage(repository: g<AuthRepository>()),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => RiderTabShell(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.home,
                builder: (_, _) => BlocProvider(
                  create: (_) => HomeCubit(
                    profile: g<RiderProfileRepository>(),
                    stations: g<RiderStationRepository>(),
                    wallet: g<WalletRepository>(),
                    activity: g<ActivityRepository>(),
                  )..load(),
                  child: const HomePage(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.stations,
                builder: (_, _) => BlocProvider(
                  create: (_) => StationsCubit(g<RiderStationRepository>())..load(),
                  child: const StationsPage(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.activity,
                builder: (_, _) => BlocProvider(
                  create: (_) => ActivityCubit(g<ActivityRepository>())..load(),
                  child: const ActivityPage(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.wallet,
                builder: (_, _) => BlocProvider(
                  create: (_) => WalletCubit(g<WalletRepository>())..load(),
                  child: const WalletPage(),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.support,
                builder: (_, _) => BlocProvider(
                  create: (_) => SupportCubit(
                    g<SupportRepository>(),
                    stations: g<RiderStationRepository>(),
                    profile: g<RiderProfileRepository>(),
                  )..load(),
                  child: const SupportPage(),
                ),
              ),
            ],
          ),
        ],
      ),
      // Full-screen routes (no bottom nav).
      GoRoute(
        path: Routes.map,
        builder: (_, state) => BlocProvider(
          create: (_) => StationsCubit(g<RiderStationRepository>())..load(),
          child: StationsMapPage(initialSelection: state.uri.queryParameters['station']),
        ),
      ),
      GoRoute(
        path: Routes.stationPattern,
        builder: (_, state) => BlocProvider(
          create: (_) => StationDetailCubit(g<RiderStationRepository>(), state.pathParameters['id']!)..load(),
          child: const StationDetailPage(),
        ),
      ),
      GoRoute(
        path: Routes.reservePattern,
        builder: (_, state) => BlocProvider(
          create: (_) => ReservationCubit(
            g<RiderStationRepository>(),
            stationId: state.pathParameters['stationId']!,
            clock: g<Clock>(),
          )..load(),
          child: const ReservationPage(),
        ),
      ),
      GoRoute(
        path: Routes.account,
        builder: (_, _) => BlocProvider(
          create: (_) => AccountCubit(g<RiderProfileRepository>())..load(),
          child: const AccountPage(),
        ),
      ),
      ShellRoute(
        builder: (context, state, child) => SwapFlowScope(
          getIt: g,
          stationId: state.uri.queryParameters['station'],
          from: state.uri.queryParameters['from'],
          child: child,
        ),
        routes: [
          GoRoute(path: Routes.swap, builder: (_, _) => const SwapIntroPage()),
          GoRoute(path: Routes.swapScan, builder: (_, _) => const SwapScanPage()),
          GoRoute(path: Routes.swapChecking, builder: (_, _) => const SwapChecksPage()),
          GoRoute(path: Routes.swapLocked, builder: (_, _) => const SwapChecksPage()),
          GoRoute(path: Routes.swapVerified, builder: (_, _) => const SwapChecksPage()),
          GoRoute(path: Routes.swapReturn, builder: (_, _) => const SwapReturnPage()),
          GoRoute(path: Routes.swapPackCheck, builder: (_, _) => const SwapPackCheckPage()),
          GoRoute(path: Routes.swapPickup, builder: (_, _) => const SwapPickupPage()),
          GoRoute(path: Routes.swapFit, builder: (_, _) => const SwapFitPage()),
          GoRoute(path: Routes.swapReceipt, builder: (_, _) => const SwapReceiptPage()),
        ],
      ),
      ShellRoute(
        builder: (context, state, child) => ChargeFlowScope(
          getIt: g,
          stationId: state.uri.queryParameters['station'],
          from: state.uri.queryParameters['from'],
          child: child,
        ),
        routes: [
          GoRoute(path: Routes.charge, builder: (_, _) => const ChargeFindPage()),
          GoRoute(path: Routes.chargeHere, builder: (_, _) => const ChargeHerePage()),
          GoRoute(path: Routes.chargeNav, builder: (_, _) => const ChargeNavPage()),
          GoRoute(path: Routes.chargeHow, builder: (_, _) => const ChargeHowPage()),
          GoRoute(path: Routes.chargeScan, builder: (_, _) => const ChargeScanPage()),
          GoRoute(path: Routes.chargePlug, builder: (_, _) => const ChargePlugPage()),
          GoRoute(path: Routes.chargeSession, builder: (_, _) => const ChargeSessionPage()),
          GoRoute(path: Routes.chargeUnplug, builder: (_, _) => const ChargeUnplugPage()),
          GoRoute(path: Routes.chargePay, builder: (_, _) => const ChargePayPage()),
          GoRoute(path: Routes.chargeReceipt, builder: (_, _) => const ChargeReceiptPage()),
        ],
      ),
      ShellRoute(
        builder: (context, state, child) =>
            TripFlowScope(getIt: g, from: state.uri.queryParameters['from'], child: child),
        routes: [
          GoRoute(path: Routes.trip, builder: (_, _) => const TripPlanPage()),
          GoRoute(path: Routes.tripRoute, builder: (_, _) => const TripRoutePage()),
          GoRoute(path: Routes.tripReady, builder: (_, _) => const TripReadyPage()),
        ],
      ),
      ShellRoute(
        builder: (context, state, child) =>
            AssistFlowScope(getIt: g, from: state.uri.queryParameters['from'], child: child),
        routes: [
          GoRoute(path: Routes.assist, builder: (_, _) => const AssistHomePage()),
          GoRoute(path: Routes.assistRequest, builder: (_, _) => const AssistRequestPage()),
          GoRoute(path: Routes.assistTrack, builder: (_, _) => const AssistTrackPage()),
        ],
      ),
    ],
  );
}

/// Signed-out users only see the public screens; signed-in users skip them.
String? authRedirect(AuthStatus status, String location) {
  final public = Routes.publicPaths.contains(location);
  return switch (status) {
    AuthStatus.unknown => location == Routes.splash ? null : Routes.splash,
    AuthStatus.signedOut => public && location != Routes.splash ? null : Routes.welcome,
    AuthStatus.signedIn => public ? Routes.home : null,
  };
}

/// Tab scaffold with the floating [BmsNavBar] overlaying the content.
class RiderTabShell extends StatelessWidget {
  const RiderTabShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) => Scaffold(
    extendBody: true,
    body: shell,
    bottomNavigationBar: BmsNavBar(
      items: riderTabs,
      currentIndex: shell.currentIndex,
      onTap: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
    ),
  );
}
