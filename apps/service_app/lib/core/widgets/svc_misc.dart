import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../svc_icons.dart';
import '../ui_feedback.dart';
import 'svc_screen.dart';

/// Initials avatar with an optional status ring (spec §3 "Avatar").
class SvcAvatar extends StatelessWidget {
  const SvcAvatar({
    super.key,
    required this.initials,
    this.size = 44,
    this.highlighted = false,
    this.ring,
    this.background,
    this.foreground,
    this.fontSize,
  });

  final String initials;
  final double size;
  final bool highlighted;

  /// Ring colour (2.5px border, 3px gap) — engineer status.
  final Color? ring;
  final Color? background;
  final Color? foreground;
  final double? fontSize;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final bg = background ?? (highlighted ? t.acc : t.surf2);
    final fg = foreground ?? (highlighted ? t.onAcc : t.text);
    final inner = Container(
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      alignment: Alignment.center,
      child: Text(
        initials,
        style: SvcText.strong(fontSize ?? (size * 0.32).clamp(10, 19).toDouble(), fg),
      ),
    );
    return SizedBox.square(
      dimension: size,
      child: ring == null
          ? inner
          : Container(
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: ring!, width: 2.5),
              ),
              child: inner,
            ),
    );
  }
}

/// Small, compact secondary button (height 44, r14, `t.surf2`, 14/700).
class SvcSoftButton extends StatelessWidget {
  const SvcSoftButton({
    super.key,
    required this.label,
    this.icon,
    this.onPressed,
    this.height = 44,
    this.color,
    this.background,
    this.radius = 14,
    this.bordered = false,
    this.fontSize = 14,
    this.iconColor,
  });

  final String label;
  final String? icon;
  final VoidCallback? onPressed;
  final double height;
  final Color? color;
  final Color? background;
  final double radius;
  final bool bordered;
  final double fontSize;
  final Color? iconColor;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final fg = color ?? t.text;
    return Semantics(
      button: true,
      enabled: onPressed != null,
      label: label,
      excludeSemantics: true,
      child: Opacity(
        opacity: onPressed == null ? 0.5 : 1,
        child: Material(
          color: background ?? t.surf2,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(radius),
            side: bordered ? BorderSide(color: t.line) : BorderSide.none,
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(radius),
            onTap: onPressed,
            child: SizedBox(
              height: height,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                // min: usable inside an unbounded Row; tight parents still stretch it.
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    if (icon != null) ...[
                      BmsIcon(icon!, size: 17, color: iconColor ?? fg, strokeWidth: 2),
                      const SizedBox(width: 8),
                    ],
                    Flexible(
                      child: Text(label, style: SvcText.strong(fontSize, fg), overflow: TextOverflow.ellipsis),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Column button (icon over label), height 60 — WO detail bottom bars.
class SvcColumnButton extends StatelessWidget {
  const SvcColumnButton({
    super.key,
    required this.label,
    required this.icon,
    this.onPressed,
    this.color,
    this.primary = false,
  });
  final String label;
  final String icon;
  final VoidCallback? onPressed;
  final Color? color;
  final bool primary;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final enabled = onPressed != null;
    final fg = primary ? (enabled ? t.onAcc : t.mute) : (color ?? t.text);
    final bg = primary ? (enabled ? t.acc : t.surf2) : t.surf;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      child: Opacity(
        opacity: enabled || primary ? 1 : 0.45,
        child: Material(
          color: bg,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: primary ? BorderSide.none : BorderSide(color: t.line),
          ),
          child: InkWell(
            borderRadius: BorderRadius.circular(16),
            onTap: onPressed,
            child: Container(
              constraints: const BoxConstraints(minHeight: 60),
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  BmsIcon(icon, size: 20, color: fg, strokeWidth: 2),
                  const SizedBox(height: 4),
                  Text(
                    label,
                    style: SvcText.strong(12, fg),
                    textAlign: TextAlign.center,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Disabled-style primary (`t.surf2` bg, `t.mute` text) used for "Tick all 4 checks to close".
class SvcDisabledButton extends StatelessWidget {
  const SvcDisabledButton({super.key, required this.label, this.height = 54});
  final String label;
  final double height;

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
        decoration: BoxDecoration(color: t.surf2, borderRadius: BorderRadius.circular(16)),
        child: Text(label, style: SvcText.strong(14, t.mute)),
      ),
    );
  }
}

/// Fact tile: padding 12, r18, label 11 mute, value 14 strong.
class SvcFactTile extends StatelessWidget {
  const SvcFactTile({super.key, required this.label, required this.value, this.valueColor});
  final String label;
  final String value;
  final Color? valueColor;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: t.surf,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: t.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: SvcText.s(11, color: t.mute)),
          const SizedBox(height: 4),
          Text(value, style: SvcText.strong(14, valueColor ?? t.text), maxLines: 2, overflow: TextOverflow.ellipsis),
        ],
      ),
    );
  }
}

/// Two-up grid helper.
class SvcGrid extends StatelessWidget {
  const SvcGrid({super.key, required this.children, this.columns = 2, this.gap = 10});
  final List<Widget> children;
  final int columns;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += columns) {
      if (i > 0) rows.add(SizedBox(height: gap));
      rows.add(
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var j = 0; j < columns; j++) ...[
                if (j > 0) SizedBox(width: gap),
                Expanded(child: i + j < children.length ? children[i + j] : const SizedBox.shrink()),
              ],
            ],
          ),
        ),
      );
    }
    return Column(mainAxisSize: MainAxisSize.min, children: rows);
  }
}

