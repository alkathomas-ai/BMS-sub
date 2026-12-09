import 'dart:async';

import 'package:bms_core/bms_core.dart';

import '../../../core/mock/mock_control.dart';
import '../../../core/mock/rider_mock_store.dart';
import '../domain/wallet_models.dart';
import '../domain/wallet_repository.dart';

class MockWalletRepository implements WalletRepository {
  MockWalletRepository(this._store, this._ctl);
  final RiderMockStore _store;
  final MockControl _ctl;

  @override
  Future<Result<WalletSummary>> wallet() => _ctl.run('wallet.get', () => Result.ok(_store.wallet));

  @override
  Stream<WalletSummary> watch() => _store.changes.map((_) => _store.wallet);

  @override
  Future<Result<WalletSummary>> topUp(double amountInr, TopUpMethod method) => _ctl.run('wallet.topUp', () {
    final invalid = WalletRules.validateTopUp(amountInr);
    if (invalid != null) return Result.err(ValidationFailure(invalid));
    _store
      ..balanceInr += amountInr
      ..addTransaction(
        WalletTxn(
          id: _store.nextId('txn'),
          kind: TxnKind.walletTopUp,
          title: 'Wallet top-up',
          place: method.label,
          at: _store.now,
          amountInr: amountInr,
        ),
      )
      ..notify();
    return Result.ok(_store.wallet);
  });

  @override
  Future<Result<WalletSummary>> payDues() => _ctl.run('wallet.payDues', () {
    final invalid = WalletRules.validatePayDues(balance: _store.balanceInr, dues: _store.duesInr);
    if (invalid != null) return Result.err(ConflictFailure(invalid));
    final dues = _store.duesInr;
    _store
      ..balanceInr -= dues
      ..duesInr = 0
      ..addTransaction(
        WalletTxn(
          id: _store.nextId('txn'),
          kind: TxnKind.duesPayment,
          title: 'Dues cleared',
          place: 'Wallet',
          at: _store.now,
          amountInr: -dues,
        ),
      )
      ..notify();
    return Result.ok(_store.wallet);
  });
}
