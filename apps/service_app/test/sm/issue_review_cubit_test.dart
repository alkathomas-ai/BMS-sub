import 'package:bloc_test/bloc_test.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:service_app/core/ui_feedback.dart';
import 'package:service_app/features/issues/presentation/cubit/issue_review_cubit.dart';

import '../se/se_harness.dart';

void main() {
  late GetIt g;

  setUp(() async => g = await signInVikram());
  tearDown(() => g.reset());

  IssueReviewCubit build([String id = 'IS-0042']) => IssueReviewCubit(id, g<IssueRepository>(), g<MessageRepository>());
  Future<IssueReviewState> ready(IssueReviewCubit c) => until(c, (s) => s.status == LoadStatus.ready);

  blocTest<IssueReviewCubit, IssueReviewState>(
    'loads IS-0042 as a new issue the manager can act on',
    build: build,
    act: ready,
    verify: (c) {
      final s = c.state;
      expect(s.found, isTrue);
      expect(s.issue!.status, IssueStatus.open);
      expect(s.canAct, isTrue);
      expect(s.canAsk, isTrue);
      expect(s.waitingForReply, isFalse);
    },
  );

  blocTest<IssueReviewCubit, IssueReviewState>(
    'an unknown issue resolves to not-found',
    build: () => build('IS-9999'),
    act: (c) => until(c, (s) => s.status != LoadStatus.loading),
    verify: (c) => expect(c.state.found, isFalse),
  );

  blocTest<IssueReviewCubit, IssueReviewState>(
    'ask → waiting for reply → Sneha answers → ready, with both messages in the thread',
    build: build,
    act: (c) async {
      await ready(c);
      expect(await c.ask('Is the cabinet fan running?'), isTrue);
      await until(c, (s) => s.issue?.status == IssueStatus.ready && s.messages.length >= 2);
    },
    expect: () => contains(
      isA<IssueReviewState>().having((s) => s.waitingForReply, 'waitingForReply', isTrue),
    ),
    verify: (c) {
      final texts = c.state.messages.map((m) => m.text).toList();
      expect(texts, contains('Is the cabinet fan running?'));
      expect(texts.any((t) => t.contains('Fan is silent')), isTrue);
      expect(c.state.canAct, isTrue);
      expect(c.state.canAsk, isFalse);
    },
  );

  blocTest<IssueReviewCubit, IssueReviewState>(
    'an empty question shows a toast and changes nothing',
    build: build,
    act: (c) async {
      await ready(c);
      expect(await c.ask('   '), isFalse);
    },
    expect: () => contains(isA<IssueReviewState>().having((s) => s.feedback?.message, 'toast', 'Type a question.')),
    verify: (c) => expect(c.state.issue!.status, IssueStatus.open),
  );

  blocTest<IssueReviewCubit, IssueReviewState>(
    'return to reporter needs a reason, then closes the issue',
    build: build,
    act: (c) async {
      await ready(c);
      expect(await c.returnToReporter(''), isFalse);
      expect(c.state.feedback?.message, 'Add a reason for the reporter.');
      expect(await c.returnToReporter('Fan replaced last week; monitor for a day'), isTrue);
      await until(c, (s) => s.issue?.status == IssueStatus.returned);
    },
    verify: (c) {
      expect(c.state.returned, isTrue);
      expect(c.state.canAct, isFalse);
    },
  );

  blocTest<IssueReviewCubit, IssueReviewState>(
    'convert creates WO-1042 with the chosen priority; converting again is a conflict toast',
    build: build,
    act: (c) async {
      await ready(c);
      final wo = await c.convert(Priority.high);
      expect(wo, isNotNull);
      expect(wo!.id, 'WO-1042');
      expect(wo.priority, Priority.high);
      expect(wo.status, WorkOrderStatus.unassigned);
      expect(wo.issueId, 'IS-0042');
      await until(c, (s) => s.issue?.status == IssueStatus.converted);
      expect(await c.convert(Priority.low), isNull);
    },
    verify: (c) {
      expect(c.state.canAct, isFalse);
      expect(c.state.busy, isFalse);
      expect(c.state.feedback?.message, contains('already handled'));
    },
  );
}