/// Key/value row with a top hairline (13px, mute label / strong value).
class SvcKvRow extends StatelessWidget {
  const SvcKvRow({
    super.key,
    required this.label,
    required this.value,
    this.icon,
    this.iconColor,
    this.valueColor,
    this.divider = true,
  });
  final String label;
  final String value;
  final String? icon;
  final Color? iconColor;
  final Color? valueColor;
  final bool divider;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: divider ? Border(top: BorderSide(color: t.line)) : null,
      ),
      child: Row(
        children: [
          if (icon != null) ...[BmsIcon(icon!, size: 16, color: iconColor ?? t.mute), const SizedBox(width: 8)],
          Expanded(
            child: Text(label, style: SvcText.s(13, color: t.mute)),
          ),
          const SizedBox(width: 12),
          Flexible(
            child: Text(value, textAlign: TextAlign.end, style: SvcText.strong(13, valueColor ?? t.text)),
          ),
        ],
      ),
    );
  }
}

/// Rotating 3/4 arc spinner (artifacts' `spin`).
class SvcSpinner extends StatefulWidget {
  const SvcSpinner({super.key, this.size = 16, this.color});
  final double size;
  final Color? color;

  @override
  State<SvcSpinner> createState() => _SvcSpinnerState();
}

class _SvcSpinnerState extends State<SvcSpinner> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 900));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduce = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    if (reduce || !TickerMode.of(context)) {
      _c.stop();
    } else if (!_c.isAnimating) {
      _c.repeat();
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => RotationTransition(
    turns: _c,
    child: BmsIcon(SvcIcons.spinner, size: widget.size, color: widget.color ?? context.bms.accText, strokeWidth: 2.6),
  );
}

/// Photo placeholder tile (dashed-look border, camera icon + label).
class SvcPhotoTile extends StatelessWidget {
  const SvcPhotoTile({super.key, required this.label, this.icon = BmsIcons.camera, this.filled = false, this.onTap});
  final String label;
  final String icon;
  final bool filled;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return AspectRatio(
      aspectRatio: 1,
      child: Material(
        color: filled ? t.surf2 : (onTap != null ? t.surf : t.surf2),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: filled ? Colors.transparent : t.line2),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              BmsIcon(icon, size: 20, color: onTap != null ? t.accText : t.mute),
              const SizedBox(height: 4),
              Text(
                label,
                style: SvcText.s(10, color: onTap != null ? t.accText : t.mute, weight: FontWeight.w600),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Tinted status strip: 36px icon tile + title + sub (spec §3 "Toast/status strip").
class SvcStatusStrip extends StatelessWidget {
  const SvcStatusStrip({
    super.key,
    required this.title,
    this.subtitle,
    required this.icon,
    required this.tone,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final String icon;
  final BmsTone tone;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final (bg, fg) = t.tone(tone);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(18)),
      child: Row(
        children: [
          BmsIconTile(icon: icon, size: 36, radius: 12, iconSize: 18, background: t.surf, foreground: fg),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: SvcText.strong(14, t.text)),
                if (subtitle != null) Text(subtitle!, style: SvcText.s(12, color: t.mute)),
              ],
            ),
          ),
          ?trailing,
        ],
      ),
    );
  }
}

/// Loading / error-with-retry / content switch for stream-backed screens.
class SvcAsync extends StatelessWidget {
  const SvcAsync({super.key, required this.status, required this.builder, this.error, this.onRetry, this.loading});
  final LoadStatus status;
  final String? error;
  final VoidCallback? onRetry;
  final WidgetBuilder builder;
  final Widget? loading;

  @override
  Widget build(BuildContext context) => switch (status) {
    LoadStatus.loading => loading ?? const BmsLoadingList(count: 3),
    LoadStatus.error => BmsErrorState(message: error ?? 'Something went wrong.', onRetry: onRetry),
    LoadStatus.ready => builder(context),
  };
}

/// Full-screen loading / error page for detail routes.
class SvcStatusPage extends StatelessWidget {
  const SvcStatusPage({super.key, required this.status, this.error, this.onRetry, this.notFound = false});
  final LoadStatus status;
  final String? error;
  final VoidCallback? onRetry;
  final bool notFound;

  @override
  Widget build(BuildContext context) => SvcScreen(
    children: [
      const SvcHeaderRow(title: SizedBox.shrink()),
      if (notFound)
        const BmsEmptyState(
          title: 'Not available',
          message: 'This item no longer exists or isn’t visible to you.',
          icon: BmsIcons.alert,
          tone: BmsTone.mute,
        )
      else if (status == LoadStatus.error)
        BmsErrorState(message: error ?? 'Something went wrong.', onRetry: onRetry)
      else
        const BmsLoadingList(count: 4),
    ],
  );
}
