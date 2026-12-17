import 'dart:async';

import 'package:bms_core/bms_core.dart';

import '../../features/account/domain/profile_models.dart';
import '../../features/activity/domain/activity_models.dart';
import '../../features/charging/domain/charging_models.dart';
import '../../features/stations/domain/station_models.dart';
import '../../features/support/domain/support_models.dart';
import '../../features/swap/domain/swap_models.dart';
import '../../features/wallet/domain/wallet_models.dart';

/// Mock-mode knobs for the rider backend.
class RiderMockOptions {
  const RiderMockOptions({this.duesInr = 455, this.balanceInr = 1240, this.chargingTick = const Duration(seconds: 3)});

  /// Outstanding dues at start-up. The artifacts disagree (Wallet shows
  /// "No dues", the swap flow is locked by ₹455). The demo starts with ₹455
  /// due so the locked → pay → unlock path is reachable; pass 0 for the
  /// "no dues" wallet.
  final double duesInr;
  final double balanceInr;

  /// How often the simulated charging session advances (0 = never).
  final Duration chargingTick;
}

/// In-memory rider backend shared by the mock repositories so that a swap,
/// a top-up or paying dues is reflected everywhere (Home, Wallet, Activity…).
/// Fixtures follow the rider artifacts (Arjun Kumar, SnapGo S1, Kochi stations).
class RiderMockStore {
  RiderMockStore({required this.clock, this.options = const RiderMockOptions()}) {
    _seed();
  }

  final Clock clock;
  final RiderMockOptions options;
  final _changes = StreamController<void>.broadcast();
  var _seq = 0;

  /// Fires after any mutation.
  Stream<void> get changes => _changes.stream;
  void notify() => _changes.add(null);

  String nextId(String prefix) => '$prefix-${++_seq}';

  late Rider rider;
  late List<Vehicle> vehicles;
  late BatteryPack pack;
  late double balanceInr;
  late double duesInr;
  late RiderPlan plan;
  late List<WalletTxn> transactions;
  late List<RiderStation> stations;
  Reservation? reservation;
  final Map<String, SwapSession> swaps = {};
  final Map<String, ChargingSession> charging = {};
  late List<ActivityEntry> activity;
  late List<SupportTicket> tickets;
  late SupportContact contact;
  late double co2TotalKg;
  late double co2ThisMonthKg;
  late int totalSwaps;
  late int swapsThisMonth;

  DateTime get now => clock.now();

  RiderProfile get profile => RiderProfile(rider: rider, vehicles: vehicles, pack: pack);

  WalletSummary get wallet => WalletSummary(
    balanceInr: balanceInr,
    duesInr: duesInr,
    plan: plan,
    transactions: List.unmodifiable(transactions),
  );

  RiderStation? stationById(String id) => stations.where((s) => s.id == id).firstOrNull;

