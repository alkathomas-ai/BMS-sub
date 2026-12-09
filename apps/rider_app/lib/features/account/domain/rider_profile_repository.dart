import 'package:bms_core/bms_core.dart';

import 'profile_models.dart';

abstract interface class RiderProfileRepository {
  Future<Result<RiderProfile>> profile();

  /// Emits whenever the profile changes (e.g. a new pack after a swap).
  Stream<RiderProfile> watch();

  Future<Result<RiderProfile>> setAlertLevels(List<int> levels);
}
