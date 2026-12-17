/// Route paths for the rider app.
abstract final class Routes {
  static const splash = '/splash';
  static const welcome = '/welcome';
  static const signIn = '/sign-in';

  // Bottom-nav tabs.
  static const home = '/home';
  static const stations = '/stations';
  static const activity = '/activity';
  static const wallet = '/wallet';
  static const support = '/support';

  // Full-screen (no nav bar).
  static const map = '/map';
  static const account = '/account';
  static const stationPattern = '/station/:id';
  static const reservePattern = '/reserve/:stationId';

  static String station(String id) => '/station/$id';
  static String reserve(String stationId) => '/reserve/$stationId';

  // Charge flow (13a → 13i).
  static const charge = '/charge';
  static const chargeHere = '/charge/here';
  static const chargeNav = '/charge/nav';
  static const chargeHow = '/charge/how';
  static const chargeScan = '/charge/scan';
  static const chargePlug = '/charge/plug';
  static const chargeSession = '/charge/session';
  static const chargeUnplug = '/charge/unplug';
  static const chargePay = '/charge/pay';
  static const chargeReceipt = '/charge/receipt';

  /// Entry into the charge flow: "Chargers near you" (13a), or "Charge here
  /// now" (13a2) when the rider is at [stationId]. [from] is where leaving
  /// the flow returns to.
  static String chargeStart({String? stationId, String? from}) {
    final query = {'station': ?stationId, 'from': ?from};
    return Uri(path: stationId == null ? charge : chargeHere, queryParameters: query.isEmpty ? null : query).toString();
  }

  // Swap flow (07a → 07i).
  static const swap = '/swap';
  static const swapScan = '/swap/scan';
  static const swapChecking = '/swap/checking';
  static const swapLocked = '/swap/locked';
  static const swapVerified = '/swap/verified';
  static const swapReturn = '/swap/return';
  static const swapPackCheck = '/swap/pack-check';
  static const swapPickup = '/swap/pickup';
  static const swapFit = '/swap/fit';
  static const swapReceipt = '/swap/receipt';

  /// Entry into the swap flow at [stationId]; [from] is where Back on 07a goes.
  static String swapStart(String stationId, {String? from}) =>
      Uri(path: swap, queryParameters: {'station': stationId, 'from': ?from}).toString();

  static const publicPaths = {splash, welcome, signIn};
}
