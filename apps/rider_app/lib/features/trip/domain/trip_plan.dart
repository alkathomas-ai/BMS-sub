import 'dart:math' as math;

import 'package:equatable/equatable.dart';

import '../../account/domain/profile_models.dart';

/// Riding mode for range estimates. [factor] scales the pack's Normal-mode
/// range (Eco goes further, Sport less).
enum RideMode {
  eco('Eco', 1.125),
  normal('Normal', 1),
  sport('Sport', 0.8)
  ;

  const RideMode(this.label, this.factor);
  final String label;
  final double factor;
}

/// A named point a trip can start or end at (WGS84).
class TripPlace extends Equatable {
  const TripPlace({required this.name, required this.lat, required this.lng, this.sub = ''});

  final String name;

  /// Area / landmark line under the name.
  final String sub;
  final double lat;
  final double lng;

  /// The rider's position (demo until device location is wired in).
  static const currentLocation = TripPlace(name: 'MG Road, Kochi', sub: 'Current location', lat: 9.9663, lng: 76.2875);

  /// Places offered in the picker (search filters these).
  static const suggestions = [
    TripPlace(name: 'Thrissur Round', sub: 'Thrissur', lat: 10.5276, lng: 76.2144),
    TripPlace(name: 'Aluva Metro', sub: 'Aluva', lat: 10.1100, lng: 76.3497),
    TripPlace(name: 'Infopark, Kakkanad', sub: 'Kakkanad', lat: 10.0080, lng: 76.3620),
    TripPlace(name: 'Lulu Mall', sub: 'Edappally', lat: 10.0271, lng: 76.3080),
    TripPlace(name: 'Cochin International Airport', sub: 'Nedumbassery', lat: 10.1518, lng: 76.3930),
    TripPlace(name: 'Fort Kochi Beach', sub: 'Fort Kochi', lat: 9.9634, lng: 76.2376),
    TripPlace(name: 'Vyttila Mobility Hub', sub: 'Vyttila', lat: 9.9673, lng: 76.3209),
    TripPlace(name: 'Kaloor Stadium', sub: 'Kaloor', lat: 9.9975, lng: 76.3005),
  ];

  /// Road distance estimate: straight line × 1.3, at least 1 km.
  int roadKmTo(TripPlace other) {
    const r = 6371.0;
    double rad(double d) => d * math.pi / 180;
    final dLat = rad(other.lat - lat), dLng = rad(other.lng - lng);
    final a =
        math.pow(math.sin(dLat / 2), 2) +
        math.cos(rad(lat)) * math.cos(rad(other.lat)) * math.pow(math.sin(dLng / 2), 2);
    final km = 2 * r * math.asin(math.sqrt(a)) * 1.3;
    return math.max(1, km.round());
  }

  @override
  List<Object?> get props => [name, lat, lng];
}

/// A destination offered on the Plan-a-trip screen.
class TripDestination extends Equatable {
  const TripDestination({
    required this.name,
    required this.via,
    required this.minutes,
    required this.km,
    required this.place,
  });

  /// A picked place, timed at about 32 km/h average.
  factory TripDestination.to(TripPlace from, TripPlace to) {
    final km = from.roadKmTo(to);
    return TripDestination(
      name: to.name,
      via: 'fastest route',
      minutes: math.max(3, (km * 60 / 32).round()),
      km: km,
      place: to,
    );
  }

  final String name;
  final String via;
  final TripPlace place;

  /// Riding time without stops.
  final int minutes;
  final int km;

  String get duration =>
      minutes < 60 ? '$minutes min' : '${minutes ~/ 60} h ${(minutes % 60).toString().padLeft(2, '0')} min';

  String get sub => 'via $via · $duration';

  @override
  List<Object?> get props => [name, km, minutes];
}

/// A swap station along the route, [km] from the start.
class TripStop extends Equatable {
  const TripStop({
    required this.name,
    required this.short,
    required this.km,
    required this.packs,
    required this.detour,
  });

  final String name;
  final String short;
  final int km;
  final int packs;
  final String detour;

  @override
  List<Object?> get props => [name, km];
}

/// Everything the trip screens show. UI-only for now: destinations, stops and
/// timings are demo data; the charge maths uses the rider's real pack.
class TripDraft extends Equatable {
  const TripDraft({
    this.packId = 'PK-2041',
    this.soc = 68,
    this.healthPct = 96,
    this.normalRangeKm = 54,
    this.start = TripPlace.currentLocation,
    this.destination = 0,
    this.custom,
    this.mode = RideMode.normal,
    this.stop = 2,
  });

  factory TripDraft.forPack(BatteryPack? p) => p == null
      ? const TripDraft()
      : TripDraft(packId: p.id, soc: p.soc, healthPct: p.healthPct, normalRangeKm: p.rangeKm);

