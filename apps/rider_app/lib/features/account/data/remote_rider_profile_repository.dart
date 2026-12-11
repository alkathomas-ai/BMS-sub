import 'package:bms_core/bms_core.dart';
import 'package:bms_network/bms_network.dart';

import '../domain/profile_models.dart';
import '../domain/rider_profile_repository.dart';

/// REST stub. **Proposed endpoints — not confirmed with the backend team**:
///
/// * `GET   /rider/me`                        → `RiderProfile` (rider, vehicles, fitted pack)
/// * `PATCH /rider/me`                      `{fullName}` → `RiderProfile`
/// * `PATCH /rider/me/alert-levels`           `{levels: [25, 15, 10]}` → `RiderProfile`
class RemoteRiderProfileRepository implements RiderProfileRepository {
  RemoteRiderProfileRepository(this._api);
  final ApiClient _api;

  @override
  Future<Result<RiderProfile>> profile() =>
      Result.guard(() async => RiderProfile.fromJson(await _api.getJson('/rider/me')));

  @override
  Stream<RiderProfile> watch() async* {
    final p = (await profile()).valueOrNull;
    if (p != null) yield p;
  }

  @override
  Future<Result<RiderProfile>> setAlertLevels(List<int> levels) => Result.guard(
    () async => RiderProfile.fromJson(await _api.patchJson('/rider/me/alert-levels', body: {'levels': levels})),
  );

  @override
  Future<Result<RiderProfile>> updateName(String fullName) => Result.guard(
    () async => RiderProfile.fromJson(await _api.patchJson('/rider/me', body: {'fullName': fullName.trim()})),
  );
}
