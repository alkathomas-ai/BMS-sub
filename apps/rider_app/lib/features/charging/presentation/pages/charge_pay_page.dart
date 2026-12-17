import 'package:bms_core/bms_core.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/routes.dart';
import '../../../../core/rider_icons.dart';
import '../../../../core/widgets/rider_widgets.dart';
import '../../domain/charge_spots.dart';
import '../../domain/charging_models.dart';
import '../cubit/charge_flow_cubit.dart';
import '../widgets/charge_chrome.dart';
import '../widgets/charge_flow_scope.dart';

/// 13h Charge · Pay: the bill and wallet / UPI / cash.
class ChargePayPage extends StatelessWidget {
  const ChargePayPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final cubit = context.read<ChargeFlowCubit>();
    final s = context.watch<ChargeFlowCubit>().state;
    final session = s.session;
    if (session == null) return const SizedBox.shrink();
    final cost = session.costInr;
    final amount = BmsFormat.inr(cost);
    final method = s.payMethod;
    final label = switch (method) {
      ChargePayMethod.wallet => 'Pay $amount from wallet',
      ChargePayMethod.upi => 'I’ve paid with UPI',
      ChargePayMethod.cash => 'I’ll pay at the counter',
    };
    final short = s.balanceInr < cost && method == ChargePayMethod.wallet;
    return ChargeStepPage(
      header: 'Pay for charging',
      showBack: false,
      body: [
        MergeSemantics(
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Column(
              spacing: 4,
              children: [
                Text('Amount to pay', style: TextStyle(fontSize: 13, color: t.mute)),
                Text(
                  amount,
                  style: TextStyle(
                    fontSize: 44,
                    height: 1,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1.32,
                    color: t.text,
                  ),
                ),
                Text(
                  '${chargeDuration(session.elapsed)} · ${session.energyKwh.toStringAsFixed(1)} kWh · '
                  '${session.stationName}',
                  style: TextStyle(fontSize: 12, color: t.mute),
                ),
              ],
            ),
          ),
        ),
        Semantics(
          label: 'Payment method',
          container: true,
          child: Column(
            spacing: 8,
            children: [
              for (final m in ChargePayMethod.values)
                ChargeOptionTile(
                  title: m.title,
                  sub: switch (m) {
                    ChargePayMethod.wallet =>
                      'Balance ${BmsFormat.inr(s.balanceInr)} · ${BmsFormat.inr(s.balanceInr - cost)} after',
                    ChargePayMethod.upi => 'GPay, PhonePe, Paytm, BHIM',
                    ChargePayMethod.cash => '${session.stationName} counter',
                  },
                  padding: 14,
                  selected: m == method,
                  onTap: () => cubit.setPayMethod(m),
                  semanticLabel: m.title,
                  leading: switch (m) {
                    ChargePayMethod.wallet => ChargeIconTile(
                      icon: RiderIcons.walletAlt,
                      background: t.chip,
                      foreground: t.accText,
                    ),
                    ChargePayMethod.upi => ChargeIconTile(
                      icon: RiderIcons.qr,
                      background: t.infoBg,
                      foreground: t.info,
                    ),
                    ChargePayMethod.cash => ChargeIconTile(
                      icon: RiderIcons.cash,
                      background: t.warnBg,
                      foreground: t.warn,
                    ),
                  },
                  trailing: _Radio(on: m == method),
                ),
            ],
          ),
        ),
        if (method == ChargePayMethod.upi)
          _UpiPanel(chargerName: session.chargerName)
        else if (method == ChargePayMethod.cash)
          _Note(
            text:
                'Pay $amount at the ${session.stationName} counter. Show code **${session.id.toUpperCase()}**. '
                'It’s added to your dues until then, and your next charge or swap unlocks once it’s paid.',
          ),
      ],
      bottom: ChargeButton(
        label: short ? 'Not enough in your wallet' : label,
        loading: s.busy,
        onPressed: short
            ? null
            : () async {
                if (await cubit.pay() && context.mounted) {
                  ChargeFlowScope.go(context, Routes.chargeReceipt, commit: true);
                }
              },
      ),
    );
  }
}

class _Radio extends StatelessWidget {
  const _Radio({required this.on});
  final bool on;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Container(
      width: 22,
      height: 22,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        border: Border.all(color: on ? t.accText : t.line, width: 2),
      ),
      child: Center(
        child: AnimatedContainer(
          duration: BmsMotion.fast,
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: on ? t.accText : Colors.transparent, shape: BoxShape.circle),
        ),
      ),
    );
  }
}

/// UPI code to scan with a payment app (a stand-in pattern in the mock).
class _UpiPanel extends StatelessWidget {
  const _UpiPanel({required this.chargerName});
  final String chargerName;

  static const _pattern = '1111111100000110111011011101101110110000011111111';

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return RiderCard(
      radius: 20,
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Semantics(
            label: 'UPI payment code',
            image: true,
            child: Container(
              width: 104,
              height: 104,
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(color: const Color(0xFFFFFFFF), borderRadius: BorderRadius.circular(12)),
              child: GridView.count(
                crossAxisCount: 7,
                mainAxisSpacing: 2,
                crossAxisSpacing: 2,
                physics: const NeverScrollableScrollPhysics(),
                children: [
                  for (var i = 0; i < 49; i++)
                    ColoredBox(
                      color: ((_pattern[i] == '1') != ((i * 7) % 5 == 0 && i > 8 && i < 40))
                          ? const Color(0xFF0E1013)
                          : const Color(0xFFFFFFFF),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text(
                  'Scan with any UPI app',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: t.text),
                ),
                Text(
                  'Or scan the code on $chargerName’s screen. Paid automatically when it goes through.',
                  style: TextStyle(fontSize: 12, height: 1.4, color: t.mute),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Note extends StatelessWidget {
  const _Note({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: t.warnBg, borderRadius: BorderRadius.circular(20)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 12,
        children: [
          BmsIcon(RiderIcons.info, size: 20, color: t.warn),
          Expanded(
            child: RichCopy(text, style: TextStyle(fontSize: 13, height: 1.45, color: t.text)),
          ),
        ],
      ),
    );
  }
}
