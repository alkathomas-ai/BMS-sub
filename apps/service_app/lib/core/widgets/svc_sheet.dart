import 'package:bms_theme/bms_theme.dart';
import 'package:flutter/material.dart';

import 'svc_screen.dart';

/// Bottom sheet per spec §3: scrim `t.scrim`, `t.surf`, radius 28 top,
/// padding `12 20 34`, 40×5 grabber, title 19 strong, subtitle 13 mute.
Future<T?> showSvcSheet<T>(BuildContext context, {required WidgetBuilder builder}) {
  final t = context.bms;
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: t.surf,
    barrierColor: t.scrim,
    useRootNavigator: true,
    shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(28))),
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 34),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 5,
                decoration: BoxDecoration(color: ctx.bms.surf2, borderRadius: BorderRadius.circular(3)),
              ),
            ),
            const SizedBox(height: 12),
            builder(ctx),
          ],
        ),
      ),
    ),
  );
}

/// Sheet content column: title, optional subtitle, children with a gap.
class SvcSheetBody extends StatelessWidget {
  const SvcSheetBody({super.key, required this.title, this.subtitle, required this.children, this.gap = 12});
  final String title;
  final String? subtitle;
  final List<Widget> children;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(title, style: SvcText.strong(19, t.text)),
        if (subtitle != null) ...[
          const SizedBox(height: 4),
          Text(subtitle!, style: SvcText.s(13, color: t.mute, height: 1.4)),
        ],
        for (final c in children) ...[SizedBox(height: gap), c],
      ],
    );
  }
}

/// Destructive confirm button used inside sheets (height 52, r16, `t.bad`).
class SvcDangerButton extends StatelessWidget {
  const SvcDangerButton({super.key, required this.label, this.onPressed});
  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final enabled = onPressed != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      excludeSemantics: true,
      child: Material(
        color: enabled ? t.bad : t.surf2,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onPressed,
          child: SizedBox(
            height: 52,
            child: Center(child: Text(label, style: SvcText.strong(15, enabled ? t.onBad : t.mute))),
          ),
        ),
      ),
    );
  }
}
