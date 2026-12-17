import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

/// Primary (lime) button at the artifacts' sizes: 54h r16 by default,
/// compact 46h r14 / 44h r14.
class SmPrimaryButton extends StatelessWidget {
  const SmPrimaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.trailingIcon,
    this.height = 54,
    this.radius = 16,
    this.loading = false,
    this.expand = true,
  });

  const SmPrimaryButton.compact({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.trailingIcon,
    this.height = 46,
    this.radius = 14,
    this.loading = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final String? icon;
  final String? trailingIcon;
  final double height;
  final double radius;
  final bool loading;
  final bool expand;

  @override
  Widget build(BuildContext context) {
    if (onPressed == null && !loading) return SmDisabledButton(label: label, height: height, radius: radius);
    return BmsButton(
      label: label,
      icon: icon,
      trailingIcon: trailingIcon,
      onPressed: onPressed,
      height: height,
      radius: radius,
      loading: loading,
      expand: expand,
    );
  }
}

/// Secondary button: `t.surf`, hairline border, optional text colour override.
class SmSecondaryButton extends StatelessWidget {
  const SmSecondaryButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.height = 54,
    this.radius = 16,
    this.color,
    this.iconSize = 17,
    this.background,
    this.bordered = true,
    this.expand = true,
  });

  final String label;

  /// False for inline buttons (headers): sizes to the label.
  final bool expand;
  final VoidCallback? onPressed;
  final String? icon;
  final double height;
  final double radius;
  final Color? color;
  final double iconSize;
  final Color? background;
  final bool bordered;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final fg = color ?? t.text;
    return Opacity(
      opacity: onPressed == null ? 0.5 : 1,
      child: SizedBox(
        height: height,
        child: BmsTap(
          onTap: onPressed,
          radius: radius,
          color: background ?? t.surf,
          border: bordered ? Border.all(color: t.line) : null,
          semanticLabel: label,
          padding: expand ? null : const EdgeInsets.symmetric(horizontal: 14),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            mainAxisSize: expand ? MainAxisSize.max : MainAxisSize.min,
            children: [
              if (icon != null) ...[
                BmsIcon(icon!, size: iconSize, color: fg, strokeWidth: 1.9),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: BmsType.button.copyWith(color: fg, fontSize: height < 50 ? 13 : 14),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Disabled button: `t.surf2` fill, muted label, no border.
class SmDisabledButton extends StatelessWidget {
  const SmDisabledButton({super.key, required this.label, this.height = 54, this.radius = 16});
  final String label;
  final double height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Semantics(
      button: true,
      enabled: false,
      label: label,
      excludeSemantics: true,
      child: Container(
        height: height,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: t.surf2, borderRadius: BorderRadius.circular(radius)),
        child: Text(label, style: BmsType.button.copyWith(color: t.mute, fontSize: 14)),
      ),
    );
  }
}

/// Small coloured tag / status chip with configurable padding and radius.
class SmTag extends StatelessWidget {
  const SmTag({
    super.key,
    required this.label,
    required this.tone,
    this.padding = const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
    this.radius = 7,
    this.fontSize = 11,
    this.icon,
    this.background,
    this.foreground,
  });

  final String label;
  final BmsTone tone;
  final EdgeInsets padding;
  final double radius;
  final double fontSize;
  final String? icon;
  final Color? background;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = context.bms.tone(tone);
    final f = foreground ?? fg;
    return Container(
      padding: padding,
      decoration: BoxDecoration(color: background ?? bg, borderRadius: BorderRadius.circular(radius)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[BmsIcon(icon!, size: fontSize, color: f, strokeWidth: 2.4), const SizedBox(width: 4)],
          Text(
            label,
            maxLines: 1,
            softWrap: false,
            style: BmsType.caption.copyWith(color: f, fontSize: fontSize, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
  }
}

/// One segment of [SmSegmented].
class SmSegment<T> {
  const SmSegment(this.value, this.label, {this.icon, this.count});
  final T value;
  final String label;
  final String? icon;
  final int? count;
}

/// Segmented filter (brief §2.1, copied from the Rider Stations filter): a
/// grey track (`#E3E6E0`, radius 14, 3px padding) split into equal parts,
/// each with a 14px icon and a label (" · count" when [SmSegment.count] is
/// set). The selected part is a white pill with a soft shadow. Use it for
/// every filter or tab group. [vertical] stacks the icon over the label.
/// [badgeAt] draws a red count badge on a segment (e.g. faults per cabinet).
class SmSegmented<T> extends StatelessWidget {
  const SmSegmented({
    super.key,
    required this.segments,
    required this.value,
    required this.onChanged,
    this.height = 38,
    this.vertical = false,
    this.semanticLabel,
    this.badgeAt,
  });

  final List<SmSegment<T>> segments;
  final T value;
  final ValueChanged<T> onChanged;
  final double height;
  final bool vertical;
  final String? semanticLabel;
  final int Function(T value)? badgeAt;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Semantics(
      label: semanticLabel,
      container: true,
      child: Container(
        padding: const EdgeInsets.all(3),
        decoration: BoxDecoration(color: t.surf2, borderRadius: BorderRadius.circular(14)),
        child: Row(
          spacing: 2,
          children: [for (final s in segments) Expanded(child: _segment(context, s))],
        ),
      ),
    );
  }

  Widget _segment(BuildContext context, SmSegment<T> s) {
    final t = context.bms;
    final selected = s.value == value;
    final fg = selected ? t.text : t.mute;
    final text = s.count == null ? s.label : '${s.label} · ${s.count}';
    final label = Text(
      text,
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: BmsType.caption.copyWith(
        color: fg,
        fontSize: vertical ? 11 : 13,
        fontWeight: selected ? FontWeight.w700 : FontWeight.w600,
      ),
    );
    final icon = s.icon == null ? null : BmsIcon(s.icon!, size: 14, color: fg, strokeWidth: 2);
    final badge = badgeAt?.call(s.value) ?? 0;
    final pill = AnimatedContainer(
      duration: BmsMotion.fast,
      height: height,
      padding: const EdgeInsets.symmetric(horizontal: 4),
      decoration: BoxDecoration(
        color: selected ? (t.isDark ? t.surf : const Color(0xFFFFFFFF)) : Colors.transparent,
        borderRadius: BorderRadius.circular(11),
        boxShadow: selected
            ? const [
                BoxShadow(color: Color(0x140A0C0F), offset: Offset(0, 1), blurRadius: 2),
                BoxShadow(color: Color(0x0F0A0C0F), offset: Offset(0, 2), blurRadius: 8),
              ]
            : null,
      ),
      alignment: Alignment.center,
      child: vertical
          ? Column(mainAxisSize: MainAxisSize.min, spacing: 2, children: [?icon, label])
          : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                if (icon != null) ...[icon, const SizedBox(width: 5)],
                Flexible(child: label),
                if (badge > 0) ...[const SizedBox(width: 6), _Badge(badge)],
              ],
            ),
    );
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      button: true,
      label: [
        s.label,
        if (s.count != null) '${s.count}',
        if (badge > 0) '$badge need attention',
      ].join(', '),
      excludeSemantics: true,
      child: BmsTap(
        style: BmsPressStyle.filter, // filters keep their established press
        onTap: () => onChanged(s.value),
        radius: 11,
        child: pill,
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge(this.count);
  final int count;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Container(
      constraints: const BoxConstraints(minWidth: 18),
      height: 18,
      padding: const EdgeInsets.symmetric(horizontal: 5),
      alignment: Alignment.center,
      decoration: BoxDecoration(color: t.bad, borderRadius: BorderRadius.circular(9)),
      child: Text(
        '$count',
        style: BmsType.caption.copyWith(color: t.onBad, fontSize: 10, fontWeight: FontWeight.w800),
      ),
    );
  }
}

/// Horizontally scrolling filter pills that bleed to the screen edges.
class SmPillRow<T> extends StatelessWidget {
  const SmPillRow({super.key, required this.items, required this.value, required this.onChanged, this.height = 38});
  final List<(T, String, Color?)> items;
  final T value;
  final ValueChanged<T> onChanged;
  final double height;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    // Bleeds 20px past the page padding on both sides (artifact `margin: 0 -20px`).
    return SizedBox(
      height: height,
      child: OverflowBox(
        maxWidth: MediaQuery.sizeOf(context).width,
        child: ListView(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.only(left: 20, right: 12),
          children: [
            for (final (v, label, dot) in items) ...[
              _pill(t, v, label, dot),
              const SizedBox(width: 8),
            ],
          ],
        ),
      ),
    );
  }

  Widget _pill(BmsTokens t, T v, String label, Color? dot) {
    final selected = v == value;
    return Semantics(
      selected: selected,
      button: true,
      label: label,
      excludeSemantics: true,
      child: BmsTap(
        style: BmsPressStyle.filter, // filters keep their established press
        onTap: () => onChanged(v),
        radius: 999,
        color: selected ? t.acc : t.surf,
        border: Border.all(color: selected ? t.acc : t.line),
        padding: const EdgeInsets.symmetric(horizontal: 13),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (dot != null) ...[
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(color: dot, borderRadius: BorderRadius.circular(2)),
              ),
              const SizedBox(width: 6),
            ],
            Text(label, style: BmsType.meta.copyWith(color: selected ? t.onAcc : t.text)),
          ],
        ),
      ),
    );
  }
}

