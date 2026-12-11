import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/rider_icons.dart';
import '../../../../core/rider_tokens.dart';
import '../../../../core/svg_path.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/rider_widgets.dart';
import '../../domain/station_models.dart';
import 'kochi_map_data.dart';

/// Stylised Kochi map (CustomPaint port of the artifact SVG) with the rider's
/// position, the route to the best station, an ETA bubble and station pins.
///
/// Works in a 390-wide design space of [designHeight]; map geometry is
/// transformed by `y' = offsetY + scaleY·y` (full-screen map uses 70 / 1.2)
/// and the whole layer is scaled to cover the available size.
class KochiMap extends StatelessWidget {
  const KochiMap({
    super.key,
    required this.stations,
    this.designHeight = 476,
    this.scaleY = 1,
    this.offsetY = 0,
    this.zoom = 1,
    this.selectedId,
    this.onPinTap,
    this.showTooltip = false,
  });

  static const designWidth = 390.0;

  final List<RiderStation> stations;
  final double designHeight;
  final double scaleY;
  final double offsetY;
  final double zoom;
  final String? selectedId;
  final ValueChanged<RiderStation>? onPinTap;

  /// Shows the name / packs tooltip above the selected pin.
  final bool showTooltip;

  double _y(double y) => offsetY + scaleY * y;

