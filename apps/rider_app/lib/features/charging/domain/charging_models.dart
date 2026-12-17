import 'package:equatable/equatable.dart';

import '../../../core/json.dart';

/// Where a plug-in charging session is in the 13d → 13i flow.
enum ChargingStatus {
  /// 13d: the charger is unlocked for the rider, waiting for the plug.
  unlocked,

  /// 13e: the cable is in and the connection check passed.
  connected,

  /// 13f: energy is flowing.
  charging,

  /// 13f: the battery reached 100%; still plugged in.
  full,

  /// 13g / 13h: the rider stopped; the bill is ready to pay.
  stopped,

  /// 13i: paid (or left to pay at the counter).
  paid,
}

/// How the rider settles a charging bill (13h).
enum ChargePayMethod {
  wallet('SnapGo wallet', 'wallet'),
  upi('Scan & pay with UPI', 'UPI'),
  cash('Cash at the counter', 'cash at the counter')
  ;

  const ChargePayMethod(this.title, this.short);
  final String title;

  /// For the receipt: "₹163 · wallet".
  final String short;
}

/// A plug-in charging session on one station charger.
class ChargingSession extends Equatable {
  const ChargingSession({
    required this.id,
    required this.stationId,
    required this.stationName,
    required this.chargerId,
    required this.chargerName,
    required this.connector,
    required this.fast,
    required this.powerKw,
    required this.rateInr,
    required this.startSoc,
    required this.soc,
    required this.energyKwh,
    required this.elapsed,
    required this.timeToFull,
    required this.notifyAtFull,
    required this.status,
    this.startedAt,
    this.endedAt,
    this.costInr = 0,
    this.receiptNo,
    this.paidWith,
  });

  factory ChargingSession.fromJson(Json j) => ChargingSession(
    id: j.str('id'),
    stationId: j.str('stationId'),
    stationName: j.str('stationName'),
    chargerId: j.str('chargerId'),
    chargerName: j.str('chargerName'),
    connector: j.str('connector'),
    fast: j.flag('fast'),
    powerKw: j.dbl('powerKw'),
    rateInr: j.dbl('rateInr'),
    startSoc: j.dbl('startSoc'),
    soc: j.dbl('soc'),
    energyKwh: j.dbl('energyKwh'),
    elapsed: Duration(minutes: j.integer('minutesCharged')),
    timeToFull: Duration(minutes: j.integer('minutesToFull')),
    notifyAtFull: j.flag('notifyAtFull'),
    status: j.enumOf('status', ChargingStatus.values, ChargingStatus.unlocked),
    startedAt: j.dateOrNull('startedAt'),
    endedAt: j.dateOrNull('endedAt'),
    costInr: j.dbl('costInr'),
    receiptNo: j['receiptNo'] as String?,
    paidWith: j['paidWith'] == null ? null : j.enumOf('paidWith', ChargePayMethod.values, ChargePayMethod.wallet),
  );

  final String id;
  final String stationId;
  final String stationName;
  final String chargerId;
  final String chargerName;
  final String connector;
  final bool fast;
  final double powerKw;

  /// Per minute on AC chargers, per kWh on DC ones.
  final double rateInr;

  /// Battery % when charging started.
  final double startSoc;
  final double soc;
  final double energyKwh;

  /// Time spent charging so far.
  final Duration elapsed;
  final Duration timeToFull;
  final bool notifyAtFull;
  final ChargingStatus status;
  final DateTime? startedAt;
  final DateTime? endedAt;

  /// Running cost while charging; the bill once stopped.
  final double costInr;
  final String? receiptNo;
  final ChargePayMethod? paidWith;

  bool get isLive => status == ChargingStatus.charging || status == ChargingStatus.full;
  bool get billedPerMinute => !fast;

  /// Range at the current charge (the artifact's 42% → 28 km).
  int get rangeKm => (soc * 0.66).round();

  /// `Kaloor Hub · Charger 2`.
  String get where => '$stationName · $chargerName';

  /// `Normal AC · Type 2 · 7.4 kW`.
  String get spec => '${fast ? 'Fast DC' : 'Normal AC'} · $connector · ${_num(powerKw)} kW';

  /// `₹2.5 per minute` / `₹16 per kWh`.
  String get rateLabel => '₹${_num(rateInr)} per ${billedPerMinute ? 'minute' : 'kWh'}';

  /// Kilograms of CO₂ saved against a petrol scooter, per kWh delivered.
  static const co2KgPerKwh = 0.24;
  double get co2SavedKg => energyKwh * co2KgPerKwh;

  static String _num(double v) => v == v.roundToDouble() ? v.toStringAsFixed(0) : '$v';

  ChargingSession copyWith({
    double? soc,
    double? startSoc,
    double? energyKwh,
    Duration? elapsed,
    Duration? timeToFull,
    bool? notifyAtFull,
    ChargingStatus? status,
    DateTime? startedAt,
    DateTime? endedAt,
    double? costInr,
    String? receiptNo,
    ChargePayMethod? paidWith,
  }) => ChargingSession(
    id: id,
    stationId: stationId,
    stationName: stationName,
    chargerId: chargerId,
    chargerName: chargerName,
    connector: connector,
    fast: fast,
    powerKw: powerKw,
    rateInr: rateInr,
    startSoc: startSoc ?? this.startSoc,
    soc: soc ?? this.soc,
    energyKwh: energyKwh ?? this.energyKwh,
    elapsed: elapsed ?? this.elapsed,
    timeToFull: timeToFull ?? this.timeToFull,
    notifyAtFull: notifyAtFull ?? this.notifyAtFull,
    status: status ?? this.status,
    startedAt: startedAt ?? this.startedAt,
    endedAt: endedAt ?? this.endedAt,
    costInr: costInr ?? this.costInr,
    receiptNo: receiptNo ?? this.receiptNo,
    paidWith: paidWith ?? this.paidWith,
  );

  @override
  List<Object?> get props => [
    id,
    chargerId,
    soc,
    energyKwh,
    elapsed,
    timeToFull,
    notifyAtFull,
    status,
    costInr,
    receiptNo,
    paidWith,
  ];
}

/// What the QR code on a charger carries:
/// `snapgo://charger/<stationId>/<chargerId>`, e.g.
/// `snapgo://charger/kaloor-hub/kh-ch2`.
class ChargerQr extends Equatable {
  const ChargerQr(this.stationId, this.chargerId);

  static const scheme = 'snapgo';
  static const host = 'charger';

  final String stationId;
  final String chargerId;

  /// Null when [raw] isn't a SnapGo charger code.
  static ChargerQr? parse(String raw) {
    final uri = Uri.tryParse(raw.trim());
    if (uri == null || uri.scheme.toLowerCase() != scheme || uri.host.toLowerCase() != host) return null;
    final segs = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    if (segs.length != 2) return null;
    return ChargerQr(segs[0], segs[1].toLowerCase());
  }

  String encode() => '$scheme://$host/$stationId/$chargerId';

  @override
  List<Object?> get props => [stationId, chargerId];
}
