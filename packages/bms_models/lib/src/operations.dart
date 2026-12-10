import 'package:freezed_annotation/freezed_annotation.dart';

part 'operations.freezed.dart';
part 'operations.g.dart';

@JsonEnum(fieldRename: FieldRename.snake)
enum SwapStatus {
  completed('Completed'),
  rejected('Rejected'),
  interrupted('Interrupted')
  ;

  const SwapStatus(this.label);
  final String label;
}

/// A swap as seen by station operations.
@freezed
abstract class SwapRecord with _$SwapRecord {
  const factory SwapRecord({
    required String id,
    required String stationId,
    required String riderName,
    required String vehicle,
    required DateTime at,
    required SwapStatus status,
    required String packInId,
    required int packInSoc,
    String? packOutId,
    int? packOutSoc,
    @Default(0) int amount,
    String? reason,
    String? bayLabel,
  }) = _SwapRecord;

  factory SwapRecord.fromJson(Map<String, dynamic> json) => _$SwapRecordFromJson(json);
}

/// Remote device commands (bay / station).
@JsonEnum(fieldRename: FieldRename.snake)
enum CommandType {
  lockOut('Lock out'),
  hold('Hold'),
  markFaultyBattery('Faulty battery'),
  podMaintenance('Pod maintenance'),
  openDoor('Open door'),
  remoteReleaseDoor('Remote release door'),
  releaseHold('Release hold'),
  returnToService('Return to service'),
  maintenanceOn('Put into maintenance'),
  maintenanceOff('End maintenance'),
  takeOffline('Take offline'),
  bringOnline('Bring online')
  ;

  const CommandType(this.label);
  final String label;
}

@JsonEnum(fieldRename: FieldRename.snake)
enum CommandStatus { pending, acknowledged, failed }

@freezed
abstract class DeviceCommand with _$DeviceCommand {
  const factory DeviceCommand({
    required String id,
    required CommandType type,
    required String stationId,
    String? cabinetId,
    int? bayNumber,
    required CommandStatus status,
    required DateTime issuedAt,
    DateTime? completedAt,
    String? error,
  }) = _DeviceCommand;

  factory DeviceCommand.fromJson(Map<String, dynamic> json) => _$DeviceCommandFromJson(json);
}

@JsonEnum(fieldRename: FieldRename.snake)
enum NotificationKind { workOrder, alert, inventory, swap, account, system }

@freezed
abstract class AppNotification with _$AppNotification {
  const factory AppNotification({
    required String id,
    required NotificationKind kind,
    required String title,
    required String body,
    required DateTime createdAt,
    @Default(false) bool read,
    String? deepLink,
    @Default('info') String tone,
  }) = _AppNotification;

  factory AppNotification.fromJson(Map<String, dynamic> json) => _$AppNotificationFromJson(json);
}
