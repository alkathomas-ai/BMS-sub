import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/ui_state.dart';
import '../../domain/rider_station_repository.dart';
import '../../domain/station_models.dart';

class StationDetailState extends Equatable {
  const StationDetailState({this.status = LoadStatus.loading, this.station, this.cabinetIndex, this.error});

  final LoadStatus status;
  final RiderStation? station;

  /// Selected cabinet tab; defaults to the cabinet holding a reserved pack.
  final int? cabinetIndex;
  final String? error;

  int get selectedCabinet {
    if (cabinetIndex != null) return cabinetIndex!;
    final cabs = station?.cabinets ?? const [];
    final i = cabs.indexWhere((c) => c.bays.any((b) => b.state == BayState.reserved));
    return i < 0 ? 0 : i;
  }

  @override
  List<Object?> get props => [status, station, cabinetIndex, error];
}

class StationDetailCubit extends Cubit<StationDetailState> {
  StationDetailCubit(this._repo, this.stationId) : super(const StationDetailState());
  final RiderStationRepository _repo;
  final String stationId;

  Future<void> load() async {
    emit(StationDetailState(cabinetIndex: state.cabinetIndex));
    final r = await _repo.station(stationId);
    if (isClosed) return;
    r.fold(
      (f) => emit(StationDetailState(status: LoadStatus.failure, error: f.message)),
      (s) => emit(StationDetailState(status: LoadStatus.ready, station: s, cabinetIndex: state.cabinetIndex)),
    );
  }

  void selectCabinet(int i) =>
      emit(StationDetailState(status: state.status, station: state.station, cabinetIndex: i, error: state.error));
}
