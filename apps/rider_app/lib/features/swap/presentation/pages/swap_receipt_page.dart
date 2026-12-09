import 'package:bms_core/bms_core.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/format.dart';
import '../../../../core/rider_icons.dart';
import '../../../../core/rider_tokens.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/rider_widgets.dart';
import '../../../../core/widgets/scooter_art.dart';
import '../../domain/swap_models.dart';
import '../cubit/swap_cubit.dart';
import '../widgets/swap_chrome.dart';

/// 07i Swap · Receipt.
class SwapReceiptPage extends StatelessWidget {
  const SwapReceiptPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final receipt = context.watch<SwapCubit>().state.session!.receipt!;
    final rows = [
      ('Station', '${receipt.stationName} · ${receipt.cabinetRoute}'),
      ('Date', RiderFormat.dateLong(receipt.completedAt)),
      ('Returned', '${receipt.returned.id} · ${receipt.returned.soc}%'),
      ('Taken', '${receipt.taken.id} · ${receipt.taken.soc}%'),
      ('Plan', receipt.planLabel),
      ('Swaps this month', '${receipt.swapsThisMonth}'),
    ];
    return Scaffold(
      body: SafeArea(
        child: Stack(
          children: [
            ListView(
              padding: const EdgeInsets.fromLTRB(20, 26, 20, 24),
              children: [
                FadeUp(
                  child: Column(
                    children: [
                      Container(
                        width: 76,
                        height: 76,
                        decoration: BoxDecoration(
                          color: t.acc,
                          shape: BoxShape.circle,
                          boxShadow: const [BoxShadow(color: Color(0x598CBE14), offset: Offset(0, 14), blurRadius: 30)],
                        ),
                        alignment: Alignment.center,
                        child: const BmsIcon(RiderIcons.check, size: 36, color: RiderColors.ink, strokeWidth: 3),
                      ),
                      const SizedBox(height: 12),
                      Semantics(
                        header: true,
                        child: Text(
                          'Swap complete',
                          style: TextStyle(fontSize: 26, fontWeight: FontWeight.w800, color: t.text),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'You’re good for about ${receipt.rangeKm} km. Ride safe.',
                        style: TextStyle(fontSize: 14, color: t.mute),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                FadeUp(
                  step: 2,
                  child: RiderCard(
                    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    child: Column(
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(vertical: 12),
                          child: Row(
                            children: [
                              Container(
                                width: 48,
                                height: 72,
                                alignment: Alignment.center,
                                child: const ScooterArt(width: 48, view: ScooterView.front),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${receipt.vehicleName} · ${receipt.registration}',
                                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: t.text),
                                    ),
                                    Text(
                                      '${receipt.taken.id} fitted · ${receipt.taken.soc}%',
                                      style: TextStyle(fontSize: 12, color: t.mute),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                        const RiderDivider(),
                        for (var i = 0; i < rows.length; i++) ...[
                          if (i > 0) const RiderDivider(dashed: true),
                          _Row(label: rows[i].$1, value: rows[i].$2),
                        ],
                        Container(
                          padding: const EdgeInsets.fromLTRB(0, 14, 0, 10),
                          decoration: BoxDecoration(
                            border: Border(top: BorderSide(color: t.line)),
                          ),
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.baseline,
                            textBaseline: TextBaseline.alphabetic,
                            children: [
                              Text(
                                'Total',
                                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: t.text),
                              ),
                              const Spacer(),
                              Text(
                                BmsFormat.inr(receipt.amountInr, decimals: true),
                                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: t.text),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                FadeUp(step: 4, child: _ImpactLink(receipt: receipt)),
                const SizedBox(height: 16),
                FadeUp(
                  step: 5,
                  child: SwapButtonRow(
                    secondary: SwapSecondaryButton(label: 'Invoice', onPressed: () => _invoice(context, receipt)),
                    primary: BmsButton(label: 'Done', height: 56, radius: 18, onPressed: () => context.go(Routes.home)),
                  ),
                ),
              ],
            ),
            const Positioned(top: 18, left: 0, right: 0, child: Center(child: _CompleteToast())),
          ],
        ),
      ),
    );
  }

  Future<void> _invoice(BuildContext context, SwapReceipt r) => showRiderSheet<void>(
    context,
    builder: (ctx) {
      final t = ctx.bms;
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Invoice',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: t.text),
            ),
            Text('Swap ${r.swapId.toUpperCase()}', style: TextStyle(fontSize: 13, color: t.mute)),
            const SizedBox(height: 14),
            BmsKeyValue(label: 'Battery swap · ${r.stationName}', value: BmsFormat.inr(0, decimals: true)),
            BmsKeyValue(label: 'Plan', value: r.planLabel),
            BmsKeyValue(label: 'GST', value: BmsFormat.inr(0, decimals: true)),
            BmsKeyValue(label: 'Total paid', value: BmsFormat.inr(r.amountInr, decimals: true)),
            const SizedBox(height: 18),
            BmsButton(label: 'Close', height: 52, onPressed: () => Navigator.of(ctx).pop()),
          ],
        ),
      );
    },
  );
}

class _Row extends StatelessWidget {
  const _Row({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 11),
      child: Row(
        children: [
          Text(label, style: TextStyle(fontSize: 14, color: t.mute)),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: t.text),
            ),
          ),
        ],
      ),
    );
  }
}

class _ImpactLink extends StatelessWidget {
  const _ImpactLink({required this.receipt});
  final SwapReceipt receipt;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return BmsTap(
      onTap: () => context.go(Routes.activity),
      radius: 20,
      color: context.rider.okBg,
      border: Border.all(color: t.line),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      semanticLabel: 'See your impact',
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: t.acc, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: const BmsIcon(RiderIcons.leaf, size: 20, color: RiderColors.ink),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'You saved ${RiderFormat.kg(receipt.co2SavedKg)} CO₂',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: t.text),
                ),
                Text(
                  'On this swap · ${RiderFormat.kg(receipt.co2TotalKg)} in total',
                  style: TextStyle(fontSize: 12, color: t.mute),
                ),
              ],
            ),
          ),
          Text(
            'See your impact',
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: t.accText),
          ),
          BmsIcon(RiderIcons.chevronRight, size: 14, color: t.accText),
        ],
      ),
    );
  }
}

