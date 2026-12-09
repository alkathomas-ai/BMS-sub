import 'package:bms_core/bms_core.dart';

import 'support_models.dart';

abstract interface class SupportRepository {
  Future<Result<SupportContact>> contact();

  /// Open and recent tickets, most recent first.
  Future<Result<List<SupportTicket>>> tickets();

  Future<Result<void>> requestCallback(CallbackSlot slot);

  Future<Result<SupportTicket>> reportIssue(IssueCategory category, {String? stationName, String? note});
}
