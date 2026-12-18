import 'dart:async';

import 'package:bms_auth/bms_auth.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../core/feature_flags.dart';
import '../features/account/presentation/pages/se_account_page.dart';
import '../features/account/presentation/pages/sm_account_page.dart';
import '../features/auth/presentation/pages/sign_in_page.dart';
import '../features/issues/presentation/pages/issue_review_page.dart';
import '../features/notifications/presentation/pages/notifications_page.dart';
import '../features/onboarding/presentation/pages/install_page.dart';
import '../features/onboarding/presentation/pages/onboarding_assign_page.dart';
import '../features/onboarding/presentation/pages/onboarding_review_page.dart';
import '../features/onboarding/presentation/pages/site_visit_page.dart';
import '../features/se_history/presentation/pages/history_page.dart';
import '../features/se_home/presentation/pages/se_home_page.dart';
import '../features/se_home/presentation/se_icons.dart';
import '../features/se_inspect/presentation/pages/inspect_page.dart';
import '../features/se_jobs/presentation/pages/job_detail_page.dart';
import '../features/se_jobs/presentation/pages/my_jobs_page.dart';
import '../features/se_jobs/presentation/pages/repair_page.dart';
import '../features/se_van_stock/presentation/pages/van_stock_page.dart';
import '../features/sm_home/presentation/pages/sm_home_page.dart';
import '../features/stations/presentation/pages/station_detail_page.dart';
import '../features/stations/presentation/pages/stations_page.dart';
import '../features/team/presentation/pages/team_page.dart';
import '../features/work_orders/presentation/pages/assign_engineer_page.dart';
import '../features/work_orders/presentation/pages/created_page.dart';
import '../features/work_orders/presentation/pages/new_work_order_page.dart';
import '../features/work_orders/presentation/pages/verify_page.dart';
import '../features/work_orders/presentation/pages/work_order_detail_page.dart';
import '../features/work_orders/presentation/pages/work_orders_page.dart';
import 'routes.dart';

/// Home route for a signed-in [role].
String homeFor(UserRole role) => role == UserRole.serviceEngineer ? Routes.seHome : Routes.smHome;

