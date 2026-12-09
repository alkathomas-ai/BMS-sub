import 'dart:async';

import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/view_status.dart';

class InventoryState extends Equatable {
  const InventoryState({
    this.status = ViewStatus.loading,
    this.stock = const [],
    this.requests = const [],
    this.lastSent,
    this.busy = false,
    this.error,
    this.notice,
  });

  final ViewStatus status;
  final List<StationStock> stock;
  final List<PackRequest> requests;

  /// Request sent from this screen (drives the "Request sent" banner).
  final PackRequest? lastSent;
  final bool busy;
  final String? error;
  final String? notice;

  /// Low-stock stations first, then the rest in backend order.
  List<StationStock> get sortedStock => [...stock.where((s) => s.lowStock), ...stock.where((s) => !s.lowStock)];

  List<PackRequest> get sortedRequests => [...requests]..sort((a, b) => b.requestedAt.compareTo(a.requestedAt));

  InventoryState copyWith({
    ViewStatus? status,
    List<StationStock>? stock,
    List<PackRequest>? requests,
    PackRequest? lastSent,
    bool? busy,
    String? error,
    String? notice,
  }) => InventoryState(
    status: status ?? this.status,
    stock: stock ?? this.stock,
    requests: requests ?? this.requests,
    lastSent: lastSent ?? this.lastSent,
    busy: busy ?? this.busy,
    error: error,
    notice: notice,
  );

  @override
  List<Object?> get props => [status, stock, requests, lastSent, busy, error, notice];
}

/// Stock per station, pack requests to the Inventory Manager and transfers.
class InventoryCubit extends Cubit<InventoryState> {
  InventoryCubit(this._repo) : super(const InventoryState()) {
    _subscribe();
  }

  final InventoryRepository _repo;
  final _subs = <StreamSubscription<Object?>>[];

  void _subscribe() {
    for (final s in _subs) {
      unawaited(s.cancel());
    }
    void fail(Object _) => emit(state.copyWith(status: ViewStatus.error, error: 'Couldn’t load inventory.'));
    _subs
      ..clear()
      ..add(
        _repo.watchStock().listen(
          (l) => emit(state.copyWith(status: ViewStatus.ready, stock: l)),
          onError: fail,
        ),
      )
      ..add(
        _repo.watchRequests().listen((l) {
          final sent = state.lastSent == null ? null : l.where((r) => r.id == state.lastSent!.id).firstOrNull;
          emit(state.copyWith(requests: l, lastSent: sent));
        }, onError: fail),
      );
  }

  void retry() {
    emit(state.copyWith(status: ViewStatus.loading));
    _subscribe();
  }

  /// Sends a pack request to the Inventory Manager.
  Future<bool> requestPacks(String stationId, int quantity) async {
    emit(state.copyWith(busy: true));
    final r = await _repo.requestPacks(PackRequestInput(stationId: stationId, quantity: quantity));
    if (isClosed) return false;
    return r.fold(
      (f) {
        emit(state.copyWith(busy: false, error: f.message));
        return false;
      },
      (req) {
        emit(state.copyWith(busy: false, lastSent: req));
        return true;
      },
    );
  }

  /// Confirms the ticked packs; any [missing] ones are reported as a discrepancy.
  Future<void> receive(PackRequest request, {required List<String> received, List<String> missing = const []}) async {
    emit(state.copyWith(busy: true));
    final results = <Result<PackRequest>>[
      if (received.isNotEmpty) await _repo.confirmReceived(request.id, received),
      if (missing.isNotEmpty) await _repo.reportMissing(request.id, missing),
    ];
    if (isClosed) return;
    final failure = results.map((r) => r.failureOrNull).nonNulls.firstOrNull;
    if (failure != null) {
      emit(state.copyWith(busy: false, error: failure.message));
      return;
    }
    final id = request.displayId;
    emit(
      state.copyWith(
        busy: false,
        notice: missing.isNotEmpty
            ? 'Reported ${missing.length} missing on $id · the Inventory Manager will follow up'
            : 'Confirmed ${received.length} ${received.length == 1 ? 'pack' : 'packs'} on $id',
      ),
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
