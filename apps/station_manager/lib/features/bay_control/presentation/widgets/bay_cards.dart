import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/icons.dart';
import '../../../../core/ui/sm_controls.dart';

/// "Station is offline" banner (role alert).
class OfflineBanner extends StatelessWidget {
  const OfflineBanner({super.key, required this.stationName});
  final String stationName;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final style = BmsType.meta.copyWith(color: t.text, fontWeight: FontWeight.w500, height: 1.4);
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(color: t.surf2, borderRadius: BorderRadius.circular(16)),
        child: Row(
          spacing: 12,
          children: [
            BmsIcon(SmIcons.wifiOff, size: 20, color: t.text, strokeWidth: 1.9),
            Expanded(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: 'Station is offline. ',
                      style: style.copyWith(fontWeight: FontWeight.w700),
                    ),
                    TextSpan(text: 'Controls are off until $stationName sends a heartbeat again.'),
                  ],
                ),
                style: style,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Closed / back-in-service note.
class ServiceNote extends StatelessWidget {
  const ServiceNote({super.key, required this.title, required this.sub, this.onTap});
  final String title;
  final String sub;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Semantics(
      liveRegion: true,
      child: BmsTap(
        onTap: onTap,
        radius: 18,
        color: t.chip,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          spacing: 12,
          children: [
            SmIconTile(
              icon: BmsIcons.shield,
              size: 44,
              radius: 14,
              iconSize: 22,
              background: t.surf,
              foreground: t.accText,
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    title,
                    style: BmsType.bodySm.copyWith(color: t.text, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    sub,
                    style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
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
