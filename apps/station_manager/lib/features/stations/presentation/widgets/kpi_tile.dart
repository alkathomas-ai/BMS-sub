import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/ui/sm_controls.dart';

/// KPI tile: 28px tone tile, 20px value, 11px label (4-up grids).
class KpiTile extends StatelessWidget {
  const KpiTile({
    super.key,
    required this.value,
    required this.label,
    required this.icon,
    required this.tone,
    this.onTap,
    this.accent = false,
  });

  final String value;
  final String label;
  final String icon;
  final BmsTone tone;
  final VoidCallback? onTap;

  /// Lime tile + accent border (Station detail "Swaps today").
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Semantics(
      label: '$value $label',
      button: onTap != null,
      excludeSemantics: true,
      child: BmsTap(
        onTap: onTap,
        radius: 18,
        color: t.surf,
        border: Border.all(color: accent ? t.accLine : t.line),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 6,
          children: [
            SmIconTile(
              icon: icon,
              tone: tone,
              size: 28,
              radius: 9,
              iconSize: 15,
              stroke: 2.2,
              background: accent ? t.acc : null,
              foreground: accent ? t.onAcc : null,
            ),
            Text(value, style: BmsType.headline.copyWith(fontSize: 20, height: 1, color: t.text, letterSpacing: 0)),
            Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: BmsType.caption.copyWith(fontSize: 11, color: t.mute, fontWeight: FontWeight.w500),
            ),
          ],
        ),
      ),
    );
  }
}
