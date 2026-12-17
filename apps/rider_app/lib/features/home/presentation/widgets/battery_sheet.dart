import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/format.dart';
import '../../../../core/rider_icons.dart';
import '../../../../core/rider_tokens.dart';
import '../../../../core/widgets/rider_widgets.dart';
import '../../../account/domain/profile_models.dart';

/// 03a Battery details sheet over Home, for [pack] (defaults to the
/// primary vehicle's pack).
Future<void> showBatterySheet(BuildContext context, RiderProfile profile, {BatteryPack? pack}) => showRiderSheet<void>(
  context,
  scrollable: false,
  maxHeightFactor: 0.8,
  builder: (ctx) => BatterySheet(profile: profile, pack: pack),
);

class BatterySheet extends StatelessWidget {
  const BatterySheet({super.key, required this.profile, this.pack});
  final RiderProfile profile;
  final BatteryPack? pack;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final pack = this.pack ?? profile.pack;
    final levels = profile.rider.alertLevels;
    final segOpacity = [for (var i = 0; i < 5; i++) ((pack.soc - i * 20) / 20).clamp(0.0, 1.0)];
    final last = pack.lastSwapAt;
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 26),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _Glyph(opacities: segOpacity),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Semantics(
                      header: true,
                      child: Text(
                        'Battery · Pack ${pack.id}',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: t.mute),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text.rich(
                      TextSpan(
                        text: '${pack.soc}',
                        children: const [TextSpan(text: '%', style: TextStyle(fontSize: 19))],
                      ),
                      style: TextStyle(
                        fontSize: 38,
                        height: 1,
                        fontWeight: FontWeight.w900,
                        letterSpacing: -1.1,
                        color: t.text,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${pack.socLabel} · about ${pack.rangeKm} km left',
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: t.accText),
                    ),
                    if (last != null) ...[
                      const SizedBox(height: 3),
                      Text(
                        'Last swap ${_lowerFirst(RiderFormat.dayTime(last, DateTime.now()))}'
                        ' · ${pack.lastSwapStation}',
                        style: TextStyle(fontSize: 12, color: t.mute),
                      ),
                    ],
                  ],
                ),
              ),
              RiderSquareButton(
                icon: RiderIcons.close,
                label: 'Close',
                size: 36,
                radius: 12,
                iconSize: 15,
                strokeWidth: 2.4,
                bordered: false,
                background: t.surf2,
                onTap: () => Navigator.of(context).pop(),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // 2×2 metrics. Rows size to their content (equal height per row), so
          // tiles never clip on narrow phones or with larger system text; the
          // old fixed 2.4:1 grid cells overflowed by 1px at 360dp wide.
          _MetricGrid(
            children: [
              _Metric(
                icon: RiderIcons.heart,
                label: 'Health · ${pack.healthLabel}',
                value: '${pack.healthPct}%',
                bar: pack.healthPct / 100,
              ),
              _Metric(
                icon: RiderIcons.thermometer,
                label: 'Temp · ${pack.tempLabel}',
                value: '${pack.tempC.round()} °C',
              ),
              _Metric(icon: RiderIcons.bolt, label: 'Capacity', value: '${pack.capacityKwh} kWh'),
              _Metric(
                icon: RiderIcons.history,
                label: 'Charge cycles',
                value: '${pack.cycles}',
                suffix: ' / ${_thousands(pack.maxCycles)}',
                bar: pack.cycles / pack.maxCycles,
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              BmsIcon(RiderIcons.bell, size: 15, color: t.accText),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  levels.isEmpty ? 'Low-battery alerts are off' : 'Low-battery alerts at ${_joinLevels(levels)}',
                  style: TextStyle(fontSize: 12, color: t.mute),
                ),
              ),
              Semantics(
                button: true,
                child: BmsPressable(
                  onTap: () {
                    Navigator.of(context).pop();
                    context.push(Routes.account);
                  },
                  child: Text(
                    'Edit',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: t.accText),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          BmsButton(
            label: 'Find a swap',
            icon: RiderIcons.swap,
            height: 52,
            radius: 18,
            onPressed: () {
              Navigator.of(context).pop();
              context.go(Routes.stations);
            },
          ),
        ],
      ),
    );
  }

  static String _lowerFirst(String s) => s.isEmpty ? s : '${s[0].toLowerCase()}${s.substring(1)}';

  static String _thousands(int n) => n >= 1000 ? '${n ~/ 1000},${(n % 1000).toString().padLeft(3, '0')}' : '$n';

  static String _joinLevels(List<int> levels) {
    final s = levels.map((l) => '$l%').toList();
    if (s.length == 1) return s.first;
    return '${s.sublist(0, s.length - 1).join(', ')} and ${s.last}';
  }
}

class _Glyph extends StatelessWidget {
  const _Glyph({required this.opacities});
  final List<double> opacities;

  @override
  Widget build(BuildContext context) {
    final r = context.rider;
    final t = context.bms;
    return ExcludeSemantics(
      child: Column(
        children: [
          Container(
            width: 20,
            height: 6,
            decoration: BoxDecoration(
              color: r.casing,
              borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
            ),
          ),
          Container(
            width: 46,
            height: 80,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              color: t.surf,
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: r.casing, width: 3),
            ),
            child: Column(
              verticalDirection: VerticalDirection.up,
              children: [
                for (var i = 0; i < 5; i++) ...[
                  if (i > 0) const SizedBox(height: 3),
                  Expanded(
                    child: Opacity(
                      opacity: opacities[i] >= 1 ? 1 : (opacities[i] > 0 ? 0.45 : 0),
                      child: Container(
                        decoration: BoxDecoration(color: t.acc, borderRadius: BorderRadius.circular(3)),
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _MetricGrid extends StatelessWidget {
  const _MetricGrid({required this.children});
  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Column(
    spacing: 8,
    children: [
      for (var i = 0; i < children.length; i += 2)
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              Expanded(child: children[i]),
              Expanded(child: i + 1 < children.length ? children[i + 1] : const SizedBox()),
            ],
          ),
        ),
    ],
  );
}

class _Metric extends StatelessWidget {
  const _Metric({required this.icon, required this.label, required this.value, this.suffix, this.bar});
  final String icon;
  final String label;
  final String value;
  final String? suffix;
  final double? bar;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final r = context.rider;
    return Container(
      // Same height as the original grid cell on a 390dp phone.
      constraints: const BoxConstraints(minHeight: 71),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: r.surf2s,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: t.line),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(color: t.chip, borderRadius: BorderRadius.circular(10)),
            alignment: Alignment.center,
            child: BmsIcon(icon, size: 16, color: t.accText, strokeWidth: 2.2),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: t.mute),
                ),
                const SizedBox(height: 3),
                Text.rich(
                  TextSpan(
                    text: value,
                    children: [
                      if (suffix != null)
                        TextSpan(
                          text: suffix,
                          style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: t.mute),
                        ),
                    ],
                  ),
                  style: TextStyle(fontSize: 17, height: 1, fontWeight: FontWeight.w900, color: t.text),
                ),
                if (bar != null) ...[
                  const SizedBox(height: 5),
                  BmsProgressBar(value: bar!, height: 4, color: t.acc, track: t.surf2),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}
