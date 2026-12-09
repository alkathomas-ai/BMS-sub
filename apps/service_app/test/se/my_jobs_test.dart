import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:service_app/core/ui_feedback.dart';
import 'package:service_app/features/se_jobs/presentation/cubit/my_jobs_cubit.dart';

import 'se_harness.dart';

void main() {
  late GetIt g;

  setUp(() async => g = await signInRiya());
  tearDown(() => g.reset());

  MyJobsCubit build() => MyJobsCubit(
    userId: 'u-riya',
    workOrders: g<WorkOrderRepository>(),
    engineers: g<EngineerRepository>(),
    notifications: g<NotificationRepository>(),
  );

  test('loads only Riya’s jobs and surfaces the newest assigned one', () async {
    final c = build();
    addTearDown(c.close);
    final s = await until(c, (s) => s.status == LoadStatus.ready && s.me != null);
    expect(s.jobs, isNotEmpty);
    expect(s.jobs.every((w) => w.assigneeId == 'u-riya'), isTrue);
    expect(s.today.map((w) => w.id), contains('WO-1045'));
    expect(s.newJob?.status, WorkOrderStatus.assigned);
    c.dismissNewJob(s.newJob!.id);
    expect(c.state.newJob?.id, isNot(s.newJob!.id));
  });

  test('decline without a reason only toasts', () async {
    final c = build();
    addTearDown(c.close);
    await until(c, (s) => s.status == LoadStatus.ready);
    expect(await c.decline('WO-1045', '  '), isNull);
    expect(c.state.feedback?.message, 'Add a reason for Vikram.');
    expect(c.state.dismissed, isEmpty);
    expect(c.state.today.map((w) => w.id), contains('WO-1045'));
  });

  test('decline with a reason sends the job back to Vikram', () async {
    final c = build();
    addTearDown(c.close);
    await until(c, (s) => s.status == LoadStatus.ready);
    final wo = await c.decline('WO-1045', 'Van has no BMS cable today');
    expect(wo, isNotNull);
    expect(c.state.feedback?.message, 'WO-1045 declined · back to Vikram');
    final s = await until(c, (s) => s.today.every((w) => w.id != 'WO-1045'));
    expect(s.dismissed, contains('WO-1045'));
  });

  test('setAvailability goes off shift and ignores “On job”', () async {
    final c = build();
    addTearDown(c.close);
    await until(c, (s) => s.me != null);
    expect(await c.setAvailability(EngineerAvailability.busy), isFalse);
    expect(await c.setAvailability(EngineerAvailability.offline), isTrue);
    final s = await until(c, (s) => s.availability == EngineerAvailability.offline);
    expect(s.me!.availability, EngineerAvailability.offline);
  });
}
