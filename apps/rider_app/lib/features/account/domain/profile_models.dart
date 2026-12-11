import 'package:equatable/equatable.dart';

import '../../../core/json.dart';

class Rider extends Equatable {
  const Rider({
    required this.id,
    required this.fullName,
    required this.phone,
    this.kycVerified = true,
    this.unreadNotifications = 0,
    this.alertLevels = const [25, 15, 10],
  });

  factory Rider.fromJson(Json j) => Rider(
    id: j.str('id'),
    fullName: j.str('fullName'),
    phone: j.str('phone'),
    kycVerified: j.flag('kycVerified', true),
    unreadNotifications: j.integer('unreadNotifications'),
    alertLevels: ((j['alertLevels'] as List<dynamic>?) ?? const []).map((e) => (e as num).toInt()).toList(),
  );

  static const maxAlertLevels = 4;

  final String id;
  final String fullName;

  /// Display format "+91 98470 12345".
  final String phone;
  final bool kycVerified;
  final int unreadNotifications;

  /// Low-battery alert thresholds in percent, highest first.
  final List<int> alertLevels;

  String get firstName => fullName.split(' ').first;
  String get initials => fullName.split(' ').where((p) => p.isNotEmpty).take(2).map((p) => p[0]).join().toUpperCase();

  Rider copyWith({String? fullName, List<int>? alertLevels, int? unreadNotifications}) => Rider(
    id: id,
    fullName: fullName ?? this.fullName,
    phone: phone,
    kycVerified: kycVerified,
    unreadNotifications: unreadNotifications ?? this.unreadNotifications,
    alertLevels: alertLevels ?? this.alertLevels,
  );

  @override
  List<Object?> get props => [id, fullName, phone, kycVerified, unreadNotifications, alertLevels];
}

enum VehicleState {
  parked('Parked'),
  riding('Riding'),
  charging('Charging')
  ;

  const VehicleState(this.label);
  final String label;
}

class Vehicle extends Equatable {
  const Vehicle({
    required this.id,
    required this.model,
    required this.registration,
    this.active = true,
    this.state = VehicleState.parked,
    this.pack,
  });

  factory Vehicle.fromJson(Json j) => Vehicle(
    id: j.str('id'),
    model: j.str('model'),
    registration: j.str('registration'),
    active: j.flag('active', true),
    state: j.enumOf('state', VehicleState.values, VehicleState.parked),
    pack: j['pack'] == null ? null : BatteryPack.fromJson(j.obj('pack')),
  );

  final String id;
  final String model;
  final String registration;
  final bool active;
  final VehicleState state;

  /// Pack fitted in this vehicle, when the API sends one per vehicle.
  final BatteryPack? pack;

  @override
  List<Object?> get props => [id, model, registration, active, state, pack];
}

class BatteryPack extends Equatable {
  const BatteryPack({
    required this.id,
    required this.soc,
    required this.rangeKm,
    required this.healthPct,
    required this.tempC,
    required this.capacityKwh,
    required this.cycles,
    required this.maxCycles,
    this.lastSwapAt,
    this.lastSwapStation,
  });

  factory BatteryPack.fromJson(Json j) => BatteryPack(
    id: j.str('id'),
    soc: j.integer('soc'),
    rangeKm: j.integer('rangeKm'),
    healthPct: j.integer('healthPct'),
    tempC: j.dbl('tempC'),
    capacityKwh: j.dbl('capacityKwh'),
    cycles: j.integer('cycles'),
    maxCycles: j.integer('maxCycles', 1500),
    lastSwapAt: j.dateOrNull('lastSwapAt'),
    lastSwapStation: j.strOrNull('lastSwapStation'),
  );

  final String id;
  final int soc;
  final int rangeKm;
  final int healthPct;
  final double tempC;
  final double capacityKwh;
  final int cycles;
  final int maxCycles;
  final DateTime? lastSwapAt;
  final String? lastSwapStation;

  String get socLabel => soc >= 40 ? 'Good' : (soc >= 15 ? 'Low' : 'Critical');
  String get healthLabel => healthPct >= 80 ? 'Good' : 'Fair';
  String get tempLabel => tempC <= 45 ? 'Normal' : 'High';

  @override
  List<Object?> get props => [id, soc, rangeKm, healthPct, tempC, capacityKwh, cycles, lastSwapAt, lastSwapStation];
}

class RiderProfile extends Equatable {
  const RiderProfile({required this.rider, required this.vehicles, required this.pack});

  factory RiderProfile.fromJson(Json j) => RiderProfile(
    rider: Rider.fromJson(j.obj('rider')),
    vehicles: j.list('vehicles').map(Vehicle.fromJson).toList(),
    pack: BatteryPack.fromJson(j.obj('pack')),
  );

  final Rider rider;
  final List<Vehicle> vehicles;

  /// Pack currently fitted in the primary vehicle.
  final BatteryPack pack;

  Vehicle get vehicle => vehicles.first;

  /// Pack fitted in [v]: its own pack, else the primary [pack].
  BatteryPack packFor(Vehicle v) => v.pack ?? pack;

  @override
  List<Object?> get props => [rider, vehicles, pack];
}

/// Rules for the low-battery alert chips (Account).
abstract final class AlertLevelRules {
  static const suggestions = [50, 40, 30, 25, 20, 15, 10, 5];

  static List<int> toggle(List<int> levels, int level) {
    final next = levels.contains(level) ? (List.of(levels)..remove(level)) : [...levels, level];
    next.sort((a, b) => b.compareTo(a));
    return next;
  }

  static bool canAdd(List<int> levels) => levels.length < Rider.maxAlertLevels;

  /// Next suggested level not yet used.
  static int? nextSuggestion(List<int> levels) => suggestions.where((l) => !levels.contains(l)).firstOrNull;
}
