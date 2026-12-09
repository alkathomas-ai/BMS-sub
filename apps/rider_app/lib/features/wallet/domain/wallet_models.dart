import 'package:bms_core/bms_core.dart';
import 'package:equatable/equatable.dart';

import '../../../core/json.dart';

enum TxnKind { batterySwap, walletTopUp, chargingSession, refund, duesPayment }

enum TopUpMethod {
  upi('UPI'),
  card('Card'),
  netBanking('Net banking')
  ;

  const TopUpMethod(this.label);
  final String label;
}

class WalletTxn extends Equatable {
  const WalletTxn({
    required this.id,
    required this.kind,
    required this.title,
    required this.place,
    required this.at,
    required this.amountInr,
    this.coveredByPlan = false,
  });

  factory WalletTxn.fromJson(Json j) => WalletTxn(
    id: j.str('id'),
    kind: j.enumOf('kind', TxnKind.values, TxnKind.batterySwap),
    title: j.str('title'),
    place: j.str('place'),
    at: j.date('at'),
    amountInr: j.dbl('amountInr'),
    coveredByPlan: j.flag('coveredByPlan'),
  );

  final String id;
  final TxnKind kind;
  final String title;

  /// Station / method, e.g. "Kaloor Hub", "UPI", "Cancelled swap".
  final String place;
  final DateTime at;

  /// Signed: credits positive, debits negative.
  final double amountInr;
  final bool coveredByPlan;

  bool get isCredit => amountInr > 0;

  @override
  List<Object?> get props => [id, kind, title, place, at, amountInr, coveredByPlan];
}

class RiderPlan extends Equatable {
  const RiderPlan({required this.name, required this.renewsOn, this.unlimitedSwaps = true});

  factory RiderPlan.fromJson(Json j) =>
      RiderPlan(name: j.str('name'), renewsOn: j.date('renewsOn'), unlimitedSwaps: j.flag('unlimitedSwaps', true));

  final String name;
  final DateTime renewsOn;
  final bool unlimitedSwaps;

  @override
  List<Object?> get props => [name, renewsOn, unlimitedSwaps];
}

class WalletSummary extends Equatable {
  const WalletSummary({
    required this.balanceInr,
    required this.duesInr,
    required this.plan,
    required this.transactions,
  });

  factory WalletSummary.fromJson(Json j) => WalletSummary(
    balanceInr: j.dbl('balanceInr'),
    duesInr: j.dbl('duesInr'),
    plan: RiderPlan.fromJson(j.obj('plan')),
    transactions: j.list('transactions').map(WalletTxn.fromJson).toList(),
  );

  final double balanceInr;
  final double duesInr;
  final RiderPlan plan;

  /// Most recent first.
  final List<WalletTxn> transactions;

  bool get swapsUnlocked => duesInr <= 0;

  @override
  List<Object?> get props => [balanceInr, duesInr, plan, transactions];
}

/// Wallet business rules shared by the mock backend and the UI.
abstract final class WalletRules {
  static const minTopUp = 100.0;
  static const maxTopUp = 10000.0;
  static const quickAmounts = [200.0, 500.0, 1000.0, 2000.0];

  static String? validateTopUp(double? amount) {
    if (amount == null || amount <= 0) return 'Enter an amount';
    if (amount < minTopUp) return 'Minimum top-up is ${BmsFormat.inr(minTopUp)}';
    if (amount > maxTopUp) return 'Maximum top-up is ${BmsFormat.inr(maxTopUp)}';
    return null;
  }

  /// Dues are settled from the balance; returns a failure message if not possible.
  static String? validatePayDues({required double balance, required double dues}) {
    if (dues <= 0) return 'You have no dues to pay.';
    if (balance < dues) {
      return 'Your balance is ${BmsFormat.inr(balance)}. Top up ${BmsFormat.inr(dues - balance)} to clear your dues.';
    }
    return null;
  }
}
