import 'dart:async';

import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/view_status.dart';
import '../../domain/fault_types.dart';

class ReportFaultState extends Equatable {
  const ReportFaultState({
    this.status = ViewStatus.loading,
    this.stations = const [],
    this.alerts = const [],
    this.stationId,
    this.kind = AssetKind.bay,
    this.cabinetId = 'C1',
    this.bayNumber,
    this.chargerId,
    this.faultType,
    this.customTitle = '',
    this.priority = Priority.high,
    this.photo = false,
    this.notes = '',
    this.submitting = false,
    this.submitted,
    this.error,
  });

  final ViewStatus status;
  final List<Station> stations;
  final List<Alert> alerts;
  final String? stationId;
  final AssetKind kind;
  final String cabinetId;

  /// Picked bay; null until the manager picks one (or it is pre-filled).
  final int? bayNumber;
  final String? chargerId;

  /// Selected tile label (see [FaultType]).
  final String? faultType;

  /// Title typed for an "Other" fault (becomes the work-order title).
  final String customTitle;

  /// "How urgent?" — High (4 h) / Medium (8 h) / Low (24 h). The issue
  /// repository takes it as the issue priority, which sets the SLA.
  final Priority priority;
  final bool photo;
  final String notes;
  final bool submitting;
  final Issue? submitted;

  /// One-shot error message for a toast.
  final String? error;

  Station? get station => stations.where((s) => s.id == stationId).firstOrNull;
  bool get hasEvidence => photo || notes.trim().isNotEmpty;
  bool get isOther => faultType == FaultType.otherLabel;
  bool get hasTitle => !isOther || customTitle.trim().isNotEmpty;

  /// Step 1 "Where": a station plus a bay or charger.
  bool get whereDone => station != null && (kind == AssetKind.bay ? bayNumber != null : chargerId != null);

  /// Step 2 "What": a fault type (and a title for "Other").
  bool get whatDone => faultType != null && hasTitle;

  /// Step 3 "Photo or note".
  bool get evidenceDone => hasEvidence;

  int get stepsDone => [whereDone, whatDone, evidenceDone].where((d) => d).length;

  bool get valid => whereDone && whatDone && evidenceDone;

  /// Disabled-button hint: what is still missing.
  String get hint => station == null
      ? 'Pick a station'
      : !whereDone
      ? (kind == AssetKind.bay ? 'Pick a bay' : 'Pick a charger')
      : faultType == null
      ? 'Pick what’s wrong'
      : !hasTitle
      ? 'Add a title for the fault'
      : 'Add a note or a photo';

  /// The picked bay, when it exists at the station.
  Bay? get bay => bayNumber == null ? null : station?.bay(cabinetId, bayNumber!);

  /// `C1 · Bay 4` / `Charger 2`.
  String get assetLabel => kind == AssetKind.bay
      ? (bayNumber == null ? cabinetId : '$cabinetId · Bay $bayNumber')
      : (station?.chargers.where((c) => c.id == chargerId).firstOrNull?.name ?? chargerId ?? 'Charger');

  ReportFaultState copyWith({
    ViewStatus? status,
    List<Station>? stations,
    List<Alert>? alerts,
    String? stationId,
    AssetKind? kind,
    String? cabinetId,
    int? Function()? bayNumber,
    String? Function()? chargerId,
    String? Function()? faultType,
    String? customTitle,
    Priority? priority,
    bool? photo,
    String? notes,
    bool? submitting,
    Issue? submitted,
    String? error,
  }) => ReportFaultState(
    status: status ?? this.status,
    stations: stations ?? this.stations,
    alerts: alerts ?? this.alerts,
    stationId: stationId ?? this.stationId,
    kind: kind ?? this.kind,
    cabinetId: cabinetId ?? this.cabinetId,
    bayNumber: bayNumber == null ? this.bayNumber : bayNumber(),
    chargerId: chargerId == null ? this.chargerId : chargerId(),
    faultType: faultType == null ? this.faultType : faultType(),
    customTitle: customTitle ?? this.customTitle,
    priority: priority ?? this.priority,
    photo: photo ?? this.photo,
    notes: notes ?? this.notes,
    submitting: submitting ?? this.submitting,
    submitted: submitted ?? this.submitted,
    error: error,
  );

  @override
  List<Object?> get props => [
    status,
    stations,
    alerts,
    stationId,
    kind,
    cabinetId,
    bayNumber,
    chargerId,
    faultType,
    customTitle,
    priority,
    photo,
    notes,
    submitting,
    submitted,
    error,
  ];
}

/// New work order form: reports an Issue to the Service Manager and locks
/// the asset straight away.
class ReportFaultCubit extends Cubit<ReportFaultState> {
  ReportFaultCubit({
    required StationRepository stations,
    required AlertRepository alerts,
    required IssueRepository issues,
    this.initialStationId,
    this.initialCabinetId,
    this.initialBay,
    this.initialChargerId,
  }) : _stations = stations,
       _alerts = alerts,
       _issues = issues,
       super(const ReportFaultState()) {
    _subscribe();
  }

