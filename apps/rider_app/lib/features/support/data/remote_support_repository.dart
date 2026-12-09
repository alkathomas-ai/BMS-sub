import 'package:bms_core/bms_core.dart';
import 'package:bms_network/bms_network.dart';

import '../../../core/json.dart';
import '../domain/support_models.dart';
import '../domain/support_repository.dart';

/// REST stub. **Proposed endpoints — not confirmed with the backend team**:
///
/// * `GET  /rider/support/contact`     → `SupportContact`
/// * `GET  /rider/support/tickets`     → `[SupportTicket]`
/// * `POST /rider/support/callbacks`   `{slot}`
/// * `POST /rider/support/tickets`     `{category, stationName?, note?}` → `SupportTicket`
class RemoteSupportRepository implements SupportRepository {
  RemoteSupportRepository(this._api);
  final ApiClient _api;

  @override
  Future<Result<SupportContact>> contact() =>
      Result.guard(() async => SupportContact.fromJson(await _api.getJson('/rider/support/contact')));

  @override
  Future<Result<List<SupportTicket>>> tickets() => Result.guard(() async {
    final list = await _api.getList('/rider/support/tickets');
    return list.cast<Json>().map(SupportTicket.fromJson).toList();
  });

  @override
  Future<Result<void>> requestCallback(CallbackSlot slot) =>
      Result.guard(() => _api.postJson('/rider/support/callbacks', body: {'slot': slot.name}));

  @override
  Future<Result<SupportTicket>> reportIssue(IssueCategory category, {String? stationName, String? note}) =>
      Result.guard(
        () async => SupportTicket.fromJson(
          await _api.postJson(
            '/rider/support/tickets',
            body: {'category': category.name, 'stationName': ?stationName, 'note': ?note},
          ),
        ),
      );
}
