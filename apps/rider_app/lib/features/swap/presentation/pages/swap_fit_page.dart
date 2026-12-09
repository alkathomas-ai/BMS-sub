import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/rider_icons.dart';
import '../../../../core/rider_tokens.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/rider_widgets.dart';
import '../../../../core/widgets/scooter_art.dart';
import '../cubit/swap_cubit.dart';
import '../widgets/swap_chrome.dart';

/// 07h Swap · Fit pack. The artifact uses a photo of the open seat; the app
/// draws an illustrated battery bay instead (photo assets are not in the repo).
class SwapFitPage extends StatelessWidget {
  const SwapFitPage({super.key});

  static const steps = [
    'Lift the seat to open the battery bay',
    'Hold the lime handle and slide the pack in until it clicks',
    'Close and lock the seat',
  ];

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final cubit = context.read<SwapCubit>();
    final state = context.watch<SwapCubit>().state;
    final s = state.session!;
    return SwapPageScaffold(
      title: 'Fit it in your scooter',
      subtitle: 'Fit **${s.newPack.id}** in **${s.vehicleRegistration}**, then lock the seat.',
      fill: 0,
      body: [
        const FadeUp(step: 3, child: _BayIllustration()),
        FadeUp(
          step: 4,
          child: RiderCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Column(
              children: [
                for (var i = 0; i < steps.length; i++) ...[
                  if (i > 0) const RiderDivider(),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    child: Row(
                      children: [
                        Container(
                          width: 26,
                          height: 26,
                          decoration: BoxDecoration(color: t.surf2, shape: BoxShape.circle),
                          alignment: Alignment.center,
                          child: Text(
                            '${i + 1}',
                            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: t.text),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            steps[i],
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: t.text),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      ],
      bottom: FadeUp(
        step: 5,
        child: SwapPrimaryButton(
          label: 'Pack fitted, finish',
          icon: RiderIcons.check,
          loading: state.busy,
          onPressed: cubit.complete,
        ),
      ),
    );
  }
}

class _BayIllustration extends StatelessWidget {
  const _BayIllustration();

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Semantics(
      label: 'Open seat showing the battery bay with the pack and lime handle',
      child: Container(
        constraints: const BoxConstraints(minHeight: 230),
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: t.line),
          color: const Color(0xFF0E1013),
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Positioned.fill(
              child: Image.asset(RiderImages.swapFitPack, fit: BoxFit.cover, excludeFromSemantics: true),
            ),
            Positioned(
              top: 18,
              child: Bob(
                distance: 6,
                child: Column(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(color: t.acc, borderRadius: BorderRadius.circular(8)),
                      child: const Text(
                        'Handle up, slide in',
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, color: RiderColors.ink),
                      ),
                    ),
                    const SizedBox(height: 2),
                    const BmsIcon(RiderIcons.arrowDown, size: 18, color: RiderColors.lime, strokeWidth: 2.4),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