  @override
  Widget build(BuildContext context) {
    final r = context.rider;
    final best = stations.where((s) => s.isBest).firstOrNull;
    final selected = stations.where((s) => s.id == selectedId).firstOrNull;
    return ColoredBox(
      color: r.map,
      child: ClipRect(
        child: FittedBox(
          fit: BoxFit.cover,
          child: SizedBox(
            width: designWidth,
            height: designHeight,
            child: AnimatedScale(
              scale: zoom,
              duration: BmsMotion.medium,
              curve: BmsMotion.emphasized,
              alignment: Alignment(
                (kUser[0] / designWidth) * 2 - 1,
                (_y(kUser[1]) / designHeight) * 2 - 1,
              ),
              child: Stack(
                clipBehavior: Clip.none,
                children: [
                  Positioned.fill(
                    child: ExcludeSemantics(
                      child: CustomPaint(
                        painter: _MapPainter(r, scaleY: scaleY, offsetY: offsetY),
                      ),
                    ),
                  ),
                  if (best != null)
                    Positioned.fill(
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: reduceMotion(context) ? 1 : 0, end: 1),
                        duration: const Duration(milliseconds: 1600),
                        curve: Curves.easeInOut,
                        builder: (_, v, _) => CustomPaint(
                          painter: _RoutePainter(progress: v, scaleY: scaleY, offsetY: offsetY),
                        ),
                      ),
                    ),
                  _at(kUser[0], _y(kUser[1]), const _UserDot()),
                  if (best != null)
                    Positioned(
                      left: kEta[0],
                      top: _y(kEta[1]),
                      child: _EtaBubble(label: '${best.etaMin} min'),
                    ),
                  for (final s in stations) _at(s.mapX, _y(s.mapY), _Pin(station: s, onTap: onPinTap)),
                  if (showTooltip && selected != null)
                    Positioned(
                      left: selected.mapX,
                      top: _y(selected.mapY) - (selected.isBest ? 28 : 22),
                      child: FractionalTranslation(
                        translation: const Offset(-0.5, -1),
                        child: _Tooltip(station: selected),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Centres a 70×70 box on (x, y).
  Widget _at(double x, double y, Widget child) => Positioned(
    left: x - 35,
    top: y - 35,
    width: 70,
    height: 70,
    child: Center(child: child),
  );
}

class _MapPainter extends CustomPainter {
  _MapPainter(this.r, {required this.scaleY, required this.offsetY});
  final RiderTokens r;
  final double scaleY;
  final double offsetY;

  @override
  void paint(Canvas canvas, Size size) {
    canvas
      ..save()
      ..translate(0, offsetY)
      ..scale(1, scaleY);
    final fill = Paint()..isAntiAlias = true;
    canvas
      ..drawPath(SvgPathParser.parse(kWaterPath), fill..color = r.water)
      ..drawOval(
        Rect.fromCenter(center: Offset(kInlet[0], kInlet[1]), width: kInlet[2] * 2, height: kInlet[3] * 2),
        fill..color = r.map,
      )
      ..drawOval(
        Rect.fromCenter(
          center: Offset(kParkEllipse[0], kParkEllipse[1]),
          width: kParkEllipse[2] * 2,
          height: kParkEllipse[3] * 2,
        ),
        fill..color = r.park,
      )
      ..drawPath(SvgPathParser.parse(kParkPath), fill..color = r.park);
    for (final p in kParks) {
      canvas.drawRRect(_rr(p), fill..color = r.park);
    }
    for (final b in kBlocks) {
      canvas.drawRRect(_rr(b), fill..color = r.block);
    }
    canvas.restore();

    // Roads keep a non-scaling stroke (vector-effect in the artifact): paint
    // the transformed path rather than scaling the canvas.
    final m = Matrix4.identity()
      ..translateByDouble(0, offsetY, 0, 1)
      ..scaleByDouble(1, scaleY, 1, 1);
    void road((String, double) seg, Color c) => canvas.drawPath(
      SvgPathParser.parse(seg.$1).transform(m.storage),
      Paint()
        ..color = c
        ..style = PaintingStyle.stroke
        ..strokeWidth = seg.$2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round,
    );
    for (final s in kRoadCase) {
      road(s, r.roadCase);
    }
    for (final s in kRoadFill) {
      road(s, r.roadMajor);
    }

    for (final c in kMetro) {
      final o = Offset(c[0], offsetY + scaleY * c[1]);
      canvas.drawCircle(o, 5, Paint()..color = r.metroLabel);
      final glyph = Path()
        ..moveTo(o.dx - 2.6, o.dy + 1.5)
        ..lineTo(o.dx - 2.6, o.dy - 1.5)
        ..lineTo(o.dx, o.dy + 0.6)
        ..lineTo(o.dx + 2.6, o.dy - 1.5)
        ..lineTo(o.dx + 2.6, o.dy + 1.5);
      canvas.drawPath(
        glyph,
        Paint()
          ..color = RiderColors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.1
          ..strokeJoin = StrokeJoin.round,
      );
    }
    for (final l in kLabels) {
      _label(canvas, l);
    }
  }

  RRect _rr(List<double> v) => RRect.fromRectAndRadius(Rect.fromLTWH(v[0], v[1], v[2], v[3]), Radius.circular(v[4]));

  void _label(Canvas canvas, MapLabel l) {
    final (color, size, weight, italic) = switch (l.kind) {
      MapLabelKind.metro => (r.metroLabel, 10.0, FontWeight.w700, false),
      MapLabelKind.area => (r.areaLabel, 10.0, FontWeight.w800, false),
      MapLabelKind.road => (r.roadLabel, 8.5, FontWeight.w700, false),
      MapLabelKind.water => (r.waterLabel, 10.0, FontWeight.w700, true),
      MapLabelKind.poi => (r.poiLabel, 10.0, FontWeight.w700, false),
    };
    TextStyle style(Paint? fg) => BmsType.caption.copyWith(
      fontSize: size,
      fontWeight: weight,
      fontStyle: italic ? FontStyle.italic : FontStyle.normal,
      letterSpacing: italic ? 0.6 : 0,
      height: 1,
      color: fg == null ? color : null,
      foreground: fg,
    );
    final halo = Paint()
      ..color = r.map
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeJoin = StrokeJoin.round;
    TextPainter tp(TextStyle s) => TextPainter(
      text: TextSpan(text: l.text, style: s),
      textDirection: TextDirection.ltr,
    )..layout();
    final back = tp(style(halo));
    final front = tp(style(null));
    final y = offsetY + scaleY * l.y;
    final dx = switch (l.anchor) {
      -1 => -front.width,
      1 => 0.0,
      _ => -front.width / 2,
    };
    // SVG y is the baseline.
    final baseline = front.computeDistanceToActualBaseline(TextBaseline.alphabetic);
    canvas
      ..save()
      ..translate(l.x, y)
      ..rotate(l.rotate * math.pi / 180);
    back.paint(canvas, Offset(dx, -baseline));
    front.paint(canvas, Offset(dx, -baseline));
    canvas.restore();
    back.dispose();
    front.dispose();
  }

  @override
  bool shouldRepaint(_MapPainter old) => old.r != r || old.scaleY != scaleY || old.offsetY != offsetY;
}

class _RoutePainter extends CustomPainter {
  _RoutePainter({required this.progress, required this.scaleY, required this.offsetY});
  final double progress;
  final double scaleY;
  final double offsetY;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path();
    for (var i = 0; i < kRoute.length; i++) {
      final p = Offset(kRoute[i][0], offsetY + scaleY * kRoute[i][1]);
      i == 0 ? path.moveTo(p.dx, p.dy) : path.lineTo(p.dx, p.dy);
    }
    final paint = Paint()
      ..color = RiderColors.lime
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    for (final ui.PathMetric m in path.computeMetrics()) {
      canvas.drawPath(m.extractPath(0, m.length * progress), paint);
    }
  }

  @override
  bool shouldRepaint(_RoutePainter old) => old.progress != progress || old.scaleY != scaleY;
}

class _UserDot extends StatelessWidget {
  const _UserDot();

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Your location',
    child: SizedBox.square(
      dimension: 44,
      child: Stack(
        alignment: Alignment.center,
        children: [
          const PulseHalo(size: 44, color: Color(0x8CC8F560)),
          Container(
            width: 16,
            height: 16,
            decoration: BoxDecoration(
              color: RiderColors.white,
              shape: BoxShape.circle,
              border: Border.all(color: RiderColors.cabinetBar, width: 4),
            ),
          ),
        ],
      ),
    ),
  );
}

class _EtaBubble extends StatelessWidget {
  const _EtaBubble({required this.label});
  final String label;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: reduceMotion(context) ? 1 : 0, end: 1),
    duration: const Duration(milliseconds: 800),
    curve: Curves.easeOutBack,
    builder: (_, v, child) => Opacity(
      opacity: v.clamp(0, 1),
      child: Transform.translate(offset: Offset(0, -12 * (1 - v)), child: child),
    ),
    child: Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: RiderColors.lime,
        borderRadius: BorderRadius.circular(12),
        boxShadow: const [BoxShadow(color: Color(0x4D78AA00), offset: Offset(0, 6), blurRadius: 14)],
      ),
      child: Text(
        label,
        style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: RiderColors.ink),
      ),
    ),
  );
}

class _Pin extends StatelessWidget {
  const _Pin({required this.station, this.onTap});
  final RiderStation station;
  final ValueChanged<RiderStation>? onTap;

