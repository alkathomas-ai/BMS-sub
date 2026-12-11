import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../rider_icons.dart';
import '../rider_tokens.dart';
import '../svg_path.dart';
import 'motion.dart';

/// Filled glyph (artifacts draw `bolt` with `fill` instead of stroke).
class RiderFilledIcon extends StatelessWidget {
  const RiderFilledIcon(this.pathData, {super.key, this.size = 16, this.color, this.outline, this.outlineWidth = 0});

  const RiderFilledIcon.bolt({super.key, this.size = 16, this.color, this.outline, this.outlineWidth = 0})
    : pathData = RiderIcons.bolt;

  final String pathData;
  final double size;
  final Color? color;
  final Color? outline;
  final double outlineWidth;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: CustomPaint(
      size: Size.square(size),
      painter: _FilledPainter(
        SvgPathParser.parse(pathData),
        color ?? DefaultTextStyle.of(context).style.color ?? RiderColors.ink,
        outline,
        outlineWidth,
      ),
    ),
  );
}

class _FilledPainter extends CustomPainter {
  _FilledPainter(this.path, this.color, this.outline, this.outlineWidth);
  final Path path;
  final Color color;
  final Color? outline;
  final double outlineWidth;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24);
    if (outline != null && outlineWidth > 0) {
      canvas.drawPath(
        path,
        Paint()
          ..color = outline!
          ..style = PaintingStyle.stroke
          ..strokeWidth = outlineWidth
          ..strokeJoin = StrokeJoin.round,
      );
    }
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_FilledPainter old) => old.path != path || old.color != color || old.outline != outline;
}

/// 44×44 back button (header pattern A).
class RiderBackButton extends StatelessWidget {
  const RiderBackButton({super.key, required this.onTap, this.label = 'Back'});
  final VoidCallback onTap;
  final String label;

  @override
  Widget build(BuildContext context) => RiderSquareButton(icon: RiderIcons.chevronLeft, label: label, onTap: onTap);
}

/// 44×44 rounded icon button on `t.surf` with a hairline border.
class RiderSquareButton extends StatelessWidget {
  const RiderSquareButton({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.size = 44,
    this.radius = 14,
    this.iconSize = 18,
    this.strokeWidth = 2.2,
    this.color,
    this.background,
    this.bordered = true,
  });

  final String icon;
  final String label;
  final VoidCallback? onTap;
  final double size;
  final double radius;
  final double iconSize;
  final double strokeWidth;
  final Color? color;
  final Color? background;
  final bool bordered;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return SizedBox.square(
      dimension: size,
      child: BmsTap(
        onTap: onTap,
        radius: radius,
        color: background ?? t.surf,
        border: bordered ? Border.all(color: t.line) : null,
        semanticLabel: label,
        child: Center(
          child: BmsIcon(icon, size: iconSize, color: color ?? t.text, strokeWidth: strokeWidth),
        ),
      ),
    );
  }
}

/// Uppercase accent kicker (fs 11/600, 0.06em, `t.accText`).
class Kicker extends StatelessWidget {
  const Kicker(this.text, {super.key, this.color});
  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) => Text(
    text.toUpperCase(),
    style: BmsType.overline.copyWith(color: color ?? context.bms.accText, fontWeight: FontWeight.w700),
  );
}

/// Accent pill ("Open now", "Live", "No dues · swaps unlocked").
class RiderPill extends StatelessWidget {
  const RiderPill({
    super.key,
    required this.label,
    this.background,
    this.foreground,
    this.dot = false,
    this.blink = false,
    this.icon,
    this.padding = const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
    this.weight = FontWeight.w700,
  });

