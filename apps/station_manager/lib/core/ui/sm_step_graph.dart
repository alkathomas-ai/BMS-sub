import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import 'sm_people.dart';
import 'sm_tokens.dart';

/// Reported → Assigned → Repairing → Verify → Confirm as a line graph: grey
/// dots for finished steps, the current step a app-accent dot with a soft halo
/// (red when escalated), hollow dots for what is left, the line coloured up
/// to the current step, and the step names under the dots with "→" between.
class SmStepGraph extends StatelessWidget {
  const SmStepGraph({super.key, required this.progress});
  final WoProgress progress;

  static const _dot = 14.0;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final sm = context.sm;
    final p = progress;
    final now = p.cancelled ? -1 : p.current;
    final accent = p.escalated ? sm.fault : t.accText;
    final doneColor = Color.alphaBlend(t.mute.withValues(alpha: 0.6), t.surf);
    const steps = WoStep.values;
    return Semantics(
      label: p.cancelled ? 'Cancelled' : p.semantics,
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (_, c) {
          final cell = c.maxWidth / steps.length;
          Color segment(int i) {
            // Segment i joins dot i and dot i + 1.
            if (i + 1 < now || (p.done && !p.cancelled)) return doneColor;
            if (i + 1 == now) return accent;
            return t.line2;
          }

          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              SizedBox(
                height: _dot + 4,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    for (var i = 0; i < steps.length - 1; i++)
                      Positioned(
                        left: cell * i + cell / 2,
                        width: cell,
                        child: Container(height: 2, color: segment(i)),
                      ),
                    Row(
                      children: [
                        for (var i = 0; i < steps.length; i++)
                          Expanded(child: Center(child: _dotAt(context, i, now, accent, doneColor))),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(
                height: 15,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Row(
                      children: [
                        for (var i = 0; i < steps.length; i++)
                          Expanded(
                            child: Text(
                              steps[i].label,
                              maxLines: 1,
                              softWrap: false,
                              textAlign: TextAlign.center,
                              overflow: TextOverflow.visible,
                              style: BmsType.caption.copyWith(
                                fontSize: 11,
                                fontWeight: i == now ? FontWeight.w800 : FontWeight.w500,
                                color: i == now ? t.text : t.mute,
                              ),
                            ),
                          ),
                      ],
                    ),
                    for (var i = 1; i < steps.length; i++)
                      Positioned(
                        left: cell * i - 5,
                        top: 2,
                        child: BmsIcon(BmsIcons.arrowRight, size: 10, color: t.line2, strokeWidth: 2),
                      ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _dotAt(BuildContext context, int i, int now, Color accent, Color doneColor) {
    final t = context.bms;
    final done = i < now || (progress.done && !progress.cancelled);
    if (i == now) {
      return Container(
        width: _dot,
        height: _dot,
        decoration: BoxDecoration(
          color: accent,
          shape: BoxShape.circle,
          border: Border.all(color: t.surf, width: 2.5),
          boxShadow: [BoxShadow(color: accent.withValues(alpha: 0.35), blurRadius: 0, spreadRadius: 2)],
        ),
      );
    }
    return Container(
      width: _dot,
      height: _dot,
      decoration: BoxDecoration(
        color: done ? doneColor : t.surf,
        shape: BoxShape.circle,
        border: done ? null : Border.all(color: t.line2, width: 1.8),
      ),
    );
  }
}
