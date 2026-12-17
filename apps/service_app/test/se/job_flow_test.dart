import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:service_app/core/ui_feedback.dart';
import 'package:service_app/features/se_jobs/presentation/cubit/job_detail_cubit.dart';
import 'package:service_app/features/se_jobs/presentation/cubit/repair_cubit.dart';
import 'package:service_app/features/se_van_stock/data/van_stock_repository.dart';

import 'se_harness.dart';

void main() {
  late GetIt g;

  setUp(() async => g = await signInRiya());
  tearDown(() => g.reset());

  test('seStepOf maps workflow statuses onto the 5-step bar', () {
    expect(seStepOf(WorkOrderStatus.assigned), 0);
    expect(seStepOf(WorkOrderStatus.accepted), 1);
    expect(seStepOf(WorkOrderStatus.enRoute), 2);
    expect(seStepOf(WorkOrderStatus.repairing), 3);
    expect(seStepOf(WorkOrderStatus.onHold), 3);
    expect(seStepOf(WorkOrderStatus.resolved), 5);
  });

  test('JobDetailCubit walks accept → travel → arrive → repair', () async {
    final c = JobDetailCubit('WO-1045', g<WorkOrderRepository>());
    addTearDown(c.close);
    var s = await until(c, (s) => s.status == LoadStatus.ready);
    expect(s.workOrder!.status, WorkOrderStatus.assigned);
    expect(s.step, 0);
    expect(s.can(WorkOrderAction.decline), isTrue);

    final expected = [
      WorkOrderStatus.accepted,
      WorkOrderStatus.enRoute,
      WorkOrderStatus.onSite,
      WorkOrderStatus.repairing,
    ];
    for (final status in expected) {
      expect(await c.advance(), isNotNull);
      s = await until(c, (s) => s.workOrder?.status == status);
      expect(s.step, seStepOf(status));
    }
    expect(s.readOnly, isFalse);
  });

  group('RepairCubit', () {
    Future<RepairCubit> repairing(String id) async {
      final job = JobDetailCubit(id, g<WorkOrderRepository>());
      addTearDown(job.close);
      await until(job, (s) => s.status == LoadStatus.ready);
      while (job.state.workOrder!.status != WorkOrderStatus.repairing) {
        final before = job.state.workOrder!.status;
        expect(await job.advance(), isNotNull);
        await until(job, (s) => s.workOrder!.status != before);
      }
      final c = RepairCubit(id, g<WorkOrderRepository>(), g<VanStockRepository>());
      addTearDown(c.close);
      await until(c, (s) => s.workOrder?.status == WorkOrderStatus.repairing && s.stock != null);
      return c;
    }

    test('gates Mark resolved until checklist, photo and root cause are done', () async {
      final c = await repairing('WO-1045');
      expect(c.state.canResolve, isFalse);
      expect(c.state.missing, ['5 checklist items', 'a photo', 'root cause']);
      expect(await c.resolve(), isNull);

      for (var i = 0; i < repairChecklist.length - 1; i++) {
        c.toggleCheck(i);
      }
      expect(c.state.missing.first, '1 checklist item');
      c.toggleCheck(repairChecklist.length - 1);
      c
        ..addPhoto()
        ..setRootCause(rootCauses.first);
      expect(c.state.missing, isEmpty);
      expect(c.state.canResolve, isTrue);

      final wo = await c.resolve(notes: 'Swapped fan');
      expect(wo, isNotNull);
      expect(wo!.status, WorkOrderStatus.resolved);
      expect(c.state.resolved, isNotNull);
    });

    test('photos are capped and parts clamp to van stock', () async {
      final c = await repairing('WO-1045');
      for (var i = 0; i < maxPhotos + 2; i++) {
        c.addPhoto();
      }
      expect(c.state.photos, maxPhotos);
      final part = repairParts.first;
      c.setPart(part, 999);
      expect(c.state.qty(part), c.state.inVan(part));
      c.setPart(part, -1);
      expect(c.state.qty(part), 0);
    });

    test('the engineer opens the bay door on site; it is logged', () async {
      final c = await repairing('WO-1045');
      expect(c.state.canOpenDoor, isTrue);
      expect(c.state.doorOpened, isFalse);

      expect(await c.openDoor(), isNotNull);
      final s = await until(c, (s) => s.doorOpened);
      expect(s.feedback?.message, 'Door opened · logged');
      expect(s.lastDoorOpening?.title, 'Door opened on site');
      expect(s.lastDoorOpening?.actorName, People.riya.name);
      expect(s.canOpenDoor, isTrue, reason: 'every opening is logged, so it may be opened again');
    });

    test('the door cannot be opened before the engineer is on site', () async {
      final job = JobDetailCubit('WO-1045', g<WorkOrderRepository>());
      addTearDown(job.close);
      await until(job, (s) => s.status == LoadStatus.ready);
      final c = RepairCubit('WO-1045', g<WorkOrderRepository>(), g<VanStockRepository>());
      addTearDown(c.close);
      final s = await until(c, (s) => s.workOrder != null);
      expect(s.workOrder!.status, WorkOrderStatus.assigned);
      expect(s.canOpenDoor, isFalse);
      expect(await c.openDoor(), isNull);
    });

    test('can’t fix puts the job on hold, resume returns to repairing', () async {
      final c = await repairing('WO-1045');
      expect(await c.putOnHold(holdReasons.first.$1, '   '), isNull);
      expect(c.state.feedback?.message, isNotEmpty);

      expect(await c.putOnHold(holdReasons.first.$1, 'Fan seized'), isNotNull);
      var s = await until(c, (s) => s.onHold);
      expect(s.canResolve, isFalse);

      expect(await c.resume(), isNotNull);
      s = await until(c, (s) => s.workOrder?.status == WorkOrderStatus.repairing);
      expect(s.onHold, isFalse);
    });
  });
}
