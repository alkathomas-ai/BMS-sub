import 'dart:async';

import 'package:bms_core/bms_core.dart';
import 'package:equatable/equatable.dart';

/// Canonical 8-stage onboarding tracker (spec §6, `OnbAssignLight`).
enum OnboardingStage {
  requested('Requested on tenant website'),
  approved('Approved by Admin'),
  siteInspection('Site inspection'),
  siteReview('Site report · your review'),
  adminStockCheck('Admin stock check'),
  hardwareDelivered('Hardware delivered'),
  installation('Installation and handover'),
  live('Station live')
  ;

  const OnboardingStage(this.label);
  final String label;

  /// 1-based step ("Step 3 of 8").
  int get step => index + 1;
}

/// Engineer's site report (SE 08).
class SiteReport extends Equatable {
  const SiteReport({
    required this.checks,
    required this.cabinets,
    required this.batteries,
    required this.chargers,
    required this.photos,
    required this.sentAt,
    required this.engineerName,
  });

  final List<String> checks;
  final int cabinets;
  final int batteries;
  final int chargers;
  final int photos;
  final DateTime sentAt;
  final String engineerName;

  @override
  List<Object?> get props => [checks, cabinets, batteries, chargers, photos, sentAt, engineerName];
}

/// Station onboarding request SR-0412 (Station7 · Edappally).
class OnboardingRequest extends Equatable {
  const OnboardingRequest({
    required this.id,
    required this.stationName,
    required this.area,
    required this.location,
    required this.applicant,
    required this.appliedAt,
    required this.stage,
    this.notes = 'Covered parking, 24 h access',
    this.cabinets = 2,
    this.batteries = 24,
    this.chargers = 2,
    this.siteEngineerId,
    this.siteEngineerName,
    this.siteReport,
    this.installEngineerId,
    this.installEngineerName,
    this.rejectedReason,
    this.liveAt,
    this.handoverTo = 'Sneha Pillai',
    this.handoverPhone = '+91 98470 10000',
  });

  final String id;
  final String stationName;
  final String area;
  final String location;
  final String applicant;
  final DateTime appliedAt;
  final OnboardingStage stage;
  final String notes;
  final int cabinets;
  final int batteries;
  final int chargers;
  final String? siteEngineerId;
  final String? siteEngineerName;
  final SiteReport? siteReport;
  final String? installEngineerId;
  final String? installEngineerName;
  final String? rejectedReason;
  final DateTime? liveAt;
  final String handoverTo;
  final String handoverPhone;

  String get title => '$stationName · $area';
  String get siteJobId => 'SV-${id.split('-').last}';
  String get installJobId => 'IN-${id.split('-').last}';
  bool get rejected => rejectedReason != null;

  /// The Service Manager has something to do at this stage.
  bool get needsManager =>
      !rejected &&
      ((stage == OnboardingStage.siteInspection && siteEngineerId == null) ||
          stage == OnboardingStage.siteReview ||
          (stage == OnboardingStage.hardwareDelivered && installEngineerId == null));

  OnboardingRequest copyWith({
    OnboardingStage? stage,
    String? siteEngineerId,
    String? siteEngineerName,
    SiteReport? siteReport,
    String? installEngineerId,
    String? installEngineerName,
    String? rejectedReason,
    DateTime? liveAt,
  }) => OnboardingRequest(
    id: id,
    stationName: stationName,
    area: area,
    location: location,
    applicant: applicant,
    appliedAt: appliedAt,
    stage: stage ?? this.stage,
    notes: notes,
    cabinets: cabinets,
    batteries: batteries,
    chargers: chargers,
    siteEngineerId: siteEngineerId ?? this.siteEngineerId,
    siteEngineerName: siteEngineerName ?? this.siteEngineerName,
    siteReport: siteReport ?? this.siteReport,
    installEngineerId: installEngineerId ?? this.installEngineerId,
    installEngineerName: installEngineerName ?? this.installEngineerName,
    rejectedReason: rejectedReason ?? this.rejectedReason,
    liveAt: liveAt ?? this.liveAt,
    handoverTo: handoverTo,
    handoverPhone: handoverPhone,
  );

  @override
  List<Object?> get props => [
    id,
    stage,
    siteEngineerId,
    siteReport,
    installEngineerId,
    rejectedReason,
    liveAt,
  ];
}