  void _seed() {
    final n = now;
    DateTime ago(Duration d) => n.subtract(d);

    rider = const Rider(
      id: 'u-arjun',
      fullName: 'Arjun Kumar',
      phone: '+91 98470 12345',
      unreadNotifications: 3,
    );
    vehicles = [
      const Vehicle(id: 'v-s1', model: 'SnapGo S1', registration: 'KL-07 EV 2041'),
      // Second scooter on the same account (swipe the home hero to see it).
      Vehicle(
        id: 'v-s1b',
        model: 'SnapGo S1',
        registration: 'KL-07 EV 3318',
        state: VehicleState.charging,
        pack: BatteryPack(
          id: 'PK-3318',
          soc: 42,
          rangeKm: 33,
          healthPct: 91,
          tempC: 34,
          capacityKwh: 2.4,
          cycles: 488,
          maxCycles: 1500,
          lastSwapAt: ago(const Duration(days: 1, hours: 3)),
          lastSwapStation: 'Edappally',
        ),
      ),
    ];
    pack = BatteryPack(
      id: 'PK-2041',
      soc: 68,
      rangeKm: 54,
      healthPct: 96,
      tempC: 31,
      capacityKwh: 2.4,
      cycles: 214,
      maxCycles: 1500,
      lastSwapAt: ago(const Duration(hours: 2)),
      lastSwapStation: 'Kaloor Hub',
    );
    balanceInr = options.balanceInr;
    duesInr = options.duesInr;
    plan = RiderPlan(name: 'Monthly plan', renewsOn: DateTime(n.year, n.month + 1));
    transactions = [
      WalletTxn(
        id: 't-4',
        kind: TxnKind.batterySwap,
        title: 'Battery swap',
        place: 'Kaloor Hub',
        at: ago(const Duration(hours: 2)),
        amountInr: 0,
        coveredByPlan: true,
      ),
      WalletTxn(
        id: 't-3',
        kind: TxnKind.walletTopUp,
        title: 'Wallet top-up',
        place: 'UPI',
        at: ago(const Duration(hours: 8, minutes: 32)),
        amountInr: 500,
      ),
      WalletTxn(
        id: 't-2',
        kind: TxnKind.chargingSession,
        title: 'Charging session',
        place: 'Edappally',
        at: ago(const Duration(days: 1, hours: 3)),
        amountInr: -64,
      ),
      WalletTxn(
        id: 't-1',
        kind: TxnKind.refund,
        title: 'Refund',
        place: 'Cancelled swap',
        at: ago(const Duration(days: 4)),
        amountInr: 45,
      ),
    ];
    stations = _stations();
    activity = [
      ActivityEntry(
        id: 'a-1',
        kind: ActivityKind.swap,
        stationName: 'Kaloor Hub',
        at: ago(const Duration(hours: 2)),
        tag: 'walk-in',
      ),
      ActivityEntry(
        id: 'a-2',
        kind: ActivityKind.swap,
        stationName: 'Edappally Junction',
        at: ago(const Duration(days: 1, hours: 9)),
        tag: 'reserved',
      ),
      ActivityEntry(
        id: 'a-3',
        kind: ActivityKind.swap,
        stationName: 'M.G. Road',
        at: ago(const Duration(days: 2, hours: 1)),
        tag: 'walk-in',
      ),
      ActivityEntry(
        id: 'a-4',
        kind: ActivityKind.reservation,
        stationName: 'Edappally Junction',
        at: ago(const Duration(days: 1, hours: 9, minutes: 12)),
        tag: 'fulfilled',
        detail: 'C1 · Bay 2 · PK-077',
        hasInvoice: false,
      ),
      ActivityEntry(
        id: 'a-5',
        kind: ActivityKind.reservation,
        stationName: 'Vyttila Mobility Hub',
        at: ago(const Duration(days: 5)),
        tag: 'no-show',
        detail: 'Hold released after 15 min',
        hasInvoice: false,
      ),
      ActivityEntry(
        id: 'a-6',
        kind: ActivityKind.charging,
        stationName: 'Edappally Junction',
        at: ago(const Duration(days: 1, hours: 3)),
        tag: '₹64',
        detail: 'Charger 1 · 1.6 kWh',
      ),
    ];
    tickets = [
      SupportTicket(
        id: '#VT-48213',
        category: IssueCategory.doorDidNotOpen,
        stationName: 'Kaloor Hub',
        status: TicketStatus.inProgress,
        openedAt: ago(const Duration(days: 1)),
      ),
    ];
    contact = const SupportContact(
      supportPhone: '1800 120 7766',
      riderPhone: '+91 98470 12345',
      hours: 'Rider support, every day',
    );
    co2TotalKg = 42.6;
    co2ThisMonthKg = 8.4;
    totalSwaps = 86;
    swapsThisMonth = 14;
  }

  static List<Bay> _bays(List<BayState> states, {Map<int, String> packs = const {}}) => [
    for (var i = 0; i < states.length; i++)
      Bay(
        number: i + 1,
        state: states[i],
        packId: packs[i + 1],
        soc: switch (states[i]) {
          BayState.ready || BayState.reserved => 100,
          BayState.charging => 62,
          BayState.fault => 40,
          BayState.empty => null,
        },
      ),
  ];

  static const _r = BayState.ready;
  static const _c = BayState.charging;
  static const _e = BayState.empty;
  static const _v = BayState.reserved;
  static const _f = BayState.fault;

