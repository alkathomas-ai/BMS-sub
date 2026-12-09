import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/widgets/widgets.dart';
import '../../data/onboarding_repository.dart';

/// 8-stage tracker (spec §4.9): done = filled check, current = ring + dot +
/// optional "YOU" chip, future = outlined.
class OnboardingTracker extends StatelessWidget {
  const OnboardingTracker({super.key, required this.request});
  final OnboardingRequest request;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final current = request.stage.index;
    return BmsCard(
      radius: 20,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final st in OnboardingStage.values) ...[
            if (st.index > 0) const SizedBox(height: 11),
            _StageRow(
              label: st.label,
              done: st.index < current || request.stage == OnboardingStage.live,
              current: st.index == current && request.stage != OnboardingStage.live,
              you: st.index == current && request.needsManager,
              rejected: request.rejected && st.index == current,
              t: t,
            ),
          ],
        ],
      ),
    );
  }
}

class _StageRow extends StatelessWidget {
  const _StageRow({
    required this.label,
    required this.done,
    required this.current,
    required this.you,
    required this.rejected,
    required this.t,
  });

  final String label;
  final bool done;
  final bool current;
  final bool you;
  final bool rejected;
  final BmsTokens t;

  @override
  Widget build(BuildContext context) {
    final ring = rejected ? t.bad : t.accText;
    final Widget circle = done
        ? Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(color: t.acc, shape: BoxShape.circle),
            child: Center(child: BmsIcon(BmsIcons.check, size: 13, color: t.onAcc, strokeWidth: 2.6)),
          )
        : Container(
            width: 24,
            height: 24,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: current ? ring : t.line2, width: current ? 1.5 : 1),
            ),
            child: current ? Center(child: SvcDot(color: ring)) : null,
          );
    return Semantics(
      label: '$label, ${done ? 'done' : (current ? (rejected ? 'rejected' : 'current') : 'upcoming')}',
      excludeSemantics: true,
      child: Row(
        children: [
          circle,
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: SvcText.s(
                14,
                color: done || current ? t.text : t.mute,
                weight: current ? FontWeight.w700 : FontWeight.w500,
              ),
            ),
          ),
          if (you)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(color: t.chip, borderRadius: BorderRadius.circular(7)),
              child: Text('YOU', style: SvcText.strong(11, t.accText)),
            ),
          if (rejected) const SvcStatusChip(label: 'Rejected', tone: BmsTone.bad, compact: true),
        ],
      ),
    );
  }
}
