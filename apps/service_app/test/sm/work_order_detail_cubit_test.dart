import 'package:bloc_test/bloc_test.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:service_app/core/ui_feedback.dart';
import 'package:service_app/features/work_orders/presentation/cubit/verify_cubit.dart';
import 'package:service_app/features/work_orders/presentation/cubit/work_order_detail_cubit.dart';

import '../se/se_harness.dart';

void main() {
  late GetIt g;
  late String woId;

  setUp(() async {
    g = await signInVikram();
    final r = await g<IssueRepository>().convertToWorkOrder('IS-0042', priority: Priority.high);
    woId = r.valueOrNull!.id;
  });
  tearDown(() => g.reset());

  WorkOrderDetailCubit build() => WorkOrderDetailCubit(woId, g<WorkOrderRepository>(), g<EngineerRepository>());
  Future<WorkOrderDetailState> ready(WorkOrderDetailCubit c) =>
      until(c, (s) => s.status == LoadStatus.ready && s.workOrder != null && s.engineers.isNotEmpty);

  blocTest<WorkOrderDetailCubit, WorkOrderDetailState>(
    'loads an unassigned work order with the nearest free engineer pre-selected',
    build: build,
    act: ready,
    verify: (c) {
      final s = c.state;
      expect(s.workOrder!.status, WorkOrderStatus.unassigned);
      expect(s.can(WorkOrderAction.assign), isTrue);
      final best = s.engineers.firstWhere((e) => e.id == s.selectedEngineerId);
      expect(best.availability, EngineerAvailability.available);
      expect(s.selectedEngineerId, s.bestFitId);
      final km = [for (final e in s.engineers) e.distanceKm ?? 99];
      expect(km, orderedEquals([...km]..sort()));
    },
  );

  blocTest<WorkOrderDetailCubit, WorkOrderDetailState>(
    'off-shift engineers cannot be selected',
    build: build,
    act: (c) async {
      await ready(c);
      final before = c.state.selectedEngineerId;
      final off = c.state.engineers.where((e) => e.availability == EngineerAvailability.offline).firstOrNull;
      if (off != null) {
        c.select(off.id);
        expect(c.state.selectedEngineerId, before);
      }
    },
    verify: (c) => expect(c.state.selectedEngineerId, isNotNull),
  );

  blocTest<WorkOrderDetailCubit, WorkOrderDetailState>(
    'assign Riya → assigned; reassigning to Riya again is refused with a toast',
    build: build,
    act: (c) async {
      await ready(c);
      c.select('u-riya');
      expect(await c.assign(), isNotNull);
      await until(c, (s) => s.workOrder?.status == WorkOrderStatus.assigned);
      expect(await c.reassign('u-riya'), isNull);
    },
    verify: (c) {
      expect(c.state.workOrder!.assigneeId, 'u-riya');
      expect(c.state.feedback?.message, 'Pick a different engineer.');
      expect(c.state.can(WorkOrderAction.assign), isFalse);
    },
  );

  blocTest<WorkOrderDetailCubit, WorkOrderDetailState>(
    'change priority updates the live work order and toasts',
    build: build,
    act: (c) async {
      await ready(c);
      expect(await c.changePriority(Priority.medium), isNotNull);
      await until(c, (s) => s.workOrder?.priority == Priority.medium);
    },
    expect: () => contains(isA<WorkOrderDetailState>().having((s) => s.busy, 'busy', isTrue)),
    verify: (c) => expect(c.state.feedback?.message, 'Priority set to ${Priority.medium.label}'),
  );

  blocTest<WorkOrderDetailCubit, WorkOrderDetailState>(
    'escalate needs a reason',
    build: build,
    act: (c) async {
      await ready(c);
      expect(await c.escalate(' '), isNull);
    },
    verify: (c) => expect(c.state.feedback?.message, 'Add a reason for Kiran.'),
  );

  blocTest<WorkOrderDetailCubit, WorkOrderDetailState>(
    'a stale action surfaces the backend conflict as a toast',
    build: build,
    act: (c) async {
      await ready(c);
      // Someone else assigns first; this screen still offers Assign.
      await g<WorkOrderRepository>().assign(woId, 'u-riya');
      expect(await c.assign('u-joseph'), isNull);
    },
    verify: (c) => expect(c.state.feedback?.message, contains('Refresh and try again')),
  );

  group('VerifyCubit', () {
    blocTest<VerifyCubit, VerifyState>(
      'approve needs all 4 safety checks',
      build: () => VerifyCubit(woId, g<WorkOrderRepository>()),
      act: (c) async {
        await until(c, (s) => s.status == LoadStatus.ready);
        c
          ..toggle(0)
          ..toggle(1);
        expect(await c.approve(), isFalse);
      },
      verify: (c) {
        expect(c.state.allChecked, isFalse);
        expect(c.state.feedback?.message, 'Tick all 4 checks to close.');
      },
    );
  });
}
