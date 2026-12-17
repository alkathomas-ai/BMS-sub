import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';

import 'inputs.dart';

/// Contracts implemented by the mock backend today and REST later.
/// Streams emit the current value immediately, then on every change
/// (backed by polling/WebSocket push in the remote implementation).

abstract interface class StationRepository {
  Stream<List<Station>> watchStations();
  Future<Result<Station>> getStation(String id);
  Future<Result<DeviceCommand>> sendCommand({
    required CommandType type,
    required String stationId,
    String? cabinetId,
    int? bayNumber,
  });
  Stream<List<SwapRecord>> watchSwapsToday({String? stationId});
}

abstract interface class AlertRepository {
  Stream<List<Alert>> watchAlerts();
}

abstract interface class IssueRepository {
  Stream<List<Issue>> watchIssues();
  Stream<Issue?> watchIssue(String id);
  Future<Result<Issue>> report(ReportIssueInput input);
  Future<Result<Issue>> askQuestion(String issueId, String question);
  Future<Result<Issue>> reply(String issueId, String text, {String? photo});
  Future<Result<Issue>> returnToReporter(String issueId, String reason);
  Future<Result<WorkOrder>> convertToWorkOrder(String issueId, {Priority? priority});
}

abstract interface class WorkOrderRepository {
  Stream<List<WorkOrder>> watchWorkOrders();
  Stream<WorkOrder?> watchWorkOrder(String id);
  Future<Result<WorkOrder>> create(CreateWorkOrderInput input);

  // Service Manager
  Future<Result<WorkOrder>> assign(String id, String engineerId);
  Future<Result<WorkOrder>> reassign(String id, String engineerId);
  Future<Result<WorkOrder>> orderPart(String id);
  Future<Result<WorkOrder>> approveAndClose(String id, List<String> safetyChecks);
  Future<Result<WorkOrder>> reopen(String id, String reason);
  Future<Result<WorkOrder>> escalate(String id, String reason);
  Future<Result<WorkOrder>> changePriority(String id, Priority priority);

  /// Backup remote unlock of the bay door; the engineer normally opens it.
  Future<Result<WorkOrder>> remoteOpenDoor(String id);

  // Service Engineer
  Future<Result<WorkOrder>> decline(String id, String reason);
  Future<Result<WorkOrder>> accept(String id);
  Future<Result<WorkOrder>> startTravel(String id);
  Future<Result<WorkOrder>> arrive(String id);
  Future<Result<WorkOrder>> startRepair(String id);

  /// Opens the bay door on site (assigned engineer, On site or later).
  /// Logged as a work-order event; both managers are notified.
  Future<Result<WorkOrder>> openDoor(String id);

  Future<Result<WorkOrder>> putOnHold(String id, {required String reason, required String finding});
  Future<Result<WorkOrder>> resume(String id);
  Future<Result<WorkOrder>> resolve(String id, ResolveInput input);

  // Station Manager (never opens the bay door)
  Future<Result<WorkOrder>> confirmResolution(String id);
  Future<Result<WorkOrder>> reportNotFixed(String id, String reason);
}

abstract interface class MessageRepository {
  Stream<List<ChatMessage>> watchThread(String threadId);
  Future<Result<ChatMessage>> send(String threadId, String text, {String? photo});
}

abstract interface class EngineerRepository {
  Stream<List<Engineer>> watchEngineers();
  Future<Result<Engineer>> setAvailability(String engineerId, EngineerAvailability availability);
}

abstract interface class InventoryRepository {
  Stream<List<StationStock>> watchStock();
  Stream<List<PackRequest>> watchRequests();
  Future<Result<PackRequest>> requestPacks(PackRequestInput input);
  Future<Result<PackRequest>> confirmReceived(String requestId, List<String> packIds);
  Future<Result<PackRequest>> reportMissing(String requestId, List<String> packIds);
}

abstract interface class NotificationRepository {
  Stream<List<AppNotification>> watchNotifications();
  Future<void> markRead(String id);
  Future<void> markAllRead();
}
