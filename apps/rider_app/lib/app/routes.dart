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
  static const chargingPattern = '/charging/:stationId';

  static String station(String id) => '/station/$id';
  static String reserve(String stationId) => '/reserve/$stationId';
  static String charging(String stationId) => '/charging/$stationId';

  // Trip planner (Trip 01 → 03). The draft travels as GoRouter `extra`.
  static const trip = '/trip';
  static const tripRoute = '/trip/route';
  static const tripReady = '/trip/ready';
  static const tripPick = '/trip/pick';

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
