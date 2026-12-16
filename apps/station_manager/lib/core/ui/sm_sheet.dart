import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

/// Artifact bottom sheet: `t.surf`, 28px top radius, padding 12 20 30,
/// 40×5 grabber, column gap 14, `t.scrim` barrier (tap closes).
Future<T?> showSmSheet<T>(BuildContext context, {required WidgetBuilder builder, bool dismissible = true}) {
  final t = context.bms;
  return showModalBottomSheet<T>(
    context: context,
    // Above the tab shell, so the floating nav bar never covers the sheet.
    useRootNavigator: true,
    isScrollControlled: true,
    useSafeArea: true,
    isDismissible: dismissible,
    enableDrag: dismissible,
    backgroundColor: t.surf,
    barrierColor: t.scrim,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (ctx) => SmSheetBody(child: builder(ctx)),
  );
}

class SmSheetBody extends StatelessWidget {
  const SmSheetBody({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 5,
                decoration: BoxDecoration(color: t.surf2, borderRadius: BorderRadius.circular(3)),
              ),
            ),
            child,
          ],
        ),
      ),
    );
  }
}

/// Sheet title (19px bold) with optional muted subline and leading tile.
class SmSheetTitle extends StatelessWidget {
  const SmSheetTitle({super.key, required this.title, this.subtitle, this.leading, this.trailing});
  final String title;
  final String? subtitle;
  final Widget? leading;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Row(
      children: [
        if (leading != null) ...[leading!, const SizedBox(width: 12)],
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Text(title, style: BmsType.headline.copyWith(color: t.text, fontSize: 19, letterSpacing: 0)),
              if (subtitle != null)
                Text(
                  subtitle!,
                  style: BmsType.meta.copyWith(color: t.mute, fontWeight: FontWeight.w500),
                ),
            ],
          ),
        ),
        ?trailing,
      ],
    );
  }
}

/// Redesign sheet header (brief §2.5): 20px bold title, 13px muted subtitle
/// and a 40×40 ✕ button that closes the sheet.
class SmSheetHeader extends StatelessWidget {
  const SmSheetHeader({super.key, required this.title, this.subtitle, this.onClose});
  final String title;
  final String? subtitle;

  /// Defaults to popping the sheet.
  final VoidCallback? onClose;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 2,
            children: [
              Semantics(
                header: true,
                child: Text(
                  title,
                  style: BmsType.headline.copyWith(color: t.text, fontSize: 20, letterSpacing: 0),
                ),
              ),
              if (subtitle != null) Text(subtitle!, style: BmsType.meta.copyWith(color: t.mute, fontSize: 13)),
            ],
          ),
        ),
        Semantics(
          button: true,
          label: 'Close',
          excludeSemantics: true,
          child: BmsTap(
            onTap: onClose ?? () => Navigator.of(context).maybePop(),
            radius: 12,
            color: t.bg,
            child: SizedBox.square(
              dimension: 40,
              child: Center(child: BmsIcon(BmsIcons.close, size: 18, color: t.text, strokeWidth: 2.4)),
            ),
          ),
        ),
      ],
    );
  }
}

/// A row in a "⋯ More options" sheet: icon tile, label, optional sub, and a
/// chevron. [danger] draws it in the fault red.
class SmSheetAction extends StatelessWidget {
  const SmSheetAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.sub,
    this.danger = false,
    this.enabled = true,
  });

  final String icon;
  final String label;
  final String? sub;
  final VoidCallback onTap;
  final bool danger;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final fg = danger ? t.bad : t.text;
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: Semantics(
        button: true,
        enabled: enabled,
        label: sub == null ? label : '$label. $sub',
        excludeSemantics: true,
        child: BmsTap(
          onTap: enabled ? onTap : null,
          radius: 16,
          color: t.bg,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          child: Row(
            spacing: 12,
            children: [
              Container(
                width: 38,
                height: 38,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: danger ? t.badBg : t.surf,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: BmsIcon(icon, size: 18, color: fg, strokeWidth: 2),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 1,
                  children: [
                    Text(
                      label,
                      style: BmsType.bodySm.copyWith(color: fg, fontWeight: FontWeight.w700),
                    ),
                    if (sub != null) Text(sub!, style: BmsType.caption.copyWith(color: t.mute, fontSize: 12)),
                  ],
                ),
              ),
              BmsIcon(BmsIcons.chevron, size: 16, color: t.mute, strokeWidth: 2.2),
            ],
          ),
        ),
      ),
    );
  }
}
