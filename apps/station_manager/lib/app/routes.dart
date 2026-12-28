/// Route paths. Detail paths match the backend's notification deep links
/// (`/stations/porter1/bays/C1/4`, `/work-orders/WO-1042`, `/issues/IS-0042`,
/// `/inventory`), so a notification's `deepLink` can be opened directly.
abstract final class Routes {
  static const splash = '/splash';
  static const signIn = '/sign-in';
  static const verify = '/sign-in/verify';

  static const stations = '/stations';
  static const alerts = '/alerts';
<<<<<<< Updated upstream
=======

  /// The work order list (Home "View all ›", station history). A full-screen
  /// page of its own, separate from Alerts.
  static const workOrders = '/work-orders';
>>>>>>> Stashed changes
  static const inventory = '/inventory';
  static const account = '/account';

  static const notifications = '/notifications';
  static const report = '/report';

  static String station(String id) => '/stations/$id';
  static String bay(String stationId, String cabinetId, int bay) => '/stations/$stationId/bays/$cabinetId/$bay';
  static String swaps(String stationId) => '/stations/$stationId/swaps';
  static String issue(String id) => '/issues/$id';
  static String issueMessages(String id) => '/issues/$id/messages';
  static String workOrder(String id) => '/work-orders/$id';
  static String workOrderMessages(String id) => '/work-orders/$id/messages';

  /// New work order form, optionally pre-filled.
  static String reportFault({String? stationId, String? cabinetId, int? bay, String? chargerId, String? alertId}) {
    final q = <String, String>{
      'station': ?stationId,
      'cab': ?cabinetId,
      if (bay != null) 'bay': '$bay',
      'charger': ?chargerId,
      'alert': ?alertId,
    };
    return Uri(path: report, queryParameters: q.isEmpty ? null : q).toString();
  }

  static const tabRoots = [stations, alerts, inventory, account];
}
