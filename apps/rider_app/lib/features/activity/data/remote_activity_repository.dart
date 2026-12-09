import 'package:bms_core/bms_core.dart';
import 'package:bms_network/bms_network.dart';

import '../../../core/json.dart';
import '../domain/activity_models.dart';
import '../domain/activity_repository.dart';

/// REST stub. **Proposed endpoints — not confirmed with the backend team**:
///
/// * `GET /rider/impact?period=day|week|month`        → `ImpactStats`
/// * `GET /rider/activity?kind=swap|reservation|charging` → `[ActivityEntry]`
/// * `GET /rider/swaps/{id}/invoice`                  → PDF (not wired in the app yet)
class RemoteActivityRepository implements ActivityRepository {
  RemoteActivityRepository(this._api);
  final ApiClient _api;

  @override
  Future<Result<ImpactStats>> impact(ImpactPeriod period) => Result.guard(
    () async => ImpactStats.fromJson(await _api.getJson('/rider/impact', query: {'period': period.name})),
  );

  @override
  Future<Result<List<ActivityEntry>>> history(ActivityKind kind) => Result.guard(() async {
    final list = await _api.getList('/rider/activity', query: {'kind': kind.name});
    return list.cast<Json>().map(ActivityEntry.fromJson).toList();
  });
}
