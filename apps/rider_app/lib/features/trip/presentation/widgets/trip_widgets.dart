import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/rider_icons.dart';
import '../../../../core/rider_tokens.dart';
import '../../../../core/widgets/rider_widgets.dart';
import '../../domain/trip_plan.dart';

/// Back button + title + subtitle (trip screens' header).
class TripHeader extends StatelessWidget {
  const TripHeader({super.key, required this.title, required this.subtitle, required this.onBack, this.trailing});
  final String title;
  final String subtitle;
  final VoidCallback onBack;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Row(
      children: [
        RiderBackButton(onTap: onBack),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  title,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: t.text),
                ),
              ),
              Text(
                subtitle,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12, color: t.mute),
              ),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

/// 56-high lime action. With [icon] it trails a dark disc holding the icon
/// (Plan / Start ride); with [leadingIcon] the icon sits before the label.
class TripPrimaryButton extends StatelessWidget {
  const TripPrimaryButton({super.key, required this.label, required this.onTap, this.icon, this.leadingIcon});
  final String label;
  final VoidCallback onTap;
  final String? icon;
  final String? leadingIcon;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return SizedBox(
      height: 56,
      width: double.infinity,
      child: BmsTap(
        onTap: onTap,
        radius: 18,
        color: t.acc,
        glow: true,
        semanticLabel: label,
        shadow: const [BoxShadow(color: Color(0x994A6A00), offset: Offset(0, 10), blurRadius: 24, spreadRadius: -10)],
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (leadingIcon != null) ...[
              BmsIcon(leadingIcon!, size: 17, color: t.onAcc, strokeWidth: 2.2),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: t.onAcc),
              ),
            ),
            if (icon != null) ...[
              const SizedBox(width: 10),
              Container(
                width: 30,
                height: 30,
                decoration: const BoxDecoration(color: RiderColors.cabinetBar, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: BmsIcon(icon!, size: 15, color: RiderColors.lime, strokeWidth: 2.6),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Green "covers this trip" / amber "1 swap on the way" banner.
class TripVerdict extends StatelessWidget {
  const TripVerdict({super.key, required this.trip});
  final TripDraft trip;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final ok = trip.coversTrip;
    final color = ok ? t.accText : t.warn;
    final title = ok ? 'Your charge covers this trip' : 'You need 1 swap on the way';
    final sub = ok
        ? 'You will arrive with about ${trip.arrivePct}% left.'
        : '${trip.dest.km} km trip · your charge covers ${trip.rangeKm} km.';
    return Semantics(
      liveRegion: true,
      label: '$title. $sub',
      excludeSemantics: true,
      child: AnimatedContainer(
        duration: BmsMotion.medium,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.10),
          borderRadius: BorderRadius.circular(18),
        ),
        child: Row(
          children: [
            AnimatedContainer(
              duration: BmsMotion.medium,
              width: 34,
              height: 34,
              decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: BmsIcon(
                ok ? RiderIcons.check : 'M12 8v5M12 16.5v.5',
                size: 16,
                color: RiderColors.white,
                strokeWidth: 2.6,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: color),
                  ),
                  Text(sub, style: TextStyle(fontSize: 12, color: t.text.withValues(alpha: 0.8))),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
