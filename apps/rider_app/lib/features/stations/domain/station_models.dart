import 'package:equatable/equatable.dart';

import '../../../core/json.dart';

enum Reachability {
  reachable('Reachable'),
  tight('Tight'),
  outOfRange('Out of range')
  ;

  const Reachability(this.label);
  final String label;
}

enum StationKind { swap, chargeOnly }

enum BayState {
  ready('ready'),
  charging('charging'),
  empty('empty'),
  reserved('reserved'),
  fault('out of service')
  ;

  const BayState(this.label);
  final String label;
}

class Bay extends Equatable {
  const Bay({required this.number, required this.state, this.packId, this.soc});

  factory Bay.fromJson(Json j) => Bay(
    number: j.integer('number'),
    state: j.enumOf('state', BayState.values, BayState.empty),
    packId: j.strOrNull('packId'),
    soc: (j['soc'] as num?)?.toInt(),
  );

  final int number;
  final BayState state;
  final String? packId;
  final int? soc;

  String get label => number.toString().padLeft(2, '0');

  /// Accessibility label, e.g. "Bay 7, reserved, 100 percent".
  String get semantics => [
    'Bay $number',
    state.label,
    if (soc != null && state != BayState.empty) '$soc percent',
  ].join(', ');

  @override
  List<Object?> get props => [number, state, packId, soc];
}

class Cabinet extends Equatable {
  const Cabinet({required this.id, required this.locationHint, required this.bays, this.online = true});

  factory Cabinet.fromJson(Json j) => Cabinet(
    id: j.str('id'),
    locationHint: j.str('locationHint'),
    online: j.flag('online', true),
    bays: j.list('bays').map(Bay.fromJson).toList(),
  );

  final String id;
  final String locationHint;
  final bool online;
  final List<Bay> bays;

  int get readyCount => bays.where((b) => b.state == BayState.ready).length;

  @override
  List<Object?> get props => [id, locationHint, online, bays];
}

enum ChargerStatus {
  free('Free'),
  inUse('In use')
  ;

  const ChargerStatus(this.label);
  final String label;
}

class Charger extends Equatable {
  const Charger({
    required this.id,
    required this.name,
    required this.fast,
    required this.connector,
    required this.powerKw,
    required this.status,
    required this.rateInr,
    this.freeAt,
  });

  factory Charger.fromJson(Json j) => Charger(
    id: j.str('id'),
    name: j.str('name'),
    fast: j.flag('fast'),
    connector: j.str('connector'),
    powerKw: j.dbl('powerKw'),
    status: j.enumOf('status', ChargerStatus.values, ChargerStatus.free),
    rateInr: j.dbl('rateInr'),
    freeAt: j.dateOrNull('freeAt'),
  );

  final String id;
  final String name;
  final bool fast;
  final String connector;
  final double powerKw;
  final ChargerStatus status;

  /// Price: per minute on AC (normal) chargers, per kWh on DC (fast) ones.
  final double rateInr;

  /// When an in-use charger is expected to be free again.
  final DateTime? freeAt;

  bool get isFree => status == ChargerStatus.free;
  bool get billedPerMinute => !fast;

  String get badge => fast ? 'DC' : 'AC';
  String get title => '${fast ? 'Fast' : 'Slow'} charger · $connector';

  /// `Normal AC` / `Fast DC`.
  String get kindLabel => fast ? 'Fast DC' : 'Normal AC';

  /// `₹2.5/min` / `₹16/kWh`.
  String get priceLabel => '₹${_num(rateInr)}/${billedPerMinute ? 'min' : 'kWh'}';

  /// `₹2.5 per minute` / `₹16 per kWh`.
  String get priceLong => '₹${_num(rateInr)} per ${billedPerMinute ? 'minute' : 'kWh'}';

  /// `7.4 kW`.
  String get powerLabel => '${_num(powerKw)} kW';

  static String _num(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : '$v';

  @override
  List<Object?> get props => [id, name, fast, connector, powerKw, status, rateInr, freeAt];
}

/// A swap / charge station as the rider sees it.
class RiderStation extends Equatable {
  const RiderStation({
    required this.id,
    required this.name,
    required this.address,
    required this.distanceKm,
    required this.etaMin,
    required this.batteryNeededPct,
    required this.reach,
    required this.packsReady,
    required this.chargersFree,
    required this.mapX,
    required this.mapY,
    this.lat,
    this.lng,
    this.isBest = false,
    this.kind = StationKind.swap,
    this.isOpen = true,
    this.cabinets = const [],
    this.chargers = const [],
  });

