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
  Future<Result<SupportTicket>> reportIssue(IssueCategory category, {String? stationName, String? note}) =>
      _ctl.run('support.report', () {
        final t = SupportTicket(
          id: '#VT-${_ticketNo++}',
          category: category,
          stationName: stationName ?? _store.pack.lastSwapStation ?? 'Kaloor Hub',
          status: TicketStatus.received,
          openedAt: _store.now,
          note: note,
        );
        _store
          ..tickets = [t, ..._store.tickets]
          ..notify();
        return Result.ok(t);
      });
}
