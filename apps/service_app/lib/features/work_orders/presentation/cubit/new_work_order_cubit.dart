import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/action_runner.dart';
import '../../../../core/stream_cubit.dart';
import '../../../../core/ui_feedback.dart';

enum AssetChoice { bay, charger }

/// Fault types on the create form (spec §7.2).
const faultTypes = [
  'Cell over-temperature',
  'Door lock fault',
  'Comms loss',
  'Pack not detected',
  'Charger no output',
  'Other',
];

class NewWorkOrderState extends Equatable implements ActionState<NewWorkOrderState> {
  const NewWorkOrderState({
    this.status = LoadStatus.loading,
    this.stations = const [],
    this.stationId,
    this.kind = AssetChoice.bay,
    this.cabinetId = 'C1',
    this.bay = 4,
    this.charger = 'Charger 1',
    this.fault = 'Cell over-temperature',
    this.priority = Priority.high,
    this.busy = false,
    this.feedback,
    this.error,
  });

  final LoadStatus status;
  final List<Station> stations;
  final String? stationId;
  final AssetChoice kind;
  final String cabinetId;
  final int bay;
  final String charger;
  final String fault;
  final Priority priority;
  @override
  final bool busy;
  @override
  final UiFeedback? feedback;
  final String? error;

  Station? get station => stations.where((s) => s.id == stationId).firstOrNull;

  List<String> get cabinets => station?.cabinets.map((c) => c.id).toList() ?? const ['C1'];
  List<String> get chargers {
    final list = station?.chargers.map((c) => c.name).toList() ?? const <String>[];
    return list.isEmpty ? const ['Charger 1', 'Charger 2'] : list;
  }

  Bay? bayAt(int n) => station?.bay(cabinetId, n);

  AssetRef? get asset {
    final s = station;
    if (s == null) return null;
    return kind == AssetChoice.bay
        ? AssetRef(
            stationId: s.id,
            stationName: s.name,
            kind: AssetKind.bay,
            cabinetId: cabinetId,
            bayNumber: bay,
            packId: bayAt(bay)?.pack?.id,
          )
        : AssetRef(stationId: s.id, stationName: s.name, kind: AssetKind.charger, chargerId: charger);
  }

  /// "Station1 · C1 · Bay 4" / "Station1 · AC charger 1".
  String get assetLabel {
    final s = station?.name ?? '';
    return kind == AssetChoice.bay ? '$s · $cabinetId · Bay $bay' : '$s · AC ${charger.toLowerCase()}';
  }

  @override
  NewWorkOrderState withAction({required bool busy, UiFeedback? feedback}) => copyWith(busy: busy, feedback: feedback);

  NewWorkOrderState copyWith({
    LoadStatus? status,
    List<Station>? stations,
    String? stationId,
    AssetChoice? kind,
    String? cabinetId,
    int? bay,
    String? charger,
    String? fault,
    Priority? priority,
    bool? busy,
    UiFeedback? feedback,
    String? error,
  }) => NewWorkOrderState(
    status: status ?? this.status,
    stations: stations ?? this.stations,
    stationId: stationId ?? this.stationId,
    kind: kind ?? this.kind,
    cabinetId: cabinetId ?? this.cabinetId,
    bay: bay ?? this.bay,
    charger: charger ?? this.charger,
    fault: fault ?? this.fault,
    priority: priority ?? this.priority,
    busy: busy ?? this.busy,
    feedback: feedback ?? this.feedback,
    error: error ?? this.error,
  );

  @override
  List<Object?> get props => [
    status,
    stations,
    stationId,
    kind,
    cabinetId,
    bay,
    charger,
    fault,
    priority,
    busy,
    feedback,
    error,
  ];
}

/// SM 06 New work order.
class NewWorkOrderCubit extends Cubit<NewWorkOrderState> with StreamSubscriptions, ActionRunner<NewWorkOrderState> {
  NewWorkOrderCubit(this._stations, this._repo) : super(const NewWorkOrderState()) {
    _subscribe();
  }

  final StationRepository _stations;
  final WorkOrderRepository _repo;

  void _subscribe() {
    listenTo<List<Station>>(
      _stations.watchStations(),
      (list) => emit(
        state.copyWith(
          status: LoadStatus.ready,
          stations: list,
          stationId: state.stationId ?? list.firstOrNull?.id,
        ),
      ),
      onError: (e) => emit(state.copyWith(status: LoadStatus.error, error: errorMessage(e))),
    );
  }

  Future<void> retry() async {
    await cancelSubscriptions();
    emit(state.copyWith(status: LoadStatus.loading));
    _subscribe();
  }

  void selectStation(String id) {
    final next = state.copyWith(stationId: id);
    emit(next.copyWith(cabinetId: next.cabinets.first, charger: next.chargers.first));
  }

  void setKind(AssetChoice k) => emit(state.copyWith(kind: k));
  void setCabinet(String c) => emit(state.copyWith(cabinetId: c));
  void setBay(int b) => emit(state.copyWith(bay: b));
  void setCharger(String c) => emit(state.copyWith(charger: c));
  void setFault(String f) => emit(state.copyWith(fault: f));
  void setPriority(Priority p) => emit(state.copyWith(priority: p));

  Future<WorkOrder?> create(String notes) {
    final asset = state.asset;
    if (asset == null) {
      toast('Pick a station first.');
      return Future.value();
    }
    return run(
      () => _repo.create(
        CreateWorkOrderInput(
          asset: asset,
          title: state.fault,
          priority: state.priority,
          description: notes.trim().isEmpty ? null : notes.trim(),
        ),
      ),
    );
  }
}
