import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../tone.dart';
import 'svc_screen.dart';

/// Status chip. List size: padding 4×8, r8, 11/700. Header size: 6×10, r10, 12/700.
class SvcStatusChip extends StatelessWidget {
  const SvcStatusChip({super.key, required this.label, required this.tone, this.header = false, this.compact = false});
  final String label;
  final BmsTone tone;
  final bool header;

  /// 3×7 r7 variant used on Home rows.
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = context.bms.tone(tone);
    final pad = header
        ? const EdgeInsets.symmetric(horizontal: 10, vertical: 6)
        : compact
        ? const EdgeInsets.symmetric(horizontal: 7, vertical: 3)
        : const EdgeInsets.symmetric(horizontal: 8, vertical: 4);
    return Container(
      padding: pad,
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(header ? 10 : (compact ? 7 : 8))),
      child: Text(label, style: SvcText.strong(header ? 12 : 11, fg), maxLines: 1, overflow: TextOverflow.ellipsis),
    );
  }
}

/// Work-order status chip with the SM label.
class WoStatusChip extends StatelessWidget {
  const WoStatusChip({super.key, required this.status, this.header = false, this.compact = false, this.label});
  final WorkOrderStatus status;
  final bool header;
  final bool compact;
  final String? label;

  @override
  Widget build(BuildContext context) => SvcStatusChip(
    label: label ?? (status == WorkOrderStatus.confirmed ? 'Closed' : status.label),
    tone: status == WorkOrderStatus.confirmed ? BmsTone.mute : statusTone(status),
    header: header,
    compact: compact,
  );
}

/// Header priority chip: `t.surf2`, 8×8 r2 colour square + label.
class PriorityChip extends StatelessWidget {
  const PriorityChip({super.key, required this.priority});
  final Priority priority;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(color: t.surf2, borderRadius: BorderRadius.circular(10)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          SvcSwatch(color: priorityColor(t, priority)),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              priority.label,
              style: SvcText.strong(12, t.text),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

/// Inline list priority: square + label in the priority colour, 12/600.
class PriorityInline extends StatelessWidget {
  const PriorityInline({super.key, required this.priority, this.suffix});
  final Priority priority;
  final String? suffix;

  @override
  Widget build(BuildContext context) {
    final c = priorityColor(context.bms, priority);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SvcSwatch(color: c),
        const SizedBox(width: 6),
        Text(
          suffix == null ? priority.label : '${priority.label} · $suffix',
          style: SvcText.s(12, color: c, weight: FontWeight.w600),
        ),
      ],
    );
  }
}

/// 8×8 radius-2 colour square.
class SvcSwatch extends StatelessWidget {
  const SvcSwatch({super.key, required this.color, this.size = 8});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(size / 4)),
  );
}

/// Round dot.
class SvcDot extends StatelessWidget {
  const SvcDot({super.key, required this.color, this.size = 8});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

/// Choice pill (height 40, r999, 13/600, 1.5px border). Selected styles vary:
/// [accentFill] = `t.acc` fill (dark mode: `t.text` fill), otherwise inverted text fill.
class SvcChoicePill extends StatelessWidget {
  const SvcChoicePill({
    super.key,
    required this.label,
    required this.selected,
    required this.onTap,
    this.accentFill = true,
    this.height = 40,
    this.leading,
    this.count,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool accentFill;
  final double height;
  final Widget? leading;
  final int? count;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final useText = !accentFill || t.isDark;
    final bg = selected ? (useText ? t.text : t.acc) : t.surf;
    final fg = selected ? (useText ? t.bg : t.onAcc) : t.text;
    final border = selected ? bg : t.line;
    return Semantics(
      selected: selected,
      button: true,
      child: BmsPressable(
        key: ValueKey(label),
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        decoration: BoxDecoration(
          color: bg,
          border: Border.fromBorderSide(BorderSide(color: border, width: 1.5)),
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: height),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (leading != null) ...[leading!, const SizedBox(width: 6)],
                Flexible(
                  child: Text(
                    label,
                    style: SvcText.s(13, color: fg, weight: FontWeight.w600),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                if (count != null) ...[
                  const SizedBox(width: 6),
                  Container(
                    constraints: const BoxConstraints(minWidth: 20),
                    height: 20,
                    padding: const EdgeInsets.symmetric(horizontal: 5),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: selected ? const Color(0x1F0A0C0F) : t.surf2,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text('$count', style: SvcText.strong(11, fg)),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }
}
