import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/ui/motion.dart';
import '../../../../core/ui/sm_controls.dart';

/// Full-screen "Fault reported" overlay.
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
  final String serviceManager;
  final VoidCallback onTrack;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final a = issue.asset;
    final where = a.kind == AssetKind.bay
        ? '${a.stationName} · Cabinet ${a.cabinetId} · Bay ${a.bayNumber}'
        : '${a.stationName} · ${a.chargerId}';
    return Positioned.fill(
      child: Semantics(
        scopesRoute: true,
        explicitChildNodes: true,
        label: 'Fault reported',
        child: ColoredBox(
          color: t.bg,
          child: SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 40),
              child: Column(
                spacing: 20,
                children: [
                  _LockDrop(t: t),
                  Text(
                    '$assetLabel is locked',
                    textAlign: TextAlign.center,
                    style: BmsType.title.copyWith(color: t.text, fontSize: 26),
                  ),
                  Text(
                    'Riders can’t use it. $serviceManager reviews your report, creates the work order and assigns an engineer.',
                    textAlign: TextAlign.center,
                    style: BmsType.body.copyWith(color: t.mute, fontWeight: FontWeight.w500, height: 1.5),
                  ),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: t.surf,
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: t.line),
                    ),
                    child: Row(
                      spacing: 12,
                      children: [
                        const SmIconTile(icon: BmsIcons.wo, tone: BmsTone.info, size: 44, radius: 14, iconSize: 22),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            spacing: 2,
                            children: [
                              Text(
                                'Issue sent to $serviceManager · ${issue.faultType}',
                                style: BmsType.body.copyWith(color: t.text, fontWeight: FontWeight.w700),
                              ),
                              Text(
                                '$where · he’ll review it and create the work order',
                                style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
                              ),
                            ],
                          ),
                        ),
                        const SmTag(
                          label: 'Sent',
                          tone: BmsTone.bad,
                          padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                          radius: 8,
                        ),
                      ],
                    ),
                  ),
                  Column(
                    spacing: 10,
                    children: [
                      SmPrimaryButton(label: 'Track this issue', icon: BmsIcons.wo, onPressed: onTrack),
                      SmSecondaryButton(label: 'Back to stations', onPressed: onBack),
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
  const _LockDrop({required this.t});
  final BmsTokens t;

  @override
  Widget build(BuildContext context) {
    final tile = Container(
      width: 88,
      height: 88,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: t.bad, borderRadius: BorderRadius.circular(26)),
      child: BmsIcon(BmsIcons.lock, size: 42, color: t.onBad, strokeWidth: 2.2),
    );
    return Container(
      width: 132,
      height: 132,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(colors: [t.badBg, t.badBg.withValues(alpha: 0)]),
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
