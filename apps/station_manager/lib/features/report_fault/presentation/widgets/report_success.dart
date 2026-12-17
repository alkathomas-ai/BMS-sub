import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/ui/motion.dart';
import '../../../../core/ui/sm_controls.dart';
import '../../../../core/ui/sm_people.dart';
import '../../../../core/ui/sm_tokens.dart';
import '../../../../core/ui/sm_type.dart';

/// Full-screen "C1 · Bay 4 is locked" confirmation.
class ReportSuccess extends StatelessWidget {
  const ReportSuccess({
    super.key,
    required this.issue,
    required this.assetLabel,
    required this.serviceManager,
    required this.onTrack,
    required this.onBack,
  });

  final Issue issue;
  final String assetLabel;

  /// Service Manager full name.
  final String serviceManager;
  final VoidCallback onTrack;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final sm = context.sm;
    final first = SmRoles.firstName(serviceManager);
    return Positioned.fill(
      child: Semantics(
        scopesRoute: true,
        explicitChildNodes: true,
        label: 'Fault reported',
        child: ColoredBox(
          color: t.bg,
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 40),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 20,
                children: [
                  const Center(child: _LockDrop()),
                  Text(
                    '$assetLabel is locked',
                    textAlign: TextAlign.center,
                    style: SmType.page.copyWith(color: t.text),
                  ),
                  Text(
                    'Riders can’t use it now. $first, your service manager, has your report and will assign an engineer.',
                    textAlign: TextAlign.center,
                    style: BmsType.body.copyWith(color: t.mute, fontWeight: FontWeight.w500, height: 1.5),
                  ),
                  Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: t.surf,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: t.line),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 12,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 2,
                          children: [
                            Text(
                              issue.faultType,
                              style: BmsType.body.copyWith(color: t.text, fontWeight: FontWeight.w700),
                            ),
                            Text(
                              issue.asset.label,
                              style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
                            ),
                          ],
                        ),
                        SmWoProgressBar(progress: WoProgress.of(issue: issue), labels: true),
                        Row(
                          spacing: 6,
                          children: [
                            BmsIcon(BmsIcons.clock, size: 14, color: sm.charging, strokeWidth: 2),
                            Expanded(
                              child: Text(
                                'Waiting for ${SmRoles.withRole(serviceManager, SmRoles.serviceManager)} · '
                                'fix within ${issue.priority.sla.inHours} h',
                                style: BmsType.caption.copyWith(color: t.text, fontWeight: FontWeight.w600),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  Row(
                    spacing: 10,
                    children: [
                      Expanded(
                        child: SmSecondaryButton(label: 'Back to station', onPressed: onBack),
                      ),
                      Expanded(
                        child: SmPrimaryButton(label: 'Track it', icon: BmsIcons.wo, onPressed: onTrack),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LockDrop extends StatelessWidget {
  const _LockDrop();

  @override
  Widget build(BuildContext context) {
    final sm = context.sm;
    final tile = Container(
      width: 88,
      height: 88,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: sm.fault, borderRadius: BorderRadius.circular(26)),
      child: const BmsIcon(BmsIcons.lock, size: 42, color: Color(0xFFFFFFFF), strokeWidth: 2.2),
    );
    return Container(
      width: 132,
      height: 132,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [context.smTint(sm.fault), context.smTint(sm.fault).withValues(alpha: 0)]),
      ),
      child: reduceMotion(context)
          ? tile
          : TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 1200),
              curve: const Interval(0.25, 1, curve: BmsMotion.emphasized),
              builder: (_, v, c) => Opacity(
                opacity: (v * 1.6).clamp(0, 1),
                child: Transform.translate(offset: Offset(0, -40 * (1 - v)), child: c),
              ),
              child: tile,
            ),
    );
  }
}
