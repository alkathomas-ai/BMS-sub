import 'package:equatable/equatable.dart';

import '../../stations/domain/station_models.dart';

/// 13a "Charger type" tabs.
enum ChargerKind {
  all('All'),
  ac('Normal AC'),
  dc('Fast DC')
  ;

  const ChargerKind(this.label);
  final String label;

  bool matches(Charger c) => switch (this) {
    all => true,
    ac => !c.fast,
    dc => c.fast,
  };
}

/// One row / pin of 13a "Chargers near you": a station's AC or DC chargers.
class ChargeSpot extends Equatable {
  const ChargeSpot({required this.station, required this.fast, required this.chargers});

  final RiderStation station;
  final bool fast;
  final List<Charger> chargers;

  /// Stable id for selection: `kaloor-hub:ac`.
  String get key => '${station.id}:${fast ? 'dc' : 'ac'}';

  int get free => chargers.where((c) => c.isFree).length;
  bool get available => free > 0;

  /// The charger the rider gets: the first free one, else the next to free up.
  Charger get best => chargers.where((c) => c.isFree).firstOrNull ?? _soonest;

  Charger get _soonest {
    final timed = chargers.where((c) => c.freeAt != null).toList()..sort((a, b) => a.freeAt!.compareTo(b.freeAt!));
    return timed.firstOrNull ?? chargers.first;
  }

  /// `AC` / `DC`.
  String get badge => fast ? 'DC' : 'AC';

  /// `1.8 km · 6 min`.
  String get distance => '${station.distanceKm} km · ${station.etaMin} min';

  /// `Type 2 · 7.4 kW`.
  String get plug => '${best.connector} · ${best.powerLabel}';

  /// `2 of 3 free` / `All busy · 15 min`.
  String availability(DateTime now) {
    if (available) return '$free of ${chargers.length} free';
    final at = _soonest.freeAt;
    if (at == null) return 'All busy';
    final mins = at.difference(now).inMinutes.clamp(1, 999);
    return 'All busy · $mins min';
  }

  /// Every station's chargers split into AC and DC rows, nearest first.
  static List<ChargeSpot> near(List<RiderStation> stations, ChargerKind kind) {
    final spots = <ChargeSpot>[
      for (final s in stations)
        for (final fast in const [false, true])
          if (s.chargers.where((c) => c.fast == fast && kind.matches(c)).toList() case final cs when cs.isNotEmpty)
            ChargeSpot(station: s, fast: fast, chargers: cs),
    ]..sort((a, b) => a.station.distanceKm.compareTo(b.station.distanceKm));
    return spots;
  }

  @override
  List<Object?> get props => [station, fast, chargers];
}

/// `1 h 05 m` / `35 min`.
String chargeDuration(Duration d) {
  final m = d.inMinutes;
  if (m < 60) return '$m min';
  return '${m ~/ 60} h ${(m % 60).toString().padLeft(2, '0')} m';
}

/// Rough time and cost to 100% on [charger] from [soc] (13a2 summary line),
/// using the same model as the charger backend mock: AC is billed per minute,
/// DC per kWh; one kWh adds about 7% to the battery.
({Duration time, double cost}) estimateToFull(Charger charger, double soc) {
  const socPerKwh = 7.0;
  final kwh = (100 - soc).clamp(0, 100) / socPerKwh;
  final minutes = (kwh / charger.powerKw * 60).ceil();
  final cost = charger.billedPerMinute ? minutes * charger.rateInr : kwh * charger.rateInr;
  return (time: Duration(minutes: minutes), cost: cost.roundToDouble());
}
