import 'dart:math' as math;

import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import 'motion.dart';
import 'sm_tokens.dart';

/// Status of a pack or bay, drawn in the status colours (brief §1).
enum SmPackStatus {
  ready('Ready'),
  charging('Charging'),
  reserved('Reserved'),
  fault('Fault'),
  empty('Empty'),
  offline('Offline')
  ;

  const SmPackStatus(this.label);
  final String label;

  static SmPackStatus ofBay(BayState s) => switch (s) {
    BayState.ready => ready,
    BayState.charging => charging,
    BayState.reserved => reserved,
    BayState.faulted => fault,
    BayState.empty => empty,
  };

  Color color(SmTokens sm) => switch (this) {
    ready => sm.ready,
    charging => sm.charging,
    reserved => sm.reserved,
    fault => sm.fault,
    empty => sm.emptyLine,
    offline => sm.offline,
  };
}

/// Glyph drawn inside the large battery's fill.
enum SmBatteryGlyph { none, tick, bolt, alert }

enum _Shape { upright, sideways, large }

/// Battery icon (brief §2.2): an outline with a terminal cap, filled to
/// [level] (0–100) in the status colour. Charging fills blink slowly, faults
/// pulse red, empty is a dashed outline with no fill.
///
/// * [SmBattery.upright] — lists and grids (`mini` 12×20, default 24×40).
/// * [SmBattery.sideways] — colour keys and cabinets (13×8 + nub).
/// * [SmBattery.large] — bay screens (96×140) with a [glyph] in the fill.
class SmBattery extends StatelessWidget {
  const SmBattery.upright({
    super.key,
    required this.status,
    this.level,
    bool mini = false,
    this.animate = true,
    this.locked = false,
  }) : _shape = _Shape.upright,
       _scale = mini ? 0.5 : 1,
       glyph = SmBatteryGlyph.none;

  const SmBattery.sideways({super.key, required this.status, this.level, this.animate = false, double scale = 1})
    : _shape = _Shape.sideways,
      _scale = scale,
      glyph = SmBatteryGlyph.none,
      locked = false;

  const SmBattery.large({
    super.key,
    required this.status,
    this.level,
    this.glyph = SmBatteryGlyph.none,
    this.animate = true,
    this.locked = false,
  }) : _shape = _Shape.large,
       _scale = 1;

  final SmPackStatus status;

  /// Charge 0–100; null fills fully (or not at all when empty).
  final int? level;
  final SmBatteryGlyph glyph;

  /// Blink / pulse (always off with reduced motion).
  final bool animate;

  /// Bay is locked: a lock badge sits on the battery's bottom-right corner.
  final bool locked;
  final _Shape _shape;
  final double _scale;

  Size get _size => switch (_shape) {
    _Shape.upright => Size(24 * _scale, 43 * _scale),
    _Shape.sideways => Size(15 * _scale, 8 * _scale),
    _Shape.large => const Size(96, 140),
  };

  double get _fill {
    if (status == SmPackStatus.empty) return 0;
    final l = level;
    if (l == null) return 1;
    // Keep a sliver visible for a nearly-flat pack.
    return math.max(l, 6) / 100;
  }

  @override
  Widget build(BuildContext context) {
    final sm = context.sm;
    final t = context.bms;
    final color = status.color(sm);
    final still = !animate || reduceMotion(context);
    Widget paint(double fillOpacity) => CustomPaint(
      size: _size,
      painter: _BatteryPainter(
        shape: _shape,
        color: color,
        fill: _fill,
        fillOpacity: fillOpacity,
        dashed: status == SmPackStatus.empty,
        casing: t.isDark ? const Color(0xFF3A4048) : const Color(0xFFC4C9C0),
        body: sm.soft,
        glyph: glyph,
      ),
    );
    Widget child = status == SmPackStatus.charging && !still ? _BlinkFill(builder: paint) : paint(1);
    if (status == SmPackStatus.fault && !still && _shape != _Shape.sideways) {
      child = Pulse(color: color.withValues(alpha: 0.45), radius: _shape == _Shape.large ? 16 : 6, child: child);
    }
    if (locked) {
      final d = switch (_shape) {
        _Shape.large => 36.0,
        _ => _scale < 1 ? 16.0 : 20.0,
      };
      child = Stack(
        clipBehavior: Clip.none,
        children: [
          child,
          Positioned(
            right: -d * 0.55,
            bottom: -d * 0.25,
            child: Container(
              width: d,
              height: d,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: t.text,
                shape: BoxShape.circle,
                border: Border.all(color: t.surf, width: d > 20 ? 3 : 2),
              ),
              child: BmsIcon(BmsIcons.lock, size: d * 0.55, color: t.surf, strokeWidth: 2.4),
            ),
          ),
        ],
      );
    }
    final what = level == null ? 'Battery, ${status.label}' : 'Battery $level%, ${status.label}';
    return Semantics(label: locked ? '$what, locked' : what, excludeSemantics: true, child: child);
  }
}

