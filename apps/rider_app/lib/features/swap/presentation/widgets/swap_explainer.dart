import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/rider_icons.dart';
import '../../../../core/rider_tokens.dart';
import '../../../../core/widgets/motion.dart';
import '../../domain/swap_models.dart';

/// Phase helpers for the 8 s explainer loop (spec 07a).
double _seg(double v, double a, double b) => ((v - a) / (b - a)).clamp(0, 1);
bool _in(double v, double a, double b) => v >= a && v < b;

/// "How your swap works" card: animated cabinet ↔ scooter stage.
class SwapExplainerCard extends StatelessWidget {
  const SwapExplainerCard({super.key, required this.session});
  final SwapSession session;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final r = context.rider;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: r.frame,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: t.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SizedBox.square(
                dimension: 14,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    PulseHalo(
                      size: 8,
                      color: RiderColors.lime.withValues(alpha: 0.6),
                      duration: const Duration(milliseconds: 1800),
                      from: 1,
                      to: 2.4,
                    ),
                    Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(color: RiderColors.lime, shape: BoxShape.circle),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 6),
              Text(
                'HOW YOUR SWAP WORKS',
                style: TextStyle(fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: 0.66, color: t.accText),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Center(
            child: ExcludeSemantics(
              child: SizedBox(
                width: 316,
                height: 150,
                child: SwapLoop(
                  builder: (context, v) => _Stage(v: v, session: session),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Shares one 8 s loop value between the stage and the steps list.
class SwapLoop extends StatelessWidget {
  const SwapLoop({super.key, required this.builder});
  final Widget Function(BuildContext context, double v) builder;

  @override
  Widget build(BuildContext context) => LoopAnimation(
    duration: const Duration(seconds: 8),
    curve: const Cubic(0.45, 0, 0.2, 1),
    builder: (ctx, v, _) => builder(ctx, v),
  );
}

class _Stage extends StatelessWidget {
  const _Stage({required this.v, required this.session});
  final double v;
  final SwapSession session;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final r = context.rider;
    final doorOpen = v < 0.13 ? 0.0 : (v < 0.17 ? _seg(v, 0.13, 0.17) : (v < 0.70 ? 1.0 : 1 - _seg(v, 0.70, 0.74)));
    final returnGlow = _in(v, 0.15, 0.47);
    final pickupGlow = _in(v, 0.49, 0.71);
    final oldPackX = 240 - 217 * _seg(v, 0.27, 0.46);
    final newPackX = 23 + 217 * _seg(v, 0.49, 0.70);
    final showOld = _in(v, 0.27, 0.47);
    final showNew = _in(v, 0.49, 0.72);
    final coin = _in(v, 0.75, 0.92);
    final beam = v < 0.13;
    final dash = t.mute.withValues(alpha: 0.5);
    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned(
          left: 128,
          right: 66,
          top: 39,
          child: _FlowLine(color: dash, phase: v, forward: true),
        ),
        Positioned(
          left: 128,
          right: 66,
          top: 109,
          child: _FlowLine(color: dash, phase: v, forward: false),
        ),
        // Cabinet.
        Positioned(
          left: 0,
          top: 0,
          width: 128,
          height: 150,
          child: Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: r.body,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: t.line),
            ),
            child: Column(
              children: [
                Expanded(
                  child: Row(
                    children: [
                      Expanded(
                        // The charged pack waits in the pickup bay until the rider takes it.
                        child: _Cell(
                          label: _short(session.pickupBay),
                          door: doorOpen,
                          glow: pickupGlow,
                          pack: v < 0.49 ? List.filled(4, r.seg) : null,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Expanded(child: _Cell(label: 'C2·8', fill: 4)),
                    ],
                  ),
                ),
                const SizedBox(height: 6),
                Expanded(
                  child: Row(
                    children: [
                      Expanded(
                        // Empty until the old pack slides in.
                        child: _Cell(
                          label: _short(session.returnBay),
                          door: doorOpen,
                          glow: returnGlow,
                          empty: v < 0.47,
                          pack: v >= 0.47 ? [t.warn, null, null, null] : null,
                        ),
                      ),
                      const SizedBox(width: 6),
                      const Expanded(child: _Cell(label: 'C1·5', fill: 3, charging: true)),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        // Scooter tile.
        Positioned(
          right: 0,
          top: 42,
          child: Stack(
            clipBehavior: Clip.none,
            alignment: Alignment.center,
            children: [
              if (beam)
                Positioned(
                  left: -6,
                  top: -6,
                  right: -6,
                  bottom: -6,
                  child: Container(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(24),
                      border: Border.all(color: RiderColors.lime.withValues(alpha: 1 - v / 0.13), width: 2),
                    ),
                  ),
                ),
              Container(
                width: 66,
                height: 66,
                decoration: BoxDecoration(
                  color: r.body,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: t.line),
                ),
                alignment: Alignment.center,
                child: BmsIcon(RiderIcons.scooter, size: 34, color: t.text, strokeWidth: 1.8),
              ),
              if (coin)
                Positioned(
                  top: -30,
                  child: Container(
                    width: 64,
                    height: 24,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(color: RiderColors.lime, borderRadius: BorderRadius.circular(12)),
                    child: const Text(
                      'On plan',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w900, color: RiderColors.ink),
                    ),
                  ),
                ),
            ],
          ),
        ),
        if (showOld)
          Positioned(
            left: oldPackX,
            top: _packTop(row: 1),
            child: _MiniPack(segments: [t.warn, null, null, null]),
          ),
        if (showNew)
          Positioned(
            left: newPackX,
            top: _packTop(row: 0),
            child: _MiniPack(segments: List.filled(4, r.seg)),
          ),
      ],
    );
  }

  static String _short(BayRef b) => '${b.cabinetId}·${b.bayNumber}';

  /// Top of a bay's pack in stage coordinates, so a sliding pack lands
  /// exactly where the bay draws it. Cabinet: 150 high, 8 padding, two rows
  /// with a 6 gap; inside a bay the pack is centred above the label strip.
  static double _packTop({required int row}) {
    const cellH = (150 - 16 - 6) / 2;
    const packH = 3 + 40.0; // _MiniPack: cap + body
    const area = cellH - _Cell.padTop - _Cell.padBottom - _Cell.labelGap - _Cell.labelHeight;
    return 8 + row * (cellH + 6) + _Cell.padTop + (area - packH) / 2;
  }
}

class _FlowLine extends StatelessWidget {
  const _FlowLine({required this.color, required this.phase, required this.forward});
  final Color color;
  final double phase;
  final bool forward;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 2,
    child: CustomPaint(painter: _DashFlowPainter(color, (phase * 5 % 1) * (forward ? 1 : -1))),
  );
}

class _DashFlowPainter extends CustomPainter {
  _DashFlowPainter(this.color, this.offset);
  final Color color;
  final double offset;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final shift = offset * 12;
    for (var x = shift - 12; x < size.width; x += 12) {
      final a = x.clamp(0.0, size.width);
      final b = (x + 4).clamp(0.0, size.width);
      if (b > a) canvas.drawLine(Offset(a, 1), Offset(b, 1), p);
    }
  }

  @override
  bool shouldRepaint(_DashFlowPainter old) => old.offset != offset || old.color != color;
}

class _Cell extends StatelessWidget {
  const _Cell({
    required this.label,
    this.door = 0,
    this.glow = false,
    this.fill = 0,
    this.empty = false,
    this.charging = false,
    this.pack,
  });
  final String label;

  /// Explicit pack segments (bottom-up); a bay with a [pack] has a door.
  final List<Color?>? pack;

  /// 0 = closed door overlay, 1 = fully open.
  final double door;
  final bool glow;
  final int fill;
  final bool empty;
  final bool charging;

  // Layout inside a bay (shared with the flying packs in [_Stage]).
  static const padTop = 4.0;
  static const padBottom = 3.0;
  static const labelGap = 2.0;
  static const labelHeight = 9.0;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final r = context.rider;
    return Container(
      decoration: BoxDecoration(
        color: r.bay,
        borderRadius: BorderRadius.circular(11),
        border: glow
            ? Border.all(color: RiderColors.lime, width: 3)
            : (empty ? Border.all(color: r.emptySlot, width: 1.5) : Border.all(color: t.line)),
        boxShadow: glow ? [BoxShadow(color: RiderColors.lime.withValues(alpha: 0.5), blurRadius: 22)] : null,
      ),
      child: Stack(
        children: [
          // Pack above, bay label in its own strip below, so they never overlap.
          Padding(
            padding: const EdgeInsets.fromLTRB(3, _Cell.padTop, 3, _Cell.padBottom),
            child: Column(
              children: [
                Expanded(
                  child: Center(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: pack != null
                          ? _MiniPack(segments: pack!)
                          : fill > 0
                          ? _MiniPack(
                              segments: [for (var i = 0; i < 4; i++) i < fill ? r.seg : null],
                              pulse: charging ? 1 : null,
                            )
                          : const SizedBox.shrink(),
                    ),
                  ),
                ),
                const SizedBox(height: _Cell.labelGap),
                SizedBox(
                  height: _Cell.labelHeight,
                  child: label.isEmpty
                      ? null
                      : Text(
                          label,
                          maxLines: 1,
                          textScaler: TextScaler.noScaling,
                          style: TextStyle(fontSize: 9, height: 1, fontWeight: FontWeight.w900, color: t.mute),
                        ),
                ),
              ],
            ),
          ),
          if (door < 1 && (empty || fill == 0 || pack != null))
            Positioned.fill(
              child: Align(
                alignment: Alignment.topCenter,
                child: FractionallySizedBox(
                  heightFactor: 1 - 0.92 * door,
                  widthFactor: 1,
                  child: Container(
                    decoration: BoxDecoration(color: r.doorC, borderRadius: BorderRadius.circular(10)),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _MiniPack extends StatelessWidget {
  const _MiniPack({required this.segments, this.pulse});
  final List<Color?> segments;
  final int? pulse;

  @override
  Widget build(BuildContext context) {
    final r = context.rider;
    final t = context.bms;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 3,
          decoration: BoxDecoration(
            color: r.casing,
            borderRadius: const BorderRadius.vertical(top: Radius.circular(2)),
          ),
        ),
        Container(
          width: 24,
          height: 40,
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: t.surf,
            borderRadius: BorderRadius.circular(6),
            border: Border.all(color: r.casing, width: 2),
          ),
          child: Column(
            verticalDirection: VerticalDirection.up,
            children: [
              for (var i = 0; i < segments.length; i++) ...[
                if (i > 0) const SizedBox(height: 2),
                Expanded(
                  child: i == pulse
                      ? LoopAnimation(
                          duration: const Duration(milliseconds: 700),
                          reverse: true,
                          still: 1,
                          builder: (_, v, _) => _seg(segments[i], 0.3 + 0.7 * v),
                        )
                      : _seg(segments[i], 1),
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }

  Widget _seg(Color? c, double opacity) => Opacity(
    opacity: opacity,
    child: Container(
      decoration: BoxDecoration(color: c ?? Colors.transparent, borderRadius: BorderRadius.circular(2)),
    ),
  );
}

/// One row of the 07a steps list.
class SwapStepItem {
  const SwapStepItem(this.title, this.sub, this.activeFrom, this.activeTo, this.doneFrom);
  final String title;
  final String sub;
  final double activeFrom;
  final double activeTo;
  final double? doneFrom;
}

/// Ordered steps with an animated active ring / done fill per step.
class SwapStepsList extends StatelessWidget {
  const SwapStepsList({super.key, required this.items, this.expand = false});
  final List<SwapStepItem> items;

  /// Spread the steps over a tight height (see `SwapPageScaffold.fill`).
  final bool expand;

  @override
  Widget build(BuildContext context) => SwapLoop(
    builder: (context, v) => Column(
      children: [
        for (var i = 0; i < items.length; i++)
          if (expand)
            Expanded(
              child: _StepRow(index: i, item: items[i], v: v, last: i == items.length - 1),
            )
          else
            _StepRow(index: i, item: items[i], v: v, last: i == items.length - 1),
      ],
    ),
  );
}

class _StepRow extends StatelessWidget {
  const _StepRow({required this.index, required this.item, required this.v, required this.last});
  final int index;
  final SwapStepItem item;
  final double v;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final done = item.doneFrom != null && v >= item.doneFrom!;
    final active = !done && v >= item.activeFrom && v < item.activeTo;
    return Semantics(
      label: 'Step ${index + 1}: ${item.title}. ${item.sub}',
      excludeSemantics: true,
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SizedBox(
              width: 30,
              child: Column(
                children: [
                  _circle(context, done: done, active: active),
                  if (!last)
                    Expanded(
                      child: Container(
                        width: 2,
                        constraints: const BoxConstraints(minHeight: 8),
                        color: done ? t.acc : t.surf2,
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(0, 4, 0, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      item.title,
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: t.text),
                    ),
                    Text(item.sub, style: TextStyle(fontSize: 13, color: t.mute)),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _circle(BuildContext context, {required bool done, required bool active}) {
    final t = context.bms;
    if (done) {
      return Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(color: t.acc, shape: BoxShape.circle),
        alignment: Alignment.center,
        child: const BmsIcon(RiderIcons.check, size: 14, color: RiderColors.ink, strokeWidth: 3),
      );
    }
    if (active) {
      return Container(
        width: 30,
        height: 30,
        decoration: BoxDecoration(
          color: t.bg,
          shape: BoxShape.circle,
          border: Border.all(color: t.accText, width: 2),
        ),
        alignment: Alignment.center,
        child: Transform.rotate(
          angle: v * 40,
          child: BmsIcon(RiderIcons.spinnerArc, size: 14, color: t.accText, strokeWidth: 2.4),
        ),
      );
    }
    return Container(
      width: 30,
      height: 30,
      decoration: BoxDecoration(color: t.surf2, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: Text(
        '${index + 1}',
        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: t.mute),
      ),
    );
  }
}
