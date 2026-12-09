import 'package:bms_core/bms_core.dart';

import 'activity_models.dart';

abstract interface class ActivityRepository {
  Future<Result<ImpactStats>> impact(ImpactPeriod period);

  /// History for a tab, most recent first.
  Future<Result<List<ActivityEntry>>> history(ActivityKind kind);
}