/// "Swap complete" toast: slides in, holds, fades out over 3.2 s.
class _CompleteToast extends StatefulWidget {
  const _CompleteToast();
  @override
  State<_CompleteToast> createState() => _CompleteToastState();
}

class _CompleteToastState extends State<_CompleteToast> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 3500));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_c.isAnimating || _c.isCompleted) return;
    if (reduceMotion(context)) {
      _c.value = 1;
    } else {
      _c.forward();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return IgnorePointer(
      child: AnimatedBuilder(
        animation: _c,
        builder: (_, child) {
          // 0.3 s delay, 0–12 % in, hold to 80 %, out.
          final p = ((_c.value * 3.5 - 0.3) / 3.2).clamp(0.0, 1.0);
          final o = p < 0.12 ? p / 0.12 : (p < 0.8 ? 1.0 : (1 - (p - 0.8) / 0.2));
          final dy = p < 0.12 ? -12 * (1 - p / 0.12) : (p < 0.8 ? 0.0 : -12 * (p - 0.8) / 0.2);
          return Opacity(
            opacity: _c.value == 0 ? 0 : o.clamp(0, 1),
            child: Transform.translate(offset: Offset(0, dy), child: child),
          );
        },
        child: Container(
          width: 176,
          height: 36,
          decoration: BoxDecoration(color: t.text, borderRadius: BorderRadius.circular(999)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const BmsIcon(RiderIcons.check, size: 15, color: RiderColors.lime, strokeWidth: 3),
              const SizedBox(width: 6),
              Text(
                'Swap complete',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: t.bg),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