/// Tinted square icon tile (tone pair or explicit colours).
class SmIconTile extends StatelessWidget {
  const SmIconTile({
    super.key,
    required this.icon,
    this.tone = BmsTone.mute,
    this.size = 44,
    this.radius,
    this.iconSize,
    this.stroke = 1.9,
    this.background,
    this.foreground,
  });

  final String icon;
  final BmsTone tone;
  final double size;
  final double? radius;
  final double? iconSize;
  final double stroke;
  final Color? background;
  final Color? foreground;

  @override
  Widget build(BuildContext context) {
    final (bg, fg) = context.bms.tone(tone);
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: background ?? bg,
        borderRadius: BorderRadius.circular(radius ?? (size * 0.32).roundToDouble()),
      ),
      child: BmsIcon(icon, size: iconSize ?? size / 2, color: foreground ?? fg, strokeWidth: stroke),
    );
  }
}

/// Section heading (brief §1): 16px bold title, with an optional muted
/// [note], a [trailing] widget, or a green "View all ›" style link
/// ([actionLabel] + [onAction]). Replaces the old uppercase labels.
class SmSectionLabel extends StatelessWidget {
  const SmSectionLabel(this.label, {super.key, this.note, this.trailing, this.actionLabel, this.onAction});
  final String label;
  final String? note;
  final Widget? trailing;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              label,
              style: BmsType.body.copyWith(color: t.text, fontSize: 16, fontWeight: FontWeight.w700),
            ),
          ),
        ),
        if (note != null)
          Text(
            note!,
            style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
          ),
        if (actionLabel != null) SmLink(actionLabel!, onTap: onAction),
        ?trailing,
      ],
    );
  }
}