  factory RiderStation.fromJson(Json j) => RiderStation(
    id: j.str('id'),
    name: j.str('name'),
    address: j.str('address'),
    distanceKm: j.dbl('distanceKm'),
    etaMin: j.integer('etaMin'),
    batteryNeededPct: j.integer('batteryNeededPct'),
    reach: j.enumOf('reach', Reachability.values, Reachability.reachable),
    packsReady: j.integer('packsReady'),
    chargersFree: j.integer('chargersFree'),
    mapX: j.dbl('mapX'),
    mapY: j.dbl('mapY'),
    lat: (j['lat'] as num?)?.toDouble(),
    lng: (j['lng'] as num?)?.toDouble(),
    isBest: j.flag('isBest'),
    kind: j.enumOf('kind', StationKind.values, StationKind.swap),
    isOpen: j.flag('isOpen', true),
    cabinets: j.list('cabinets').map(Cabinet.fromJson).toList(),
    chargers: j.list('chargers').map(Charger.fromJson).toList(),
  );

  final String id;
  final String name;
  final String address;
  final double distanceKm;
  final int etaMin;
  final int batteryNeededPct;
  final Reachability reach;
  final int packsReady;
  final int chargersFree;

  /// Legacy design-space position (390×476) from the API; the app's maps use
  /// [lat] / [lng].
  final double mapX;
  final double mapY;

  /// Real-world position (WGS84) for the Google map. Null when the backend
  /// has not sent one; such stations only show on the stylised map and list.
  final double? lat;
  final double? lng;
  final bool isBest;
  final StationKind kind;
  final bool isOpen;
  final List<Cabinet> cabinets;
  final List<Charger> chargers;

  String get distanceLabel => '${distanceKm.toStringAsFixed(1)} km · $etaMin min';
  bool get hasLocation => lat != null && lng != null;
  bool get hasSwap => kind == StationKind.swap;
  int get bayCount => cabinets.fold(0, (n, c) => n + c.bays.length);

  int countBays(BayState s) => cabinets.fold(0, (n, c) => n + c.bays.where((b) => b.state == s).length);

  @override
  List<Object?> get props => [id, name, distanceKm, reach, packsReady, chargersFree, isBest, kind, cabinets, chargers];
}

enum StationFilter {
  all('All'),
  swap('Swap'),
  charge('Charge'),
  inRange('In range')
  ;

  const StationFilter(this.label);
  final String label;

  bool matches(RiderStation s) => switch (this) {
    StationFilter.all => true,
    StationFilter.swap => s.hasSwap && s.packsReady > 0,
    StationFilter.charge => s.chargersFree > 0,
    StationFilter.inRange => s.reach != Reachability.outOfRange,
  };
}

enum ReservationStatus { active, cancelled, fulfilled, noShow }

/// A pack hold at a station (15 minutes by default).
class Reservation extends Equatable {
  const Reservation({
    required this.id,
    required this.stationId,
    required this.stationName,
    required this.cabinetId,
    required this.bayNumber,
    required this.packId,
    required this.packSoc,
    required this.packHealth,
    required this.heldAt,
    required this.expiresAt,
    this.status = ReservationStatus.active,
    this.chargerSlot,
  });

  factory Reservation.fromJson(Json j) => Reservation(
    id: j.str('id'),
    stationId: j.str('stationId'),
    stationName: j.str('stationName'),
    cabinetId: j.str('cabinetId'),
    bayNumber: j.integer('bayNumber'),
    packId: j.str('packId'),
    packSoc: j.integer('packSoc'),
    packHealth: j.integer('packHealth'),
    heldAt: j.date('heldAt'),
    expiresAt: j.date('expiresAt'),
    status: j.enumOf('status', ReservationStatus.values, ReservationStatus.active),
    chargerSlot: j.strOrNull('chargerSlot'),
  );

  static const holdLength = Duration(minutes: 15);
  static const reminderAt = Duration(minutes: 5);

  final String id;
  final String stationId;
  final String stationName;
  final String cabinetId;
  final int bayNumber;
  final String packId;
  final int packSoc;
  final int packHealth;
  final DateTime heldAt;
  final DateTime expiresAt;
  final ReservationStatus status;
  final String? chargerSlot;

  Duration get length => expiresAt.difference(heldAt);
  Duration remaining(DateTime now) {
    final d = expiresAt.difference(now);
    return d.isNegative ? Duration.zero : d;
  }

  bool isExpired(DateTime now) => !now.isBefore(expiresAt);

  String get title => '$stationName · $cabinetId · Bay $bayNumber';
  String get packLine => 'Pack $packId · $packSoc% · health $packHealth%';

  Reservation copyWith({ReservationStatus? status}) => Reservation(
    id: id,
    stationId: stationId,
    stationName: stationName,
    cabinetId: cabinetId,
    bayNumber: bayNumber,
    packId: packId,
    packSoc: packSoc,
    packHealth: packHealth,
    heldAt: heldAt,
    expiresAt: expiresAt,
    status: status ?? this.status,
    chargerSlot: chargerSlot,
  );

  @override
  List<Object?> get props => [id, stationId, cabinetId, bayNumber, packId, heldAt, expiresAt, status, chargerSlot];
}
