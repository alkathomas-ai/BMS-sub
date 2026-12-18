import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/action_runner.dart';
import '../../../../core/stream_cubit.dart';
import '../../../../core/ui_feedback.dart';
import '../../../se_van_stock/data/van_stock_repository.dart';

/// SE repair checklist (spec §7.2).
const repairChecklist = [
  'Isolate the bay',
  'Check fan and filter',
  'Read the BMS log',
  'Check charger output',
  'Run a 10-minute charge test',
];

/// Parts offered in the repair picker (from van stock).
const repairParts = ['Cabinet fan 92 mm', 'Air filter', 'Temp sensor NTC'];

/// Root-cause options.
const rootCauses = [
  'Fan failure',
  'Loose connector',
  'Firmware bug',
  'Worn latch',
  'Power supply',
  'Water ingress',
  'Other',
];

/// Can’t-fix reasons: (title, sub).
const holdReasons = [
  ('Needs a part', 'Not in my van'),
  ('Needs help', 'Another engineer or specialist'),
  ('Unsafe to continue', 'Manager alerted now'),
  ('Something else', 'Explain below'),
];

const maxPhotos = 3;

class RepairState extends Equatable implements ActionState<RepairState> {
  const RepairState({
    this.status = LoadStatus.loading,
    this.workOrder,
    this.found = true,
    this.checks = const {},
    this.photos = 0,
    this.parts = const {},
    this.stock,
    this.station,
    this.rootCause,
    this.resolved,
    this.busy = false,
    this.feedback,
    this.error,
  });

  final LoadStatus status;
  final WorkOrder? workOrder;
  final bool found;
  final Set<int> checks;
  final int photos;

  /// Part name → quantity used.
  final Map<String, int> parts;
  final VanStock? stock;

  /// Station of the job (live bay pack readings for the gauge).
  final Station? station;
  final String? rootCause;

  /// Set after "Mark resolved" succeeds (drives the overlay).
  final WorkOrder? resolved;
  @override
  final bool busy;
  @override
  final UiFeedback? feedback;
  final String? error;

  /// The bay being repaired, when it is a bay job.
  Bay? get bay {
    final a = workOrder?.asset;
    if (a == null || a.cabinetId == null || a.bayNumber == null) return null;
    return station?.bay(a.cabinetId!, a.bayNumber!);
  }

  bool get onHold => workOrder?.status == WorkOrderStatus.onHold;
  bool get doorOpened => workOrder?.doorOpened ?? false;

  /// The assigned engineer may open the bay door once on site (brief §4).
  bool get canOpenDoor =>
      workOrder != null && WorkOrderWorkflow.can(workOrder!, WorkOrderAction.openDoor, UserRole.serviceEngineer);

  /// Latest door opening on the work-order log (by the engineer, or the
  /// Service Manager's backup remote unlock).
  WorkOrderEvent? get lastDoorOpening => workOrder?.events.where((e) => e.title.startsWith('Door opened')).lastOrNull;

  int qty(String part) => parts[part] ?? 0;
  int inVan(String part) => stock?.qtyOf(part) ?? 0;

  int get missingChecks => repairChecklist.length - checks.length;

  /// "Still needed:" chips.
  List<String> get missing => [
    if (missingChecks > 0) '$missingChecks checklist ${missingChecks == 1 ? 'item' : 'items'}',
    if (photos < 1) 'a photo',
    if (rootCause == null) 'root cause',
  ];

  bool get canResolve => missing.isEmpty && workOrder?.status == WorkOrderStatus.repairing;

  /// "Cabinet fan 92 mm × 1" entries.
  List<String> get partsUsed => [
    for (final p in repairParts)
      if (qty(p) > 0) '$p × ${qty(p)}',
  ];

  @override
  RepairState withAction({required bool busy, UiFeedback? feedback}) => copyWith(busy: busy, feedback: feedback);

  RepairState copyWith({
    LoadStatus? status,
    WorkOrder? workOrder,
    bool? found,
    Set<int>? checks,
    int? photos,
    Map<String, int>? parts,
    VanStock? stock,
    Station? station,
    String? rootCause,
    WorkOrder? resolved,
    bool? busy,
    UiFeedback? feedback,
    String? error,
  }) => RepairState(
    status: status ?? this.status,
    workOrder: workOrder ?? this.workOrder,
    found: found ?? this.found,
    checks: checks ?? this.checks,
    photos: photos ?? this.photos,
    parts: parts ?? this.parts,
    stock: stock ?? this.stock,
    station: station ?? this.station,
    rootCause: rootCause ?? this.rootCause,
    resolved: resolved ?? this.resolved,
    busy: busy ?? this.busy,
    feedback: feedback ?? this.feedback,
    error: error ?? this.error,
  );