/// Green text link with a chevron ("View all ›", "View details ›").
class SmLink extends StatelessWidget {
  const SmLink(this.label, {super.key, this.onTap, this.chevron = true});
  final String label;
  final VoidCallback? onTap;
  final bool chevron;

  @override
  Widget build(BuildContext context) {
    final c = context.bms.accText;
    return Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: BmsTap(
        onTap: onTap,
        radius: 10,
        child: SizedBox(
          height: 32,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: [
                Text(
                  label,
                  style: BmsType.caption.copyWith(color: c, fontSize: 13, fontWeight: FontWeight.w700),
                ),
                if (chevron) BmsIcon(BmsIcons.chevron, size: 14, color: c, strokeWidth: 2.4),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Initials avatar in the artifact palette (`acc` for engineers / you,
/// `surf2` for others).
class SmAvatar extends StatelessWidget {
  const SmAvatar(this.initials, {super.key, this.size = 44, this.accent = false, this.fontSize, this.border});
  final String initials;
  final double size;
  final bool accent;
  final double? fontSize;
  final Color? border;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: accent ? t.acc : t.surf2,
        shape: BoxShape.circle,
        border: border == null ? null : Border.all(color: border!, width: 2),
      ),
      child: Text(
        initials,
        style: BmsType.caption.copyWith(
          color: accent ? t.onAcc : t.text,
          fontSize: fontSize ?? (size * 0.3).roundToDouble(),
          fontWeight: FontWeight.w800,
        ),
      ),
    );
  }
}

/// Segmented progress (`gap 3, height 5/6, radius 3`).
class SmStepBar extends StatelessWidget {
  const SmStepBar({
    super.key,
    required this.total,
    required this.colorAt,
    this.height = 5,
    this.semanticLabel,
  });

  final int total;
  final Color Function(int index) colorAt;
  final double height;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) => Semantics(
    label: semanticLabel,
    child: Row(
      spacing: 3,
      children: [
        for (var i = 0; i < total; i++)
          Expanded(
            child: Container(
              height: height,
              decoration: BoxDecoration(color: colorAt(i), borderRadius: BorderRadius.circular(3)),
            ),
          ),
      ],
    ),
  );
}
