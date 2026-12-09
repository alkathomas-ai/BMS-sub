import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/icons.dart';
import '../../../../core/ui/photo_thumb.dart';
import '../../../../core/ui/sm_controls.dart';

/// Icon for a system message, from its wording.
String systemIcon(String text) {
  final t = text.toLowerCase();
  if (t.contains('reported')) return BmsIcons.lock;
  if (t.contains('created')) return BmsIcons.wo;
  if (t.contains('assigned')) return BmsIcons.user;
  if (t.contains('open')) return BmsIcons.latch;
  if (t.contains('closed')) return BmsIcons.shield;
  if (t.contains('resolved')) return BmsIcons.wrench;
  if (t.contains('returned')) return BmsIcons.cycle;
  return BmsIcons.bell;
}

class SystemPill extends StatelessWidget {
  const SystemPill({super.key, required this.message});
  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Center(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(color: t.surf2, borderRadius: BorderRadius.circular(999)),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 6,
          children: [
            BmsIcon(systemIcon(message.text), size: 12, color: t.mute, strokeWidth: 2.4),
            Flexible(
              child: Text(
                '${message.text} · ${BmsFormat.hm(message.sentAt)}',
                textAlign: TextAlign.center,
                style: BmsType.caption.copyWith(fontSize: 11, color: t.mute, fontWeight: FontWeight.w700),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Someone else's message (left).
class TheirBubble extends StatelessWidget {
  const TheirBubble({super.key, required this.message, required this.initials, required this.accent});
  final ChatMessage message;
  final String initials;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Align(
      alignment: Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: 0.86,
        alignment: Alignment.centerLeft,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: 8,
          children: [
            SmAvatar(initials, size: 28, accent: accent, fontSize: 10),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Text(
                    '${message.senderName ?? ''} · ${BmsFormat.hm(message.sentAt)}',
                    style: BmsType.caption.copyWith(fontSize: 11, color: t.mute, fontWeight: FontWeight.w700),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: t.surf,
                      border: Border.all(color: t.line),
                      borderRadius: const BorderRadius.only(
                        topLeft: Radius.circular(16),
                        topRight: Radius.circular(16),
                        bottomRight: Radius.circular(16),
                        bottomLeft: Radius.circular(4),
                      ),
                    ),
                    child: _Content(message: message, color: t.text),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// My message (right, lime) with a receipt line.
class MyBubble extends StatelessWidget {
  const MyBubble({super.key, required this.message});
  final ChatMessage message;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final read = message.receipt == MessageReceipt.read;
    return Align(
      alignment: Alignment.centerRight,
      child: FractionallySizedBox(
        widthFactor: 0.8,
        alignment: Alignment.centerRight,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          spacing: 4,
          children: [
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
              decoration: BoxDecoration(
                color: t.acc,
                borderRadius: const BorderRadius.only(
                  topLeft: Radius.circular(16),
                  topRight: Radius.circular(16),
                  bottomLeft: Radius.circular(16),
                  bottomRight: Radius.circular(4),
                ),
              ),
              child: _Content(message: message, color: t.onAcc),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              spacing: 4,
              children: [
                Text(BmsFormat.hm(message.sentAt), style: BmsType.caption.copyWith(fontSize: 11, color: t.mute)),
                BmsIcon(SmIcons.doubleTick, size: 14, color: read ? t.info : t.mute, strokeWidth: 2.2),
                Text(
                  read ? 'Read' : (message.receipt == MessageReceipt.delivered ? 'Delivered' : 'Sent'),
                  style: BmsType.caption.copyWith(fontSize: 11, color: t.mute),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Content extends StatelessWidget {
  const _Content({required this.message, required this.color});
  final ChatMessage message;
  final Color color;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    spacing: 8,
    children: [
      if (message.text.isNotEmpty) Text(message.text, style: BmsType.bodySm.copyWith(color: color, height: 1.4)),
      if (message.photo != null) SmPhotoThumb(label: 'Photo ${message.photo}'),
    ],
  );
}
