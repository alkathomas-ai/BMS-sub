import 'package:flutter/material.dart';

import '../rider_tokens.dart';
import 'rider_widgets.dart';

/// Battery pack glyph used across the artifacts (bays, return/pickup cards,
/// battery sheet): cap on top, rounded body, segments stacked bottom-up.
/// [segments] are listed bottom→top; `null` = empty segment.
class PackGlyph extends StatelessWidget {
  const PackGlyph({
    super.key,
    required this.segments,
    this.width = 46,
    this.bodyHeight = 82,
    this.capWidthFactor = 0.42,
    this.capHeight = 6,
    this.radius = 9,
    this.border = 2.5,
    this.casing,
    this.background,
    this.padding = 3,
    this.gap = 2,
    this.segmentRadius = 3,
    this.gloss = false,
    this.dashedEmpty,
    this.segmentOpacity,
  });

  final List<Color?> segments;
  final double width;
  final double bodyHeight;
  final double capWidthFactor;
  final double capHeight;
  final double radius;
  final double border;
  final Color? casing;
  final Color? background;
  final double padding;
  final double gap;
  final double segmentRadius;
  final bool gloss;

  /// When set, empty segments are drawn with a dashed outline in this colour.
  final Color? dashedEmpty;

  /// Optional per-segment opacity (bottom→top), e.g. the charging fill.
  final List<double>? segmentOpacity;

  @override
  Widget build(BuildContext context) {
    final r = context.rider;
    final c = casing ?? r.casing;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: width * capWidthFactor,
          height: capHeight,
          decoration: BoxDecoration(
            color: c,
            borderRadius: BorderRadius.vertical(top: Radius.circular(capHeight / 2)),
          ),
        ),
        Container(
          width: width,
          height: bodyHeight,
          padding: EdgeInsets.all(padding),
          decoration: BoxDecoration(
            color: background ?? Theme.of(context).colorScheme.surface,
            borderRadius: BorderRadius.circular(radius),
            border: Border.all(color: c, width: border),
          ),
          child: Stack(
            children: [
              Column(
                verticalDirection: VerticalDirection.up,
                children: [
                  for (var i = 0; i < segments.length; i++) ...[
                    if (i > 0) SizedBox(height: gap),
                    Expanded(child: _segment(i)),
                  ],
                ],
              ),
              if (gloss)
                Positioned(
                  left: 1,
                  top: 1,
                  bottom: 1,
                  child: Container(
                    width: 3,
                    decoration: BoxDecoration(
                      color: const Color(0x80FFFFFF),
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _segment(int i) {
    final color = segments[i];
    final op = segmentOpacity == null ? 1.0 : segmentOpacity![i];
    if (color == null) {
      if (dashedEmpty == null) return const SizedBox.expand();
      return CustomPaint(
        painter: DashedRRectPainter(color: dashedEmpty!, radius: segmentRadius, dash: 3, gap: 2),
        child: const SizedBox.expand(),
      );
    }
    return Opacity(
      opacity: op,
      child: Container(
        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(segmentRadius)),
      ),
    );
  }
}

/// Large pack glyph from the swap flow (cap 23×7, body 56×92, 5 segments).
class LargePackGlyph extends StatelessWidget {
  const LargePackGlyph({super.key, required this.segments});
  final List<Color?> segments;

  @override
  Widget build(BuildContext context) => PackGlyph(
    segments: segments,
    width: 56,
    bodyHeight: 92,
    capWidthFactor: 23 / 56,
    capHeight: 7,
    radius: 12,
    border: 3,
    padding: 4,
    gap: 3,
  );
}
