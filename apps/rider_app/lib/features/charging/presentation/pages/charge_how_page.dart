import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/routes.dart';
import '../../../../core/rider_icons.dart';
import '../../../../core/rider_tokens.dart';
import '../../../../core/widgets/motion.dart';
import '../../../stations/domain/station_models.dart';
import '../cubit/charge_flow_cubit.dart';
import '../widgets/charge_chrome.dart';
import '../widgets/charge_flow_scope.dart';

/// 13c Charge · How it works: the plug-in animation and the five steps.
class ChargeHowPage extends StatelessWidget {
  const ChargeHowPage({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.watch<ChargeFlowCubit>().state;
    final station = s.station;
    final c = s.charger;
    if (station == null || c == null) return const SizedBox.shrink();
    return ChargeStepPage(
      header: 'Charge at ${station.name}',
      step: 1,
      title: 'Charge your scooter',
      subtitle: '${c.name} · ${c.kindLabel} · ${c.connector} plug · ${c.priceLong}',
      body: [
        _HowCard(charger: c),
        _Steps(
          items: [
            ('Scan the charger QR', 'Unlocks ${c.name} for you'),
            ('Plug in your scooter', '${c.connector} cable · we check the connection'),
            ('Charge while you’re away', 'Shop, eat or catch a movie · we track it'),
            ('Unplug when you’re ready', 'Stop anytime from the app'),
            ('Pay for what you used', 'Wallet, UPI scan or cash'),
          ],
        ),
      ],
      bottom: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 8,
        children: [
          ChargeButton(
            label: 'Scan charger QR',
            icon: RiderIcons.qr,
            onPressed: c.isFree ? () => ChargeFlowScope.go(context, Routes.chargeScan) : null,
          ),
          ChargeGhostButton(
            label: 'Pick another charger',
            icon: RiderIcons.list,
            onPressed: () => ChargeFlowScope.go(context, Routes.chargeHere),
          ),
        ],
      ),
    );
  }
}

/// "How charging works": charger → animated cable → scooter, battery filling.
class _HowCard extends StatelessWidget {
  const _HowCard({required this.charger});
  final Charger charger;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final r = context.rider;
    return Semantics(
      label: 'Animation: the cable plugs into your scooter and the battery fills',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: r.frame,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: t.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          spacing: 10,
          children: [
            Row(
              children: [
                const SizedBox.square(
                  dimension: 8,
                  child: Stack(
                    clipBehavior: Clip.none,
                    alignment: Alignment.center,
                    children: [
                      PulseHalo(size: 8, color: Color(0x8CC8F560)),
                      _Dot(),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  'HOW CHARGING WORKS',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, letterSpacing: 0.66, color: t.accText),
                ),
              ],
            ),
            SizedBox(
              height: 130,
              child: LoopAnimation(
                duration: const Duration(milliseconds: 3200),
                reverse: true,
                curve: Curves.easeInOut,
                still: 1,
                builder: (context, v, _) => Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned(left: 6, top: 6, child: _ChargerBox(charger: charger)),
                    Positioned(
                      left: 80,
                      top: 50,
                      child: LoopAnimation(
                        duration: const Duration(milliseconds: 900),
                        builder: (_, flow, _) => CustomPaint(
                          size: const Size(140, 60),
                          painter: _CablePainter(casing: t.casing, flow: flow),
                        ),
                      ),
                    ),
                    Positioned(
                      left: 196 + 10 * v,
                      top: 76,
                      child: Container(
                        width: 22,
                        height: 18,
                        decoration: BoxDecoration(color: t.casing, borderRadius: BorderRadius.circular(5)),
                      ),
                    ),
                    Positioned(
                      right: 6,
                      top: 20,
                      width: 98,
                      child: Column(
                        spacing: 6,
                        children: [
                          BmsIcon(RiderIcons.scooter, size: 46, color: t.text, strokeWidth: 1.7),
                          _BatteryBar(fill: 0.18 + 0.64 * v),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot();
  @override
  Widget build(BuildContext context) => Container(
    width: 8,
    height: 8,
    decoration: const BoxDecoration(color: RiderColors.lime, shape: BoxShape.circle),
  );
}

class _ChargerBox extends StatelessWidget {
  const _ChargerBox({required this.charger});
  final Charger charger;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Container(
      width: 74,
      height: 118,
      padding: const EdgeInsets.only(top: 12),
      decoration: BoxDecoration(
        color: context.rider.body,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: t.line),
      ),
      child: Column(
        spacing: 8,
        children: [
          Container(
            width: 44,
            height: 26,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: RiderColors.cabinetBar, borderRadius: BorderRadius.circular(6)),
            child: Text(
              charger.powerLabel,
              style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w800, color: RiderColors.lime),
            ),
          ),
          Container(
            width: 34,
            height: 34,
            decoration: BoxDecoration(
              color: t.surf,
              borderRadius: BorderRadius.circular(8),
              border: Border.all(color: t.line),
            ),
            child: Center(child: BmsIcon(RiderIcons.plug, size: 18, color: t.text, strokeWidth: 2.2)),
          ),
          Text(
            charger.name.toUpperCase(),
            maxLines: 1,
            style: TextStyle(fontSize: 9, fontWeight: FontWeight.w800, color: t.mute),
          ),
        ],
      ),
    );
  }
}

class _BatteryBar extends StatelessWidget {
  const _BatteryBar({required this.fill});
  final double fill;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 70,
          height: 20,
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: t.casing, width: 2),
          ),
          child: Align(
            alignment: Alignment.centerLeft,
            child: FractionallySizedBox(
              widthFactor: fill.clamp(0, 1),
              heightFactor: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(color: RiderColors.lime, borderRadius: BorderRadius.circular(3)),
              ),
            ),
          ),
        ),
        Container(
          width: 4,
          height: 8,
          decoration: BoxDecoration(
            color: t.casing,
            borderRadius: const BorderRadius.horizontal(right: Radius.circular(2)),
          ),
        ),
      ],
    );
  }
}

