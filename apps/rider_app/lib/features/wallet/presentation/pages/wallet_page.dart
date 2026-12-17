import 'dart:math' as math;

import 'package:bms_core/bms_core.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/format.dart';
import '../../../../core/rider_icons.dart';
import '../../../../core/rider_tokens.dart';
import '../../../../core/ui_state.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/rider_widgets.dart';
import '../../../../core/widgets/scooter_art.dart';
import '../../domain/wallet_models.dart';
import '../cubit/wallet_cubit.dart';
import '../widgets/top_up_sheet.dart';

/// 08 Wallet: balance, dues, plan and transactions.
class WalletPage extends StatelessWidget {
  const WalletPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Scaffold(
      body: BlocListener<WalletCubit, WalletState>(
        listenWhen: (a, b) => b.message != null && a.message != b.message,
        listener: (context, s) => showBmsToast(context, s.message!.text),
        child: SafeArea(
          bottom: false,
          child: BlocBuilder<WalletCubit, WalletState>(
            builder: (context, s) {
              final cubit = context.read<WalletCubit>();
              final w = s.wallet;
              return RefreshIndicator(
                color: t.accText,
                backgroundColor: t.surf,
                onRefresh: cubit.load,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, BmsNavBar.reservedHeight + 8),
                  children: [
                    FadeUp(child: _Header(wallet: w)),
                    const SizedBox(height: 14),
                    if (w == null && s.status == LoadStatus.loading)
                      const BmsLoadingList(count: 3, itemHeight: 120)
                    else if (w == null)
                      BmsErrorState(message: s.error ?? 'Something went wrong.', onRetry: cubit.load)
                    else ...[
                      FadeUp(
                        step: 1,
                        child: _BalanceCard(wallet: w, busy: s.busy),
                      ),
                      const SizedBox(height: 14),
                      FadeUp(step: 2, child: _PlanRow(plan: w.plan)),
                      const SizedBox(height: 18),
                      FadeUp(
                        step: 3,
                        child: SectionHeader(
                          title: 'Transactions',
                          action: w.transactions.isEmpty ? null : 'See all',
                          onAction: () => _allTransactions(context, w.transactions),
                        ),
                      ),
                      const SizedBox(height: 8),
                      if (w.transactions.isEmpty)
                        const BmsEmptyState(
                          title: 'No transactions yet',
                          message: 'Top-ups, swaps and charging sessions will show up here.',
                          icon: RiderIcons.wallet,
                        )
                      else
                        for (final (i, tx) in w.transactions.take(4).indexed)
                          FadeUp(
                            step: math.min(4 + i, 6),
                            child: TransactionRow(txn: tx),
                          ),
                    ],
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _allTransactions(BuildContext context, List<WalletTxn> txns) => showRiderSheet<void>(
    context,
    scrollable: false,
    builder: (ctx) => ListView(
      shrinkWrap: true,
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
      children: [
        Text(
          'All transactions',
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: ctx.bms.text),
        ),
        const SizedBox(height: 10),
        for (final tx in txns) TransactionRow(txn: tx),
      ],
    ),
  );
}

class _Header extends StatelessWidget {
  const _Header({required this.wallet});
  final WalletSummary? wallet;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final w = wallet;
    return Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              'Wallet',
              style: TextStyle(fontSize: 28, fontWeight: FontWeight.w700, letterSpacing: -0.84, color: t.text),
            ),
          ),
        ),
        if (w != null)
          w.swapsUnlocked
              ? const RiderPill(label: 'No dues · swaps unlocked')
              : RiderPill(
                  label: '${BmsFormat.inr(w.duesInr)} due · swaps locked',
                  background: t.badBg,
                  foreground: t.bad,
                ),
      ],
    );
  }
}

