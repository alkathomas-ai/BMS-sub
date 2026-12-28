import 'dart:math' as math;

import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import 'motion.dart';
import 'sm_tokens.dart';
import 'sm_type.dart';

/// One slice of a [SmRing] or [SmStackedBar].
class SmSlice {
  const SmSlice(this.value, this.color);
  final num value;
  final Color color;
}

/// Ring (donut) chart on the `#E3E6E0` track, starting at 12 o'clock, with
/// an optional [center] (e.g. the total). Slices are drawn in order.
class SmRing extends StatelessWidget {
  const SmRing({
    super.key,
    required this.slices,
    this.size = 96,
    this.thickness = 10,
    this.center,
    this.total,
    this.semanticLabel,
  });

  final List<SmSlice> slices;
  final double size;
  final double thickness;
  final Widget? center;

  /// Denominator; defaults to the sum of [slices] (a ring that isn't full
  /// shows the remainder as track).
  final num? total;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => Semantics(
    label: semanticLabel,
    excludeSemantics: semanticLabel != null,
    child: SizedBox.square(
      dimension: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: Size.square(size),
            painter: _RingPainter(slices, total, thickness, context.sm.track),
          ),
          ?center,
        ],
      ),
    ),
  );
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.slices, this.total, this.thickness, this.track);
  final List<SmSlice> slices;
  final num? total;
  final double thickness;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Offset.zero & size;
    final arcRect = rect.deflate(thickness / 2);
    final w = bmsThin(thickness);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(arcRect, 0, math.pi * 2, false, p..color = track.withValues(alpha: 0.7));
    final sum = total ?? slices.fold<num>(0, (a, s) => a + s.value);
    if (sum <= 0) return;
    final live = [
      for (final (i, s) in slices.indexed)
        if (s.value > 0) (i, s),
    ];
    final radius = arcRect.width / 2;
    // Hairline slices with a small gap.
    final gap = live.length > 1 ? w / 2 / radius + 0.07 : 0.0;
    var start = -math.pi / 2;
    for (final (_, s) in live) {
      final sweep = math.pi * 2 * s.value / sum;
      final inner = math.max(0.02, sweep - gap * 2);
      paintBmsArc(canvas, arcRect, start: start + (sweep - inner) / 2, sweep: inner, color: s.color, stroke: w);
      start += sweep;
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) => true;
}

/// Big number + small caption, centred inside a [SmRing].
class SmRingCenter extends StatelessWidget {
  const SmRingCenter(this.value, this.caption, {super.key, this.fontSize = 24});
  final String value;
  final String caption;
  final double fontSize;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          value,
          style: SmType.metric(fontSize).copyWith(color: t.text),
        ),
        if (caption.isNotEmpty) Text(caption, style: BmsType.caption.copyWith(color: t.mute, fontSize: 11)),
      ],
    );
  }
}

/// Vertical bars (e.g. swaps by hour). Bars grow from the bottom; the
/// [highlight] bar (default: the peak) is lime, the rest are track grey.
class SmBars extends StatelessWidget {
  const SmBars({
    super.key,
    required this.values,
    this.highlight,
    this.height = 72,
    this.gap = 4,
    this.startLabel,
    this.endLabel,
    this.semanticLabel,
    this.highlightColor,
  });

  final List<num> values;

  /// Index drawn in lime (defaults to the largest value).
  final int? highlight;
  final double height;
  final double gap;
  final String? startLabel;
  final String? endLabel;
  final String? semanticLabel;
  final Color? highlightColor;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final sm = context.sm;
    final peak = values.isEmpty ? 0 : values.fold<num>(0, math.max);
    final hi = highlight ?? (values.isEmpty ? -1 : values.indexOf(peak));
    final still = reduceMotion(context);
    return Semantics(
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          SizedBox(
            height: height,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              spacing: gap,
              children: [
                for (var i = 0; i < values.length; i++)
                  Expanded(
                    child: _GrowY(
                      still: still,
                      factor: peak <= 0 ? 0.04 : math.max(values[i] / peak, 0.04).toDouble(),
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: i == hi ? (highlightColor ?? t.acc) : sm.track,
                          borderRadius: BorderRadius.circular(4),
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
          if (startLabel != null || endLabel != null)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(startLabel ?? '', style: BmsType.caption.copyWith(color: t.mute, fontSize: 11)),
                Text(endLabel ?? '', style: BmsType.caption.copyWith(color: t.mute, fontSize: 11)),
              ],
            ),
        ],
      ),
    );
  }
}

/// `growy`: scaleY 0 → 1 from the bottom over 1 s (bars).
class _GrowY extends StatelessWidget {
  const _GrowY({required this.factor, required this.child, required this.still});
  final double factor;
  final Widget child;
  final bool still;

  @override
  Widget build(BuildContext context) {
    final bar = FractionallySizedBox(heightFactor: factor.clamp(0, 1), alignment: Alignment.bottomCenter, child: child);
    if (still) return bar;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 1000),
      curve: const Cubic(0.16, 1, 0.3, 1),
      builder: (_, v, c) =>
          Transform(alignment: Alignment.bottomCenter, transform: Matrix4.diagonal3Values(1, v, 1), child: c),
      child: bar,
    );
  }
}

