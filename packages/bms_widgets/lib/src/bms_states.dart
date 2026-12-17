import 'package:bms_theme/bms_theme.dart';
import 'package:flutter/material.dart';

import 'bms_button.dart';
import 'bms_chip.dart';
import 'bms_icon.dart';
import 'bms_icons.dart';
import 'bms_pressable.dart';

/// Centered empty state with tone icon tile, title, message and optional action.
class BmsEmptyState extends StatelessWidget {
  const BmsEmptyState({
    super.key,
    required this.title,
    this.message,
    this.icon = BmsIcons.check,
    this.tone = BmsTone.ok,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String? message;
  final String icon;
  final BmsTone tone;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 12),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          BmsIconTile(icon: icon, tone: tone, size: 56),
          const SizedBox(height: 14),
          Text(
            title,
            style: BmsType.subtitle.copyWith(color: t.text),
            textAlign: TextAlign.center,
          ),
          if (message != null) ...[
            const SizedBox(height: 6),
            Text(
              message!,
              style: BmsType.bodySm.copyWith(color: t.mute),
              textAlign: TextAlign.center,
            ),
          ],
          if (actionLabel != null) ...[
            const SizedBox(height: 18),
            BmsButton.secondary(label: actionLabel!, onPressed: onAction, expand: false, height: 48),
          ],
        ],
      ),
    );
  }
}

/// Error state with retry.
class BmsErrorState extends StatelessWidget {
  const BmsErrorState({super.key, required this.message, this.onRetry, this.title = 'Couldn’t load this'});
  final String title;
  final String message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) => BmsEmptyState(
    title: title,
    message: message,
    icon: BmsIcons.alert,
    tone: BmsTone.bad,
    actionLabel: onRetry == null ? null : 'Try again',
    onAction: onRetry,
  );
}

/// Skeleton block with a soft pulse, used for loading placeholders.
class BmsSkeleton extends StatefulWidget {
  const BmsSkeleton({super.key, this.height = 16, this.width, this.radius = 12});
  final double height;
  final double? width;
  final double radius;

  @override
  State<BmsSkeleton> createState() => _BmsSkeletonState();
}

class _BmsSkeletonState extends State<BmsSkeleton> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1200))
    ..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return FadeTransition(
      opacity: Tween(begin: 0.45, end: 1.0).animate(_c),
      child: Container(
        height: widget.height,
        width: widget.width,
        decoration: BoxDecoration(color: t.surf2, borderRadius: BorderRadius.circular(widget.radius)),
      ),
    );
  }
}

/// A list-shaped loading placeholder.
class BmsLoadingList extends StatelessWidget {
  const BmsLoadingList({super.key, this.count = 4, this.itemHeight = 92});
  final int count;
  final double itemHeight;

  @override
  Widget build(BuildContext context) => Semantics(
    label: 'Loading',
    child: Column(
      children: [
        for (var i = 0; i < count; i++) ...[
          if (i > 0) const SizedBox(height: 10),
          BmsSkeleton(height: itemHeight, radius: 22),
        ],
      ],
    ),
  );
}

/// Inline banner (offline, info, warnings).
class BmsBanner extends StatelessWidget {
  const BmsBanner({
    super.key,
    required this.title,
    this.message,
    this.tone = BmsTone.info,
    this.icon,
    this.onTap,
    this.trailing,
  });

  const BmsBanner.offline({super.key, this.message = 'Showing saved data. Changes will sync when you’re back online.'})
    : title = 'You’re offline',
      tone = BmsTone.warn,
      icon = BmsIcons.signal,
      onTap = null,
      trailing = null;

  final String title;
  final String? message;
  final BmsTone tone;
  final String? icon;
  final VoidCallback? onTap;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final (bg, fg) = t.tone(tone);
    return Material(
      color: bg,
      borderRadius: BorderRadius.circular(18),
      child: BmsPressable(
        enabled: onTap != null,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(18),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Row(
              children: [
                if (icon != null) ...[BmsIcon(icon!, size: 20, color: fg, strokeWidth: 2.2), const SizedBox(width: 12)],
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        title,
                        style: BmsType.body.copyWith(color: t.text, fontWeight: FontWeight.w700),
                      ),
                      if (message != null)
                        Text(
                          message!,
                          style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
                        ),
                    ],
                  ),
                ),
                if (trailing != null)
                  trailing!
                else if (onTap != null)
                  BmsIcon(BmsIcons.chevron, size: 18, color: t.mute),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
