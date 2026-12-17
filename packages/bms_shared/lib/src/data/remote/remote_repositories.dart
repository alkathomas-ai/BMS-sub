import 'dart:async';

import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_network/bms_network.dart';
import 'package:bms_realtime/bms_realtime.dart';

import '../../domain/inputs.dart';
import '../../domain/repositories.dart';

/// REST implementations against the *proposed* contracts in
/// docs/api_contracts.md. None of these endpoints are confirmed by the
/// backend team yet; they exist so switching `BMS_USE_MOCKS=false` is a
/// wiring change, not a rewrite.
///
/// Lists are fetched over REST and refreshed when the backend pushes an
/// `EntityChanged` event on `users/{id}/events` (backend-mediated realtime),
/// with a slow poll as a fallback.
class RemoteBackend {
  RemoteBackend(this.api, this.realtime, {required this.userId, this.pollEvery = const Duration(seconds: 30)});

  final ApiClient api;
  final RealtimeClient realtime;
  final String? Function() userId;
  final Duration pollEvery;

  /// Emits the list from [path] now, on every push for [entity], and on poll.
  Stream<List<T>> watchList<T>(
    String path,
    String entity,
    T Function(Map<String, dynamic>) parse, {
    Map<String, Object?>? query,
  }) {
    late StreamController<List<T>> c;
    StreamSubscription<RealtimeEvent>? sub;
    Timer? poll;
    Future<void> load() async {
      final r = await Result.guard(
        () async => (await api.getList(path, query: query)).cast<Map<String, dynamic>>().map(parse).toList(),
      );
      if (c.isClosed) return;
      r.fold((f) => c.addError(f), c.add);
    }

    c = StreamController<List<T>>(
      onListen: () {
        unawaited(load());
        final uid = userId();
        if (uid != null) {
          sub = realtime
              .subscribe(RealtimeTopic.userEvents(uid))
              .where((e) => e is EntityChangedEvent && e.entity == entity)
              .listen((_) => unawaited(load()));
        }
        poll = Timer.periodic(pollEvery, (_) => unawaited(load()));
      },
      onCancel: () async {
        poll?.cancel();
        await sub?.cancel();
        await c.close();
      },
    );
    return c.stream;
  }

  Future<Result<T>> post<T>(String path, T Function(Map<String, dynamic>) parse, [Object? body]) =>
      Result.guard(() async => parse(await api.postJson(path, body: body)));
}

class RemoteStationRepository implements StationRepository {
  RemoteStationRepository(this._b);
  final RemoteBackend _b;

  @override
  Stream<List<Station>> watchStations() => _b.watchList('/stations', 'station', Station.fromJson);

  @override
  Future<Result<Station>> getStation(String id) =>
      Result.guard(() async => Station.fromJson(await _b.api.getJson('/stations/$id')));

  @override
  Future<Result<DeviceCommand>> sendCommand({
    required CommandType type,
    required String stationId,
    String? cabinetId,
    int? bayNumber,
  }) => _b.post('/stations/$stationId/commands', DeviceCommand.fromJson, {
    'type': type.name,
    'cabinetId': cabinetId,
    'bayNumber': bayNumber,
  });

  @override
  Stream<List<SwapRecord>> watchSwapsToday({String? stationId}) =>
      _b.watchList('/swaps', 'swap', SwapRecord.fromJson, query: {'date': 'today', 'stationId': ?stationId});
}

class RemoteAlertRepository implements AlertRepository {
  RemoteAlertRepository(this._b);
  final RemoteBackend _b;

  @override
  Stream<List<Alert>> watchAlerts() => _b.watchList('/alerts', 'alert', Alert.fromJson, query: {'status': 'open'});
}

class RemoteIssueRepository implements IssueRepository {
  RemoteIssueRepository(this._b);
  final RemoteBackend _b;

  @override
  Stream<List<Issue>> watchIssues() => _b.watchList('/issues', 'issue', Issue.fromJson);

  @override
  Stream<Issue?> watchIssue(String id) => watchIssues().map((l) => l.where((i) => i.id == id).firstOrNull);

  @override
  Future<Result<Issue>> report(ReportIssueInput i) => _b.post('/issues', Issue.fromJson, {
    'asset': i.asset.toJson(),
    'faultType': i.faultType,
    'priority': i.priority.name,
    'note': i.note,
    'photos': i.photos,
    'alertId': ?i.alertId,
  });

  @override
  Future<Result<Issue>> askQuestion(String issueId, String question) =>
      _b.post('/issues/$issueId/questions', Issue.fromJson, {'text': question});

  @override
  Future<Result<Issue>> reply(String issueId, String text, {String? photo}) =>
      _b.post('/issues/$issueId/replies', Issue.fromJson, {'text': text, 'photo': ?photo});

  @override
  Future<Result<Issue>> returnToReporter(String issueId, String reason) =>
      _b.post('/issues/$issueId/return', Issue.fromJson, {'reason': reason});

  @override
  Future<Result<WorkOrder>> convertToWorkOrder(String issueId, {Priority? priority}) =>
      _b.post('/issues/$issueId/convert', WorkOrder.fromJson, {'priority': ?priority?.name});
}

class RemoteWorkOrderRepository implements WorkOrderRepository {
  RemoteWorkOrderRepository(this._b);
  final RemoteBackend _b;

  Future<Result<WorkOrder>> _act(String id, String action, [Map<String, Object?> body = const {}]) =>
      _b.post('/work-orders/$id/actions/$action', WorkOrder.fromJson, body);

  @override
  Stream<List<WorkOrder>> watchWorkOrders() => _b.watchList('/work-orders', 'work_order', WorkOrder.fromJson);

