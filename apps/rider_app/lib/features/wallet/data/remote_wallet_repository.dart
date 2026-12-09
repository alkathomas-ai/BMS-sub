import 'package:bms_core/bms_core.dart';
import 'package:bms_network/bms_network.dart';

import '../domain/wallet_models.dart';
import '../domain/wallet_repository.dart';

/// REST stub. **Proposed endpoints — not confirmed with the backend team**:
///
/// * `GET  /rider/wallet`               → `WalletSummary` (balance, dues, plan, latest transactions)
/// * `POST /rider/wallet/top-ups`       `{amountInr, method}` → `WalletSummary`
///   (the real flow will hand off to the payment gateway first)
/// * `POST /rider/wallet/dues/pay`      → `WalletSummary`
class RemoteWalletRepository implements WalletRepository {
  RemoteWalletRepository(this._api);
  final ApiClient _api;

  @override
  Future<Result<WalletSummary>> wallet() =>
      Result.guard(() async => WalletSummary.fromJson(await _api.getJson('/rider/wallet')));

  /// No push channel yet: emits once; screens refresh on pull / after commands.
  @override
  Stream<WalletSummary> watch() async* {
    final w = (await wallet()).valueOrNull;
    if (w != null) yield w;
  }

  @override
  Future<Result<WalletSummary>> topUp(double amountInr, TopUpMethod method) => Result.guard(
    () async => WalletSummary.fromJson(
      await _api.postJson('/rider/wallet/top-ups', body: {'amountInr': amountInr, 'method': method.name}),
    ),
  );

  @override
  Future<Result<WalletSummary>> payDues() =>
      Result.guard(() async => WalletSummary.fromJson(await _api.postJson('/rider/wallet/dues/pay')));
}
