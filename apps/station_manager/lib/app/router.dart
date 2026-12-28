import 'dart:async';

import 'package:bms_auth/bms_auth.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../features/account/presentation/cubit/connection_cubit.dart';
import '../features/account/presentation/cubit/notification_prefs_cubit.dart';
import '../features/account/presentation/pages/account_page.dart';
import '../features/alerts/presentation/cubit/alerts_cubit.dart';
import '../features/alerts/presentation/pages/alerts_page.dart';
import '../features/alerts/presentation/pages/work_orders_page.dart';
import '../features/auth/presentation/pages/sign_in_page.dart';
import '../features/auth/presentation/pages/splash_page.dart';
import '../features/auth/presentation/pages/verify_otp_page.dart';
import '../features/bay_control/presentation/cubit/bay_control_cubit.dart';
import '../features/bay_control/presentation/pages/bay_control_page.dart';
import '../features/home/presentation/cubit/home_cubit.dart';
import '../features/home/presentation/pages/home_page.dart';
import '../features/inventory/presentation/cubit/inventory_cubit.dart';
import '../features/inventory/presentation/pages/inventory_page.dart';
import '../features/messages/presentation/cubit/thread_cubit.dart';
import '../features/messages/presentation/pages/thread_page.dart';
import '../features/notifications/presentation/cubit/notifications_cubit.dart';
import '../features/notifications/presentation/pages/notifications_page.dart';
import '../features/report_fault/presentation/cubit/report_fault_cubit.dart';
import '../features/report_fault/presentation/pages/report_fault_page.dart';
import '../features/stations/presentation/cubit/station_detail_cubit.dart';
import '../features/stations/presentation/cubit/stations_cubit.dart';
import '../features/stations/presentation/pages/station_detail_page.dart';
import '../features/stations/presentation/pages/stations_page.dart';
import '../features/swaps/presentation/cubit/swaps_cubit.dart';
import '../features/swaps/presentation/pages/swaps_page.dart';
import '../features/work_orders/presentation/cubit/case_cubit.dart';
import '../features/work_orders/presentation/pages/work_order_detail_page.dart';
import 'di.dart';
import 'routes.dart';

/// Pure redirect rules (exposed for tests):
/// unknown → splash; signed out → sign-in; signed in on an auth route → home.
String? stationRedirect(AuthStatus status, String location) {
  final onAuth = location == Routes.signIn || location == Routes.verify;
  return switch (status) {
    AuthStatus.unknown => location == Routes.splash ? null : Routes.splash,
    AuthStatus.signedOut => onAuth ? null : Routes.signIn,
    AuthStatus.signedIn when onAuth || location == Routes.splash || location == '/' => Routes.home,
    AuthStatus.signedIn => null,
  };
}

/// Re-runs redirects whenever the session changes.
class AuthRefresh extends ChangeNotifier {
  AuthRefresh(Stream<AuthState> stream) {
    _sub = stream.listen((_) => notifyListeners());
  }

  late final StreamSubscription<AuthState> _sub;

  @override
  void dispose() {
    unawaited(_sub.cancel());
    super.dispose();
  }
}

/// Bottom tabs: Home / Stations / Alerts / Inventory / Account.
const stationTabs = [
  BmsNavItem(label: 'Home', icon: BmsIcons.home),
  BmsNavItem(label: 'Stations', icon: BmsIcons.cabinet),
  BmsNavItem(label: 'Alerts', icon: BmsIcons.bell),
  BmsNavItem(label: 'Inventory', icon: BmsIcons.battery),
  BmsNavItem(label: 'Account', icon: BmsIcons.user),
];

