import 'package:bms_core/bms_core.dart';

import '../../../core/mock/mock_control.dart';
import '../../../core/mock/rider_mock_store.dart';
import '../domain/support_models.dart';
import '../domain/support_repository.dart';

class MockSupportRepository implements SupportRepository {
  MockSupportRepository(this._store, this._ctl);
  final RiderMockStore _store;
  final MockControl _ctl;
  var _ticketNo = 48214;

  @override
  Future<Result<SupportContact>> contact() => _ctl.run('support.contact', () => Result.ok(_store.contact));

  @override
  Future<Result<List<SupportTicket>>> tickets() =>
      _ctl.run('support.tickets', () => Result.ok(List.unmodifiable(_store.tickets)));

  @override
  Future<Result<void>> requestCallback(CallbackSlot slot) => _ctl.run('support.callback', () => const Result.ok(null));

  @override
  Future<Result<SupportTicket>> reportIssue(IssueReport report) => _ctl.run('support.report', () {
    final missing = report.missing;
    if (missing != null) return Result.err(ValidationFailure(missing));
    final t = SupportTicket(
      id: '#VT-${_ticketNo++}',
      category: report.category,
      stationName: report.stationName,
      status: TicketStatus.received,
      openedAt: _store.now,
      note: report.note,
      cabinetId: report.cabinetId,
      bayNumber: report.bayNumber,
      packId: report.packId,
    );
    _store
      ..tickets = [t, ..._store.tickets]
      ..notify();
    return Result.ok(t);
  });
}
