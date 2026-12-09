import 'package:bms_theme/bms_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/rider_icons.dart';
import '../../../../core/widgets/motion.dart';
import '../cubit/swap_cubit.dart';
import '../widgets/swap_chrome.dart';

/// 07g Swap · Take new pack.
class SwapPickupPage extends StatelessWidget {
  const SwapPickupPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final cubit = context.read<SwapCubit>();
    final state = context.watch<SwapCubit>().state;
    final s = state.session!;
    return SwapPageScaffold(
      title: 'Take your new pack',
      subtitle: 'Take **${s.newPack.id}** from **${s.pickupBay.label}**. It’s charged and ready.',
      fill: 1,
      body: [
        FadeUp(
          step: 3,
          child: PackCard(
            kicker: 'YOUR NEW PACK',
            packId: s.newPack.id,
            detail: '${s.newPack.soc}% charged · health ${s.newPack.healthPct ?? 98}%',
            soc: s.newPack.soc,
            returning: false,
          ),
        ),
        FadeUp(
          step: 4,
          child: CabinetDiagram(
            cabinetId: s.pickupBay.cabinetId,
            locationHint: s.pickupBay.locationHint,
            target: s.pickupBay.bayNumber,
            leds: [t.accText, t.accText, t.accText, t.warn, t.accText, t.mute, t.accText, t.bad],
            footer: 'Pick up here',
            pickup: true,
            expand: true,
          ),
        ),
      ],
      bottom: FadeUp(
        step: 5,
        child: SwapPrimaryButton(
          label: 'I’ve taken the new pack',
          icon: RiderIcons.check,
          loading: state.busy,
          onPressed: cubit.confirmPickup,
        ),
      ),
    );
  }
}
