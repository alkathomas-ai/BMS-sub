import 'package:bms_auth/bms_auth.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:service_app/core/ui_feedback.dart';
import 'package:service_app/features/issues/presentation/cubit/issue_review_cubit.dart';
import 'package:service_app/features/se_jobs/presentation/cubit/job_detail_cubit.dart';
import 'package:service_app/features/se_jobs/presentation/cubit/repair_cubit.dart';
import 'package:service_app/features/se_van_stock/data/van_stock_repository.dart';
import 'package:service_app/features/work_orders/presentation/cubit/verify_cubit.dart';
import 'package:service_app/features/work_orders/presentation/cubit/work_order_detail_cubit.dart';

import '../se/se_harness.dart';

/// Workflow A end to end against the mock backend (zero latency / pace):
/// IS-0042 → convert → assign Riya → Riya accepts, travels, arrives, repairs,
/// resolves → Vikram verifies and closes → Sneha (scenario) confirms.
void main() {
  late GetIt g;

  setUp(() async => g = await signInVikram());
  tearDown(() => g.reset());

  Future<void> switchTo(DemoAccount account) async {
    await signInAs(g, account);
    await Future<void>.delayed(const Duration(milliseconds: 20));
  }

  test('IS-0042 → WO-1042 → resolved by Riya → closed by Vikram → confirmed', () async {
    // A3–A5 · Vikram reviews the issue and converts it.
    final issue = IssueReviewCubit('IS-0042', g<IssueRepository>(), g<MessageRepository>());
    addTearDown(issue.close);
    await until(issue, (s) => s.status == LoadStatus.ready && s.issue != null);
    final wo = await issue.convert(Priority.high);
    expect(wo?.id, 'WO-1042');
    await until(issue, (s) => s.issue?.status == IssueStatus.converted);
    final id = wo!.id;

    // A6 · assign Riya.
    final detail = WorkOrderDetailCubit(id, g<WorkOrderRepository>(), g<EngineerRepository>());
    addTearDown(detail.close);
    await until(detail, (s) => s.workOrder != null && s.engineers.isNotEmpty);
    expect(await detail.assign('u-riya'), isNotNull);
    await until(detail, (s) => s.workOrder?.status == WorkOrderStatus.assigned);

    // A7–A10 · Riya signs in and works the job.
    await switchTo(DemoAccounts.riya);
    final job = JobDetailCubit(id, g<WorkOrderRepository>());
    addTearDown(job.close);
    await until(job, (s) => s.workOrder?.status == WorkOrderStatus.assigned);
    for (final next in [
      WorkOrderStatus.accepted,
      WorkOrderStatus.enRoute,
      WorkOrderStatus.onSite,
      WorkOrderStatus.repairing,
    ]) {
      expect(await job.advance(), isNotNull, reason: 'advance to $next');
      await until(job, (s) => s.workOrder?.status == next);
    }

    final repair = RepairCubit(id, g<WorkOrderRepository>(), g<VanStockRepository>());
    addTearDown(repair.close);
    await until(repair, (s) => s.workOrder?.status == WorkOrderStatus.repairing && s.stock != null);
    // A8 · Riya opens the bay door herself, on site (Sneha never does).
    expect(repair.state.canOpenDoor, isTrue);
    expect(await repair.openDoor(), isNotNull);
    await until(repair, (s) => s.doorOpened);
    for (var i = 0; i < repairChecklist.length; i++) {
      repair.toggleCheck(i);
    }
    repair
      ..addPhoto()
      ..setRootCause(rootCauses.first);
    final resolved = await repair.resolve(notes: 'Fan replaced');
    expect(resolved?.status, WorkOrderStatus.resolved);

    // A12 · Vikram verifies and closes.
    await switchTo(DemoAccounts.vikram);
    final verify = VerifyCubit(id, g<WorkOrderRepository>());
    addTearDown(verify.close);
    await until(verify, (s) => s.workOrder?.status == WorkOrderStatus.resolved);
    for (var i = 0; i < 4; i++) {
      verify.toggle(i);
    }
    expect(await verify.approve(), isTrue);
    expect(verify.state.outcome, VerifyOutcome.closed);

    // A13 · Sneha (played by the scenario director) confirms the fix.
    final done = await until(verify, (s) => s.workOrder?.status == WorkOrderStatus.confirmed);
    expect(done.workOrder!.assigneeId, 'u-riya');
    expect(done.workOrder!.resolution?.summary, isNotEmpty);
  });
}
