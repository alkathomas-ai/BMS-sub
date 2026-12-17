import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/rider_icons.dart';
import '../../../../core/widgets/motion.dart';
import '../cubit/swap_cubit.dart';
import '../widgets/swap_chrome.dart';
import '../widgets/swap_explainer.dart';
import '../widgets/swap_flow_scope.dart';

/// 07a Swap · How it works.
class SwapIntroPage extends StatelessWidget {
  const SwapIntroPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final cubit = context.read<SwapCubit>();
    final s = context.watch<SwapCubit>().state.session!;
    return SwapPageScaffold(
      title: 'Swap your battery',
      subtitle: 'Takes about a minute at the cabinet.',
      gap: 14,
      onBack: () => SwapFlowScope.leave(context),
      fill: 1,
      body: [
        FadeUp(step: 4, child: SwapExplainerCard(session: s)),
        FadeUp(
          step: 5,
          child: SwapStepsList(
            expand: true,
            items: [
              const SwapStepItem('Scan to unlock', 'QR, card, NFC or cabinet OTP', 0, 0.13, 0.15),
              SwapStepItem('Bay opens', '${s.returnBay.label} opens for your return', 0.15, 0.25, 0.27),
              SwapStepItem('Return old battery', '${s.returnedPack.id} into ${s.returnBay.label}', 0.27, 0.47, 0.49),
              SwapStepItem('Take charged battery', '${s.newPack.id} from ${s.pickupBay.label}', 0.49, 0.71, 0.73),
              const SwapStepItem('Ride on', 'Covered by your plan', 0.73, 0.94, null),
            ],
          ),
        ),
      ],
      bottom: FadeUp(
        step: 6,
        child: Column(
          children: [
            SwapPrimaryButton(label: 'Scan QR', icon: RiderIcons.qr, onPressed: cubit.beginScan),
            const SizedBox(height: 8),
            SizedBox(
              height: 48,
              child: BmsTap(
                onTap: cubit.beginScan,
                radius: 16,
                color: t.surf,
                border: Border.all(color: t.line),
                semanticLabel: 'Use card, NFC or OTP',
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    BmsIcon(RiderIcons.keypad, size: 16, color: t.text),
                    const SizedBox(width: 8),
                    Text(
                      'Use card, NFC or OTP',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: t.text),
                    ),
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