  @override
  Stream<WorkOrder?> watchWorkOrder(String id) => watchWorkOrders().map((l) => l.where((w) => w.id == id).firstOrNull);

  @override
  Future<Result<WorkOrder>> create(CreateWorkOrderInput i) => _b.post('/work-orders', WorkOrder.fromJson, {
    'asset': i.asset.toJson(),
    'title': i.title,
    'priority': i.priority.name,
    'kind': i.kind.name,
    'description': ?i.description,
    'lockAsset': i.lockAsset,
  });

  @override
  Future<Result<WorkOrder>> assign(String id, String engineerId) => _act(id, 'assign', {'engineerId': engineerId});
  @override
  Future<Result<WorkOrder>> reassign(String id, String engineerId) => _act(id, 'reassign', {'engineerId': engineerId});
  @override
  Future<Result<WorkOrder>> orderPart(String id) => _act(id, 'order-part');
  @override
  Future<Result<WorkOrder>> approveAndClose(String id, List<String> safetyChecks) =>
      _act(id, 'close', {'safetyChecks': safetyChecks});
  @override
  Future<Result<WorkOrder>> reopen(String id, String reason) => _act(id, 'reopen', {'reason': reason});
  @override
  Future<Result<WorkOrder>> escalate(String id, String reason) => _act(id, 'escalate', {'reason': reason});
  @override
  Future<Result<WorkOrder>> changePriority(String id, Priority priority) =>
      _act(id, 'priority', {'priority': priority.name});
  @override
  Future<Result<WorkOrder>> remoteOpenDoor(String id) => _act(id, 'remote-open-door');
  @override
  Future<Result<WorkOrder>> decline(String id, String reason) => _act(id, 'decline', {'reason': reason});
  @override
  Future<Result<WorkOrder>> accept(String id) => _act(id, 'accept');
  @override
  Future<Result<WorkOrder>> startTravel(String id) => _act(id, 'start-travel');
  @override
  Future<Result<WorkOrder>> arrive(String id) => _act(id, 'arrive');
  @override
  Future<Result<WorkOrder>> startRepair(String id) => _act(id, 'start-repair');
  @override
  Future<Result<WorkOrder>> openDoor(String id) => _act(id, 'open-door');
  @override
  Future<Result<WorkOrder>> putOnHold(String id, {required String reason, required String finding}) =>
      _act(id, 'hold', {'reason': reason, 'finding': finding});
  @override
  Future<Result<WorkOrder>> resume(String id) => _act(id, 'resume');
  @override
  Future<Result<WorkOrder>> resolve(String id, ResolveInput i) => _act(id, 'resolve', {
    'checklistDone': i.checklistDone,
    'photoCount': i.photoCount,
    'rootCause': i.rootCause,
    'parts': i.parts,
    'notes': ?i.notes,
    'summary': ?i.summary,
  });
  @override
  Future<Result<WorkOrder>> confirmResolution(String id) => _act(id, 'confirm');
  @override
  Future<Result<WorkOrder>> reportNotFixed(String id, String reason) => _act(id, 'not-fixed', {'reason': reason});
}

class RemoteMessageRepository implements MessageRepository {
  RemoteMessageRepository(this._b);
  final RemoteBackend _b;

  @override
  Stream<List<ChatMessage>> watchThread(String threadId) =>
      _b.watchList('/threads/$threadId/messages', 'message', ChatMessage.fromJson);

  @override
  Future<Result<ChatMessage>> send(String threadId, String text, {String? photo}) =>
      _b.post('/threads/$threadId/messages', ChatMessage.fromJson, {'text': text, 'photo': ?photo});
}

class RemoteEngineerRepository implements EngineerRepository {
  RemoteEngineerRepository(this._b);
  final RemoteBackend _b;

  @override
  Stream<List<Engineer>> watchEngineers() => _b.watchList('/engineers', 'engineer', Engineer.fromJson);

  @override
  Future<Result<Engineer>> setAvailability(String engineerId, EngineerAvailability availability) => Result.guard(
    () async =>
        Engineer.fromJson(await _b.api.patchJson('/engineers/$engineerId', body: {'availability': availability.name})),
  );
}

class RemoteInventoryRepository implements InventoryRepository {
  RemoteInventoryRepository(this._b);
  final RemoteBackend _b;

  @override
  Stream<List<StationStock>> watchStock() => _b.watchList('/inventory/stock', 'stock', StationStock.fromJson);

  @override
  Stream<List<PackRequest>> watchRequests() =>
      _b.watchList('/inventory/requests', 'pack_request', PackRequest.fromJson);

  @override
  Future<Result<PackRequest>> requestPacks(PackRequestInput i) => _b.post('/inventory/requests', PackRequest.fromJson, {
    'stationId': i.stationId,
    'quantity': i.quantity,
    'note': i.note,
  });

  @override
  Future<Result<PackRequest>> confirmReceived(String requestId, List<String> packIds) =>
      _b.post('/inventory/requests/$requestId/received', PackRequest.fromJson, {'packIds': packIds});

  @override
  Future<Result<PackRequest>> reportMissing(String requestId, List<String> packIds) =>
      _b.post('/inventory/requests/$requestId/missing', PackRequest.fromJson, {'packIds': packIds});
}

class RemoteNotificationRepository implements NotificationRepository {
  RemoteNotificationRepository(this._b);
  final RemoteBackend _b;

  @override
  Stream<List<AppNotification>> watchNotifications() =>
      _b.watchList('/notifications', 'notification', AppNotification.fromJson);

  @override
  Future<void> markRead(String id) async => Result.guard(() => _b.api.postJson('/notifications/$id/read'));

  @override
  Future<void> markAllRead() async => Result.guard(() => _b.api.postJson('/notifications/read-all'));
}