/// Fill opacity 1 ↔ 0.35 over 1.4 s (`blink`), only the fill blinks.
class _BlinkFill extends StatefulWidget {
  const _BlinkFill({required this.builder});
  final Widget Function(double fillOpacity) builder;

  @override
  State<_BlinkFill> createState() => _BlinkFillState();
}

class _BlinkFillState extends State<_BlinkFill> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1400))
    ..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => AnimatedBuilder(
    animation: _c,
    builder: (_, _) {
      final v = Curves.easeInOut.transform(_c.value < 0.5 ? _c.value * 2 : (1 - _c.value) * 2);
      return widget.builder(1 - 0.65 * v);
    },
  );
}

class _BatteryPainter extends CustomPainter {
  _BatteryPainter({
    required this.shape,
    required this.color,
    required this.fill,
    required this.fillOpacity,
    required this.dashed,
    required this.casing,
    required this.body,
    required this.glyph,
  });

  final _Shape shape;
  final Color color;
  final double fill;
  final double fillOpacity;
  final bool dashed;
  final Color casing;
  final Color body;
  final SmBatteryGlyph glyph;

  @override
  void paint(Canvas canvas, Size size) {
    switch (shape) {
      case _Shape.upright:
        _upright(canvas, size);
      case _Shape.sideways:
        _sideways(canvas, size);
      case _Shape.large:
        _large(canvas);
    }
  }

  Paint _stroke(Color c, double w) => Paint()
    ..color = c
    ..style = PaintingStyle.stroke
    ..strokeWidth = w;

  Paint _fill(Color c) => Paint()..color = c;

