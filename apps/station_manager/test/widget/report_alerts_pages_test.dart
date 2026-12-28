import 'package:bms_core/bms_core.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';
import 'package:station_manager/core/ui/sm_tokens.dart';
import 'package:station_manager/features/account/data/static_team_directory.dart';
import 'package:station_manager/features/account/domain/team_directory.dart';
import 'package:station_manager/features/alerts/presentation/cubit/alerts_cubit.dart';
import 'package:station_manager/features/alerts/presentation/pages/alerts_page.dart';
import 'package:station_manager/features/alerts/presentation/pages/work_orders_page.dart';
import 'package:station_manager/features/report_fault/presentation/cubit/report_fault_cubit.dart';
import 'package:station_manager/features/report_fault/presentation/pages/report_fault_page.dart';

import '../helpers/backend.dart';

/// Pumps the Alerts and Report-a-fault pages on their own (no app router), so
/// they can be checked while other features are mid-change.
void main() {
  late BmsMockBackend backend;
  setUp(() async {
    backend = snehaBackend();
    await GetIt.I.reset();
    GetIt.I
      ..registerSingleton<Clock>(const SystemClock())
      ..registerSingleton<TeamDirectory>(const StaticTeamDirectory());
  });
  tearDown(() async {
    await backend.dispose();
    await GetIt.I.reset();
  });

  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 8; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
  }

  Future<void> pump(WidgetTester tester, GoRouter router) async {
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    tester.view.physicalSize = const Size(400 * 3, 1000 * 3);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp.router(theme: smTheme(BmsTokens.light), routerConfig: router));
    await settle(tester);
  }

  Widget placeholder(GoRouterState s) => Scaffold(body: Text('route ${s.uri}'));

  group('Alerts and Work orders', () {
    late AlertsCubit cubit;
    setUp(() => cubit = AlertsCubit(alerts: backend, workOrders: backend, issues: backend, stations: backend));
    tearDown(() async => cubit.close());

    GoRouter router(String initial) => GoRouter(
      initialLocation: initial,
      routes: [
        GoRoute(
          path: '/alerts',
          builder: (_, _) => BlocProvider.value(value: cubit, child: const AlertsPage()),
        ),
        GoRoute(
          path: '/work-orders',
          builder: (_, _) => BlocProvider.value(value: cubit, child: const WorkOrdersPage()),
        ),
        GoRoute(path: '/work-orders/:id', builder: (_, s) => placeholder(s)),
      ],
    );

    testWidgets('Alerts shows alerts only, with a link to the Work orders page', (tester) async {
      await pump(tester, router('/alerts'));
      expect(find.text('Avg fix time'), findsNothing);
      expect(find.bySemanticsLabel(RegExp(r'^Active work orders, ')), findsOneWidget);

      await tester.tap(find.bySemanticsLabel(RegExp(r'^Active work orders, ')));
      await settle(tester);
      expect(find.byType(WorkOrdersPage), findsOneWidget);
      expect(find.byType(AlertsPage), findsNothing);
    });

    testWidgets('Work orders page: filters and details work', (tester) async {
      await pump(tester, router('/work-orders'));
      expect(find.text('Avg fix time'), findsOneWidget);
      expect(find.text('Read only · Service Manager view'), findsOneWidget);
      expect(find.textContaining('open the door'), findsNothing);

      final closed = cubit.state.woStats.closed;
      await tester.tap(find.bySemanticsLabel(RegExp(r'^Closed, ')));
      await settle(tester);
      expect(cubit.state.filteredWorkOrders.length, closed);

      await tester.tap(find.bySemanticsLabel(RegExp(r'^All, ')));
      await settle(tester);
      final first = find.text('Show details').first;
      await tester.ensureVisible(first);
      await tester.tap(first);
      await settle(tester);
      expect(find.text('Your report'), findsOneWidget);
      expect(find.text('Root cause'), findsOneWidget);
      await tester.ensureVisible(find.text('Open full work order'));
      await tester.tap(find.text('Open full work order'));
      await settle(tester);
      expect(find.textContaining('route /work-orders/'), findsOneWidget);
    });
  });

  group('Report a fault', () {
    late ReportFaultCubit cubit;
    setUp(() => cubit = ReportFaultCubit(stations: backend, alerts: backend, issues: backend));
    tearDown(() async => cubit.close());

    GoRouter router() => GoRouter(
      initialLocation: '/report',
      routes: [
        GoRoute(
          path: '/report',
          builder: (_, _) => BlocProvider.value(value: cubit, child: const ReportFaultPage()),
        ),
        GoRoute(path: '/issues/:id', builder: (_, s) => placeholder(s)),
        GoRoute(path: '/stations/:id', builder: (_, s) => placeholder(s)),
      ],
    );

    testWidgets('steps, sticky hint, send and track', (tester) async {
      await pump(tester, router());
      expect(find.text('Report a fault'), findsOneWidget);
      expect(find.text('The bay locks as soon as you send'), findsOneWidget);
      expect(find.text('Add a note or a photo'), findsOneWidget);
      expect(find.bySemanticsLabel('2 of 3 steps done'), findsOneWidget);

      await tester.enterText(find.byKey(const Key('report-notes')), 'Bay is hot to touch');
      await settle(tester);
      expect(find.bySemanticsLabel('3 of 3 steps done'), findsOneWidget);
      await tester.tap(find.text('Send and lock bay'));
      await settle(tester);
      expect(find.text('C1 · Bay 4 is locked'), findsOneWidget);
      expect(find.text('Waiting for Vikram (Service manager) · fix within 4 h'), findsOneWidget);
      await tester.tap(find.text('Track it'));
      await settle(tester);
      expect(find.textContaining('route /issues/'), findsOneWidget);
    });

    testWidgets('"Other" asks for a title; a new cabinet asks for a bay', (tester) async {
      await pump(tester, router());
      final title = find.byKey(const Key('report-other-title'));
      expect(title, findsNothing);
      await tester.ensureVisible(find.bySemanticsLabel('Other'));
      await tester.tap(find.bySemanticsLabel('Other'));
      await settle(tester);
      expect(title, findsOneWidget);
      await tester.enterText(find.byKey(const Key('report-notes')), 'Rattling from the top');
      await settle(tester);
      expect(find.text('Add a title for the fault'), findsOneWidget);
      await tester.enterText(title, 'Cabinet fan noisy');
      await settle(tester);
      expect(find.text('Send and lock bay'), findsOneWidget);

      await tester.ensureVisible(find.text('Cabinet 2'));
      await tester.tap(find.text('Cabinet 2'));
      await settle(tester);
      expect(find.text('Pick a bay'), findsOneWidget);
    });
  });
}