class _BalanceCard extends StatelessWidget {
  const _BalanceCard({required this.wallet, required this.busy});
  final WalletSummary wallet;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<WalletCubit>();
    final whole = BmsFormat.inr(wallet.balanceInr.truncate());
    final cents = ((wallet.balanceInr - wallet.balanceInr.truncate()).abs() * 100).round().toString().padLeft(2, '0');
    return ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: Container(
        color: RiderColors.lime,
        child: Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              height: 100,
              child: LoopAnimation(
                duration: const Duration(seconds: 3),
                reverse: true,
                curve: Curves.easeInOut,
                builder: (_, v, _) => CustomPaint(painter: _WavePainter(v)),
              ),
            ),
            // Shine: a soft, feathered band of light sliding across the
            // card (no hard edges, so it reads as a sheen, not a shape).
            Positioned.fill(
              child: IgnorePointer(
                child: LoopAnimation(
                  duration: const Duration(milliseconds: 3500),
                  still: 1.2,
                  curve: Curves.easeInOut,
                  builder: (_, v, _) => DecoratedBox(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: const Alignment(-1, -0.35),
                        end: const Alignment(1, 0.35),
                        colors: const [Color(0x00FFFFFF), Color(0x47FFFFFF), Color(0x00FFFFFF)],
                        stops: [
                          (v * 1.6 - 0.45).clamp(0.0, 1.0),
                          (v * 1.6 - 0.3).clamp(0.0, 1.0),
                          (v * 1.6 - 0.15).clamp(0.0, 1.0),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Available balance',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w700,
                            color: RiderColors.ink.withValues(alpha: 0.75),
                          ),
                        ),
                      ),
                      const SnapGoLogo(size: 24),
                      const SizedBox(width: 6),
                      const Text(
                        'SNAPGO',
                        style: TextStyle(
                          fontStyle: FontStyle.italic,
                          fontWeight: FontWeight.w900,
                          fontSize: 14,
                          height: 1,
                          color: RiderColors.ink,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  Semantics(
                    label: 'Balance ${BmsFormat.inr(wallet.balanceInr, decimals: true)}',
                    excludeSemantics: true,
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: whole),
                          TextSpan(text: '.$cents', style: const TextStyle(fontSize: 22)),
                        ],
                      ),
                      style: const TextStyle(
                        fontSize: 46,
                        height: 1,
                        fontWeight: FontWeight.w700,
                        letterSpacing: -1.84,
                        color: RiderColors.ink,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  Row(
                    children: [
                      Expanded(
                        child: _CardButton(
                          label: '+ Top up',
                          filled: true,
                          onTap: () => showTopUpSheet(context, cubit),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _CardButton(
                          label: wallet.duesInr > 0 ? 'Pay dues · ${BmsFormat.inr(wallet.duesInr)}' : 'Pay dues',
                          filled: false,
                          onTap: busy ? null : () => _payDues(context, cubit),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _payDues(BuildContext context, WalletCubit cubit) async {
    if (wallet.duesInr <= 0) {
      showBmsToast(context, 'You have no dues');
      return;
    }
    final amount = BmsFormat.inr(wallet.duesInr);
    final ok = await showBmsConfirm(
      context,
      title: 'Pay $amount dues?',
      message: 'We’ll take $amount from your wallet balance and unlock swaps right away.',
      confirmLabel: 'Pay $amount',
    );
    if (ok) await cubit.payDues();
  }
}

class _CardButton extends StatelessWidget {
  const _CardButton({required this.label, required this.filled, this.onTap});
  final String label;
  final bool filled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 48,
    child: BmsTap(
      onTap: onTap,
      radius: 16,
      color: filled ? RiderColors.ink : Colors.transparent,
      border: filled ? null : Border.all(color: RiderColors.ink.withValues(alpha: 0.35), width: 1.5),
      semanticLabel: label,
      child: Center(
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            color: filled ? RiderColors.nearWhite : RiderColors.ink,
          ),
        ),
      ),
    ),
  );
}

class _WavePainter extends CustomPainter {
  _WavePainter(this.v);
  final double v;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final a = 18 + 14 * v;
    final path = Path()
      ..moveTo(0, h * 0.55)
      ..cubicTo(w * 0.25, h * 0.55 - a, w * 0.5, h * 0.55 + a, w * 0.75, h * 0.5 - a * 0.4)
      ..cubicTo(w * 0.88, h * 0.4, w * 0.95, h * 0.45, w, h * 0.4 + a * 0.3)
      ..lineTo(w, h)
      ..lineTo(0, h)
      ..close();
    canvas.drawPath(path, Paint()..color = RiderColors.ink.withValues(alpha: 0.25));
  }

  @override
  bool shouldRepaint(_WavePainter old) => old.v != v;
}

class _PlanRow extends StatelessWidget {
  const _PlanRow({required this.plan});
  final RiderPlan plan;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return RiderCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(color: t.surf2, borderRadius: BorderRadius.circular(14)),
            alignment: Alignment.center,
            child: BmsIcon(RiderIcons.calendar, size: 20, color: t.text, strokeWidth: 1.9),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  plan.name,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: t.text),
                ),
                Text(
                  'Renews ${RiderFormat.dayMonth(plan.renewsOn)}${plan.unlimitedSwaps ? ' · unlimited swaps' : ''}',
                  style: TextStyle(fontSize: 12, color: t.mute),
                ),
              ],
            ),
          ),
          SizedBox(
            height: 36,
            child: BmsTap(
              onTap: () => _plans(context),
              radius: 12,
              border: Border.all(color: t.line),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              semanticLabel: 'Switch plan',
              child: Center(
                child: Text(
                  'Switch',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: t.text),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _plans(BuildContext context) => showRiderSheet<void>(
    context,
    builder: (ctx) {
      final t = ctx.bms;
      Widget option(String title, String sub, {required bool selected}) => Padding(
        padding: const EdgeInsets.only(bottom: 10),
        child: RiderCard(
          borderColor: selected ? t.accText : null,
          onTap: () {
            Navigator.of(ctx).pop();
            if (!selected) showBmsToast(context, 'Plan changes apply from the next renewal');
          },
          semanticLabel: '$title, $sub${selected ? ', current plan' : ''}',
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: t.text),
                    ),
                    Text(sub, style: TextStyle(fontSize: 12, color: t.mute)),
                  ],
                ),
              ),
              if (selected) const RiderPill(label: 'Current'),
            ],
          ),
        ),
      );
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Choose a plan',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: t.text),
            ),
            const SizedBox(height: 14),
            option(plan.name, 'Unlimited swaps · renews ${RiderFormat.dayMonth(plan.renewsOn)}', selected: true),
            option('Pay per swap', 'No monthly fee · charged from your wallet per swap', selected: false),
          ],
        ),
      );
    },
  );
}

