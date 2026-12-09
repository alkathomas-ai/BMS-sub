import 'package:bms_theme/bms_theme.dart';
import 'package:flutter/material.dart';

/// Artifact bottom sheet: `t.surf`, 28px top radius, padding 12 20 30,
/// 40×5 grabber, column gap 14, `t.scrim` barrier (tap closes).
Future<T?> showSmSheet<T>(BuildContext context, {required WidgetBuilder builder, bool dismissible = true}) {
  final t = context.bms;
  return showModalBottomSheet<T>(
    context: context,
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