/// Station onboarding is not part of the shared repositories yet, so the
/// Service app keeps its own contract (to be promoted to `bms_shared`).
abstract interface class OnboardingRepository {
  Stream<OnboardingRequest> watch();
  Future<Result<OnboardingRequest>> assignSiteInspection(String engineerId, String engineerName);
  Future<Result<OnboardingRequest>> submitSiteReport(SiteReport report);
  Future<Result<OnboardingRequest>> approveSiteReport();
  Future<Result<OnboardingRequest>> rejectSite(String reason);
  Future<Result<OnboardingRequest>> assignInstallation(String engineerId, String engineerName);
  Future<Result<OnboardingRequest>> handOver();
  Future<void> dispose();
}

/// In-memory implementation; simulates the Admin stock check and the
/// hardware delivery after the SM approves the site report.
class InMemoryOnboardingRepository implements OnboardingRepository {
  InMemoryOnboardingRepository({required Clock clock, this.pace = 1.0}) : _clock = clock {
    final now = clock.now();
    _value = OnboardingRequest(
      id: 'SR-0412',
      stationName: 'Station7',
      area: 'Edappally',
      location: 'NH 66 service road, Edappally',
      applicant: 'GreenMile Fleet',
      appliedAt: now.subtract(const Duration(days: 7)),
      stage: OnboardingStage.siteInspection,
    );
  }

  final Clock _clock;

  /// Multiplier for the simulated Admin / logistics delays (tests use 0).
  final double pace;
  late OnboardingRequest _value;
  final _changes = StreamController<OnboardingRequest>.broadcast(sync: true);
  Timer? _timer;

  OnboardingRequest get current => _value;

  @override
  Stream<OnboardingRequest> watch() async* {
    yield _value;
    yield* _changes.stream;
  }

  Future<Result<OnboardingRequest>> _set(
    OnboardingRequest Function(OnboardingRequest r) change, {
    OnboardingStage? from,
  }) async {
    if (from != null && _value.stage != from) {
      return Result.err(ConflictFailure('${_value.id} is at “${_value.stage.label}” now. Refresh and try again.'));
    }
    if (_value.rejected) return const Result.err(ConflictFailure('This site was rejected.'));
    _value = change(_value);
    if (!_changes.isClosed) _changes.add(_value);
    return Result.ok(_value);
  }

  @override
  Future<Result<OnboardingRequest>> assignSiteInspection(String engineerId, String engineerName) => _set(
    (r) => r.copyWith(siteEngineerId: engineerId, siteEngineerName: engineerName),
    from: OnboardingStage.siteInspection,
  );

  @override
  Future<Result<OnboardingRequest>> submitSiteReport(SiteReport report) => _set(
    (r) => r.copyWith(stage: OnboardingStage.siteReview, siteReport: report),
    from: OnboardingStage.siteInspection,
  );

  @override
  Future<Result<OnboardingRequest>> approveSiteReport() async {
    final r = await _set((r) => r.copyWith(stage: OnboardingStage.adminStockCheck), from: OnboardingStage.siteReview);
    if (r.isOk) {
      _timer?.cancel();
      _timer = Timer(Duration(milliseconds: (8000 * pace).round()), () {
        unawaited(
          _set((r) => r.copyWith(stage: OnboardingStage.hardwareDelivered), from: OnboardingStage.adminStockCheck),
        );
      });
    }
    return r;
  }

  @override
  Future<Result<OnboardingRequest>> rejectSite(String reason) async {
    if (reason.trim().isEmpty) return const Result.err(ValidationFailure('Add a reason for the applicant.'));
    return _set((r) => r.copyWith(rejectedReason: reason.trim()), from: OnboardingStage.siteReview);
  }

  @override
  Future<Result<OnboardingRequest>> assignInstallation(String engineerId, String engineerName) => _set(
    (r) => r.copyWith(
      stage: OnboardingStage.installation,
      installEngineerId: engineerId,
      installEngineerName: engineerName,
    ),
    from: OnboardingStage.hardwareDelivered,
  );

  @override
  Future<Result<OnboardingRequest>> handOver() => _set(
    (r) => r.copyWith(stage: OnboardingStage.live, liveAt: _clock.now()),
    from: OnboardingStage.installation,
  );

  @override
  Future<void> dispose() async {
    _timer?.cancel();
    await _changes.close();
  }
}
