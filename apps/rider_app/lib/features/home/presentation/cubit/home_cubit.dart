import 'dart:async';

import 'package:bms_core/bms_core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/ui_state.dart';
import '../../../account/domain/profile_models.dart';
import '../../../account/domain/rider_profile_repository.dart';
import '../../../activity/domain/activity_models.dart';
import '../../../activity/domain/activity_repository.dart';
import '../../../stations/domain/rider_station_repository.dart';
import '../../../stations/domain/station_models.dart';
import '../../../wallet/domain/wallet_models.dart';
import '../../../wallet/domain/wallet_repository.dart';

class HomeState extends Equatable {
  const HomeState({
    this.status = LoadStatus.loading,
    this.profile,
    this.stations = const [],
    this.wallet,
    this.swapsThisMonth = 0,
    this.vehicleIndex = 0,
    this.error,
  });

  final LoadStatus status;
  final RiderProfile? profile;
  final List<RiderStation> stations;
  final WalletSummary? wallet;
  final int swapsThisMonth;

  /// Vehicle shown in the home hero (swipe between a rider's vehicles).
  final int vehicleIndex;
  final String? error;

  Vehicle? get selectedVehicle {
    final vs = profile?.vehicles ?? const <Vehicle>[];
    return vs.isEmpty ? null : vs[vehicleIndex.clamp(0, vs.length - 1)];
  }

  /// Pack fitted in [selectedVehicle].
  BatteryPack? get selectedPack {
    final v = selectedVehicle;
    return v == null ? profile?.pack : profile!.packFor(v);
  }

  RiderStation? get best => stations.where((s) => s.isBest).firstOrNull ?? stations.firstOrNull;

  /// Station used by the quick actions (Reserve / Charge / Scan).
  String get defaultStationId => best?.id ?? 'kaloor-hub';

  HomeState copyWith({
    LoadStatus? status,
    RiderProfile? profile,
    List<RiderStation>? stations,
    WalletSummary? wallet,
    int? swapsThisMonth,
    int? vehicleIndex,
    String? error,
  }) => HomeState(
    status: status ?? this.status,
    profile: profile ?? this.profile,
    stations: stations ?? this.stations,
    wallet: wallet ?? this.wallet,
    swapsThisMonth: swapsThisMonth ?? this.swapsThisMonth,
    vehicleIndex: vehicleIndex ?? this.vehicleIndex,
    error: error,
  );

  @override
  List<Object?> get props => [status, profile, stations, wallet, swapsThisMonth, vehicleIndex, error];
}

/// Dashboard: vehicle + fitted pack, best nearby station, wallet balance.
class HomeCubit extends Cubit<HomeState> {
  HomeCubit({
    required RiderProfileRepository profile,
    required RiderStationRepository stations,
    required WalletRepository wallet,
    required ActivityRepository activity,
  }) : _profile = profile,
       _stations = stations,
       _wallet = wallet,
       _activity = activity,
       super(const HomeState());

  final RiderProfileRepository _profile;
  final RiderStationRepository _stations;
  final WalletRepository _wallet;
  final ActivityRepository _activity;
  final List<StreamSubscription<Object?>> _subs = [];

  Future<void> load() async {
    if (_subs.isEmpty) {
      _subs
        ..add(_profile.watch().listen((p) => _refreshSilently()))
        ..add(_wallet.watch().listen((w) => emit(state.copyWith(wallet: w))));
    }
    emit(state.copyWith(status: LoadStatus.loading));
    await _fetch();
  }

  Future<void> _refreshSilently() => _fetch(silent: true);

  Future<void> _fetch({bool silent = false}) async {
    final results = await Future.wait<Result<Object?>>([
      _profile.profile(),
      _stations.nearbyStations(),
      _wallet.wallet(),
      _activity.impact(ImpactPeriod.month),
    ]);
    if (isClosed) return;
    final failure = results.map((r) => r.failureOrNull).whereType<Failure>().firstOrNull;
    if (failure != null) {
      if (!silent) emit(state.copyWith(status: LoadStatus.failure, error: failure.message));
      return;
    }
    emit(
      state.copyWith(
        status: LoadStatus.ready,
        profile: results[0].valueOrNull! as RiderProfile,
        stations: results[1].valueOrNull! as List<RiderStation>,
        wallet: results[2].valueOrNull! as WalletSummary,
        swapsThisMonth: (results[3].valueOrNull! as ImpactStats).swapsThisMonth,
      ),
    );
  }

  /// Shows vehicle [index] in the hero and its pack in the stats.
  void selectVehicle(int index) {
    final n = state.profile?.vehicles.length ?? 0;
    if (n == 0) return;
    emit(state.copyWith(vehicleIndex: index.clamp(0, n - 1)));
  }

  @override
  Future<void> close() async {
    for (final s in _subs) {
      await s.cancel();
    }
    return super.close();
  }
}