/// The artifact's cable curve with lime energy dashes running along it.
class _CablePainter extends CustomPainter {
  _CablePainter({required this.casing, required this.flow});
  final Color casing;
  final double flow;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(0, 30)
      ..cubicTo(40, 30, 50, 10, 80, 14)
      ..cubicTo(110, 18, 112, 40, 140, 36);
    canvas.drawPath(
      path,
      Paint()
        ..color = casing
        ..style = PaintingStyle.stroke
        ..strokeWidth = 5
        ..strokeCap = StrokeCap.round,
    );
    final dash = Paint()
      ..color = RiderColors.lime
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    for (final m in path.computeMetrics()) {
      for (var d = flow * 12 - 12; d < m.length; d += 12) {
        final a = d.clamp(0, m.length).toDouble();
        final b = (d + 4).clamp(0, m.length).toDouble();
        if (b > a) canvas.drawPath(m.extractPath(a, b), dash);
      }
    }
  }

  @override
  bool shouldRepaint(_CablePainter old) => old.flow != flow || old.casing != casing;
}

/// Numbered steps joined by a line; the first one is current.
class _Steps extends StatelessWidget {
  const _Steps({required this.items});
  final List<(String, String)> items;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Semantics(
      label: 'Charging steps',
      container: true,
      child: Column(
        children: [
          for (final (i, (title, sub)) in items.indexed)
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  SizedBox(
                    width: 30,
                    child: Column(
                      children: [
                        Container(
                          width: 30,
                          height: 30,
                          alignment: Alignment.center,
                          decoration: BoxDecoration(color: i == 0 ? t.acc : t.surf2, shape: BoxShape.circle),
                          child: Text(
                            '${i + 1}',
                            style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w700,
                              color: i == 0 ? RiderColors.ink : t.mute,
                            ),
                          ),
                        ),
                        if (i < items.length - 1)
                          Expanded(
                            child: Container(width: 2, constraints: const BoxConstraints(minHeight: 8), color: t.surf2),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 4, bottom: 10),
                      child: MergeSemantics(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              title,
                              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: t.text),
                            ),
                            Text(sub, style: TextStyle(fontSize: 13, color: t.mute)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
