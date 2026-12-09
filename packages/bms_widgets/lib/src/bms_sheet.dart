import 'package:bms_theme/bms_theme.dart';
import 'package:flutter/material.dart';

import 'bms_button.dart';

/// Shows a BMS bottom sheet (28px top radius, grabber, `t.bg`).
Future<T?> showBmsSheet<T>(BuildContext context, {required WidgetBuilder builder, bool scrollable = true}) {
  final t = context.bms;
  return showModalBottomSheet<T>(
    context: context,
    isScrollControlled: scrollable,
    useSafeArea: true,
    backgroundColor: t.bg,
    barrierColor: t.scrim,
    builder: (ctx) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(ctx).bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 10),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(color: t.line2, borderRadius: BorderRadius.circular(2)),
          ),
          Flexible(child: builder(ctx)),
        ],
      ),
    ),
  );
}

/// Confirmation dialog. Returns true when confirmed.
Future<bool> showBmsConfirm(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Confirm',
  String cancelLabel = 'Cancel',
  bool destructive = false,
}) async {
  final res = await showDialog<bool>(
    context: context,
    barrierColor: context.bms.scrim,
    builder: (ctx) => AlertDialog(
      title: Text(title),
      content: Text(message),
      actionsPadding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
      actions: [
        Row(
          children: [
            Expanded(
              child: BmsButton.secondary(label: cancelLabel, height: 48, onPressed: () => Navigator.pop(ctx, false)),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: BmsButton(
                label: confirmLabel,
                height: 48,
                variant: destructive ? BmsButtonVariant.danger : BmsButtonVariant.primary,
                onPressed: () => Navigator.pop(ctx, true),
              ),
            ),
          ],
        ),
      ],
    ),
  );
  return res ?? false;
}

/// Floating toast-style feedback.
void showBmsToast(BuildContext context, String message) {
  ScaffoldMessenger.maybeOf(context)
    ?..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message), duration: const Duration(seconds: 3)));
}
