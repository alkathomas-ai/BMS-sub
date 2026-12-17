import 'dart:async';

import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';

import '../../domain/inputs.dart';
import '../../domain/repositories.dart';
import '../../domain/work_order_workflow.dart';
import 'fixtures.dart';

/// Something that happened in the backend; the [ScenarioDirector] reacts to
/// these to play the other people in the workflow.
class BackendEvent {
  const BackendEvent(this.type, this.id, this.actor);
  final String type;
  final String id;
  final AppUser actor;

  @override
  String toString() => 'BackendEvent($type, $id, ${actor.name})';
}

/// In-process stand-in for the BMS backend.
///
/// * Implements every repository contract, so the apps talk to it exactly as
///   they will talk to the REST implementation.
/// * Enforces the same rules a server would: role checks and state
///   transitions through [WorkOrderWorkflow], bay locking, per-user
///   visibility and per-user notifications.
/// * Supports latency, offline mode and one-shot failure injection, so
///   loading / error / offline states can be exercised.
///
/// Every mutating method takes an optional `actor`; when omitted the signed-in
/// [currentUser] acts. The scenario director passes other people explicitly.
class BmsMockBackend
    implements
        StationRepository,
        AlertRepository,
        IssueRepository,
        WorkOrderRepository,
        MessageRepository,
        EngineerRepository,
        InventoryRepository,
        NotificationRepository {
  BmsMockBackend({
    Clock clock = const SystemClock(),
    SeedStage stage = SeedStage.beforeReport,
    this.latency = const Duration(milliseconds: 350),
  }) : _clock = clock {
    final f = Fixtures(clock.now(), stage);
    _stations = f.stations();
    _alerts = f.alerts();
    _issues = f.issues();
    _workOrders = f.workOrders();
    _threads = f.threads();
    _engineers = f.engineers();
    _stock = f.stock();
    _requests = f.requests();
    _swaps = f.swaps();
    _notifications = f.notifications();
  }

  final Clock _clock;

  /// Simulated network round-trip.
  Duration latency;

  /// Signed-in user (set by the app from its AuthCubit).
  AppUser? get currentUser => _currentUser;
  set currentUser(AppUser? u) {
    _currentUser = u;
    _changed();
  }

  AppUser? _currentUser;

  /// When true every call fails with [NetworkFailure] (streams keep the last
  /// known data, like a cache).
  bool get offline => _offline;
  set offline(bool v) {
    _offline = v;
    _changed();
  }

  bool _offline = false;
  Failure? _failNext;

  /// The next mutating call fails with [failure] (for demos and tests).
  void failNext(Failure failure) => _failNext = failure;

  late List<Station> _stations;
  late List<Alert> _alerts;
  late List<Issue> _issues;
  late List<WorkOrder> _workOrders;
  late Map<String, List<ChatMessage>> _threads;
  late List<Engineer> _engineers;
  late List<StationStock> _stock;
  late List<PackRequest> _requests;
  late List<SwapRecord> _swaps;
  late Map<String, List<AppNotification>> _notifications;
  final List<DeviceCommand> _commands = [];

  var _seq = 100;
  final _changes = StreamController<void>.broadcast(sync: true);
  final _events = StreamController<BackendEvent>.broadcast();

  /// Domain events (`issue.reported`, `wo.assign`, …).
  Stream<BackendEvent> get events => _events.stream;

  DateTime get now => _clock.now();

  Future<void> dispose() async {
    await _changes.close();
    await _events.close();
  }

  // ------------------------------------------------------------- internals
  void _changed() {
    if (!_changes.isClosed) _changes.add(null);
  }

  void _emit(String type, String id, AppUser actor) {
    if (!_events.isClosed) _events.add(BackendEvent(type, id, actor));
  }

  /// Emits [read]'s value on listen and after every change. Built on a plain
  /// controller (not `async*`) so cancelling never waits on a pending event.
  Stream<T> _watch<T>(T Function() read) {
    StreamSubscription<void>? sub;
    late final StreamController<T> c;
    c = StreamController<T>(
      onListen: () {
        c.add(read());
        sub = _changes.stream.listen((_) {
          if (!c.isClosed) c.add(read());
        });
      },
      onCancel: () {
        unawaited(sub?.cancel());
        unawaited(c.close());
      },
    );
    return c.stream;
  }

  /// Runs [body] after the simulated latency, honouring offline / failure
  /// injection and turning thrown failures into [Err].
  Future<Result<T>> _call<T>(T Function() body) async {
    if (latency > Duration.zero) await Future<void>.delayed(latency);
    if (_offline) return const Result.err(NetworkFailure());
    final injected = _failNext;
    if (injected != null) {
      _failNext = null;
      return Result.err(injected);
    }
    try {
      final v = body();
      _changed();
      return Result.ok(v);
    } on Failure catch (f) {
      return Result.err(f);
    }
  }

  AppUser _who(AppUser? actor) {
    final u = actor ?? _currentUser;
    if (u == null) throw const UnauthorizedFailure();
    return u;
  }

  String _id(String prefix) => '$prefix-${++_seq}';

  void _notify(String userId, AppNotification Function(String id) build) {
    (_notifications[userId] ??= []).insert(0, build(_id('n')));
  }

  void _notifyNow(
    String userId,
    String title,
    String body, {
    String tone = 'info',
    String? link,
    NotificationKind kind = NotificationKind.workOrder,
  }) => _notify(
    userId,
    (id) => AppNotification(id: id, kind: kind, title: title, body: body, createdAt: now, tone: tone, deepLink: link),
  );

  bool _isSnehaStation(String stationId) => Fixtures.snehaStations.contains(stationId);

  // ------------------------------------------------------------ bay helpers
  void _updateBay(String stationId, String? cabinetId, int? bayNumber, Bay Function(Bay) change) {
    if (cabinetId == null || bayNumber == null) return;
    _stations = [
      for (final s in _stations)
        if (s.id != stationId)
          s
        else
          s.copyWith(
            cabinets: [
              for (final c in s.cabinets)
                if (c.id != cabinetId)
                  c
                else
                  c.copyWith(bays: [for (final b in c.bays) b.number == bayNumber ? change(b) : b]),
            ],
          ),
    ];
  }

  void _lockAsset(AssetRef a, {String? woId}) => _updateBay(
    a.stationId,
    a.cabinetId,
    a.bayNumber,
    (b) => b.copyWith(lockedOut: true, workOrderId: woId ?? b.workOrderId, faultSince: b.faultSince ?? now),
  );

  void _returnToService(AssetRef a) => _updateBay(
    a.stationId,
    a.cabinetId,
    a.bayNumber,
    (b) => b.copyWith(
      lockedOut: false,
      doorOpen: false,
      workOrderId: null,
      faultCode: null,
      faultSince: null,
      state: b.pack == null ? BayState.empty : (b.pack!.soc >= 95 ? BayState.ready : BayState.charging),
      pack: b.pack?.copyWith(tempC: 31),
    ),
  );

  // ============================================================ stations
  Iterable<Station> get _visibleStations => switch (_currentUser?.role) {
    UserRole.stationManager => _stations.where((s) => _isSnehaStation(s.id)),
    _ => _stations,
  };

  @override
  Stream<List<Station>> watchStations() => _watch(() => List.unmodifiable(_visibleStations));

  @override
  Future<Result<Station>> getStation(String id) => _call(() {
    for (final s in _stations) {
      if (s.id == id) return s;
    }
    throw const NotFoundFailure('Station not found.');
  });

  @override
  Future<Result<DeviceCommand>> sendCommand({
    required CommandType type,
    required String stationId,
    String? cabinetId,
    int? bayNumber,
    AppUser? actor,
  }) => _call(() {
    final who = _who(actor);
    final station =
        _stations.where((s) => s.id == stationId).firstOrNull ?? (throw const NotFoundFailure('Station not found.'));
    if (!station.isOnline && type != CommandType.bringOnline) {
      throw const ConflictFailure('Station is offline. Commands will fail until it reconnects.');
    }
    final cmd = DeviceCommand(
      id: _id('CMD'),
      type: type,
      stationId: stationId,
      cabinetId: cabinetId,
      bayNumber: bayNumber,
      status: CommandStatus.acknowledged,
      issuedAt: now,
      completedAt: now,
    );
    _commands.add(cmd);
    switch (type) {
      case CommandType.lockOut || CommandType.markFaultyBattery || CommandType.podMaintenance:
        _updateBay(
          stationId,
          cabinetId,
          bayNumber,
          (b) => b.copyWith(lockedOut: true, faultSince: b.faultSince ?? now),
        );
      case CommandType.hold:
        _updateBay(
          stationId,
          cabinetId,
          bayNumber,
          (b) => b.copyWith(state: BayState.reserved, holdUntil: now.add(const Duration(minutes: 10))),
        );
      case CommandType.releaseHold:
        _updateBay(
          stationId,
          cabinetId,
          bayNumber,
          (b) => b.copyWith(state: b.pack == null ? BayState.empty : BayState.ready, holdUntil: null),
        );
      case CommandType.openDoor || CommandType.remoteReleaseDoor:
        _updateBay(stationId, cabinetId, bayNumber, (b) => b.copyWith(doorOpen: true));
      case CommandType.returnToService:
        final bay = station.bay(cabinetId ?? '', bayNumber ?? 0);
        final wo = bay?.workOrderId == null ? null : _workOrders.where((w) => w.id == bay!.workOrderId).firstOrNull;
        if (wo != null && WorkOrderWorkflow.keepsBayLocked(wo.status)) {
          throw ConflictFailure('${wo.id} is still open. Confirm the fix first.');
        }
        _returnToService(
          AssetRef(
            stationId: stationId,
            stationName: station.name,
            kind: AssetKind.bay,
            cabinetId: cabinetId,
            bayNumber: bayNumber,
          ),
        );
      case CommandType.maintenanceOn:
        _setMode(stationId, StationMode.maintenance);
      case CommandType.maintenanceOff || CommandType.bringOnline:
        _setMode(stationId, StationMode.online);
      case CommandType.takeOffline:
        _setMode(stationId, StationMode.offline);
    }
    _emit('command.${type.name}', cmd.id, who);
    return cmd;
  });

  void _setMode(String stationId, StationMode mode) =>
      _stations = [for (final s in _stations) s.id == stationId ? s.copyWith(mode: mode, lastHeartbeatAt: now) : s];

  /// Live telemetry hook: the realtime simulator pushes pack readings here so
  /// bay screens and the backend agree.
  void applyPackReading(String stationId, String cabinetId, int bay, {int? soc, double? tempC}) {
    _updateBay(
      stationId,
      cabinetId,
      bay,
      (b) => b.pack == null
          ? b
          : b.copyWith(
              pack: b.pack!.copyWith(soc: soc ?? b.pack!.soc, tempC: tempC ?? b.pack!.tempC),
            ),
    );
    _changed();
  }

  @override
  Stream<List<SwapRecord>> watchSwapsToday({String? stationId}) => _watch(
    () => List.unmodifiable(
      _swaps.where((s) => (stationId == null && _isVisibleStation(s.stationId)) || s.stationId == stationId),
    ),
  );

  bool _isVisibleStation(String id) => _currentUser?.role != UserRole.stationManager || _isSnehaStation(id);

  // ============================================================== alerts
  @override
  Stream<List<Alert>> watchAlerts() =>
      _watch(() => List.unmodifiable(_alerts.where((a) => _isVisibleStation(a.stationId))));

  // ============================================================== issues
  Iterable<Issue> get _visibleIssues => switch (_currentUser?.role) {
    UserRole.stationManager => _issues.where((i) => i.reportedById == _currentUser!.id),
    _ => _issues,
  };

  @override
  Stream<List<Issue>> watchIssues() => _watch(() => List.unmodifiable(_visibleIssues));

  @override
  Stream<Issue?> watchIssue(String id) => _watch(() => _issues.where((i) => i.id == id).firstOrNull);

  Issue _issue(String id) =>
      _issues.where((i) => i.id == id).firstOrNull ?? (throw const NotFoundFailure('Issue not found.'));

  void _putIssue(Issue i) => _issues = [for (final x in _issues) x.id == i.id ? i : x];

  void _require(AppUser who, UserRole role) {
    if (who.role != role) throw const ForbiddenFailure();
  }

  @override
  Future<Result<Issue>> report(ReportIssueInput input, {AppUser? actor}) => _call(() {
    final who = _who(actor);
    _require(who, UserRole.stationManager);
    final duplicate = _issues
        .where((i) => i.asset == input.asset && i.status != IssueStatus.converted && i.status != IssueStatus.returned)
        .firstOrNull;
    if (duplicate != null)
      throw ConflictFailure('${input.asset.shortLabel} already has an open issue (${duplicate.id}).');
    var n = 42;
    while (_issues.any((i) => i.id == 'IS-${n.toString().padLeft(4, '0')}')) {
      n++;
    }
    final id = 'IS-${n.toString().padLeft(4, '0')}';
    final threadId = 'TH-$id';
    final station = _stations.firstWhere((s) => s.id == input.asset.stationId);
    final bay = station.bay(input.asset.cabinetId ?? '', input.asset.bayNumber ?? 0);
    final issue = Issue(
      id: id,
      asset: input.asset.copyWith(packId: input.asset.packId ?? bay?.pack?.id),
      faultType: input.faultType,
      priority: input.priority,
      reportedById: who.id,
      reportedByName: who.name,
      createdAt: now,
      status: IssueStatus.open,
      note: input.note,
      photos: input.photos,
      alertId: input.alertId,
      threadId: threadId,
      maxCellTempC: bay?.pack?.tempC,
      faultCode: bay?.faultCode,
      soc: bay?.pack?.soc,
    );
    _issues = [issue, ..._issues];
    _lockAsset(input.asset);
    if (input.alertId != null) {
      _alerts = [for (final a in _alerts) a.id == input.alertId ? a.copyWith(issueId: id) : a];
    }
    _threads[threadId] = [
      ChatMessage(
        id: _id('m'),
        threadId: threadId,
        kind: MessageKind.system,
        sentAt: now,
        text: '${who.firstName} reported ${input.faultType} at ${input.asset.label}. Bay locked for riders.',
      ),
      if (input.note.isNotEmpty || input.photos.isNotEmpty)
        ChatMessage(
          id: _id('m'),
          threadId: threadId,
          kind: MessageKind.user,
          sentAt: now,
          text: input.note,
          senderId: who.id,
          senderName: who.firstName,
          photo: input.photos.firstOrNull,
          receipt: MessageReceipt.delivered,
        ),
    ];
    _notifyNow(
      People.vikram.id,
      'New issue at ${input.asset.stationName}',
      '${input.asset.shortLabel} · ${input.faultType.toLowerCase()} · from ${who.firstName}',
      tone: 'bad',
      link: '/issues/$id',
    );
    _emit('issue.reported', id, who);
    return issue;
  });

  @override
  Future<Result<Issue>> askQuestion(String issueId, String question, {AppUser? actor}) => _call(() {
    final who = _who(actor);
    _require(who, UserRole.serviceManager);
    final i = _issue(issueId);
    if (i.status == IssueStatus.converted || i.status == IssueStatus.returned)
      throw const ConflictFailure('This issue is already handled.');
    _appendMessage(i.threadId!, who, question);
    final updated = i.copyWith(status: IssueStatus.asked);
    _putIssue(updated);
    _notifyNow(
      i.reportedById,
      '${who.firstName} asked about ${i.asset.shortLabel}',
      '“$question”',
      link: '/issues/$issueId',
    );
    _emit('issue.asked', issueId, who);
    return updated;
  });

  @override
  Future<Result<Issue>> reply(String issueId, String text, {String? photo, AppUser? actor}) => _call(() {
    final who = _who(actor);
    final i = _issue(issueId);
    _appendMessage(i.threadId!, who, text, photo: photo);
    final updated = i.status == IssueStatus.asked ? i.copyWith(status: IssueStatus.ready) : i;
    _putIssue(updated);
    if (who.role == UserRole.stationManager) {
      _notifyNow(People.vikram.id, '${who.firstName} replied on ${i.asset.label}', '“$text”', link: '/issues/$issueId');
    }
    _emit('issue.replied', issueId, who);
    return updated;
  });

  @override
  Future<Result<Issue>> returnToReporter(String issueId, String reason, {AppUser? actor}) => _call(() {
    final who = _who(actor);
    _require(who, UserRole.serviceManager);
    final i = _issue(issueId);
    if (i.status == IssueStatus.converted) throw const ConflictFailure('Already converted to a work order.');
    final updated = i.copyWith(status: IssueStatus.returned, returnReason: reason);
    _putIssue(updated);
    _returnToService(i.asset);
    _appendMessage(i.threadId!, who, reason, system: 'Returned to ${i.reportedByName.split(' ').first}: $reason');
    _notifyNow(i.reportedById, 'Issue returned by ${who.firstName}', reason, tone: 'warn', link: '/issues/$issueId');
    _emit('issue.returned', issueId, who);
    return updated;
  });

  String _nextWoId() {
    if (!_workOrders.any((w) => w.id == 'WO-1042')) return 'WO-1042';
    var n = 1048;
    while (_workOrders.any((w) => w.id == 'WO-$n')) {
      n++;
    }
    return 'WO-$n';
  }

  @override
  Future<Result<WorkOrder>> convertToWorkOrder(String issueId, {Priority? priority, AppUser? actor}) => _call(() {
    final who = _who(actor);
    _require(who, UserRole.serviceManager);
    final i = _issue(issueId);
    if (i.status == IssueStatus.converted || i.status == IssueStatus.returned)
      throw const ConflictFailure('This issue is already handled.');
    final p = priority ?? i.priority;
    final id = _nextWoId();
    final wo = WorkOrder(
      id: id,
      title: i.faultType,
      asset: i.asset,
      priority: p,
      status: WorkOrderStatus.unassigned,
      createdAt: now,
      dueAt: WorkOrderWorkflow.dueFor(p, now),
      createdById: who.id,
      issueId: i.id,
      threadId: i.threadId,
      description: i.note.isEmpty ? null : i.note,
      events: [
        WorkOrderEvent(at: i.createdAt, title: 'Reported by ${i.reportedByName}', actorName: i.reportedByName),
        WorkOrderEvent(
          at: now,
          title: 'Work order created · ${p.label}',
          actorName: who.firstName,
          status: WorkOrderStatus.unassigned,
        ),
      ],
    );
    _workOrders = [wo, ..._workOrders];
    _putIssue(i.copyWith(status: IssueStatus.converted, workOrderId: id));
    _lockAsset(i.asset, woId: id);
    _appendSystem(i.threadId!, '${who.firstName} created $id · ${p.label} priority');
    _notifyNow(
      i.reportedById,
      '$id created for ${i.asset.shortLabel}',
      '${p.label} priority · due ${BmsFormat.hm(wo.dueAt)}',
      link: '/work-orders/$id',
    );
    _emit('issue.converted', id, who);
    return wo;
  });

  // ========================================================== work orders
  Iterable<WorkOrder> get _visibleWorkOrders => switch (_currentUser?.role) {
    UserRole.serviceEngineer => _workOrders.where((w) => w.assigneeId == _currentUser!.id),
    UserRole.stationManager => _workOrders.where((w) => _isSnehaStation(w.asset.stationId)),
    _ => _workOrders,
  };

  @override
  Stream<List<WorkOrder>> watchWorkOrders() => _watch(() => List.unmodifiable(_visibleWorkOrders));

  @override
  Stream<WorkOrder?> watchWorkOrder(String id) => _watch(() => _workOrders.where((w) => w.id == id).firstOrNull);

  /// Synchronous lookup (tests, director).
  WorkOrder? workOrder(String id) => _workOrders.where((w) => w.id == id).firstOrNull;
  Issue? issue(String id) => _issues.where((i) => i.id == id).firstOrNull;
  List<Station> get stationsSnapshot => List.unmodifiable(_stations);
  Station? station(String id) => _stations.where((s) => s.id == id).firstOrNull;

  @override
  Future<Result<WorkOrder>> create(CreateWorkOrderInput input, {AppUser? actor}) => _call(() {
    final who = _who(actor);
    _require(who, UserRole.serviceManager);
    final id = _nextWoId();
    final wo = WorkOrder(
      id: id,
      title: input.title,
      asset: input.asset,
      priority: input.priority,
      status: WorkOrderStatus.unassigned,
      createdAt: now,
      dueAt: WorkOrderWorkflow.dueFor(input.priority, now),
      createdById: who.id,
      kind: input.kind,
      description: input.description,
      threadId: 'TH-$id',
      events: [
        WorkOrderEvent(
          at: now,
          title: 'Created · ${input.priority.label}',
          actorName: who.firstName,
          status: WorkOrderStatus.unassigned,
        ),
      ],
    );
    _workOrders = [wo, ..._workOrders];
    _threads['TH-$id'] = [
      ChatMessage(
        id: _id('m'),
        threadId: 'TH-$id',
        kind: MessageKind.system,
        sentAt: now,
        text: '${who.firstName} created $id · ${input.title}',
      ),
    ];
    if (input.lockAsset) _lockAsset(input.asset, woId: id);
    if (_isSnehaStation(input.asset.stationId)) {
      _notifyNow(
        People.sneha.id,
        '$id raised at ${input.asset.stationName}',
        '${input.asset.shortLabel} · ${input.title}',
        link: '/work-orders/$id',
      );
    }
    _emit('wo.created', id, who);
    return wo;
  });

  /// Applies [action] to work order [id] as [who] after the workflow allows it.
  WorkOrder _transition(
    String id,
    WorkOrderAction action,
    AppUser who, {
    WorkOrder Function(WorkOrder wo)? change,
    String? event,
    String? detail,
  }) {
    final wo = workOrder(id) ?? (throw const NotFoundFailure('Work order not found.'));
    if (!WorkOrderWorkflow.can(wo, action, who.role)) {
      final r = WorkOrderWorkflow.can(wo, action, WorkOrderWorkflow.roleFor(action))
          ? const ForbiddenFailure()
          : ConflictFailure('$id is ${wo.status.label.toLowerCase()} now. Refresh and try again.');
      throw r;
    }
    final nextStatus = WorkOrderWorkflow.next(wo, action);
    var updated = wo.copyWith(status: nextStatus);
    if (change != null) updated = change(updated);
    if (event != null) {
      updated = updated.copyWith(
        events: [
          ...updated.events,
          WorkOrderEvent(at: now, title: event, detail: detail, actorName: who.name, status: nextStatus),
        ],
      );
    }
    _workOrders = [for (final w in _workOrders) w.id == id ? updated : w];
    _emit('wo.${action.name}', id, who);
    return updated;
  }

  Engineer _engineer(String id) =>
      _engineers.where((e) => e.id == id).firstOrNull ?? (throw const NotFoundFailure('Engineer not found.'));

  void _toSneha(WorkOrder wo, String title, String body, {String tone = 'info'}) {
    if (_isSnehaStation(wo.asset.stationId))
      _notifyNow(People.sneha.id, title, body, tone: tone, link: '/work-orders/${wo.id}');
  }

  @override
  Future<Result<WorkOrder>> assign(String id, String engineerId, {AppUser? actor}) => _call(() {
    final who = _who(actor);
    final e = _engineer(engineerId);
    if (e.availability == EngineerAvailability.offline) throw ConflictFailure('${e.name} is off shift.');
    final wo = _transition(
      id,
      WorkOrderAction.assign,
      who,
      change: (w) => w.copyWith(assigneeId: e.id, assigneeName: e.name, declineReason: null),
      event: 'Assigned to ${e.name}',
    );
    _notifyNow(
      e.id,
      'New job · $id',
      '${wo.title} · ${wo.asset.label} · ${wo.priority.label}',
      tone: wo.priority == Priority.high ? 'bad' : 'info',
      link: '/jobs/$id',
    );
    _toSneha(wo, '$id assigned to ${e.name.split(' ').first}', 'Engineer will accept shortly');
    if (wo.threadId != null) _appendSystem(wo.threadId!, '${who.firstName} assigned ${e.name}');
    return wo;
  });

  @override
  Future<Result<WorkOrder>> reassign(String id, String engineerId, {AppUser? actor}) => _call(() {
    final who = _who(actor);
    final e = _engineer(engineerId);
    final previous = workOrder(id)?.assigneeId;
    final wo = _transition(
      id,
      WorkOrderAction.reassign,
      who,
      change: (w) => w.copyWith(
        assigneeId: e.id,
        assigneeName: e.name,
        status: WorkOrderStatus.assigned,
        etaMinutes: null,
        distanceKm: null,
      ),
      event: 'Reassigned to ${e.name}',
    );
    if (previous != null && previous != e.id)
      _notifyNow(previous, '$id reassigned', 'Vikram moved this job to ${e.name}', tone: 'mute');
    _notifyNow(e.id, 'New job · $id', '${wo.title} · ${wo.asset.label}', link: '/jobs/$id');
    return wo;
  });

  @override
  Future<Result<WorkOrder>> orderPart(String id, {AppUser? actor}) => _call(() {
    final who = _who(actor);
    final wo = _transition(
      id,
      WorkOrderAction.orderPart,
      who,
      change: (w) => w.copyWith(partRequested: true),
      event: 'Part ordered from Inventory',
    );
    if (wo.assigneeId != null)
      _notifyNow(wo.assigneeId!, 'Part ordered for $id', 'Inventory Manager will dispatch it', link: '/jobs/$id');
    return wo;
  });

  @override
  Future<Result<WorkOrder>> approveAndClose(String id, List<String> safetyChecks, {AppUser? actor}) => _call(() {
    final who = _who(actor);
    if (safetyChecks.length < 4) throw const ValidationFailure('Tick all safety checks before closing.');
    final wo = _transition(
      id,
      WorkOrderAction.approveAndClose,
      who,
      change: (w) => w.copyWith(resolution: w.resolution?.copyWith(safetyChecksPassed: safetyChecks)),
      event: 'Verified and closed',
      detail: '${safetyChecks.length} safety checks passed',
    );
    if (wo.assigneeId != null)
      _notifyNow(
        wo.assigneeId!,
        '$id closed by ${who.firstName}',
        'Good work. Waiting for the station to confirm.',
        tone: 'ok',
        link: '/jobs/$id',
      );
    _toSneha(wo, '$id fixed · please confirm', '${wo.asset.shortLabel} stays locked until you confirm', tone: 'ok');
    if (wo.threadId != null) _appendSystem(wo.threadId!, '${who.firstName} verified the repair and closed $id');
    return wo;
  });

  @override
  Future<Result<WorkOrder>> reopen(String id, String reason, {AppUser? actor}) => _call(() {
    final who = _who(actor);
    final wo = _transition(
      id,
      WorkOrderAction.reopen,
      who,
      change: (w) => w.copyWith(reopenReason: reason, doorRequested: false, doorOpened: false),
      event: 'Reopened',
      detail: '“$reason”',
    );
    if (wo.assigneeId != null)
      _notifyNow(wo.assigneeId!, '$id reopened by ${who.firstName}', '“$reason”', tone: 'warn', link: '/jobs/$id');
    return wo;
  });

  @override
  Future<Result<WorkOrder>> escalate(String id, String reason, {AppUser? actor}) => _call(() {
    final who = _who(actor);
    final wo = _transition(
      id,
      WorkOrderAction.escalate,
      who,
      change: (w) => w.copyWith(escalationReason: reason),
      event: 'Escalated to Kiran Das',
      detail: reason,
    );
    if (wo.assigneeId != null)
      _notifyNow(
        wo.assigneeId!,
        '$id escalated',
        'Kiran Das (Super Admin) is now involved',
        tone: 'bad',
        link: '/jobs/$id',
      );
    return wo;
  });

  @override
  Future<Result<WorkOrder>> changePriority(String id, Priority priority, {AppUser? actor}) => _call(() {
    final who = _who(actor);
    return _transition(
      id,
      WorkOrderAction.changePriority,
      who,
      change: (w) => w.copyWith(priority: priority, dueAt: WorkOrderWorkflow.dueFor(priority, w.createdAt)),
      event: 'Priority set to ${priority.label}',
    );
  });

  @override
  Future<Result<WorkOrder>> decline(String id, String reason, {AppUser? actor}) => _call(() {
    final who = _who(actor);
    _requireAssignee(id, who);
    final wo = _transition(
      id,
      WorkOrderAction.decline,
      who,
      change: (w) => w.copyWith(assigneeId: null, assigneeName: null, declineReason: reason),
      event: 'Declined by ${who.name}',
      detail: reason,
    );
    _notifyNow(
      People.vikram.id,
      '${who.firstName} declined $id',
      '“$reason” · needs a new engineer',
      tone: 'warn',
      link: '/work-orders/$id',
    );
    return wo;
  });

  void _requireAssignee(String id, AppUser who) {
    final wo = workOrder(id);
    if (wo != null && who.role == UserRole.serviceEngineer && wo.assigneeId != who.id)
      throw const ForbiddenFailure('This job is assigned to someone else.');
  }

  WorkOrder _seStep(
    String id,
    WorkOrderAction a,
    AppUser? actor,
    String event, {
    WorkOrder Function(WorkOrder)? change,
    String? detail,
  }) {
    final who = _who(actor);
    _requireAssignee(id, who);
    return _transition(id, a, who, change: change, event: event, detail: detail);
  }

  @override
  Future<Result<WorkOrder>> accept(String id, {AppUser? actor}) => _call(() {
    final wo = _seStep(id, WorkOrderAction.accept, actor, 'Accepted');
    _setBusy(wo.assigneeId);
    _notifyNow(
      People.vikram.id,
      '${wo.assigneeName?.split(' ').first} accepted $id',
      wo.asset.label,
      tone: 'ok',
      link: '/work-orders/$id',
    );
    return wo;
  });

  void _setBusy(String? engineerId) {
    _engineers = [
      for (final e in _engineers)
        e.id == engineerId && e.availability == EngineerAvailability.available
            ? e.copyWith(availability: EngineerAvailability.busy)
            : e,
    ];
  }

  @override
  Future<Result<WorkOrder>> startTravel(String id, {AppUser? actor}) => _call(() {
    final e = _engineers.where((x) => x.id == workOrder(id)?.assigneeId).firstOrNull;
    final km = e?.distanceKm ?? 1.2;
    final eta = (km * 5).clamp(3, 45).round();
    final wo = _seStep(
      id,
      WorkOrderAction.startTravel,
      actor,
      'On the way',
      detail: 'ETA $eta min · ${BmsFormat.km(km)}',
      change: (w) => w.copyWith(etaMinutes: eta, distanceKm: km),
    );
    _toSneha(wo, '${wo.assigneeName?.split(' ').first} is on the way', '$id · ETA $eta min · ${BmsFormat.km(km)}');
    return wo;
  });

  @override
  Future<Result<WorkOrder>> arrive(String id, {AppUser? actor}) => _call(() {
    final wo = _seStep(
      id,
      WorkOrderAction.arrive,
      actor,
      'Arrived on site',
      change: (w) => w.copyWith(etaMinutes: 0, distanceKm: 0),
    );
    _toSneha(wo, '${wo.assigneeName?.split(' ').first} is on site', '${wo.asset.label} · $id', tone: 'ok');
    return wo;
  });

  @override
  Future<Result<WorkOrder>> startRepair(String id, {AppUser? actor}) =>
      _call(() => _seStep(id, WorkOrderAction.startRepair, actor, 'Repair started'));

  /// The assigned engineer opens the bay door on site (brief §4). Logged as a
  /// work-order event and both managers are told; the Station Manager never
  /// opens it.
  @override
  Future<Result<WorkOrder>> openDoor(String id, {AppUser? actor}) => _call(() {
    final wo = _seStep(
      id,
      WorkOrderAction.openDoor,
      actor,
      'Door opened on site',
      detail: '${workOrder(id)?.asset.shortLabel} · from the Service app',
      change: (w) => w.copyWith(doorOpened: true),
    );
    _doorOpened(wo, by: wo.assigneeName?.split(' ').first ?? 'engineer', body: 'Engineer on site · $id');
    return wo;
  });

  /// Service Manager backup: remote unlock when the engineer's app cannot
  /// reach the cabinet.
  @override
  Future<Result<WorkOrder>> remoteOpenDoor(String id, {AppUser? actor}) => _call(() {
    final who = _who(actor);
    final wo = _transition(
      id,
      WorkOrderAction.remoteOpenDoor,
      who,
      change: (w) => w.copyWith(doorOpened: true),
      event: 'Door opened remotely',
      detail: '${workOrder(id)?.asset.shortLabel} · backup unlock',
    );
    _doorOpened(wo, by: '${who.firstName} (remote)', body: 'Backup remote unlock · $id', notifyServiceManager: false);
    if (wo.assigneeId != null)
      _notifyNow(
        wo.assigneeId!,
        '${wo.asset.shortLabel} door opened remotely',
        '${who.firstName} unlocked it for you · $id',
        tone: 'ok',
        link: '/jobs/$id',
      );
    return wo;
  });

  /// Opens the bay and tells the Station Manager and the Service Manager
  /// ("C1 · Bay 4 door opened by Riya").
  void _doorOpened(WorkOrder wo, {required String by, required String body, bool notifyServiceManager = true}) {
    _updateBay(wo.asset.stationId, wo.asset.cabinetId, wo.asset.bayNumber, (b) => b.copyWith(doorOpen: true));
    final title = '${wo.asset.shortLabel} door opened by $by';
    _toSneha(wo, title, body);
    if (notifyServiceManager) _notifyNow(People.vikram.id, title, body, link: '/work-orders/${wo.id}');
    if (wo.threadId != null) _appendSystem(wo.threadId!, title);
  }

  @override
  Future<Result<WorkOrder>> putOnHold(String id, {required String reason, required String finding, AppUser? actor}) =>
      _call(() {
        final wo = _seStep(
          id,
          WorkOrderAction.putOnHold,
          actor,
          'On hold · $reason',
          detail: '“$finding”',
          change: (w) => w.copyWith(holdReason: reason, holdFinding: finding),
        );
        _notifyNow(
          People.vikram.id,
          '${wo.assigneeName?.split(' ').first} can’t fix $id · on hold',
          '$reason · “$finding”',
          tone: 'warn',
          link: '/work-orders/$id',
        );
        return wo;
      });

  @override
  Future<Result<WorkOrder>> resume(String id, {AppUser? actor}) => _call(
    () => _seStep(
      id,
      WorkOrderAction.resume,
      actor,
      'Repair resumed',
      change: (w) => w.copyWith(holdReason: null, holdFinding: null),
    ),
  );

  @override
  Future<Result<WorkOrder>> resolve(String id, ResolveInput input, {AppUser? actor}) => _call(() {
    if (input.photoCount < 1)
      throw const ValidationFailure('Add at least one photo of the fix.', fieldErrors: {'photos': 'Required'});
    final started =
        workOrder(id)?.events.where((e) => e.title == 'Arrived on site').lastOrNull?.at ??
        workOrder(id)?.createdAt ??
        now;
    final minutes = now.difference(started).inMinutes.clamp(1, 600);
    final wo = _seStep(
      id,
      WorkOrderAction.resolve,
      actor,
      'Marked resolved',
      detail: input.summary ?? input.rootCause,
      change: (w) => w.copyWith(
        checklistDone: input.checklistDone,
        resolution: Resolution(
          summary: input.summary ?? input.rootCause,
          parts: input.parts,
          photoCount: input.photoCount,
          minutes: minutes,
          rootCause: input.rootCause,
          notes: input.notes,
        ),
      ),
    );
    _updateBay(wo.asset.stationId, wo.asset.cabinetId, wo.asset.bayNumber, (b) => b.copyWith(doorOpen: false));
    _notifyNow(
      People.vikram.id,
      '${wo.assigneeName?.split(' ').first} resolved $id · verify',
      '${wo.title} · ${wo.asset.label}',
      tone: 'ok',
      link: '/work-orders/$id/verify',
    );
    _toSneha(wo, 'Repair done on ${wo.asset.shortLabel}', 'Vikram is checking the work', tone: 'info');
    _engineers = [
      for (final e in _engineers)
        e.id == wo.assigneeId &&
                e.availability == EngineerAvailability.busy &&
                !_workOrders.any((w) => w.assigneeId == e.id && w.status.isActiveForEngineer)
            ? e.copyWith(availability: EngineerAvailability.available)
            : e,
    ];
    if (wo.threadId != null) _appendSystem(wo.threadId!, '${wo.assigneeName} marked $id resolved');
    return wo;
  });

  @override
  Future<Result<WorkOrder>> confirmResolution(String id, {AppUser? actor}) => _call(() {
    final who = _who(actor);
    final wo = _transition(
      id,
      WorkOrderAction.confirmResolution,
      who,
      change: (w) => w.copyWith(confirmedAt: now),
      event: 'Confirmed by ${who.firstName} · bay back in service',
    );
    _returnToService(wo.asset);
    _alerts = [
      for (final a in _alerts)
        a.workOrderId == id || (wo.issueId != null && a.issueId == wo.issueId) ? a.copyWith(resolved: true) : a,
    ];
    _notifyNow(
      People.vikram.id,
      '${who.firstName} confirmed $id',
      '${wo.asset.label} is back in service',
      tone: 'ok',
      link: '/work-orders/$id',
    );
    if (wo.assigneeId != null)
      _notifyNow(wo.assigneeId!, '$id confirmed, bay back in service', wo.asset.label, tone: 'ok');
    return wo;
  });

  @override
  Future<Result<WorkOrder>> reportNotFixed(String id, String reason, {AppUser? actor}) => _call(() {
    final who = _who(actor);
    final wo = _transition(
      id,
      WorkOrderAction.reportNotFixed,
      who,
      change: (w) => w.copyWith(reopenReason: reason, doorRequested: false, doorOpened: false),
      event: 'Not fixed · reopened by ${who.firstName}',
      detail: '“$reason”',
    );
    _notifyNow(
      People.vikram.id,
      '${who.firstName} says $id is not fixed',
      '“$reason”',
      tone: 'bad',
      link: '/work-orders/$id',
    );
    if (wo.assigneeId != null) _notifyNow(wo.assigneeId!, '$id reopened', '“$reason”', tone: 'warn', link: '/jobs/$id');
    return wo;
  });

  // ============================================================ messages
  void _appendMessage(String threadId, AppUser who, String text, {String? photo, String? system}) {
    final list = _threads[threadId] ??= [];
    list.add(
      ChatMessage(
        id: _id('m'),
        threadId: threadId,
        kind: MessageKind.user,
        sentAt: now,
        text: text,
        senderId: who.id,
        senderName: who.firstName,
        photo: photo,
        receipt: MessageReceipt.delivered,
      ),
    );
    if (system != null) _appendSystem(threadId, system);
  }

  void _appendSystem(String threadId, String text) => (_threads[threadId] ??= []).add(
    ChatMessage(id: _id('m'), threadId: threadId, kind: MessageKind.system, sentAt: now, text: text),
  );

  @override
  Stream<List<ChatMessage>> watchThread(String threadId) =>
      _watch(() => List.unmodifiable(_threads[threadId] ?? const <ChatMessage>[]));

  @override
  Future<Result<ChatMessage>> send(String threadId, String text, {String? photo, AppUser? actor}) => _call(() {
    final who = _who(actor);
    if (text.trim().isEmpty && photo == null) throw const ValidationFailure('Type a message.');
    // Mark the other side's messages read.
    _threads[threadId] = [
      for (final m in _threads[threadId] ?? <ChatMessage>[])
        m.senderId != who.id && m.kind == MessageKind.user ? m.copyWith(receipt: MessageReceipt.read) : m,
    ];
    _appendMessage(threadId, who, text.trim(), photo: photo);
    _emit('thread.message', threadId, who);
    return _threads[threadId]!.last;
  });

  // ============================================================ engineers
  List<Engineer> get _engineersView => [
    for (final e in _engineers)
      e.copyWith(
        activeJobs: _workOrders
            .where((w) => w.assigneeId == e.id && w.status.isOpen && w.status != WorkOrderStatus.resolved)
            .length,
      ),
  ];

  @override
  Stream<List<Engineer>> watchEngineers() => _watch(() => List.unmodifiable(_engineersView));

  @override
  Future<Result<Engineer>> setAvailability(String engineerId, EngineerAvailability availability, {AppUser? actor}) =>
      _call(() {
        final who = _who(actor);
        if (who.role == UserRole.serviceEngineer && who.id != engineerId) throw const ForbiddenFailure();
        _engineer(engineerId);
        _engineers = [for (final e in _engineers) e.id == engineerId ? e.copyWith(availability: availability) : e];
        if (who.role == UserRole.serviceEngineer) {
          _notifyNow(
            People.vikram.id,
            '${who.firstName} is ${availability == EngineerAvailability.offline ? 'off shift' : 'available'}',
            'Team status updated',
            tone: 'mute',
            kind: NotificationKind.account,
          );
        }
        return _engineersView.firstWhere((e) => e.id == engineerId);
      });

  // ============================================================ inventory
  @override
  Stream<List<StationStock>> watchStock() => _watch(() => List.unmodifiable(_stock));

  @override
  Stream<List<PackRequest>> watchRequests() => _watch(() => List.unmodifiable(_requests));

  PackRequest _request(String id) =>
      _requests.where((r) => r.id == id).firstOrNull ?? (throw const NotFoundFailure('Request not found.'));
  void _putRequest(PackRequest r) => _requests = [for (final x in _requests) x.id == r.id ? r : x];

  @override
  Future<Result<PackRequest>> requestPacks(PackRequestInput input, {AppUser? actor}) => _call(() {
    final who = _who(actor);
    _require(who, UserRole.stationManager);
    if (input.quantity < 1 || input.quantity > 20)
      throw const ValidationFailure('Ask for 1 to 20 packs.', fieldErrors: {'quantity': '1–20'});
    if (_requests.any(
      (r) =>
          r.stationId == input.stationId && (r.stage == TransferStage.requested || r.stage == TransferStage.approved),
    )) {
      throw const ConflictFailure('This station already has a pending request.');
    }
    var n = 231;
    while (_requests.any((r) => r.id == 'REQ-$n')) {
      n++;
    }
    final st = _stock.firstWhere((s) => s.stationId == input.stationId);
    final r = PackRequest(
      id: 'REQ-$n',
      stationId: input.stationId,
      stationName: st.stationName.split(' · ').first,
      quantity: input.quantity,
      requestedById: who.id,
      requestedAt: now,
      stage: TransferStage.requested,
      note: input.note,
    );
    _requests = [r, ..._requests];
    _notifyNow(
      People.inventoryManager.id,
      'Pack request ${r.id}',
      '${r.quantity} packs for ${r.stationName}',
      kind: NotificationKind.inventory,
    );
    _emit('inventory.requested', r.id, who);
    return r;
  });

  /// Inventory Manager (web console) actions, driven by the scenario director.
  Future<Result<PackRequest>> approveRequest(String id) => _call(() {
    final r = _request(id);
    if (r.stage != TransferStage.requested) throw const ConflictFailure('Already handled.');
    final updated = r.copyWith(
      stage: TransferStage.approved,
      approvedAt: now,
      transferId: 'TR-${int.parse(id.split('-').last) - 8}',
    );
    _putRequest(updated);
    _notifyNow(
      r.requestedById,
      '${r.id} approved',
      '${r.quantity} packs for ${r.stationName} · ${updated.transferId}',
      tone: 'ok',
      kind: NotificationKind.inventory,
      link: '/inventory/requests/$id',
    );
    _emit('inventory.approved', id, People.inventoryManager);
    return updated;
  });

  Future<Result<PackRequest>> dispatchRequest(String id) => _call(() {
    final r = _request(id);
    if (r.stage != TransferStage.approved) throw const ConflictFailure('Not approved yet.');
    final updated = r.copyWith(
      stage: TransferStage.onTheWay,
      vehicle: 'Van KL-07-T-118',
      eta: now.add(const Duration(minutes: 40)),
      packs: [for (var i = 0; i < r.quantity; i++) TransferPack(packId: 'PK-${400 + _seq % 50 + i}')],
    );
    _putRequest(updated);
    _notifyNow(
      r.requestedById,
      '${updated.transferId} is on its way to ${r.stationName}',
      '${updated.vehicle} · ${r.quantity} packs',
      kind: NotificationKind.inventory,
      link: '/inventory/requests/$id',
    );
    _emit('inventory.dispatched', id, People.inventoryManager);
    return updated;
  });

  @override
  Future<Result<PackRequest>> confirmReceived(String requestId, List<String> packIds, {AppUser? actor}) => _call(() {
    _who(actor);
    final r = _request(requestId);
    if (r.stage != TransferStage.onTheWay) throw const ConflictFailure('Nothing to receive on this request.');
    final packs = [for (final p in r.packs) packIds.contains(p.packId) ? p.copyWith(received: true) : p];
    final newly = packs.where((p) => p.received).length - r.packs.where((p) => p.received).length;
    final done = packs.every((p) => p.received);
    final updated = r.copyWith(
      packs: packs,
      stage: done ? TransferStage.received : r.stage,
      receivedAt: done ? now : null,
    );
    _putRequest(updated);
    _stock = [for (final s in _stock) s.stationId == r.stationId ? s.copyWith(charging: s.charging + newly) : s];
    if (done)
      _notifyNow(
        People.inventoryManager.id,
        '${r.transferId} received',
        'All ${r.quantity} packs at ${r.stationName}',
        kind: NotificationKind.inventory,
      );
    return updated;
  });

  @override
  Future<Result<PackRequest>> reportMissing(String requestId, List<String> packIds, {AppUser? actor}) => _call(() {
    final who = _who(actor);
    final r = _request(requestId);
    if (packIds.isEmpty) throw const ValidationFailure('Pick the packs that did not arrive.');
    final updated = r.copyWith(note: 'Missing: ${packIds.join(', ')}');
    _putRequest(updated);
    _notifyNow(
      People.inventoryManager.id,
      'Missing packs on ${r.transferId}',
      '${who.firstName}: ${packIds.join(', ')} not delivered',
      tone: 'bad',
      kind: NotificationKind.inventory,
    );
    return updated;
  });

  // ========================================================= notifications
  List<AppNotification> get _myNotifications => _notifications[_currentUser?.id] ?? const [];

  @override
  Stream<List<AppNotification>> watchNotifications() => _watch(() => List.unmodifiable(_myNotifications));

  @override
  Future<void> markRead(String id) async {
    final uid = _currentUser?.id;
    if (uid == null) return;
    _notifications[uid] = [
      for (final n in _notifications[uid] ?? <AppNotification>[]) n.id == id ? n.copyWith(read: true) : n,
    ];
    _changed();
  }

  @override
  Future<void> markAllRead() async {
    final uid = _currentUser?.id;
    if (uid == null) return;
    _notifications[uid] = [for (final n in _notifications[uid] ?? <AppNotification>[]) n.copyWith(read: true)];
    _changed();
  }
}