/// Builds the app router. Tab roots live in a [StatefulShellRoute]; every
/// other screen is pushed full-screen on the root navigator (no nav bar).
GoRouter buildRouter({required AuthCubit auth, String initialLocation = Routes.home}) {
  final rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');
  final refresh = AuthRefresh(auth.stream);

  GoRoute full(String path, Widget Function(GoRouterState s) build, {List<RouteBase> routes = const []}) => GoRoute(
    path: path,
    parentNavigatorKey: rootKey,
    builder: (_, s) => build(s),
    routes: routes,
  );

  Widget withCubit<C extends StateStreamableSource<Object?>>(C Function() create, Widget child) =>
      BlocProvider<C>(create: (_) => create(), child: child);

  Widget caseRoute(CaseRef ref) => withCubit<CaseCubit>(() => di<CaseCubit>(param1: ref), const WorkOrderDetailPage());
  Widget threadRoute(CaseRef ref) => withCubit<ThreadCubit>(() => di<ThreadCubit>(param1: ref), const ThreadPage());

  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: initialLocation,
    refreshListenable: refresh,
    redirect: (_, s) => stationRedirect(auth.state.status, s.matchedLocation),
    routes: [
      GoRoute(path: '/', redirect: (_, _) => Routes.home),
      GoRoute(path: Routes.splash, builder: (_, _) => const SplashPage()),

      // Sign-in and verify share one OTP flow.
      ShellRoute(
        builder: (_, _, child) => BlocProvider(create: (_) => di<OtpSignInCubit>(), child: child),
        routes: [
          GoRoute(
            path: Routes.signIn,
            builder: (_, _) => const SignInPage(),
            routes: [GoRoute(path: 'verify', builder: (_, _) => const VerifyOtpPage())],
          ),
        ],
      ),

      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => di<StationsCubit>()),
            BlocProvider(create: (_) => di<NotificationsCubit>()),
          ],
          child: StationShell(shell: shell),
        ),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.home,
                builder: (_, _) => withCubit<HomeCubit>(() => di<HomeCubit>(), const HomePage()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.stations,
                builder: (_, _) => const StationsPage(),
                routes: [
                  GoRoute(
                    path: ':id',
                    parentNavigatorKey: rootKey,
                    builder: (_, s) => withCubit<StationDetailCubit>(
                      () => di<StationDetailCubit>(param1: s.pathParameters['id']),
                      const StationDetailPage(),
                    ),
                    routes: [
                      GoRoute(
                        path: 'swaps',
                        parentNavigatorKey: rootKey,
                        builder: (_, s) => withCubit<SwapsCubit>(
                          () => di<SwapsCubit>(param1: s.pathParameters['id']),
                          const SwapsPage(),
                        ),
                      ),
                      GoRoute(
                        path: 'bays/:cab/:bay',
                        parentNavigatorKey: rootKey,
                        builder: (_, s) => withCubit<BayControlCubit>(
                          () => di<BayControlCubit>(
                            param1: (
                              stationId: s.pathParameters['id']!,
                              cabinetId: s.pathParameters['cab']!,
                              bayNumber: int.tryParse(s.pathParameters['bay']!) ?? 0,
                            ),
                          ),
                          const BayControlPage(),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.alerts,
                // Old deep links (`/alerts?tab=work-orders`) land on the Work orders page.
                redirect: (_, s) => s.uri.queryParameters['tab'] == 'work-orders' ? Routes.workOrders : null,
                builder: (_, _) => withCubit<AlertsCubit>(() => di<AlertsCubit>(), const AlertsPage()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.inventory,
                builder: (_, _) => withCubit<InventoryCubit>(() => di<InventoryCubit>(), const InventoryPage()),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.account,
                builder: (_, _) => MultiBlocProvider(
                  providers: [
                    BlocProvider(create: (_) => di<ConnectionCubit>()),
                    BlocProvider(create: (_) => di<NotificationPrefsCubit>()),
                  ],
                  child: const AccountPage(),
                ),
              ),
            ],
          ),
        ],
      ),

      full(
        Routes.notifications,
        (_) => withCubit<NotificationsCubit>(() => di<NotificationsCubit>(), const NotificationsPage()),
      ),
      full(Routes.report, (s) {
        final q = s.uri.queryParameters;
        final prefill = (
          stationId: q['station'],
          cabinetId: q['cab'],
          bay: int.tryParse(q['bay'] ?? ''),
          chargerId: q['charger'],
        );
        return withCubit<ReportFaultCubit>(() => di<ReportFaultCubit>(param1: prefill), const ReportFaultPage());
      }),
      full(
        '/issues/:id',
        (s) => caseRoute((issueId: s.pathParameters['id'], workOrderId: null)),
        routes: [
          GoRoute(
            path: 'messages',
            parentNavigatorKey: rootKey,
            builder: (_, s) => threadRoute((issueId: s.pathParameters['id'], workOrderId: null)),
          ),
        ],
      ),
      full(Routes.workOrders, (_) => withCubit<AlertsCubit>(() => di<AlertsCubit>(), const WorkOrdersPage())),
      full(
        '/work-orders/:id',
        (s) => caseRoute((issueId: null, workOrderId: s.pathParameters['id'])),
        routes: [
          GoRoute(
            path: 'messages',
            parentNavigatorKey: rootKey,
            builder: (_, s) => threadRoute((issueId: null, workOrderId: s.pathParameters['id'])),
          ),
        ],
      ),
    ],
  );
}

/// Tab shell with the floating pill nav bar (tab roots only).
class StationShell extends StatelessWidget {
  const StationShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) => Scaffold(
    extendBody: true,
    body: shell,
    bottomNavigationBar: BmsNavBar(
      items: stationTabs,
      currentIndex: shell.currentIndex,
      onTap: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
    ),
  );
}
