import 'package:bms_core/bms_core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/ui_state.dart';
import '../../../account/domain/profile_models.dart';
import '../../../account/domain/rider_profile_repository.dart';
import '../../../stations/domain/rider_station_repository.dart';
import '../../../stations/domain/station_models.dart';
import '../../domain/support_models.dart';
import '../../domain/support_repository.dart';

class SupportState extends Equatable {
  const SupportState({
    this.status = LoadStatus.loading,
    this.contact,
    this.tickets = const [],
    this.slot = CallbackSlot.asap,
    this.requesting = false,
    this.reporting,
    this.error,
    this.message,
  });

  final LoadStatus status;
  final SupportContact? contact;
  final List<SupportTicket> tickets;
  final CallbackSlot slot;
  final bool requesting;

  /// Category being reported (tile shows progress).
  final IssueCategory? reporting;
  final String? error;
  final UiMessage? message;

  SupportTicket? get openTicket => tickets.where((t) => t.status != TicketStatus.fixed).firstOrNull;

  SupportState copyWith({
    LoadStatus? status,
    SupportContact? contact,
    List<SupportTicket>? tickets,
    CallbackSlot? slot,
    bool? requesting,
    IssueCategory? reporting,
    bool clearReporting = false,
    String? error,
    UiMessage? message,
  }) => SupportState(
    status: status ?? this.status,
    contact: contact ?? this.contact,
    tickets: tickets ?? this.tickets,
    slot: slot ?? this.slot,
    requesting: requesting ?? this.requesting,
    reporting: clearReporting ? null : (reporting ?? this.reporting),
    error: error ?? this.error,
    message: message ?? this.message,
  );

  @override
  List<Object?> get props => [status, contact, tickets, slot, requesting, reporting, error, message];
}

/// What the rider can pick from when reporting an issue.
class ReportOptions extends Equatable {
  const ReportOptions({required this.stations, required this.packs, this.initialStationId});
  final List<RiderStation> stations;

  /// Pack id → vehicle it is in (`SnapGo S1 · KL-07 EV 2041`).
  final Map<String, String> packs;
  final String? initialStationId;

  @override
  List<Object?> get props => [stations, packs, initialStationId];
}

class SupportCubit extends Cubit<SupportState> {
  SupportCubit(this._repo, {RiderStationRepository? stations, RiderProfileRepository? profile})
    : _stations = stations,
      _profile = profile,
      super(const SupportState());
  final SupportRepository _repo;
  final RiderStationRepository? _stations;
  final RiderProfileRepository? _profile;

  /// Choices for the report form: nearby stations (with their cabinets and
  /// bays) and the rider's packs, pre-selecting where they last swapped.
  Future<Result<ReportOptions>> reportOptions() async {
    final stations = await (_stations?.nearbyStations() ?? Future.value(const Result.ok(<RiderStation>[])));
    final profile = await (_profile?.profile() ?? Future.value(const Result<RiderProfile?>.ok(null)));
    final f = stations.failureOrNull ?? profile.failureOrNull;
    if (f != null) return Result.err(f);
    final list = stations.valueOrNull!;
    final p = profile.valueOrNull;
    final packs = <(String, String)>[
      if (p != null)
        for (final v in p.vehicles) (p.packFor(v).id, '${v.model} · ${v.registration}'),
    ];
    final lastStation = p?.pack.lastSwapStation;
    final initial =
        list.where((s) => s.name == lastStation).firstOrNull ??
        list.where((s) => s.isBest).firstOrNull ??
        list.firstOrNull;
    return Result.ok(
      ReportOptions(stations: list, packs: {for (final (id, label) in packs) id: label}, initialStationId: initial?.id),
    );
  }

  Future<void> load() async {
    emit(state.copyWith(status: LoadStatus.loading));
    final results = await Future.wait<Result<Object?>>([_repo.contact(), _repo.tickets()]);
    if (isClosed) return;
    final f = results.map((r) => r.failureOrNull).whereType<Failure>().firstOrNull;
    if (f != null) {
      emit(state.copyWith(status: LoadStatus.failure, error: f.message));
      return;
    }
    emit(
      state.copyWith(
        status: LoadStatus.ready,
        contact: results[0].valueOrNull! as SupportContact,
        tickets: results[1].valueOrNull! as List<SupportTicket>,
      ),
    );
  }

  void selectSlot(CallbackSlot s) => emit(state.copyWith(slot: s));

  Future<void> requestCallback() async {
    if (state.requesting) return;
    emit(state.copyWith(requesting: true));
    final r = await _repo.requestCallback(state.slot);
    if (isClosed) return;
    final when = state.slot == CallbackSlot.asap ? 'soon' : 'in the ${state.slot.label.toLowerCase()}';
    r.fold(
      (f) => emit(state.copyWith(requesting: false, message: uiMessage(f.message, error: true))),
      (_) => emit(state.copyWith(requesting: false, message: uiMessage('We’ll call you back $when'))),
    );
  }

  Future<SupportTicket?> report(IssueReport report) async {
    if (state.reporting != null) return null;
    emit(state.copyWith(reporting: report.category));
    final r = await _repo.reportIssue(report);
    if (isClosed) return null;
    return r.fold(
      (f) {
        emit(state.copyWith(clearReporting: true, message: uiMessage(f.message, error: true)));
        return null;
      },
      (t) {
        emit(
          state.copyWith(
            clearReporting: true,
            tickets: [t, ...state.tickets],
            message: uiMessage('Ticket ${t.id} opened'),
          ),
        );
        return t;
      },
    );
  }
}
