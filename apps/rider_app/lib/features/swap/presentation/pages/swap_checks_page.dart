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
import '../../domain/swap_models.dart';
import '../cubit/swap_cubit.dart';
import '../widgets/swap_chrome.dart';
import '../widgets/swap_flow_scope.dart';

/// 07b Checking / 07c Cabinet locked / 07d Verified — one screen whose
/// content follows the eligibility outcome.
class SwapChecksPage extends StatelessWidget {
  const SwapChecksPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SwapCubit>();
    final state = context.watch<SwapCubit>().state;
    final session = state.session!;
    final checklist = FadeUp(step: 3, child: ChecklistCard(checks: session.checks, expand: true));
    return switch (session.status) {
      SwapStatus.locked => SwapPageScaffold(
        title: 'Cabinet stays locked',
        subtitle: 'One check didn’t pass. Sort it out and try again.',
        onBack: cubit.backToIntro,
        fill: 0,
        body: [
          checklist,
          FadeUp(step: 4, child: _LockedBanner(session: session)),
        ],
        bottom: FadeUp(
          step: 5,
          child: SwapButtonRow(
            secondary: SwapSecondaryButton(label: 'Back', onPressed: cubit.backToIntro),
            primary: session.duesInr > 0
                ? SwapPrimaryButton(
                    label: 'Pay ${BmsFormat.inr(session.duesInr)}',
                    icon: RiderIcons.wallet,
                    loading: state.payingDues,
                    onPressed: () => _confirmPay(context, cubit, session.duesInr),
                  )
                : SwapPrimaryButton(
                    label: 'Contact support',
                    icon: RiderIcons.headset,
                    onPressed: () => context.go(Routes.support),
                  ),
          ),
        ),
      ),
      SwapStatus.verified => SwapPageScaffold(
        title: 'You’re all set',
        subtitle: 'Every check passed. Open the cabinet to start the swap.',
        onBack: cubit.backToIntro,
        fill: 0,
        body: [
          checklist,
          FadeUp(step: 4, child: _VerifiedCard(session: session)),
        ],
        bottom: FadeUp(
          step: 5,
          child: SwapButtonRow(
            secondary: SwapSecondaryButton(
              label: 'Cancel',
              danger: true,
              onPressed: () => confirmCancelSwap(context, cubit),
            ),
            primary: SwapPrimaryButton(
              label: 'Open the cabinet',
              icon: RiderIcons.unlock,
              loading: state.busy,
              onPressed: cubit.openCabinet,
            ),
          ),
        ),
      ),
      _ => SwapPageScaffold(
        title: 'Checking you can swap',
        subtitle: 'Hold on while we confirm your account with the cabinet.',
        onBack: cubit.backToIntro,
        fill: 0,
        body: [checklist],
        bottom: const FadeUp(step: 5, child: SwapPrimaryButton(label: 'Checking…')),
      ),
    };
  }

  Future<void> _confirmPay(BuildContext context, SwapCubit cubit, double dues) async {
    final ok = await showBmsConfirm(
      context,
      title: 'Pay ${BmsFormat.inr(dues)} from your wallet?',
      message: 'Your dues are cleared right away and the cabinet re-checks your account.',
      confirmLabel: 'Pay ${BmsFormat.inr(dues)}',
    );
    if (ok) await cubit.payDuesAndRetry();
  }
}

class _LockedBanner extends StatelessWidget {
  const _LockedBanner({required this.session});
  final SwapSession session;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final dues = session.duesInr > 0;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(color: t.badBg, borderRadius: BorderRadius.circular(18)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(color: t.bad, borderRadius: BorderRadius.circular(10)),
              alignment: Alignment.center,
              child: const BmsIcon(RiderIcons.lock, size: 16, color: RiderColors.white, strokeWidth: 2.6),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    dues ? 'Clear your dues to swap' : 'Your account needs attention',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: t.bad),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    dues
                        ? 'Pay ${BmsFormat.inr(session.duesInr)} from your wallet and the cabinet will unlock right away.'
                        : 'Contact rider support to fix this, then try again.',
                    style: TextStyle(fontSize: 13, height: 1.4, color: t.mute),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _VerifiedCard extends StatelessWidget {
  const _VerifiedCard({required this.session});
  final SwapSession session;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return RiderCard(
      radius: 20,
      shadow: true,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: t.acc,
              shape: BoxShape.circle,
              boxShadow: const [BoxShadow(color: Color(0x598CBE14), offset: Offset(0, 6), blurRadius: 14)],
            ),
            alignment: Alignment.center,
            child: const BmsIcon(RiderIcons.check, size: 18, color: RiderColors.ink, strokeWidth: 3),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Verified · ${session.reservationId != null ? 'reserved' : 'charged'} pack ${session.newPack.id}',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: t.text),
                ),
                RichCopy(
                  'Your charged pack is waiting in **${session.pickupBay.label}**.',
                  style: TextStyle(fontSize: 13, color: t.mute),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