  @override
  List<Object?> get props => [
    status,
    workOrder,
    found,
    checks,
    photos,
    parts,
    stock,
    station,
    rootCause,
    resolved,
    busy,
    feedback,
    error,
  ];
}

/// SE 03 Repairing: open the bay door, checklist, photos, parts, root cause,
/// can’t-fix (on hold) and mark resolved.
class RepairCubit extends Cubit<RepairState> with StreamSubscriptions, ActionRunner<RepairState> {
  RepairCubit(this.id, this._repo, this._van, [this._stations]) : super(const RepairState()) {
    _subscribe();
  }

  final String id;
  final WorkOrderRepository _repo;
  final VanStockRepository _van;
  final StationRepository? _stations;

  void _subscribe() {
    listenTo<WorkOrder?>(
      _repo.watchWorkOrder(id),
      (wo) {
        if (wo == null) {
          emit(state.copyWith(status: LoadStatus.ready, found: false));
          return;
        }
        final first = state.workOrder == null;
        var next = state.copyWith(status: LoadStatus.ready, workOrder: wo, found: true);
        if (first && wo.checklistDone.isNotEmpty) {
          next = next.copyWith(
            checks: {
              for (final (i, c) in repairChecklist.indexed)
                if (wo.checklistDone.contains(c)) i,
            },
          );
        }
        emit(next);
      },
      onError: (e) => emit(state.copyWith(status: LoadStatus.error, error: errorMessage(e))),
    );
    listenTo<VanStock>(_van.watch(), (v) => emit(state.copyWith(stock: v)));
    final stations = _stations;
    if (stations != null) {
      listenTo<List<Station>>(stations.watchStations(), (list) {
        final sid = state.workOrder?.asset.stationId;
        final st = list.where((s) => s.id == sid).firstOrNull;
        if (st != null) emit(state.copyWith(station: st));
      });
    }
  }

  Future<void> retry() async {
    await cancelSubscriptions();
    emit(state.copyWith(status: LoadStatus.loading));
    _subscribe();
  }

  void toggleCheck(int i) {
    final next = {...state.checks};
    if (!next.remove(i)) next.add(i);
    emit(state.copyWith(checks: next));
  }

  void addPhoto() {
    if (state.photos < maxPhotos) emit(state.copyWith(photos: state.photos + 1));
  }

  void removePhoto() {
    if (state.photos > 0) emit(state.copyWith(photos: state.photos - 1));
  }

  /// Quantity clamped to 0..van stock.
  void setPart(String part, int qty) {
    final q = qty.clamp(0, state.inVan(part));
    emit(state.copyWith(parts: {...state.parts, part: q}));
  }

  void setRootCause(String cause) => emit(state.copyWith(rootCause: cause));

  /// Opens the bay door on site; logged on the work order and both managers
  /// are notified by the backend.
  Future<WorkOrder?> openDoor() => run(() => _repo.openDoor(id), success: 'Door opened · logged');

  Future<WorkOrder?> putOnHold(String reason, String finding) {
    if (finding.trim().isEmpty) {
      toast('Say what you found.');
      return Future.value();
    }
    return run(() => _repo.putOnHold(id, reason: reason, finding: finding.trim()));
  }

  Future<WorkOrder?> resume() => run(() => _repo.resume(id));

  Future<WorkOrder?> resolve({String notes = ''}) async {
    if (!state.canResolve) {
      toast('Still needed: ${state.missing.join(', ')}');
      return null;
    }
    final used = {...state.parts}..removeWhere((_, q) => q <= 0);
    final wo = await run(
      () => _repo.resolve(
        id,
        ResolveInput(
          checklistDone: [for (final i in state.checks.toList()..sort()) repairChecklist[i]],
          photoCount: state.photos,
          rootCause: state.rootCause!,
          parts: state.partsUsed,
          notes: notes.trim().isEmpty ? null : notes.trim(),
          summary: notes.trim().isEmpty ? null : notes.trim(),
        ),
      ),
    );
    if (wo == null) return null;
    if (used.isNotEmpty) await _van.consume(used);
    if (!isClosed) emit(state.copyWith(resolved: wo));
    return wo;
  }
}
