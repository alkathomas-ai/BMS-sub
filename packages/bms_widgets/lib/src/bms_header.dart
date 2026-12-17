import 'package:bms_theme/bms_theme.dart';
import 'package:flutter/material.dart';

import 'bms_button.dart';
import 'bms_icons.dart';
import 'bms_pressable.dart';

/// In-page header used by detail screens: 44px back button, title + optional
/// eyebrow/subtitle, trailing actions.
class BmsPageHeader extends StatelessWidget {
  const BmsPageHeader({
    super.key,
    required this.title,
    this.eyebrow,
    this.subtitle,
    this.onBack,
    this.actions = const [],
    this.showBack = true,
  });

  final String title;
  final String? eyebrow;
  final String? subtitle;
  final VoidCallback? onBack;
  final List<Widget> actions;
  final bool showBack;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Row(
      children: [
        if (showBack) ...[
          BmsIconButton(
            icon: BmsIcons.back,
            semanticLabel: 'Back',
            onPressed: onBack ?? () => Navigator.of(context).maybePop(),
          ),
          const SizedBox(width: 12),
        ],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (eyebrow != null) Text(eyebrow!.toUpperCase(), style: BmsType.overline.copyWith(color: t.accText)),
              Text(
                title,
                style: BmsType.headline.copyWith(color: t.text, fontSize: 20),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                semanticsLabel: title,
              ),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
                ),
            ],
          ),
        ),
        for (final a in actions) ...[const SizedBox(width: 8), a],
      ],
    );
  }
}

/// Greeting header used on tab roots: avatar, "Good morning / Name", bell.
class BmsGreetingHeader extends StatelessWidget {
  const BmsGreetingHeader({
    super.key,
    required this.greeting,
    required this.name,
    required this.avatar,
    this.trailing = const [],
  });

  final String greeting;
  final String name;
  final Widget avatar;
  final List<Widget> trailing;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Row(
      children: [
        avatar,
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                greeting,
                style: BmsType.meta.copyWith(color: t.mute, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 2),
              Text(name, style: BmsType.subtitle.copyWith(color: t.text, fontSize: 17)),
            ],
          ),
        ),
        for (final w in trailing) ...[const SizedBox(width: 8), w],
      ],
    );
  }
}

/// Uppercase accent eyebrow with optional trailing meta text / action.
class BmsSectionLabel extends StatelessWidget {
  const BmsSectionLabel(this.label, {super.key, this.trailing, this.onTrailingTap});
  final String label;
  final String? trailing;
  final VoidCallback? onTrailingTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Row(
      children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              label.toUpperCase(),
              style: BmsType.overline.copyWith(color: t.accText, fontWeight: FontWeight.w600),
            ),
          ),
        ),
        if (trailing != null)
          onTrailingTap == null
              ? Text(
                  trailing!,
                  style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
                )
              : BmsPressable(
                  enabled: onTrailingTap != null,
                  child: InkWell(
                    onTap: onTrailingTap,
                    borderRadius: BorderRadius.circular(8),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
                      child: Text(
                        trailing!,
                        style: BmsType.caption.copyWith(color: t.accText, fontWeight: FontWeight.w700),
                      ),
                    ),
                  ),
                ),
      ],
    );
  }
}
