/// Route paths. Service Manager routes live under `/sm`, Service Engineer
/// routes under `/se`; the router's role guard relies on these prefixes.
abstract final class Routes {
  static const signIn = '/sign-in';

  // Service Manager — tabs.
  static const smPrefix = '/sm';
  static const smHome = '/sm/home';
  static const smStations = '/sm/stations';
  static const smWorkOrders = '/sm/work-orders';
  static const smTeam = '/sm/team';
  static const smAccount = '/sm/account';

  // Service Manager — full-screen.
  static const smNotifications = '/sm/notifications';
  static const smNewWorkOrder = '/sm/new-work-order';
  static String smIssue(String id) => '/sm/issue/$id';
  static String smWorkOrder(String id) => '/sm/wo/$id';
  static String smAssign(String id) => '/sm/wo/$id/assign';
  static String smVerify(String id) => '/sm/wo/$id/verify';
  static String smCreated(String id) => '/sm/wo/$id/created';
  static String smStation(String id) => '/sm/station/$id';
  static const smOnboarding = '/sm/onboarding';
  static const smOnboardingAssign = '/sm/onboarding/assign';

  /// `/sm/work-orders?status=Unassigned` preselects a sub-filter.
  static String smWorkOrdersFiltered(String group) => '$smWorkOrders?status=$group';

  // Service Engineer — tabs.
  static const sePrefix = '/se';
  static const seHome = '/se/home';
  static const seJobs = '/se/jobs'; // "Works" tab

  static const seVanStock = '/se/van-stock';
  static const seHistory = '/se/history';
  static const seAccount = '/se/account';

  // Service Engineer — full-screen.
  static String seJob(String id) => '/se/job/$id';
  static String seRepair(String id) => '/se/job/$id/repair';
  static const seNotifications = '/se/notifications';
  static const seInspect = '/se/inspect';
  static const seSiteVisit = '/se/site-visit';
  static const seInstall = '/se/install';
}