/// Thin segmented line (e.g. ready / charging / fault / empty per station):
/// hairline segments with gaps.
class SmStackedBar extends StatelessWidget {
  const SmStackedBar({super.key, required this.slices, this.height = 8, this.semanticLabel});
  final List<SmSlice> slices;
  final double height;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => Semantics(
    label: semanticLabel,
    excludeSemantics: semanticLabel != null,
    child: SizedBox(
      height: 16,
      width: double.infinity,
      child: CustomPaint(painter: _SegLinePainter(slices, context.sm.track)),
    ),
  );
}

class _SegLinePainter extends CustomPainter {
  _SegLinePainter(this.slices, this.track);
  final List<SmSlice> slices;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final y = size.height / 2;
    const w = 3.0;
    const gap = 4.0;
    const pad = 3.0;
    final live = [
      for (final (i, s) in slices.indexed)
        if (s.value > 0) (i, s),
    ];
    final line = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round;
    if (live.isEmpty) {
      canvas.drawLine(Offset(pad, y), Offset(size.width - pad, y), line..color = track);
      return;
    }
    final sum = live.fold<num>(0, (a, e) => a + e.$2.value);
    final usable = size.width - pad * 2 - gap * (live.length - 1);
    var x = pad;
    for (final (_, s) in live) {
      final len = math.max(2.0, usable * s.value / sum);
      canvas.drawLine(Offset(x, y), Offset(x + len, y), line..color = s.color);
      x += len + gap;
    }
  }

  @override
  bool shouldRepaint(_SegLinePainter old) => true;
}

/// Horizontal meter: a track with a [value] fill (0–1) and an optional
/// [marker] (0–1, e.g. the 45° limit or the 90% swap-ready mark).
class SmMeter extends StatelessWidget {
  const SmMeter({
    super.key,
    required this.value,
    required this.color,
    this.marker,
    this.height = 8,
    this.semanticLabel,
  });

