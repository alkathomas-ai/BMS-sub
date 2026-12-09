import 'package:bms_core/bms_core.dart';

import '../../../core/mock/mock_control.dart';
import '../../../core/mock/rider_mock_store.dart';
import '../domain/activity_models.dart';
import '../domain/activity_repository.dart';

class MockActivityRepository implements ActivityRepository {
  MockActivityRepository(this._store, this._ctl);
  final RiderMockStore _store;
  final MockControl _ctl;

  @override
  Future<Result<ImpactStats>> impact(ImpactPeriod period) => _ctl.run('activity.impact', () {
    final (bars, labels) = switch (period) {
      ImpactPeriod.day => (
        const [0.0, 0.35, 0.2, 0.0, 0.62, 0.18, 0.0],
        const ['6a', '9a', '12p', '3p', '6p', '9p', '12a'],
      ),
      ImpactPeriod.week => (
        const [0.40, 0.62, 0.35, 0.78, 0.55, 0.92, 0.48],
        const ['M', 'T', 'W', 'T', 'F', 'S', 'S'],
      ),
      ImpactPeriod.month => (const [0.55, 0.72, 0.64, 0.88, 0.40], const ['W1', 'W2', 'W3', 'W4', 'W5']),
    };
    return Result.ok(
      ImpactStats(
        period: period,
        co2TotalKg: _store.co2TotalKg,
        co2ThisMonthKg: _store.co2ThisMonthKg,
        bars: bars,
        barLabels: labels,
        nextMilestoneKg: 50,
        totalSwaps: _store.totalSwaps,
        swapsThisMonth: _store.swapsThisMonth,
      ),
    );
  });

  @override
  Future<Result<List<ActivityEntry>>> history(ActivityKind kind) => _ctl.run(
    'activity.history',
    () => Result.ok(_store.activity.where((a) => a.kind == kind).toList()..sort((a, b) => b.at.compareTo(a.at))),
  );
}
