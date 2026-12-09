import 'package:equatable/equatable.dart';

import '../../../core/json.dart';

enum UnlockMethod {
  qr('QR'),
  card('Card'),
  nfc('NFC'),
  otp('OTP')
  ;

  const UnlockMethod(this.label);
  final String label;
}

enum CheckType {
  accountActive('Account active'),
  kycVerified('KYC verified'),
  planActive('Plan active'),
  noUnpaidDues('No unpaid dues'),
  vehicleActive('Vehicle active')
  ;

  const CheckType(this.label);
  final String label;
}

enum CheckStatus { pending, checking, passed, failed }

class EligibilityCheck extends Equatable {
  const EligibilityCheck(this.type, this.status, {this.detail});

  factory EligibilityCheck.fromJson(Json j) => EligibilityCheck(
    j.enumOf('type', CheckType.values, CheckType.accountActive),
    j.enumOf('status', CheckStatus.values, CheckStatus.pending),
    detail: j.strOrNull('detail'),
  );

  final CheckType type;
  final CheckStatus status;

  /// e.g. "₹455 unpaid dues".
  final String? detail;

  EligibilityCheck withStatus(CheckStatus s, {String? detail}) => EligibilityCheck(type, s, detail: detail);

  @override
  List<Object?> get props => [type, status, detail];
}

class BayRef extends Equatable {
  const BayRef(this.cabinetId, this.bayNumber, {this.locationHint = ''});

  factory BayRef.fromJson(Json j) =>
      BayRef(j.str('cabinetId'), j.integer('bayNumber'), locationHint: j.str('locationHint'));

  final String cabinetId;
  final int bayNumber;
  final String locationHint;

  /// "C1 · Bay 4"
  String get label => '$cabinetId · Bay $bayNumber';

  @override
  List<Object?> get props => [cabinetId, bayNumber];
}

class PackInfo extends Equatable {
  const PackInfo({required this.id, required this.soc, this.healthPct, this.tempC});

  factory PackInfo.fromJson(Json j) => PackInfo(
    id: j.str('id'),
    soc: j.integer('soc'),
    healthPct: (j['healthPct'] as num?)?.toInt(),
    tempC: (j['tempC'] as num?)?.toDouble(),
  );

  final String id;
  final int soc;
  final int? healthPct;
  final double? tempC;

  @override
  List<Object?> get props => [id, soc, healthPct, tempC];
}

/// Swap session lifecycle. `intro` is the "How it works" screen before the
/// cabinet is scanned.
enum SwapStatus {
  intro,
  scanning,
  checking,
  locked,
  verified,
  returning,
  verifyingPack,
  packRejected,
  pickingUp,
  fitting,
  completed,
  cancelled,
}

class SwapReceipt extends Equatable {
  const SwapReceipt({
    required this.swapId,
    required this.stationName,
    required this.cabinetRoute,
    required this.completedAt,
    required this.returned,
    required this.taken,
    required this.vehicleName,
    required this.registration,
    required this.planLabel,
    required this.amountInr,
    required this.swapsThisMonth,
    required this.co2SavedKg,
    required this.co2TotalKg,
    required this.rangeKm,
  });

  factory SwapReceipt.fromJson(Json j) => SwapReceipt(
    swapId: j.str('swapId'),
    stationName: j.str('stationName'),
    cabinetRoute: j.str('cabinetRoute'),
    completedAt: j.date('completedAt'),
    returned: PackInfo.fromJson(j.obj('returned')),
    taken: PackInfo.fromJson(j.obj('taken')),
    vehicleName: j.str('vehicleName'),
    registration: j.str('registration'),
    planLabel: j.str('planLabel'),
    amountInr: j.dbl('amountInr'),
    swapsThisMonth: j.integer('swapsThisMonth'),
    co2SavedKg: j.dbl('co2SavedKg'),
    co2TotalKg: j.dbl('co2TotalKg'),
    rangeKm: j.integer('rangeKm'),
  );

  final String swapId;
  final String stationName;

  /// "C1 → C2"
  final String cabinetRoute;
  final DateTime completedAt;
  final PackInfo returned;
  final PackInfo taken;
  final String vehicleName;
  final String registration;
  final String planLabel;
  final double amountInr;
  final int swapsThisMonth;
  final double co2SavedKg;
  final double co2TotalKg;
  final int rangeKm;

  @override
  List<Object?> get props => [swapId, completedAt, returned, taken, amountInr, swapsThisMonth];
}

class SwapSession extends Equatable {
  const SwapSession({
    required this.id,
    required this.stationId,
    required this.stationName,
    required this.status,
    required this.checks,
    required this.returnBay,
    required this.pickupBay,
    required this.returnedPack,
    required this.newPack,
    required this.vehicleRegistration,
    this.reservationId,
    this.method,
    this.duesInr = 0,
    this.receipt,
    this.rejectionReason,
  });

  factory SwapSession.fromJson(Json j) => SwapSession(
    id: j.str('id'),
    stationId: j.str('stationId'),
    stationName: j.str('stationName'),
    status: j.enumOf('status', SwapStatus.values, SwapStatus.intro),
    checks: j.list('checks').map(EligibilityCheck.fromJson).toList(),
    returnBay: BayRef.fromJson(j.obj('returnBay')),
    pickupBay: BayRef.fromJson(j.obj('pickupBay')),
    returnedPack: PackInfo.fromJson(j.obj('returnedPack')),
    newPack: PackInfo.fromJson(j.obj('newPack')),
    vehicleRegistration: j.str('vehicleRegistration'),
    reservationId: j.strOrNull('reservationId'),
    method: j['method'] == null ? null : j.enumOf('method', UnlockMethod.values, UnlockMethod.qr),
    duesInr: j.dbl('duesInr'),
    receipt: j['receipt'] == null ? null : SwapReceipt.fromJson(j.obj('receipt')),
    rejectionReason: j.strOrNull('rejectionReason'),
  );

  final String id;
  final String stationId;
  final String stationName;
  final SwapStatus status;
  final List<EligibilityCheck> checks;
  final BayRef returnBay;
  final BayRef pickupBay;
  final PackInfo returnedPack;
  final PackInfo newPack;
  final String vehicleRegistration;
  final String? reservationId;
  final UnlockMethod? method;

  /// Outstanding dues found by the eligibility check (0 when clear).
  final double duesInr;
  final SwapReceipt? receipt;
  final String? rejectionReason;

  EligibilityCheck? check(CheckType t) => checks.where((c) => c.type == t).firstOrNull;

  SwapSession copyWith({
    SwapStatus? status,
    List<EligibilityCheck>? checks,
    UnlockMethod? method,
    double? duesInr,
    SwapReceipt? receipt,
    String? rejectionReason,
    PackInfo? returnedPack,
  }) => SwapSession(
    id: id,
    stationId: stationId,
    stationName: stationName,
    status: status ?? this.status,
    checks: checks ?? this.checks,
    returnBay: returnBay,
    pickupBay: pickupBay,
    returnedPack: returnedPack ?? this.returnedPack,
    newPack: newPack,
    vehicleRegistration: vehicleRegistration,
    reservationId: reservationId,
    method: method ?? this.method,
    duesInr: duesInr ?? this.duesInr,
    receipt: receipt ?? this.receipt,
    rejectionReason: rejectionReason ?? this.rejectionReason,
  );

  @override
  List<Object?> get props => [id, status, checks, method, duesInr, receipt, rejectionReason, returnedPack];
}