  final double value;
  final Color color;
  final double? marker;
  final double height;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Semantics(
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: LayoutBuilder(
        builder: (_, c) {
          final w = c.maxWidth;
          return SizedBox(
            height: height + (marker == null ? 0 : 6),
            child: Stack(
              clipBehavior: Clip.none,
              alignment: Alignment.centerLeft,
              children: [
                Container(
                  height: height,
                  decoration: BoxDecoration(color: context.sm.track, borderRadius: BorderRadius.circular(height / 2)),
                ),
                GrowX(
                  child: Container(
                    width: w * value.clamp(0, 1),
                    height: height,
                    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(height / 2)),
                  ),
                ),
                if (marker != null)
                  Positioned(
                    left: (w * marker!.clamp(0, 1)) - 1,
                    top: 0,
                    bottom: 0,
                    child: Container(width: 2, color: t.text),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

/// Line chart (temperature today, charge today, charge curve). [points] are
/// y values left to right; points after [solidUntil] are dotted (forecast).
/// A dashed horizontal [limit] (e.g. 45 °C) can be drawn; the line turns
/// [overColor] above it.
class SmLineChart extends StatelessWidget {
  const SmLineChart({
    super.key,
    required this.points,
    required this.color,
    required this.minY,
    required this.maxY,
    this.limit,
    this.limitLabel,
    this.overColor,
    this.solidUntil,
    this.height = 110,
    this.startLabel,
    this.midLabel,
    this.endLabel,
    this.semanticLabel,
    this.fill = true,
  });

  final List<double> points;
  final Color color;
  final double minY;
  final double maxY;
  final double? limit;
  final String? limitLabel;
  final Color? overColor;

  /// Last index drawn solid; later points are dotted.
  final int? solidUntil;
  final double height;
  final String? startLabel;
  final String? midLabel;
  final String? endLabel;
  final String? semanticLabel;
  final bool fill;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final label = BmsType.caption.copyWith(color: t.mute, fontSize: 11);
    return Semantics(
      label: semanticLabel,
      excludeSemantics: semanticLabel != null,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          SizedBox(
            height: height,
            child: CustomPaint(
              painter: _LinePainter(
                points: points,
                color: color,
                minY: minY,
                maxY: maxY,
                limit: limit,
                overColor: overColor,
                solidUntil: solidUntil,
                grid: context.sm.track,
                ink: t.mute,
                fill: fill,
              ),
              child: limitLabel == null || limit == null
                  ? null
                  : Align(
                      alignment: Alignment(1, 1 - 2 * ((limit! - minY) / (maxY - minY)).clamp(0, 1)),
                      child: Padding(
                        padding: const EdgeInsets.only(bottom: 14),
                        child: Text(limitLabel!, style: label.copyWith(fontWeight: FontWeight.w700)),
                      ),
                    ),
            ),
          ),
          if (startLabel != null || endLabel != null)
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(startLabel ?? '', style: label),
                Text(midLabel ?? '', style: label),
                Text(endLabel ?? '', style: label),
              ],
            ),
        ],
      ),
    );
  }
}

class _LinePainter extends CustomPainter {
  _LinePainter({
    required this.points,
    required this.color,
    required this.minY,
    required this.maxY,
    required this.limit,
    required this.overColor,
    required this.solidUntil,
    required this.grid,
    required this.ink,
    required this.fill,
  });

  final List<double> points;
  final Color color;
  final double minY;
  final double maxY;
  final double? limit;
  final Color? overColor;
  final int? solidUntil;
  final Color grid;
  final Color ink;
  final bool fill;

  @override
  void paint(Canvas canvas, Size size) {
    if (points.length < 2) return;
    double y(double v) => size.height - (v - minY) / (maxY - minY) * size.height;
    double x(int i) => i / (points.length - 1) * size.width;
    final gridP = Paint()
      ..color = grid
      ..strokeWidth = 1;
    for (var i = 0; i <= 2; i++) {
      final gy = size.height * i / 2;
      for (var dx = 0.0; dx < size.width; dx += 6) {
        canvas.drawLine(Offset(dx, gy), Offset(math.min(dx + 2, size.width), gy), gridP);
      }
    }
    final solid = (solidUntil ?? points.length - 1).clamp(1, points.length - 1);
    final pts = [for (var i = 0; i <= solid; i++) Offset(x(i), y(points[i]))];
    final line = bmsSmoothPath(pts);
    final now = pts.last;
    final l = limit;
    if (fill) {
      final area = Path.from(line)
        ..lineTo(now.dx, size.height)
        ..lineTo(0, size.height)
        ..close();
      canvas.drawPath(
        area,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [color.withValues(alpha: 0.16), color.withValues(alpha: 0.0)],
          ).createShader(Offset.zero & size),
      );
    }
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    Paint gradientStroke(Color c) => Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2.2
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..shader = LinearGradient(
        colors: [bmsGradientStart(c), c],
      ).createShader(Rect.fromLTWH(0, 0, size.width, size.height));
    if (l != null && overColor != null) {
      // Below the limit in [color], above it in [overColor].
      final ly = y(l);
      canvas
        ..save()
        ..clipRect(Rect.fromLTRB(0, ly, size.width, size.height))
        ..drawPath(line, gradientStroke(color))
        ..restore()
        ..save()
        ..clipRect(Rect.fromLTRB(0, 0, size.width, ly))
        ..drawPath(line, stroke..color = overColor!)
        ..restore();
    } else {
      canvas.drawPath(line, gradientStroke(color));
    }
    if (solid < points.length - 1) {
      final rest = [for (var i = solid; i < points.length; i++) Offset(x(i), y(points[i]))];
      final dots = Paint()..color = color.withValues(alpha: 0.7);
      for (final m in bmsSmoothPath(rest).computeMetrics()) {
        for (var d = 0.0; d < m.length; d += 7) {
          canvas.drawCircle(m.getTangentForOffset(d)!.position, 1.6, dots);
        }
      }
    }
    if (l != null) {
      final ly = y(l);
      final dash = Paint()
        ..color = ink
        ..strokeWidth = 1.5;
      for (var dx = 0.0; dx < size.width; dx += 8) {
        canvas.drawLine(Offset(dx, ly), Offset(math.min(dx + 4, size.width), ly), dash);
      }
    }
  }

  @override
  bool shouldRepaint(_LinePainter old) => true;
}

/// Small stat tile (count tiles on Stations / Alerts, reading tiles on bay
/// screens): a big number, a label and an optional icon, on a tinted or
/// white background.
class SmStatTile extends StatelessWidget {
  const SmStatTile({
    super.key,
    required this.value,
    required this.label,
    this.color,
    this.icon,
    this.sub,
    this.tinted = false,
    this.onTap,
  });

  final String value;
  final String label;

  /// Value colour (and tint when [tinted]).
  final Color? color;
  final String? icon;
  final String? sub;
  final bool tinted;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final c = color ?? t.text;
    final body = Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: tinted ? context.smTint(c) : t.surf,
        borderRadius: BorderRadius.circular(16),
        border: tinted ? null : Border.all(color: t.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 2,
        children: [
          Row(
            spacing: 6,
            children: [
              if (icon != null) BmsIcon(icon!, size: 15, color: c, strokeWidth: 2),
              Flexible(
                child: Text(
                  value,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: SmType.metric(22).copyWith(color: c),
                ),
              ),
            ],
          ),
          Text(
            label,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: BmsType.caption.copyWith(color: t.text, fontSize: 12, fontWeight: FontWeight.w600),
          ),
          if (sub != null)
            Text(
              sub!,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: BmsType.caption.copyWith(color: t.mute, fontSize: 11),
            ),
        ],
      ),
    );
    if (onTap == null) return Semantics(label: '$label, $value', excludeSemantics: true, child: body);
    return Semantics(
      button: true,
      label: '$label, $value',
      excludeSemantics: true,
      child: BmsTap(onTap: onTap, radius: 16, child: body),
    );
  }
}
