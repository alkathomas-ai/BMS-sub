import 'package:bms_core/bms_core.dart';

import '../../../core/mock/mock_control.dart';
import '../../../core/mock/rider_mock_store.dart';
import '../domain/profile_models.dart';
import '../domain/rider_profile_repository.dart';

class MockRiderProfileRepository implements RiderProfileRepository {
  MockRiderProfileRepository(this._store, this._ctl);
  final RiderMockStore _store;
  final MockControl _ctl;

  @override
  Future<Result<RiderProfile>> profile() => _ctl.run('profile.get', () => Result.ok(_store.profile));

  @override
  Stream<RiderProfile> watch() => _store.changes.map((_) => _store.profile);

  @override
  Future<Result<RiderProfile>> setAlertLevels(List<int> levels) => _ctl.run('profile.alerts', () {
    if (levels.length > Rider.maxAlertLevels) {
      return const Result.err(ValidationFailure('Pick up to ${Rider.maxAlertLevels} levels.'));
    }
    _store
      ..rider = _store.rider.copyWith(alertLevels: List.of(levels)..sort((a, b) => b.compareTo(a)))
      ..notify();
    return Result.ok(_store.profile);
  }, latencyFactor: 0.4);

  @override
  Future<Result<RiderProfile>> updateName(String fullName) => _ctl.run('profile.name', () {
    final error = ProfileRules.nameError(fullName);
    if (error != null) return Result.err(ValidationFailure(error));
    _store
      ..rider = _store.rider.copyWith(fullName: fullName.trim().replaceAll(RegExp(r'\s+'), ' '))
      ..notify();
    return Result.ok(_store.profile);
  }, latencyFactor: 0.4);
}
