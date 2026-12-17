import 'dart:ui';

import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/rider_icons.dart';
import '../../../../core/rider_tokens.dart';
import '../../../../core/widgets/rider_widgets.dart';
import '../../domain/station_models.dart';

/// Icon per station filter (spec §3.04 B.2).
String filterIcon(StationFilter f) => switch (f) {
  StationFilter.all => RiderIcons.filter,
  StationFilter.swap => RiderIcons.swap,
  StationFilter.charge => RiderIcons.plug,
  StationFilter.inRange => RiderIcons.pinSimple,
};

Color reachColor(BuildContext context, Reachability r) => switch (r) {
  Reachability.reachable => context.bms.accText,
  Reachability.tight => context.bms.warn,
  Reachability.outOfRange => context.rider.critText,
};

/// Blurred floating control background (`t.bar`, blur 18).
class MapGlass extends StatelessWidget {
  const MapGlass({super.key, required this.child, this.radius = 18, this.shadow = false, this.color});
  final Widget child;
  final double radius;
  final bool shadow;
  final Color? color;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(radius),
      boxShadow: shadow ? const [BoxShadow(color: Color(0x26000000), offset: Offset(0, 10), blurRadius: 30)] : null,
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: color ?? context.rider.bar,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: context.bms.line),
          ),
          child: child,
        ),
      ),
    ),
  );
}

/// 50×50 floating map button.
class MapButton extends StatelessWidget {
  const MapButton({super.key, required this.icon, required this.label, required this.onTap});
  final String icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: 50,
    child: MapGlass(
      child: Material(
        type: MaterialType.transparency,
        child: BmsPressable(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Semantics(
            button: true,
            label: label,
            excludeSemantics: true,
            child: Center(child: BmsIcon(icon, size: 20, color: context.bms.text)),
          ),
        ),
      ),
    ),
  );
}

/// Map search field (height 50, radius 18, glass background).
class MapSearchField extends StatelessWidget {
  const MapSearchField({
    super.key,
    required this.controller,
    required this.hint,
    required this.onChanged,
    this.shadow = true,
  });

  final TextEditingController controller;
  final String hint;
  final ValueChanged<String> onChanged;
  final bool shadow;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return SizedBox(
      height: 50,
      child: MapGlass(
        shadow: shadow,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Row(
            children: [
              BmsIcon(RiderIcons.search, size: 18, color: t.mute),
              const SizedBox(width: 10),
              Expanded(
                child: TextField(
                  controller: controller,
                  onChanged: onChanged,
                  textInputAction: TextInputAction.search,
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: t.text),
                  decoration: InputDecoration(
                    hintText: hint,
                    hintStyle: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: t.mute),
                    filled: false,
                    isCollapsed: true,
                    border: InputBorder.none,
                    enabledBorder: InputBorder.none,
                    focusedBorder: InputBorder.none,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Station list row (spec §3.04 B.3).
class StationRow extends StatelessWidget {
  const StationRow({super.key, required this.station, required this.onTap});
  final RiderStation station;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final s = station;
    final reach = reachColor(context, s.reach);
    return BmsTap(
      onTap: onTap,
      radius: 22,
      color: t.surf,
      border: Border.all(color: s.isBest ? t.accText : t.line),
      padding: const EdgeInsets.all(14),
      semanticLabel:
          '${s.name}${s.isBest ? ', best' : ''}, ${s.distanceLabel}, ${s.reach.label}, '
          '${s.packsReady} packs, ${s.chargersFree} chargers free',
      child: ExcludeSemantics(
        child: Row(
          children: [
            Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(color: s.isBest ? t.acc : t.surf2, borderRadius: BorderRadius.circular(16)),
              alignment: Alignment.center,
              child: s.hasSwap
                  ? RiderFilledIcon.bolt(size: 22, color: s.isBest ? RiderColors.ink : t.text)
                  : BmsIcon(RiderIcons.plug, size: 22, color: t.text),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          s.name,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: t.text),
                        ),
                      ),
                      if (s.isBest) ...[const SizedBox(width: 6), const BestBadge(padding: 7)],
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(s.distanceLabel, style: TextStyle(fontSize: 12, color: t.mute)),
                  const SizedBox(height: 4),
                  Text(
                    '● ${s.reach.label}',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: reach),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                _count(context, s.packsReady, 'packs'),
                const SizedBox(height: 4),
                _count(context, s.chargersFree, 'chargers free'),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _count(BuildContext context, int n, String label) {
    final t = context.bms;
    return Text.rich(
      TextSpan(
        children: [
          TextSpan(
            text: '$n ',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: t.text),
          ),
          TextSpan(text: label),
        ],
      ),
      style: TextStyle(fontSize: 12, color: t.mute),
    );
  }
}

/// "BEST" badge.
class BestBadge extends StatelessWidget {
  const BestBadge({super.key, this.padding = 7});
  final double padding;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: padding, vertical: 2),
      decoration: BoxDecoration(color: t.chip, borderRadius: BorderRadius.circular(6)),
      child: Text(
        'BEST',
        style: TextStyle(fontSize: 10, fontWeight: FontWeight.w800, letterSpacing: 0.4, color: t.accText),
      ),
    );
  }
}

/// Back navigation for pushed full-screen pages.
void popOr(BuildContext context, void Function() fallback) {
  final nav = Navigator.of(context);
  if (nav.canPop()) {
    nav.pop();
  } else {
    fallback();
  }
}