  final String label;
  final Color? background;
  final Color? foreground;
  final bool dot;
  final bool blink;
  final String? icon;
  final EdgeInsets padding;
  final FontWeight weight;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final fg = foreground ?? t.accText;
    return Container(
      padding: padding,
      decoration: BoxDecoration(color: background ?? t.chip, borderRadius: BorderRadius.circular(999)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (dot) ...[
            if (blink) BlinkDot(color: fg) else _Dot(color: fg),
            const SizedBox(width: 6),
          ],
          if (icon != null) ...[BmsIcon(icon!, size: 14, color: fg, strokeWidth: 2.2), const SizedBox(width: 6)],
          Text(
            label,
            style: BmsType.caption.copyWith(color: fg, fontWeight: weight),
          ),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot({required this.color});
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    width: 6,
    height: 6,
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

/// One option of a [RiderSegmented] control.
class RiderSegment<T> {
  const RiderSegment(this.value, this.label, {this.icon, this.sub});
  final T value;
  final String label;
  final String? icon;
  final String? sub;
}

/// Segmented radio group in the artifact style: tinted track, selected
/// segment raised on a surface with a soft shadow.
class RiderSegmented<T> extends StatelessWidget {
  const RiderSegmented({
    super.key,
    required this.segments,
    required this.value,
    required this.onChanged,
    this.height = 36,
    this.radius = 14,
    this.innerRadius = 11,
    this.padding = 3,
    this.gap = 2,
    this.track,
    this.selectedColor,
    this.selectedText,
    this.iconSize = 14,
    this.fontSize = 13,
    this.semanticLabel,
    this.shadow = true,
    this.bordered = false,
    this.labelPadding = 0,
    this.flexByLabel = false,
  });

  final List<RiderSegment<T>> segments;
  final T value;
  final ValueChanged<T> onChanged;
  final double height;
  final double radius;
  final double innerRadius;
  final double padding;
  final double gap;
  final Color? track;
  final Color? selectedColor;
  final Color? selectedText;
  final double iconSize;
  final double fontSize;
  final String? semanticLabel;
  final bool shadow;
  final bool bordered;

  /// Horizontal padding inside each segment.
  final double labelPadding;

  /// Size segments by label length instead of equally, so a long label
  /// (e.g. "C2 · 4 ready · your pack") gets room next to a short one.
  final bool flexByLabel;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final selBg = selectedColor ?? t.surf;
    final selFg = selectedText ?? t.text;
    return Semantics(
      label: semanticLabel,
      container: true,
      child: Container(
        padding: EdgeInsets.all(padding),
        decoration: BoxDecoration(
          color: track ?? context.rider.track,
          borderRadius: BorderRadius.circular(radius),
          border: bordered ? Border.all(color: t.line) : null,
        ),
        child: Row(
          children: [
            for (var i = 0; i < segments.length; i++) ...[
              if (i > 0) SizedBox(width: gap),
              Expanded(
                flex: flexByLabel ? segments[i].label.length + 8 : 1,
                child: _segment(context, segments[i], selBg, selFg),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _segment(BuildContext context, RiderSegment<T> s, Color selBg, Color selFg) {
    final t = context.bms;
    final selected = s.value == value;
    final fg = selected ? selFg : t.mute;
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      button: true,
      label: s.sub == null ? s.label : '${s.label}, ${s.sub}',
      excludeSemantics: true,
      child: BmsPressable(
        style: BmsPressStyle.filter, // filters keep their established press
        key: ValueKey(s.value),
        onTap: () => onChanged(s.value),
        child: Container(
          height: height,
          padding: EdgeInsets.symmetric(horizontal: labelPadding),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: selected ? selBg : Colors.transparent,
            borderRadius: BorderRadius.circular(innerRadius),
            boxShadow: selected && shadow
                ? const [
                    BoxShadow(color: Color(0x140A0C0F), offset: Offset(0, 1), blurRadius: 2),
                    BoxShadow(color: Color(0x0F0A0C0F), offset: Offset(0, 2), blurRadius: 8),
                  ]
                : null,
          ),
          child: s.sub == null
              ? Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (s.icon != null) ...[
                      BmsIcon(s.icon!, size: iconSize, color: fg, strokeWidth: 2),
                      const SizedBox(width: 5),
                    ],
                    Flexible(
                      child: Text(
                        s.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: fontSize,
                          fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
                          color: fg,
                        ),
                      ),
                    ),
                  ],
                )
              : Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      s.label,
                      style: TextStyle(
                        fontSize: fontSize,
                        fontWeight: selected ? FontWeight.w800 : FontWeight.w700,
                        color: fg,
                      ),
                    ),
                    Text(
                      s.sub!,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        color: selected ? (selectedText == null ? t.mute : selFg.withValues(alpha: 0.7)) : t.mute,
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

/// Opens a rider bottom sheet (radius 30, `t.sheet`, scrim rgba(5,6,8,.55),
/// 40×5 grab handle).
/// [maxHeightFactor] caps the sheet at that fraction of the screen height;
/// taller content scrolls inside it. [overNavBar] shows it above the tab
/// bar (the builder then only sees providers above the router).
Future<T?> showRiderSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool dismissible = true,
  double? maxHeightFactor,
  bool overNavBar = true,
  bool scrollable = true,
}) {
  // Pushed directly (not via showModalBottomSheet) so the sheet does NOT
  // capture the opener's theme: it follows the app's live theme, so switching
  // Light / Dark / System inside a sheet (Appearance) restyles it at once.
  final navigator = Navigator.of(context, rootNavigator: overNavBar);
  final maxHeight = maxHeightFactor == null ? null : MediaQuery.sizeOf(context).height * maxHeightFactor;
  const radius = BorderRadius.vertical(top: Radius.circular(30));
  return navigator.push<T>(
    ModalBottomSheetRoute<T>(
      // On the root navigator the sheet sits above the tab shell's floating
      // nav bar, so its action buttons are never hidden behind it.
      constraints: maxHeight == null ? null : BoxConstraints(maxHeight: maxHeight),
      isScrollControlled: true,
      useSafeArea: true,
      isDismissible: dismissible,
      enableDrag: dismissible,
      barrierLabel: MaterialLocalizations.of(context).scrimOnTapHint(
        MaterialLocalizations.of(context).bottomSheetLabel,
      ),
      modalBarrierColor: RiderColors.scrim,
      backgroundColor: Colors.transparent,
      elevation: 0,
      shape: const RoundedRectangleBorder(borderRadius: radius),
      clipBehavior: Clip.antiAlias,
      builder: (ctx) {
        // Keyboard when open, otherwise the device's bottom safe area (gesture
        // bar / 3-button nav), plus a little breathing room under the actions.
        final keyboard = MediaQuery.viewInsetsOf(ctx).bottom;
        final safe = MediaQuery.viewPaddingOf(ctx).bottom;
        final body = builder(ctx);
        return AnimatedContainer(
          // Colour follows the live theme; blends with the app's theme change.
          duration: kThemeAnimationDuration,
          decoration: BoxDecoration(color: ctx.rider.sheet, borderRadius: radius),
          padding: EdgeInsets.only(bottom: (keyboard > safe ? keyboard : safe) + 8),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const SizedBox(height: 10),
              const SheetHandle(),
              // Sheets taller than the screen scroll instead of clipping their
              // buttons. Sheets that build their own list pass scrollable: false.
              Flexible(child: scrollable ? SingleChildScrollView(child: body) : body),
            ],
          ),
        );
      },
    ),
  );
}

class SheetHandle extends StatelessWidget {
  const SheetHandle({super.key});
  @override
  Widget build(BuildContext context) => Container(
    width: 40,
    height: 5,
    decoration: BoxDecoration(color: context.bms.surf2, borderRadius: BorderRadius.circular(3)),
  );
}

/// Bordered surface card with the rider defaults (radius 22, `t.surf`, `t.line`).
class RiderCard extends StatelessWidget {
  const RiderCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.radius = 22,
    this.color,
    this.borderColor,
    this.onTap,
    this.shadow = false,
    this.semanticLabel,
    this.dashed = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double radius;
  final Color? color;
  final Color? borderColor;
  final VoidCallback? onTap;
  final bool shadow;
  final String? semanticLabel;
  final bool dashed;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final shadows = shadow ? const [BoxShadow(color: Color(0x0D0A0C0F), offset: Offset(0, 10), blurRadius: 30)] : null;
    if (onTap != null) {
      return BmsTap(
        onTap: onTap,
        radius: radius,
        color: color ?? t.surf,
        border: Border.all(color: borderColor ?? t.line),
        shadow: shadows,
        semanticLabel: semanticLabel,
        padding: padding,
        child: child,
      );
    }
    final box = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? t.surf,
        borderRadius: BorderRadius.circular(radius),
        border: dashed ? null : Border.all(color: borderColor ?? t.line),
        boxShadow: shadows,
      ),
      child: child,
    );
    final content = dashed
        ? CustomPaint(
            foregroundPainter: DashedRRectPainter(color: borderColor ?? t.line, radius: radius),
            child: box,
          )
        : box;
    return semanticLabel == null ? content : Semantics(label: semanticLabel, container: true, child: content);
  }
}

/// Dashed rounded-rect outline (charger slot card, empty bays).
class DashedRRectPainter extends CustomPainter {
  DashedRRectPainter({required this.color, required this.radius, this.strokeWidth = 1, this.dash = 4, this.gap = 4});
  final Color color;
  final double radius;
  final double strokeWidth;
  final double dash;
  final double gap;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(strokeWidth / 2);
    final path = Path()..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius)));
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    for (final m in path.computeMetrics()) {
      var d = 0.0;
      while (d < m.length) {
        canvas.drawPath(m.extractPath(d, d + dash), paint);
        d += dash + gap;
      }
    }
  }

  @override
  bool shouldRepaint(DashedRRectPainter old) => old.color != color || old.radius != radius;
}