  @override
  Widget build(BuildContext context) {
    final r = context.rider;
    final s = station;
    final label = s.hasSwap
        ? '${s.name}, ${s.packsReady} ${s.packsReady == 1 ? 'pack' : 'packs'} ready'
        : '${s.name}, ${s.chargersFree} chargers free';
    Widget pin;
    if (s.isBest) {
      pin = SizedBox.square(
        dimension: 70,
        child: Stack(
          alignment: Alignment.center,
          children: [
            const PulseHalo(size: 70, color: Color(0x73C8F560), from: 0.4, to: 1),
            Container(
              width: 52,
              height: 52,
              decoration: const BoxDecoration(color: Color(0x73C8F560), shape: BoxShape.circle),
            ),
            Container(
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: RiderColors.lime,
                shape: BoxShape.circle,
                border: Border.all(color: RiderColors.white, width: 4),
                boxShadow: const [BoxShadow(color: Color(0x26000000), offset: Offset(0, 4), blurRadius: 10)],
              ),
              alignment: Alignment.center,
              child: const RiderFilledIcon.bolt(size: 11, color: RiderColors.ink),
            ),
          ],
        ),
      );
    } else {
      final charge = !s.hasSwap;
      pin = Container(
        width: 32,
        height: 32,
        decoration: BoxDecoration(
          color: r.mkBg,
          shape: BoxShape.circle,
          boxShadow: const [BoxShadow(color: Color(0x2E0A0C0F), offset: Offset(0, 3), blurRadius: 10)],
        ),
        alignment: Alignment.center,
        child: Container(
          width: 20,
          height: 20,
          decoration: BoxDecoration(
            color: charge ? RiderColors.amber : RiderColors.lime,
            borderRadius: BorderRadius.circular(6),
          ),
          alignment: Alignment.center,
          child: charge
              ? const BmsIcon(RiderIcons.plug, size: 11, color: RiderColors.ink, strokeWidth: 2.6)
              : const RiderFilledIcon.bolt(size: 11, color: RiderColors.ink),
        ),
      );
    }
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: BmsPressable(
        key: ValueKey(s.id),
        focusRing: false,
        inkColor: Colors.transparent,
        onTap: onTap == null ? null : () => onTap!(s),
        child: pin,
      ),
    );
  }
}

class _Tooltip extends StatelessWidget {
  const _Tooltip({required this.station});
  final RiderStation station;

  @override
  Widget build(BuildContext context) {
    final r = context.rider;
    final s = station;
    final sub = s.hasSwap
        ? '${s.packsReady} ${s.packsReady == 1 ? 'pack' : 'packs'} ready'
        : '${s.chargersFree} chargers free';
    return IgnorePointer(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
          color: r.hubBg,
          borderRadius: BorderRadius.circular(14),
          boxShadow: const [BoxShadow(color: Color(0x290A0C0F), offset: Offset(0, 10), blurRadius: 28)],
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              s.name,
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: r.hubText),
            ),
            const SizedBox(height: 1),
            Text(
              sub,
              style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: r.hubMute),
            ),
          ],
        ),
      ),
    );
  }
}
