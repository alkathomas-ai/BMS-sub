import 'dart:async';

import 'package:bms_models/bms_models.dart';

import '../../domain/inputs.dart';
import 'fixtures.dart';
import 'mock_backend.dart';

/// Which app the director runs inside; decides which people it plays.
enum ScenarioApp {
  /// Plays Vikram (Service Manager), Riya (engineer) and the Inventory
  /// Manager around the signed-in Station Manager.
  stationManager,

  /// Plays Sneha (Station Manager), engineers other than the signed-in one,
  /// and the Inventory Manager.
  service,
}

/// Drives the "other side" of the cross-app workflow (docs/app_workflows.md)
/// against the in-process [BmsMockBackend], with human-like delays.
///
/// Without a shared server three apps on one phone cannot see each other's
/// actions, so each app simulates its counterparts. The REST implementation
/// replaces all of this: the real people do these steps in their own apps.
class ScenarioDirector {
  ScenarioDirector(this.backend, this.app, {this.pace = 1.0});

  final BmsMockBackend backend;
  final ScenarioApp app;

  /// Multiplier for every delay (tests use 0).
  final double pace;

  StreamSubscription<BackendEvent>? _sub;
  final _timers = <Timer>{};

  void start() {
    _sub ??= backend.events.listen(_on);
  }

  Future<void> stop() async {
    await _sub?.cancel();
    _sub = null;
    for (final t in _timers) {
      t.cancel();
    }
    _timers.clear();
  }

  void _after(int seconds, Future<void> Function() step) {
    late Timer t;
    t = Timer(Duration(milliseconds: (seconds * 1000 * pace).round()), () {
      _timers.remove(t);
      unawaited(step());
    });
    _timers.add(t);
  }

  bool _isMe(AppUser u) => backend.currentUser?.id == u.id;

  void _on(BackendEvent e) {
    switch (app) {
      case ScenarioApp.stationManager:
        _station(e);
      case ScenarioApp.service:
        _service(e);
    }
    _inventory(e);
  }

  // ---------------------------------------------------- inside Station app
  void _station(BackendEvent e) {
    if (e.actor.role != UserRole.stationManager) {
      // Chain the engineer's progress once the previous step lands.
      _engineerChain(e, engineer: People.riya);
      return;
    }
    switch (e.type) {
      // A3: Vikram asks a question about the fresh report.
      case 'issue.reported':
        _after(6, () async {
          await backend.askQuestion(e.id, 'Is the cabinet fan running?', actor: People.vikram);
        });
      // A4/A5: Sneha answered → Vikram creates the work order and assigns Riya.
      case 'issue.replied':
        final issue = backend.issue(e.id);
        if (issue == null || issue.status != IssueStatus.ready) return;
        _after(5, () async {
          final wo = await backend.convertToWorkOrder(e.id, actor: People.vikram);
          final id = wo.valueOrNull?.id;
          if (id == null) return;
          _after(4, () async {
            await backend.assign(id, People.riya.id, actor: People.vikram);
          });
        });
      // A9: door opened → Riya repairs.
      case 'wo.openDoor':
        _after(4, () async {
          await backend.startRepair(e.id, actor: People.riya);
        });
      // Not fixed → Riya picks it back up.
      case 'wo.reportNotFixed':
        _after(6, () async {
          await backend.accept(e.id, actor: People.riya);
        });
    }
  }

  /// Engineer progress for jobs the director owns: accept → travel → arrive
  /// → ask for the door; once repairing → resolve; once resolved → Vikram
  /// verifies and closes.
  void _engineerChain(BackendEvent e, {required AppUser engineer}) {
    final wo = backend.workOrder(e.id);
    if (wo == null || wo.assigneeId != engineer.id) return;
    switch (e.type) {
      case 'wo.assign' || 'wo.reassign':
        _after(4, () async {
          await backend.accept(e.id, actor: engineer);
        });
      case 'wo.accept':
        _after(4, () async {
          await backend.startTravel(e.id, actor: engineer);
        });
      case 'wo.startTravel':
        _after(10, () async {
          await backend.arrive(e.id, actor: engineer);
        });
      case 'wo.arrive':
        final needsDoor = wo.asset.kind == AssetKind.bay && _sneha(wo);
        _after(3, () async {
          if (needsDoor && !_isMe(People.sneha) && app == ScenarioApp.service) {
            await backend.startRepair(e.id, actor: engineer);
          } else if (needsDoor) {
            await backend.requestDoor(e.id, actor: engineer);
          } else {
            await backend.startRepair(e.id, actor: engineer);
          }
        });
      case 'wo.startRepair':
        _after(12, () async {
          await backend.resolve(
            e.id,
            const ResolveInput(
              checklistDone: [
                'Isolate the bay',
                'Check fan and filter',
                'Read the BMS log',
                'Check charger output',
                'Run a 10-minute charge test',
              ],
              photoCount: 3,
              rootCause: 'Fan failure',
              parts: ['Cabinet fan 92 mm × 1'],
              summary: 'Cabinet fan replaced, charge test normal',
            ),
            actor: engineer,
          );
        });
      case 'wo.resolve' when app == ScenarioApp.stationManager:
        _after(8, () async {
          await backend.approveAndClose(e.id, safetyChecks, actor: People.vikram);
        });
    }
  }

  bool _sneha(WorkOrder wo) => Fixtures.snehaStations.contains(wo.asset.stationId);

  static const safetyChecks = [
    'Insulation and earthing within limits',
    'Temperatures normal under test charge',
    'Door lock cycles 5 times',
    'Photos and notes reviewed',
  ];

  // ----------------------------------------------------- inside Service app
  void _service(BackendEvent e) {
    // Engineers other than the signed-in one work their jobs on their own.
    if (e.type.startsWith('wo.')) {
      final wo = backend.workOrder(e.id);
      final assignee = wo?.assigneeId;
      if (assignee != null && assignee != People.riya.id && !(backend.currentUser?.id == assignee)) {
        _engineerChain(e, engineer: People.byId(assignee));
      }
    }
    switch (e.type) {
      // Sneha answers the Service Manager's question (A4).
      case 'issue.asked' when e.actor.role == UserRole.serviceManager:
        _after(6, () async {
          await backend.reply(e.id, 'Fan is silent. Photo attached.', photo: 'fan.jpg', actor: People.sneha);
        });
      // Sneha opens the bay door for whichever engineer asked (A9).
      case 'wo.requestDoor':
        final wo = backend.workOrder(e.id);
        if (wo == null || !_sneha(wo)) return;
        _after(5, () async {
          await backend.openDoor(e.id, actor: People.sneha);
        });
      // Sneha confirms the fix after the SM closes (A13).
      case 'wo.approveAndClose':
        final wo = backend.workOrder(e.id);
        if (wo == null || !_sneha(wo)) return;
        _after(8, () async {
          await backend.confirmResolution(e.id, actor: People.sneha);
        });
    }
  }

  // ------------------------------------------- web-console Inventory Manager
  void _inventory(BackendEvent e) {
    switch (e.type) {
      case 'inventory.requested':
        _after(8, () async {
          await backend.approveRequest(e.id);
        });
      case 'inventory.approved':
        _after(10, () async {
          await backend.dispatchRequest(e.id);
        });
    }
  }
}
