import 'package:bms_core/bms_core.dart';

import 'wallet_models.dart';

abstract interface class WalletRepository {
  Future<Result<WalletSummary>> wallet();

  /// Emits a fresh summary whenever balance, dues or transactions change.
  Stream<WalletSummary> watch();

  Future<Result<WalletSummary>> topUp(double amountInr, TopUpMethod method);

  /// Settles all outstanding dues from the wallet balance.
  Future<Result<WalletSummary>> payDues();
}
