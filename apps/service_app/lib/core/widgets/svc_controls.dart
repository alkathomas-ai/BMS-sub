import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import 'svc_screen.dart';

/// Checkbox row (spec §3): full-width, min-height 52–56, radius 16, `t.surf`,
/// 1.5px border (`t.accText` when on), 24px box with a check.
class SvcCheckRow extends StatelessWidget {
  const SvcCheckRow({
    super.key,
    required this.label,
    required this.checked,
    required this.onChanged,
    this.icon,
    this.trailingBox = false,
    this.minHeight = 56,
  });

  final String label;
  final bool checked;
  final ValueChanged<bool>? onChanged;

  /// Optional 34px leading icon tile (VerifyStory variant, box trails).
  final String? icon;
  final bool trailingBox;
  final double minHeight;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final box = AnimatedContainer(
      duration: BmsMotion.fast,
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: checked ? t.acc : Colors.transparent,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: checked ? t.acc : t.line2, width: 1.5),
      ),
      child: checked ? Center(child: BmsIcon(BmsIcons.check, size: 14, color: t.onAcc, strokeWidth: 3)) : null,
    );
    return Semantics(
      checked: checked,
      label: label,
      button: true,
      excludeSemantics: true,
      child: Material(
        color: t.surf,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: checked ? t.accText : t.line, width: 1.5),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onChanged == null ? null : () => onChanged!(!checked),
          child: ConstrainedBox(
            constraints: BoxConstraints(minHeight: minHeight),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
              child: Row(
                children: [
                  if (icon != null) ...[
                    BmsIconTile(
                      icon: icon!,
                      size: 34,
                      radius: 11,
                      iconSize: 17,
                      background: checked ? t.chip : t.surf2,
                      foreground: checked ? t.accText : t.mute,
                    ),
                    const SizedBox(width: 12),
                  ] else if (!trailingBox) ...[
                    box,
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: Text(
                      label,
                      style: SvcText.s(14, color: t.text, weight: FontWeight.w600),
                    ),
                  ),
                  if (icon != null || trailingBox) ...[const SizedBox(width: 12), box],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Selectable card with the radio-card border treatment.
class SvcRadioCard extends StatelessWidget {
  const SvcRadioCard({
    super.key,
    required this.selected,
    required this.child,
    this.onTap,
    this.radius = 18,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
    this.tintSelected = false,
    this.background,
    this.enabled = true,
    this.semanticLabel,
  });

  final bool selected;
  final Widget child;
  final VoidCallback? onTap;
  final double radius;
  final EdgeInsetsGeometry padding;
  final bool tintSelected;
  final Color? background;
  final bool enabled;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: Semantics(
        selected: selected,
        inMutuallyExclusiveGroup: true,
        enabled: enabled,
        label: semanticLabel,
        button: true,
        child: Material(
          color: selected && tintSelected ? t.chip : (background ?? t.surf),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius),
            side: BorderSide(color: selected ? t.accText : t.line, width: 1.5),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(radius),
            onTap: enabled ? onTap : null,
            child: Padding(padding: padding, child: child),
          ),
        ),
      ),
    );
  }
}

/// 24px radio circle.
class SvcRadio extends StatelessWidget {
  const SvcRadio({super.key, required this.selected});
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: selected ? t.acc : Colors.transparent,
        border: Border.all(color: selected ? t.acc : t.line2, width: 2),
      ),
      child: selected ? Center(child: BmsIcon(BmsIcons.check, size: 12, color: t.onAcc, strokeWidth: 3)) : null,
    );
  }
}

/// Segmented control (spec §3): `t.surf` container, 1px line, active `t.surf2`.
class SvcSegmented<T> extends StatelessWidget {
  const SvcSegmented({
    super.key,
    required this.segments,
    required this.value,
    required this.onChanged,
    this.height = 44,
  });
  final List<(T, String)> segments;
  final T value;
  final ValueChanged<T> onChanged;
  final double height;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: t.surf,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: t.line),
      ),
      child: Row(
        children: [
          for (final (i, (v, label)) in segments.indexed) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(
              child: Semantics(
                selected: v == value,
                button: true,
                child: InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: () => onChanged(v),
                  child: AnimatedContainer(
                    duration: BmsMotion.fast,
                    height: height,
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: v == value ? t.surf2 : Colors.transparent,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      label,
                      style: SvcText.s(14, color: v == value ? t.text : t.mute, weight: FontWeight.w600),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Labelled multi-line text area (spec §3 "Textarea").
class SvcTextArea extends StatelessWidget {
  const SvcTextArea({
    super.key,
    required this.label,
    required this.controller,
    this.hint,
    this.rows = 3,
    this.inSheet = false,
    this.onChanged,
    this.fieldKey,
  });

  final String label;
  final TextEditingController controller;
  final String? hint;
  final int rows;
  final bool inSheet;
  final ValueChanged<String>? onChanged;
  final Key? fieldKey;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final r = BorderRadius.circular(inSheet ? 14 : 16);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          label,
          style: SvcText.s(13, color: t.mute, weight: FontWeight.w600),
        ),
        SizedBox(height: inSheet ? 6 : 8),
        TextField(
          key: fieldKey,
          controller: controller,
          minLines: rows,
          maxLines: rows,
          onChanged: onChanged,
          style: SvcText.s(inSheet ? 14 : 15, color: t.text),
          cursorColor: t.accText,
          decoration: InputDecoration(
            hintText: hint,
            hintStyle: SvcText.s(inSheet ? 14 : 15, color: t.mute),
            filled: true,
            fillColor: inSheet ? t.bg : t.surf,
            isDense: true,
            contentPadding: EdgeInsets.all(inSheet ? 12 : 14),
            border: OutlineInputBorder(
              borderRadius: r,
              borderSide: BorderSide(color: t.line),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: r,
              borderSide: BorderSide(color: t.line),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: r,
              borderSide: BorderSide(color: t.accText, width: 1.5),
            ),
          ),
        ),
      ],
    );
  }
}

/// − value + stepper (U+2212 minus).
class SvcStepper extends StatelessWidget {
  const SvcStepper({
    super.key,
    required this.value,
    required this.onMinus,
    required this.onPlus,
    this.label = '',
    this.size = 40,
    this.valueColor,
  });

  final int value;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;
  final String label;
  final double size;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    Widget btn(String glyph, VoidCallback? onTap, String aria) => Semantics(
      button: true,
      label: aria,
      excludeSemantics: true,
      child: Material(
        color: t.surf2,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: SizedBox.square(
            dimension: size,
            child: Center(
              child: Text(
                glyph,
                style: SvcText.s(20, color: onTap == null ? t.mute : t.text, weight: FontWeight.w600),
              ),
            ),
          ),
        ),
      ),
    );
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        btn('−', onMinus, 'One fewer $label'),
        SizedBox(
          width: 40,
          child: Text(
            '$value',
            textAlign: TextAlign.center,
            style: SvcText.strong(17, valueColor ?? t.text),
          ),
        ),
        btn('+', onPlus, 'One more $label'),
      ],
    );
  }
}