  void _outline(Canvas canvas, RRect r, double w) {
    if (!dashed) {
      canvas.drawRRect(r.deflate(w / 2), _stroke(color, w));
      return;
    }
    final path = Path()..addRRect(r.deflate(w / 2));
    final p = _stroke(color, w);
    final dash = 3 * w;
    for (final m in path.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += dash * 2) {
        canvas.drawPath(m.extractPath(d, math.min(d + dash, m.length)), p);
      }
    }
  }

  void _upright(Canvas canvas, Size size) {
    final s = size.width / 24;
    final capH = 3 * s;
    final capW = 10 * s;
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH((size.width - capW) / 2, 0, capW, capH),
        topLeft: Radius.circular(2 * s),
        topRight: Radius.circular(2 * s),
      ),
      _fill(dashed ? color : color),
    );
    final bodyRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, capH, size.width, size.height - capH),
      Radius.circular(6 * s),
    );
    _outline(canvas, bodyRect, 2 * s);
    if (fill <= 0) return;
    final inner = bodyRect.outerRect.deflate(4 * s);
    final h = inner.height * fill;
    canvas.drawRRect(
      RRect.fromRectAndRadius(Rect.fromLTWH(inner.left, inner.bottom - h, inner.width, h), Radius.circular(3 * s)),
      _fill(color.withValues(alpha: color.a * fillOpacity)),
    );
  }

  void _sideways(Canvas canvas, Size size) {
    final s = size.height / 8;
    final nubW = 1.5 * s;
    final bodyW = size.width - nubW - 0.5 * s;
    final bodyRect = RRect.fromRectAndRadius(Rect.fromLTWH(0, 0, bodyW, size.height), Radius.circular(2 * s));
    _outline(canvas, bodyRect, 1.5 * s);
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(bodyW + 0.5 * s, size.height / 2 - 2 * s, nubW, 4 * s),
        topRight: Radius.circular(s),
        bottomRight: Radius.circular(s),
      ),
      _fill(color),
    );
    if (fill <= 0) return;
    final inner = bodyRect.outerRect.deflate(2.5 * s);
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(inner.left, inner.top, inner.width * fill, inner.height),
        Radius.circular(s),
      ),
      _fill(color.withValues(alpha: color.a * fillOpacity)),
    );
  }

  void _large(Canvas canvas) {
    // Matches the 96×140 SVG: cap 28×10, body 76×124 r14, fill area 60×100 r8.
    canvas
      ..drawRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(34, 4, 28, 10), const Radius.circular(3)), _fill(casing))
      ..drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(10, 12, 76, 124), const Radius.circular(14)),
        _fill(body),
      );
    if (dashed) {
      _outlineDashedLarge(canvas);
    } else {
      canvas.drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(10, 12, 76, 124), const Radius.circular(14)),
        _stroke(casing, 2),
      );
    }
    const area = Rect.fromLTWH(18, 28, 60, 100);
    canvas.drawRRect(
      RRect.fromRectAndRadius(area.inflate(1), const Radius.circular(8)),
      _fill(color.withValues(alpha: 0.12)),
    );
    if (fill > 0) {
      final h = area.height * fill;
      canvas.drawRRect(
        RRect.fromRectAndRadius(Rect.fromLTWH(area.left, area.bottom - h, area.width, h), const Radius.circular(8)),
        _fill(color.withValues(alpha: color.a * fillOpacity)),
      );
    }
    final ink = fill >= 0.5 ? const Color(0xFFFFFFFF) : color;
    final g = Paint()
      ..color = ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    switch (glyph) {
      case SmBatteryGlyph.none:
        break;
      case SmBatteryGlyph.tick:
        canvas.drawPath(
          Path()
            ..moveTo(34, 78)
            ..relativeLineTo(10, 10)
            ..relativeLineTo(18, -20),
          g,
        );
      case SmBatteryGlyph.bolt:
        canvas.drawPath(
          Path()
            ..moveTo(52, 58)
            ..lineTo(38, 80)
            ..lineTo(48, 80)
            ..lineTo(44, 98)
            ..lineTo(58, 74)
            ..lineTo(48, 74)
            ..close(),
          Paint()..color = ink,
        );
      case SmBatteryGlyph.alert:
        canvas
          ..drawLine(const Offset(48, 64), const Offset(48, 84), g)
          ..drawCircle(const Offset(48, 96), 3.5, Paint()..color = ink);
    }
  }

  void _outlineDashedLarge(Canvas canvas) {
    final path = Path()
      ..addRRect(RRect.fromRectAndRadius(const Rect.fromLTWH(10, 12, 76, 124), const Radius.circular(14)));
    final p = _stroke(color, 2);
    for (final m in path.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 12) {
        canvas.drawPath(m.extractPath(d, math.min(d + 6, m.length)), p);
      }
    }
  }

  @override
  bool shouldRepaint(_BatteryPainter old) =>
      old.color != color ||
      old.fill != fill ||
      old.fillOpacity != fillOpacity ||
      old.dashed != dashed ||
      old.glyph != glyph ||
      old.casing != casing ||
      old.body != body ||
      old.shape != shape;
}

/// Colour key with mini sideways batteries (brief: keys use batteries, not
/// squares). Pass the statuses to show, in order.
class SmBatteryKey extends StatelessWidget {
  const SmBatteryKey({
    super.key,
    this.statuses = const [
      SmPackStatus.ready,
      SmPackStatus.charging,
      SmPackStatus.reserved,
      SmPackStatus.fault,
      SmPackStatus.empty,
    ],
    this.counts,
    this.center = false,
  });

  final List<SmPackStatus> statuses;

  /// Optional numbers shown instead of the labels (e.g. ring chart keys).
  final Map<SmPackStatus, int>? counts;
  final bool center;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Wrap(
      alignment: center ? WrapAlignment.center : WrapAlignment.start,
      spacing: 12,
      runSpacing: 6,
      children: [
        for (final s in statuses)
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 4,
            children: [
              SmBattery.sideways(status: s),
              Text(
                counts == null ? s.label : '${counts![s] ?? 0}',
                style: BmsType.caption.copyWith(color: t.mute, fontSize: 11),
              ),
            ],
          ),
      ],
    );
  }
}
