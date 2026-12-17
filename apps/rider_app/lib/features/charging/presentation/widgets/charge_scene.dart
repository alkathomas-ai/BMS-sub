import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/rider_icons.dart';
import '../../../../core/rider_tokens.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/scooter_art.dart';

/// The 13e / 13g illustration: a wall charger and the SnapGo S1 on a lime
/// halo, with the cable plugged into the scooter or hung back on the charger.
class ChargeScene extends StatelessWidget {
  const ChargeScene({
    super.key,
    required this.plugged,
    required this.semanticLabel,
    this.height = 260,
    this.bottomTag,
    this.topTag,
  });

  final bool plugged;
  final String semanticLabel;
  final double height;

  /// Overlay chip at the bottom-left ("Waiting for the plug").
  final Widget? bottomTag;

  /// Overlay badge at the top-left ("96%").
  final Widget? topTag;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final r = context.rider;
    return Semantics(
      label: semanticLabel,
      image: true,
      child: Container(
        height: height,
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: t.surf,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: t.line),
          gradient: RadialGradient(
            center: const Alignment(0, 0.1),
            radius: 0.7,
            colors: [r.halo, t.surf],
            stops: const [0, 1],
          ),
        ),
        child: LayoutBuilder(
          builder: (context, box) {
            final w = box.maxWidth;
            final scooterW = (w * 0.68).clamp(180.0, 260.0);
            final scooterH = scooterW / ScooterView.side.aspect;
            final ground = height - 14;
            return Stack(
              clipBehavior: Clip.none,
              children: [
                // Wall charger on the left.
                Positioned(left: 18, top: 22, child: _WallCharger(plugged: plugged)),
                Positioned(
                  right: 6,
                  top: ground - scooterH,
                  child: ExcludeSemantics(child: ScooterArt(width: scooterW)),
                ),
                Positioned.fill(
                  child: IgnorePointer(
                    child: LoopAnimation(
                      duration: const Duration(milliseconds: 900),
                      builder: (_, flow, _) => CustomPaint(
                        painter: _CablePainter(
                          plugged: plugged,
                          casing: t.casing,
                          flow: flow,
                          // Charging port: just behind the seat, ~45% along.
                          port: Offset(w - 6 - scooterW * 0.55, ground - scooterH * 0.55),
                        ),
                      ),
                    ),
                  ),
                ),
                if (topTag != null) Positioned(left: 12, top: 12, child: topTag!),
                if (bottomTag != null) Positioned(left: 12, bottom: 12, child: bottomTag!),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _WallCharger extends StatelessWidget {
  const _WallCharger({required this.plugged});
  final bool plugged;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Container(
      width: 46,
      height: 92,
      padding: const EdgeInsets.only(top: 10),
      decoration: BoxDecoration(
        color: context.rider.body,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: t.line),
        boxShadow: const [BoxShadow(color: Color(0x22000000), offset: Offset(0, 6), blurRadius: 14)],
      ),
      child: Column(
        spacing: 8,
        children: [
          Container(
            width: 30,
            height: 16,
            alignment: Alignment.center,
            decoration: BoxDecoration(color: RiderColors.cabinetBar, borderRadius: BorderRadius.circular(4)),
            child: Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(
                color: plugged ? RiderColors.lime : RiderColors.amber,
                shape: BoxShape.circle,
              ),
            ),
          ),
          BmsIcon(RiderIcons.plug, size: 18, color: t.mute, strokeWidth: 2.2),
        ],
      ),
    );
  }
}

/// Cable from the charger (left) to the scooter's port, or hanging in a loop
/// back to the charger when unplugged. Lime dashes run along it while
/// plugged in.
class _CablePainter extends CustomPainter {
  _CablePainter({required this.plugged, required this.casing, required this.flow, required this.port});
  final bool plugged;
  final Color casing;
  final double flow;
  final Offset port;

  @override
  void paint(Canvas canvas, Size size) {
    const start = Offset(41, 100);
    final path = Path()..moveTo(start.dx, start.dy);
    if (plugged) {
      path.cubicTo(start.dx, size.height - 20, port.dx - 60, size.height - 10, port.dx, port.dy);
    } else {
      // A loop hanging from the charger, its plug resting on the hook.
      path
        ..cubicTo(start.dx, size.height - 30, start.dx + 70, size.height - 30, start.dx + 40, 96)
        ..lineTo(start.dx + 26, 80);
    }
    final casingPaint = Paint()
      ..color = casing
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round;
    canvas.drawPath(path, casingPaint);
    // The plug head.
    final head = plugged ? port : Offset(start.dx + 26, 80);
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromCenter(center: head, width: 16, height: 12), const Radius.circular(4)),
      Paint()..color = casing,
    );
    if (!plugged) return;
    final dash = Paint()
      ..color = RiderColors.lime
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    for (final m in path.computeMetrics()) {
      for (var d = flow * 12 - 12; d < m.length - 10; d += 12) {
        final a = d.clamp(0, m.length).toDouble();
        final b = (d + 4).clamp(0, m.length).toDouble();
        if (b > a) canvas.drawPath(m.extractPath(a, b), dash);
      }
    }
  }

  @override
  bool shouldRepaint(_CablePainter old) =>
      old.flow != flow || old.plugged != plugged || old.casing != casing || old.port != port;
}

/// Dark translucent chip over the scene ("Connected · 7.4 kW").
class ChargeSceneTag extends StatelessWidget {
  const ChargeSceneTag({super.key, required this.label, this.dot});
  final String label;
  final Color? dot;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
    decoration: BoxDecoration(color: const Color(0xB80A0C0F), borderRadius: BorderRadius.circular(999)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 6,
      children: [
        if (dot != null) BlinkDot(color: dot!, size: 7),
        Text(
          label,
          style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: RiderColors.nearWhite),
        ),
      ],
    ),
  );
}