/// Pure redirect rules (exposed for tests): signed-out → sign-in; SM routes
/// only for Service Managers, SE routes only for Service Engineers.
String? serviceRedirect(AuthState auth, String location, {bool showVanStock = FeatureFlags.showVanStock}) {
  final user = auth.status == AuthStatus.signedIn ? auth.user : null;
  final atSignIn = location == Routes.signIn;
  if (user == null) return atSignIn ? null : Routes.signIn;
  final home = homeFor(user.role);
  if (atSignIn || location == '/' || location.isEmpty) return home;
  final isSm = location == Routes.smPrefix || location.startsWith('${Routes.smPrefix}/');
  final isSe = location == Routes.sePrefix || location.startsWith('${Routes.sePrefix}/');
  if (isSm && user.role != UserRole.serviceManager) return home;
  if (isSe && user.role != UserRole.serviceEngineer) return home;
  if (!showVanStock && location.startsWith(Routes.seVanStock)) return home;
  return null;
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

/// Builds the app router. One app, two role shells.
GoRouter buildRouter({
  required AuthCubit auth,
  bool showVanStock = FeatureFlags.showVanStock,
  String initialLocation = Routes.signIn,
}) {
  final refresh = AuthRefresh(auth.stream);
  final rootKey = GlobalKey<NavigatorState>(debugLabel: 'root');
  // Full-screen routes cover the tab bar (they sit on the root navigator).
  GoRoute full(String path, Widget Function(GoRouterState s) build) =>
      GoRoute(path: path, parentNavigatorKey: rootKey, builder: (_, s) => build(s));
  return GoRouter(
    navigatorKey: rootKey,
    initialLocation: initialLocation,
    refreshListenable: refresh,
    redirect: (_, s) => serviceRedirect(auth.state, s.matchedLocation, showVanStock: showVanStock),
    routes: [
      GoRoute(path: '/', redirect: (_, _) => Routes.signIn),
      GoRoute(path: Routes.signIn, builder: (_, _) => const SignInPage()),

      // ------------------------------------------------ Service Manager shell
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => RoleShell(shell: shell, items: smTabs),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(path: Routes.smHome, builder: (_, _) => const SmHomePage()),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.smWorkOrders,
                builder: (_, s) => WorkOrdersPage(initialGroup: s.uri.queryParameters['status']),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.smStations, builder: (_, _) => const StationsPage())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.smTeam, builder: (_, _) => const TeamPage())],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.smAccount, builder: (_, _) => const SmAccountPage())],
          ),
        ],
      ),
      full(Routes.smNotifications, (_) => const NotificationsPage()),
      full(Routes.smNewWorkOrder, (_) => const NewWorkOrderPage()),
      full('/sm/issue/:id', (s) => IssueReviewPage(issueId: s.pathParameters['id']!)),
      full('/sm/wo/:id', (s) => WorkOrderDetailPage(workOrderId: s.pathParameters['id']!)),
      full('/sm/wo/:id/assign', (s) => AssignEngineerPage(workOrderId: s.pathParameters['id']!)),
      full('/sm/wo/:id/verify', (s) => VerifyPage(workOrderId: s.pathParameters['id']!)),
      full('/sm/wo/:id/created', (s) => CreatedPage(workOrderId: s.pathParameters['id']!)),
      full('/sm/station/:id', (s) => StationDetailPage(stationId: s.pathParameters['id']!)),
      full(Routes.smOnboarding, (_) => const OnboardingReviewPage()),
      full(Routes.smOnboardingAssign, (_) => const OnboardingAssignPage()),

      // ----------------------------------------------- Service Engineer shell
      StatefulShellRoute.indexedStack(
        builder: (_, _, shell) => RoleShell(
          shell: shell,
          items: seTabs(showVanStock: showVanStock),
        ),
        branches: [
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.seHome, builder: (_, _) => const SeHomePage())],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: Routes.seJobs,
                builder: (_, s) => MyJobsPage(initialFilter: worksFilterIndex(s.uri.queryParameters['tab'])),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.seHistory, builder: (_, _) => const HistoryPage())],
          ),
          if (showVanStock)
            StatefulShellBranch(
              routes: [GoRoute(path: Routes.seVanStock, builder: (_, _) => const VanStockPage())],
            ),
          StatefulShellBranch(
            routes: [GoRoute(path: Routes.seAccount, builder: (_, _) => const SeAccountPage())],
          ),
        ],
      ),
      full('/se/job/:id', (s) => JobDetailPage(workOrderId: s.pathParameters['id']!)),
      full('/se/job/:id/repair', (s) => RepairPage(workOrderId: s.pathParameters['id']!)),
      full(Routes.seNotifications, (_) => const NotificationsPage(role: UserRole.serviceEngineer)),
      full(Routes.seInspect, (_) => const InspectPage()),
      full(Routes.seSiteVisit, (_) => const SiteVisitPage()),
      full(Routes.seInstall, (_) => const InstallPage()),
    ],
  );
}

/// SM tabs: Home / Orders / Stations / Team / Account.
const smTabs = [
  BmsNavItem(label: 'Home', icon: BmsIcons.home),
  BmsNavItem(label: 'Orders', icon: BmsIcons.wo),
  BmsNavItem(label: 'Stations', icon: BmsIcons.pin),
  BmsNavItem(label: 'Team', icon: BmsIcons.users),
  BmsNavItem(label: 'Account', icon: BmsIcons.user),
];

/// SE tabs: Home / Works / History / (Van) / Account.
List<BmsNavItem> seTabs({required bool showVanStock}) => [
  const BmsNavItem(label: 'Home', icon: BmsIcons.home),
  const BmsNavItem(label: 'Works', icon: SeIcons.works),
  const BmsNavItem(label: 'History', icon: BmsIcons.history),
  if (showVanStock) const BmsNavItem(label: 'Van', icon: BmsIcons.truck),
  const BmsNavItem(label: 'Account', icon: BmsIcons.user),
];

/// Tab shell with the floating pill nav bar.
class RoleShell extends StatelessWidget {
  const RoleShell({super.key, required this.shell, required this.items});
  final StatefulNavigationShell shell;
  final List<BmsNavItem> items;

  @override
  Widget build(BuildContext context) => Scaffold(
    extendBody: true,
    body: shell,
    bottomNavigationBar: BmsNavBar(
      items: items,
      currentIndex: shell.currentIndex,
      onTap: (i) => shell.goBranch(i, initialLocation: i == shell.currentIndex),
    ),
  );
}