  /// Suggested destinations from the current location (design values).
  static final destinations = [
    TripDestination(
      name: 'Thrissur Round',
      via: 'NH 544 via Aluva',
      minutes: 125,
      km: 76,
      place: TripPlace.suggestions[0],
    ),
    TripDestination(name: 'Aluva Metro', via: 'Edappally', minutes: 38, km: 20, place: TripPlace.suggestions[1]),
    TripDestination(
      name: 'Infopark, Kakkanad',
      via: 'Palarivattom',
      minutes: 28,
      km: 14,
      place: TripPlace.suggestions[2],
    ),
  ];

  static const stops = [
    TripStop(name: 'Kaloor Hub', short: 'Kaloor', km: 4, packs: 6, detour: 'on route'),
    TripStop(name: 'Porter7 · Edappally', short: 'Edappally', km: 9, packs: 4, detour: '1 min detour'),
    TripStop(name: 'Porter5 · Aluva', short: 'Aluva', km: 20, packs: 7, detour: '2 min detour'),
  ];

  final String packId;
  final int soc;
  final int healthPct;

  /// Range left at [soc] in Normal mode.
  final int normalRangeKm;
  final TripPlace start;

  /// Index into [dests] when [custom] is null.
  final int destination;

  /// A destination picked in search or on the map.
  final TripDestination? custom;
  final RideMode mode;
  final int stop;

  /// Start label, e.g. "MG Road, Kochi".
  String get from => start.name;

  bool get fromCurrentLocation => start == TripPlace.currentLocation;

  /// The suggested destinations, re-measured when the start was changed.
  List<TripDestination> get dests =>
      fromCurrentLocation ? destinations : [for (final d in destinations) TripDestination.to(start, d.place)];

  TripDestination get dest => custom ?? dests[destination];

  /// Swap stations before the destination.
  List<TripStop> get routeStops => [
    for (final s in stops)
      if (s.km < dest.km) s,
  ];

  /// The chosen stop (the furthest one on short trips).
  TripStop get selectedStop {
    final r = routeStops;
    return r[stop.clamp(0, r.length - 1)];
  }

  /// The recommended stop: the furthest one, so the fresh pack goes furthest.
  TripStop get bestStop => routeStops.last;

  /// Range of a full pack in the chosen mode.
  double get fullRangeKm => (soc == 0 ? 80 : normalRangeKm * 100 / soc) * mode.factor;

  /// Range left now, in the chosen mode.
  int get rangeKm => (fullRangeKm * soc / 100).round();

  /// The trip fits when it leaves a 10 % reserve.
  bool get coversTrip => dest.km + fullRangeKm * 0.1 <= rangeKm;

  /// Charge left on arrival without a swap.
  int get arrivePct => ((rangeKm - dest.km) / fullRangeKm * 100).round();

  /// Charge left when reaching [s].
  int leftAt(TripStop s) => (soc - s.km / fullRangeKm * 100).round();

  /// Charge on arrival after swapping to a full pack at [s].
  int arriveAfterSwapAt(TripStop s) => ((fullRangeKm - (dest.km - s.km)) / fullRangeKm * 100).round();

  /// Kilometre where the pack runs out without a swap.
  int get runsOutAtKm => rangeKm;

  int get swapsNeeded => coversTrip ? 0 : 1;

  /// Minutes of riding to reach [km] along the trip.
  int minutesTo(int km) => (dest.minutes * km / dest.km).round();

  TripDraft copyWith({int? destination, RideMode? mode, int? stop}) => TripDraft(
    packId: packId,
    soc: soc,
    healthPct: healthPct,
    normalRangeKm: normalRangeKm,
    start: start,
    destination: destination ?? this.destination,
    // Picking a suggestion replaces a custom destination.
    custom: destination == null ? custom : null,
    mode: mode ?? this.mode,
    stop: stop ?? this.stop,
  );

  /// New start; a custom destination is re-measured from it.
  TripDraft withStart(TripPlace place) => TripDraft(
    packId: packId,
    soc: soc,
    healthPct: healthPct,
    normalRangeKm: normalRangeKm,
    start: place,
    destination: destination,
    custom: custom == null ? null : TripDestination.to(place, custom!.place),
    mode: mode,
    stop: stop,
  );

  /// New destination: a suggestion when [place] is one, otherwise custom.
  TripDraft withDestination(TripPlace place) {
    final i = destinations.indexWhere((d) => d.place == place);
    if (i >= 0) return copyWith(destination: i);
    return TripDraft(
      packId: packId,
      soc: soc,
      healthPct: healthPct,
      normalRangeKm: normalRangeKm,
      start: start,
      destination: destination,
      custom: TripDestination.to(start, place),
      mode: mode,
      stop: stop,
    );
  }

  @override
  List<Object?> get props => [packId, soc, normalRangeKm, start, destination, custom, mode, stop];
}
