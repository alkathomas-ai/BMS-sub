import 'package:bms_core/bms_core.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/rider_icons.dart';
import '../../../../core/rider_tokens.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/rider_widgets.dart';
import '../../domain/charging_models.dart';
import '../cubit/charge_flow_cubit.dart';
import '../widgets/charge_chrome.dart';

/// 13i Charge · Receipt.
class ChargeReceiptPage extends StatelessWidget {
  const ChargeReceiptPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final s = context.watch<ChargeFlowCubit>().state;
    final session = s.session;
    if (session == null) return const SizedBox.shrink();
    final amount = BmsFormat.inr(session.costInr);
    final cash = session.paidWith == ChargePayMethod.cash;
    final how = switch (session.paidWith) {
      ChargePayMethod.wallet => 'from your wallet',
      ChargePayMethod.upi => 'paid with UPI',
      ChargePayMethod.cash || null => 'to pay at the counter',
    };
    final start = session.startedAt;
    final end = session.endedAt;
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight - 34),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 16,
                  children: [
                    FadeUp(
                      child: Padding(
                        padding: const EdgeInsets.only(top: 40),
                        child: Column(
                          spacing: 14,
                          children: [
                            _Pop(
                              child: Container(
                                width: 92,
                                height: 92,
                                decoration: BoxDecoration(
                                  color: cash ? t.warnBg : RiderColors.lime,
                                  borderRadius: BorderRadius.circular(30),
                                ),
                                child: Center(
                                  child: BmsIcon(
                                    cash ? RiderIcons.cash : RiderIcons.check,
                                    size: 44,
                                    color: cash ? t.warn : RiderColors.ink,
                                    strokeWidth: 2.6,
                                  ),
                                ),
                              ),
                            ),
                            Semantics(
                              header: true,
                              child: Text(
                                cash ? 'Pay at the counter' : 'Paid · ride on',
                                style: TextStyle(
                                  fontSize: 28,
                                  height: 1.15,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.56,
                                  color: t.text,
                                ),
                              ),
                            ),
                            Text(
                              '$amount $how · ${session.soc.round()}% charged',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 15, color: t.mute),
                            ),
                          ],
                        ),
                      ),
                    ),
                    FadeUp(
                      step: 2,
                      child: ChargeFactsCard(
                        padding: 16,
                        rows: [
                          ('Receipt', session.receiptNo ?? session.id.toUpperCase()),
                          ('Charger', session.where),
                          if (start != null && end != null) ('Time', '${BmsFormat.hm(start)} – ${BmsFormat.hm(end)}'),
                          ('Energy', '${session.energyKwh.toStringAsFixed(1)} kWh'),
                          ('Battery', '${session.startSoc.round()}% → ${session.soc.round()}%'),
                          (cash ? 'To pay' : 'Paid', '$amount · ${session.paidWith?.short ?? ''}'),
                        ],
                      ),
                    ),
                    FadeUp(
                      step: 3,
                      child: Container(
                        padding: const EdgeInsets.all(14),
                        decoration: BoxDecoration(color: t.chip, borderRadius: BorderRadius.circular(20)),
                        child: Row(
                          spacing: 12,
                          children: [
                            BmsIcon(RiderIcons.leaf, size: 22, color: t.accText),
                            Expanded(
                              child: RichCopy(
                                'This charge saved about **${session.co2SavedKg.toStringAsFixed(1)} kg CO₂** '
                                'compared with petrol.',
                                style: TextStyle(fontSize: 13, height: 1.4, color: t.text),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const Spacer(),
                    FadeUp(
                      step: 4,
                      child: Row(
                        children: [
                          Expanded(
                            flex: 10,
                            child: ChargeGhostButton(
                              label: 'View in wallet',
                              height: 56,
                              radius: 18,
                              onPressed: () => context.go(Routes.wallet),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            flex: 14,
                            child: ChargeButton(label: 'Done', onPressed: () => context.go(Routes.home)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The artifact's `pop` entrance (scale .4 → 1.12 → 1).
class _Pop extends StatelessWidget {
  const _Pop({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: reduceMotion(context) ? 1 : 0, end: 1),
    duration: const Duration(milliseconds: 600),
    curve: Curves.easeOutBack,
    builder: (_, v, child) => Opacity(
      opacity: v.clamp(0, 1),
      child: Transform.scale(scale: 0.4 + 0.6 * v, child: child),
    ),
    child: child,
  );
}