/// One wallet transaction row (credit = accent tile, debit = muted tile).
class TransactionRow extends StatelessWidget {
  const TransactionRow({super.key, required this.txn});
  final WalletTxn txn;

  static String iconFor(TxnKind k) => switch (k) {
    TxnKind.batterySwap => RiderIcons.bolt,
    TxnKind.walletTopUp => RiderIcons.arrowUpThin,
    TxnKind.chargingSession => RiderIcons.plug,
    TxnKind.refund => RiderIcons.history,
    TxnKind.duesPayment => RiderIcons.wallet,
  };

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final credit = txn.isCredit;
    final fg = credit ? t.accText : t.text;
    final amount = txn.coveredByPlan ? 'Plan' : RiderFormat.signedInr(txn.amountInr);
    final sub = '${txn.place} · ${RiderFormat.dayTime(txn.at, DateTime.now())}';
    return Semantics(
      label: '${txn.title}, $sub, $amount',
      excludeSemantics: true,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(color: credit ? t.chip : t.surf2, borderRadius: BorderRadius.circular(14)),
              alignment: Alignment.center,
              child: BmsIcon(iconFor(txn.kind), size: 18, color: fg),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    txn.title,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: t.text),
                  ),
                  Text(sub, style: TextStyle(fontSize: 12, color: t.mute)),
                ],
              ),
            ),
            Text(
              amount,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: fg),
            ),
          ],
        ),
      ),
    );
  }
}