  final StationRepository _stations;
  final AlertRepository _alerts;
  final IssueRepository _issues;
  final String? initialStationId;
  final String? initialCabinetId;
  final int? initialBay;
  final String? initialChargerId;
  final _subs = <StreamSubscription<Object?>>[];

  void _subscribe() {
    _subs
      ..add(
        _stations.watchStations().listen(
          _onStations,
          onError: (Object _) => emit(state.copyWith(status: ViewStatus.error, error: 'Couldn’t load your stations.')),
        ),
      )
      ..add(_alerts.watchAlerts().listen((l) => emit(state.copyWith(alerts: l)), onError: (Object _) {}));
  }

  void _onStations(List<Station> list) {
    if (state.status != ViewStatus.loading) {
      emit(state.copyWith(stations: list));
      return;
    }
    final online = list.where((s) => s.isOnline).toList();
    final station = online.where((s) => s.id == initialStationId).firstOrNull ?? online.firstOrNull;
    var next = state.copyWith(status: ViewStatus.ready, stations: list, stationId: station?.id);
    if (station != null) {
      if (initialChargerId != null && initialBay == null) {
        next = next.copyWith(kind: AssetKind.charger, chargerId: () => initialChargerId);
      } else {
        final cab = station.cabinets.where((c) => c.id == initialCabinetId).firstOrNull ?? station.cabinets.firstOrNull;
        final faulted = cab?.bays.where((b) => b.state == BayState.faulted && !b.lockedOut).firstOrNull;
        final bay = initialBay ?? faulted?.number;
        next = next.copyWith(
          cabinetId: cab?.id ?? 'C1',
          bayNumber: () => bay,
          chargerId: () => station.chargers.lastOrNull?.id,
          faultType: () => bay == null ? null : FaultType.labelForCode(station.bay(cab?.id ?? '', bay)?.faultCode),
        );
      }
    }
    emit(next);
  }

  void selectStation(String id) {
    final s = state.stations.where((x) => x.id == id).firstOrNull;
    if (s == null || !s.isOnline) return;
    emit(
      state.copyWith(
        stationId: id,
        cabinetId: s.cabinets.firstOrNull?.id ?? 'C1',
        bayNumber: () => null,
        chargerId: () => s.chargers.lastOrNull?.id,
      ),
    );
  }

  /// Switching between bay and charger resets the fault type.
  void selectKind(AssetKind k) {
    if (k == state.kind) return;
    emit(state.copyWith(kind: k, faultType: () => null));
  }

  /// A different cabinet means a different bay: the pick is cleared.
  void selectCabinet(String id) {
    if (id == state.cabinetId) return;
    emit(state.copyWith(cabinetId: id, bayNumber: () => null));
  }

  void selectBay(int n) => emit(state.copyWith(bayNumber: () => n));
  void selectCharger(String id) => emit(state.copyWith(chargerId: () => id));
  void selectFault(String label) => emit(state.copyWith(faultType: () => label));
  void customTitleChanged(String v) => emit(state.copyWith(customTitle: v));
  void selectPriority(Priority p) => emit(state.copyWith(priority: p));
  void togglePhoto() => emit(state.copyWith(photo: !state.photo));
  void notesChanged(String v) => emit(state.copyWith(notes: v));

  Future<void> submit() async {
    final s = state;
    final station = s.station;
    if (!s.valid || s.submitting || station == null) return;
    emit(s.copyWith(submitting: true));
    final type = FaultType.forKind(s.kind).firstWhere((f) => f.label == s.faultType);
    final asset = AssetRef(
      stationId: station.id,
      stationName: station.name,
      kind: s.kind,
      cabinetId: s.kind == AssetKind.bay ? s.cabinetId : null,
      bayNumber: s.kind == AssetKind.bay ? s.bayNumber : null,
      chargerId: s.kind == AssetKind.charger ? s.chargerId : null,
    );
    final alert = s.kind == AssetKind.bay
        ? s.alerts
              .where(
                (a) =>
                    !a.resolved &&
                    a.issueId == null &&
                    a.stationId == station.id &&
                    a.cabinetId == s.cabinetId &&
                    a.bayNumber == s.bayNumber,
              )
              .firstOrNull
        : null;
    final photoName = s.kind == AssetKind.bay
        ? 'bay-${s.cabinetId.toLowerCase()}-${s.bayNumber}.jpg'
        : '${s.chargerId?.toLowerCase().replaceAll(' ', '-')}.jpg';
    final r = await _issues.report(
      ReportIssueInput(
        asset: asset,
        faultType: s.isOther ? s.customTitle.trim() : type.title,
        priority: s.priority,
        note: s.notes.trim(),
        photos: s.photo ? [photoName] : const [],
        alertId: alert?.id,
      ),
    );
    if (isClosed) return;
    r.fold(
      (f) => emit(state.copyWith(submitting: false, error: f.message)),
      (issue) => emit(state.copyWith(submitting: false, submitted: issue)),
    );
  }

  @override
  Future<void> close() async {
    for (final s in _subs) {
      unawaited(s.cancel());
    }
    return super.close();
  }
}
