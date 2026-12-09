import 'package:bloc_test/bloc_test.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:station_manager/core/view_status.dart';
import 'package:station_manager/features/alerts/domain/alert_display.dart';
import 'package:station_manager/features/alerts/presentation/cubit/alerts_cubit.dart';

import '../helpers/backend.dart';

void main() {
  late BmsMockBackend backend;
  setUp(() => backend = snehaBackend());
  tearDown(() => backend.dispose());

  AlertsCubit build() => AlertsCubit(alerts: backend, workOrders: backend, issues: backend, stations: backend);

  blocTest<AlertsCubit, AlertsState>(
    'loads open alerts, linking each to its work order',
    build: build,
    wait: const Duration(milliseconds: 20),
    verify: (c) {
      final s = c.state;
      expect(s.status, ViewStatus.ready);
      expect(s.stationCount, 4);
      expect(s.alerts.every((a) => !a.resolved), isTrue);
      final door = s.alerts.firstWhere((a) => a.workOrderId == 'WO-1039');
      expect(s.workOrderFor(door)?.status, WorkOrderStatus.escalated);
      final overTemp = s.alerts.firstWhere((a) => a.code == 'BMS_E12');
      expect(s.workOrderFor(overTemp), isNull, reason: 'not reported yet → "Raise work order"');
    },
  );

  blocTest<AlertsCubit, AlertsState>(
    'switches to the read-only work orders view, open ones first',
    build: build,
    act: (c) async {
      await flush();
      c.setView(AlertsView.workOrders);
    },
    verify: (c) {
      expect(c.state.view, AlertsView.workOrders);
      final list = c.state.sortedWorkOrders;
      final firstClosed = list.indexWhere((w) => !w.status.isOpen);
      if (firstClosed >= 0) expect(list.skip(firstClosed).every((w) => !w.status.isOpen), isTrue);
    },
  );

  test('status labels use the Station Manager wording', () {
    expect(woStatusLabel(WorkOrderStatus.unassigned), 'New');
    expect(woStatusLabel(WorkOrderStatus.confirmed), 'Closed');
    expect(woStatusLabel(WorkOrderStatus.enRoute), 'En route');
  });
}
