import 'package:bms_maps/bms_maps.dart';
import 'package:equatable/equatable.dart';

import '../../../core/config/maps_config.dart';

/// Riding mode: the range a full pack gives in it (km).
enum RideMode {
  eco('Eco', 90),
  normal('Normal', 80),
  sport('Sport', 64)
  ;

  const RideMode(this.label, this.fullRangeKm);
  final String label;
  final int fullRangeKm;
}

/// A swap station along a trip's route.
class TripStop extends Equatable {
  const TripStop({
    required this.name,
    required this.short,
    required this.km,
    required this.packs,
    required this.detour,
    required this.position,
  });

  final String name;
  final String short;

  /// Distance from the start along the route.
  final int km;

  /// Charged packs ready.
  final int packs;
  final String detour;
  final LatLng position;

  @override
  List<Object?> get props => [name, km, packs, detour, position];
}

class TripDestination extends Equatable {
  const TripDestination({
    required this.name,
    required this.sub,
    required this.km,
    required this.minutes,
    required this.position,
    required this.stops,
  });

  final String name;
  final String sub;
  final int km;
  final int minutes;
  final LatLng position;

  /// Swap stations on the way, nearest first.
  final List<TripStop> stops;

  /// The route drawn on the map: the rider, each stop, the destination.
  List<LatLng> path([List<TripStop>? through]) => [
    riderDemoLocation,
    for (final s in through ?? stops) s.position,
    position,
  ];

  String get duration =>
      minutes < 60 ? '$minutes min' : '${minutes ~/ 60} h ${(minutes % 60).toString().padLeft(2, '0')} min';

  @override
  List<Object?> get props => [name, km, position];
}

/// The mock trip catalogue (Kochi corridor). Real routing and station search
/// along a route need the Directions API; until then these are fixed.
const _kaloor = TripStop(
  name: 'Kaloor Hub',
  short: 'Kaloor',
  km: 4,
  packs: 6,
  detour: 'on route',
  position: LatLng(9.9975, 76.3005),
);
const _edappally = TripStop(
  name: 'Station 7 · Edappally',
  short: 'Edappally',
  km: 9,
  packs: 4,
  detour: '1 min detour',
  position: LatLng(10.0261, 76.3084),
);
const _aluva = TripStop(
  name: 'Station 5 · Aluva',
  short: 'Aluva',
  km: 20,
  packs: 7,
  detour: '2 min detour',
  position: LatLng(10.1004, 76.3570),
);
const _vyttila = TripStop(
  name: 'Vyttila Hub',
  short: 'Vyttila',
  km: 6,
  packs: 5,
  detour: '1 min detour',
  position: LatLng(9.9673, 76.3209),
);

const tripDestinations = <TripDestination>[
  TripDestination(
    name: 'Thrissur Round',
    sub: 'NH 544 via Aluva · 2 h 05 min',
    km: 76,
    minutes: 125,
    position: LatLng(10.5276, 76.2144),
    stops: [_kaloor, _edappally, _aluva],
  ),
  TripDestination(
    name: 'Aluva Metro',
    sub: 'via Edappally · 38 min',
    km: 20,
    minutes: 38,
    position: LatLng(10.1076, 76.3515),
    stops: [_kaloor, _edappally],
  ),
  TripDestination(
    name: 'Infopark, Kakkanad',
    sub: 'via Palarivattom · 28 min',
    km: 14,
    minutes: 28,
    position: LatLng(10.0100, 76.3590),
    stops: [_vyttila],
  ),
];

/// A stop and what it does to the battery.
class TripStopPlan extends Equatable {
  const TripStopPlan({required this.stop, required this.leftPct, required this.arrivePct, required this.best});

  final TripStop stop;

  /// Charge left on reaching the stop.
  final int leftPct;

  /// Charge on reaching the destination after swapping there.
  final int arrivePct;
  final bool best;

  bool get lowOnArrival => arrivePct < 15;

  @override
  List<Object?> get props => [stop, leftPct, arrivePct, best];
}

/// Pure trip maths: can the current charge cover [destination] in [mode]?
class TripPlan extends Equatable {
  const TripPlan({required this.destination, required this.mode, required this.soc});

  final TripDestination destination;
  final RideMode mode;

  /// Pack charge now, percent.
  final int soc;

  int get range => (mode.fullRangeKm * soc / 100).round();

  /// Reserve kept on arrival (10% of a full pack).
  int get buffer => (mode.fullRangeKm * 0.1).round();

  bool get covered => destination.km + buffer <= range;

  /// Charge left on arrival when no swap is needed.
  int get arriveWithoutSwapPct => ((range - destination.km) / mode.fullRangeKm * 100).round();

  /// Where the charge runs out along the route.
  int get runsOutKm => range - buffer;

  List<TripStopPlan> get stops {
    final full = mode.fullRangeKm;
    final reachable = destination.stops.where((s) => soc - s.km / full * 100 >= 10).toList();
    final bestKm = reachable.isEmpty ? null : reachable.last.km;
    return [
      for (final s in destination.stops)
        TripStopPlan(
          stop: s,
          leftPct: (soc - s.km / full * 100).round(),
          arrivePct: ((full - (destination.km - s.km)) / full * 100).round().clamp(0, 100),
          best: s.km == bestKm,
        ),
    ];
  }

  /// The farthest stop that can still be reached with a reserve.
  int get bestStopIndex => stops.indexWhere((s) => s.best).clamp(0, destination.stops.length - 1);

  @override
  List<Object?> get props => [destination, mode, soc];
}