/// Thin divider in `t.line`.
class RiderDivider extends StatelessWidget {
  const RiderDivider({super.key, this.dashed = false});
  final bool dashed;

  @override
  Widget build(BuildContext context) {
    final c = context.bms.line;
    if (!dashed) return Container(height: 1, color: c);
    return SizedBox(
      height: 1,
      width: double.infinity,
      child: CustomPaint(painter: _DashPainter(c)),
    );
  }
}

class _DashPainter extends CustomPainter {
  _DashPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = color;
    for (var x = 0.0; x < size.width; x += 6) {
      canvas.drawRect(Rect.fromLTWH(x, 0, 3, 1), p);
    }
  }

  @override
  bool shouldRepaint(_DashPainter old) => old.color != color;
}

/// Section title + optional trailing link.
class SectionHeader extends StatelessWidget {
  const SectionHeader({super.key, required this.title, this.action, this.onAction});
  final String title;
  final String? action;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Row(
      children: [
        Expanded(
          child: Text(title, style: BmsType.subtitle.copyWith(color: t.text)),
        ),
        if (action != null)
          Semantics(
            button: true,
            child: BmsPressable(
              onTap: onAction,
              child: Text(action!, style: BmsType.meta.copyWith(color: t.accText)),
            ),
          ),
      ],
    );
  }
}

/// Text with **bold** spans (`**x**` markers) in `t.text`; the rest uses [style].
class RichCopy extends StatelessWidget {
  const RichCopy(this.text, {super.key, required this.style, this.boldColor, this.textAlign});
  final String text;
  final TextStyle style;
  final Color? boldColor;
  final TextAlign? textAlign;

  @override
  Widget build(BuildContext context) {
    final parts = text.split('**');
    return Text.rich(
      TextSpan(
        children: [
          for (var i = 0; i < parts.length; i++)
            TextSpan(
              text: parts[i],
              style: i.isOdd
                  ? style.copyWith(fontWeight: FontWeight.w800, color: boldColor ?? context.bms.text)
                  : style,
            ),
        ],
      ),
      textAlign: textAlign,
    );
  }
}
