import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/rider_icons.dart';
import '../../../../core/widgets/motion.dart';
import '../cubit/swap_cubit.dart';
import '../widgets/swap_chrome.dart';
import '../widgets/swap_flow_scope.dart';

/// 07e Swap · Return pack.
class SwapReturnPage extends StatelessWidget {
  const SwapReturnPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final cubit = context.read<SwapCubit>();
    final state = context.watch<SwapCubit>().state;
    final s = state.session!;
    return SwapPageScaffold(
      title: 'Return your pack',
      subtitle: 'Put **${s.returnedPack.id}** into **${s.returnBay.label}**. The door is open and lit.',
      fill: 1,
      body: [
        FadeUp(
          step: 3,
          child: PackCard(
            kicker: 'YOUR OLD PACK',
            packId: s.returnedPack.id,
            detail: '${s.returnedPack.soc}% charge left',
            soc: s.returnedPack.soc,
            returning: true,
          ),
        ),
        FadeUp(
          step: 4,
          child: CabinetDiagram(
            cabinetId: s.returnBay.cabinetId,
            locationHint: s.returnBay.locationHint,
            target: s.returnBay.bayNumber,
            leds: [t.accText, t.accText, t.warn, t.accText, t.bad, t.accText, t.warn, t.accText],
            footer: 'Return here',
            pickup: false,
            expand: true,
          ),
        ),
      ],
      bottom: FadeUp(
        step: 5,
        child: Column(
          children: [
            Semantics(
              button: true,
              child: BmsPressable(
                onTap: () => confirmCancelSwap(context, cubit),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  child: Text(
                    'Cancel swap',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: t.bad),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 10),
            SwapPrimaryButton(
              label: 'I’ve returned my pack',
              icon: RiderIcons.check,
              loading: state.busy,
              onPressed: cubit.confirmReturn,
            ),
          ],
        ),
      ),
    );
  }
}