  List<RiderStation> _stations() => [
    RiderStation(
      id: 'kaloor-hub',
      name: 'Kaloor Hub',
      address: 'Stadium Link Road, Kaloor',
      distanceKm: 1.8,
      etaMin: 6,
      batteryNeededPct: 4,
      reach: Reachability.reachable,
      packsReady: 6,
      chargersFree: 2,
      mapX: 210,
      mapY: 190,
      lat: 9.9975,
      lng: 76.3005,
      isBest: true,
      cabinets: [
        Cabinet(id: 'C1', locationHint: 'Left side, near the entrance', bays: _bays([_r, _r, _c, _e, _f, _r, _c, _r])),
        Cabinet(
          id: 'C2',
          locationHint: 'Right side, next to C1',
          bays: _bays([_r, _r, _r, _c, _r, _e, _v, _f], packs: {7: 'PK-103'}),
        ),
      ],
      // The charge flow artifacts (13a2) show three chargers here.
      chargers: [
        Charger(
          id: 'kh-ch1',
          name: 'Charger 1',
          fast: false,
          connector: 'Type 2',
          powerKw: 7.4,
          status: ChargerStatus.inUse,
          rateInr: 2.5,
          freeAt: now.add(const Duration(minutes: 35)),
        ),
        const Charger(
          id: 'kh-ch2',
          name: 'Charger 2',
          fast: false,
          connector: 'Type 2',
          powerKw: 7.4,
          status: ChargerStatus.free,
          rateInr: 2.5,
        ),
        const Charger(
          id: 'kh-ch3',
          name: 'Charger 3',
          fast: true,
          connector: 'CCS2',
          powerKw: 15,
          status: ChargerStatus.free,
          rateInr: 16,
        ),
      ],
    ),
    _simple(
      'palarivattom',
      'Palarivattom',
      'NH 66 Service Road, Palarivattom',
      3.4,
      10,
      7,
      4,
      1,
      338,
      222,
      10.0037,
      76.3078,
    ),
    _simple('kadavanthra', 'Kadavanthra', 'K.P. Vallon Road, Kadavanthra', 3.9, 11, 8, 2, 1, 258, 338, 9.9668, 76.3003),
    _simple('edappally-jn', 'Edappally Junction', 'Edappally Toll, NH 66', 4.2, 12, 9, 3, 0, 318, 140, 10.024, 76.3085),
    _simple('mg-road', 'M.G. Road', 'M.G. Road, near Ravipuram', 4.6, 14, 9, 5, 1, 104, 372, 9.963, 76.2903),
    _simple(
      'marine-drive',
      'Marine Drive',
      'Marine Drive Walkway, Shanmugham Rd',
      5.1,
      15,
      10,
      3,
      0,
      74,
      282,
      9.9772,
      76.2778,
    ),
    _simple(
      'ekm-south',
      'Ernakulam South',
      'Railway Station Road, Ernakulam South',
      5.8,
      17,
      12,
      1,
      1,
      184,
      404,
      9.969,
      76.2925,
    ),
    const RiderStation(
      id: 'vyttila-hub',
      name: 'Vyttila Mobility Hub',
      address: 'Vyttila Junction, NH 66',
      distanceKm: 9.6,
      etaMin: 24,
      batteryNeededPct: 21,
      reach: Reachability.tight,
      packsReady: 0,
      chargersFree: 2,
      mapX: 318,
      mapY: 420,
      lat: 9.9673,
      lng: 76.3209,
      kind: StationKind.chargeOnly,
      chargers: [
        Charger(
          id: 'vy-ch1',
          name: 'Charger 1',
          fast: true,
          connector: 'CCS2',
          powerKw: 15,
          status: ChargerStatus.free,
          rateInr: 16,
        ),
        Charger(
          id: 'vy-ch2',
          name: 'Charger 2',
          fast: false,
          connector: 'Type 2',
          powerKw: 3.3,
          status: ChargerStatus.free,
          rateInr: 1.8,
        ),
      ],
    ),
  ];

  RiderStation _simple(
    String id,
    String name,
    String address,
    double km,
    int min,
    int needed,
    int packs,
    int chargers,
    double x,
    double y,
    double lat,
    double lng,
  ) {
    final states = [for (var i = 0; i < 8; i++) i < packs ? _r : (i == 7 ? _e : _c)];
    return RiderStation(
      id: id,
      name: name,
      address: address,
      distanceKm: km,
      etaMin: min,
      batteryNeededPct: needed,
      reach: Reachability.reachable,
      packsReady: packs,
      chargersFree: chargers,
      mapX: x,
      mapY: y,
      lat: lat,
      lng: lng,
      cabinets: [Cabinet(id: 'C1', locationHint: 'Next to the entrance', bays: _bays(states))],
      chargers: [
        Charger(
          id: '$id-ch1',
          name: 'Charger 1',
          fast: false,
          connector: 'Type 2',
          powerKw: 3.3,
          status: chargers > 0 ? ChargerStatus.free : ChargerStatus.inUse,
          rateInr: 1.8,
          freeAt: chargers > 0 ? null : now.add(const Duration(minutes: 15)),
        ),
      ],
    );
  }

  void addTransaction(WalletTxn t) => transactions = [t, ...transactions];

  Future<void> dispose() => _changes.close();
}
