import 'package:bms_core/bms_core.dart';

import 'support_models.dart';

abstract interface class SupportRepository {
  Future<Result<SupportContact>> contact();

  /// Open and recent tickets, most recent first.
  Future<Result<List<SupportTicket>>> tickets();

  Future<Result<void>> requestCallback(CallbackSlot slot);

  /// Opens a ticket. The backend also raises it as a station alert
  /// (`source: rider`) for that station's manager, with the cabinet, bay and
  /// pack, so they can open the door / pull the pack / raise a work order.
  Future<Result<SupportTicket>> reportIssue(IssueReport report);
}
