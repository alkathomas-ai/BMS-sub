import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/tone.dart';
import '../../../../core/ui/sm_controls.dart';
import '../../domain/notification_display.dart';

/// One inbox row. [compact] is the Account variant (36px tile, relative time
/// in the subline, no time column).
class NotificationRow extends StatelessWidget {
  const NotificationRow({
    super.key,
    required this.item,
    required this.now,
    required this.onTap,
    this.compact = false,
    this.last = false,
  });

  final AppNotification item;
  final DateTime now;
  final VoidCallback onTap;
  final bool compact;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final unread = !item.read;
    final dot = Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(color: unread ? t.accText : Colors.transparent, shape: BoxShape.circle),
    );
    final sub = compact ? '${BmsFormat.ago(item.createdAt, now)} · ${item.body}' : item.body;
    return Semantics(
      button: true,
      label: '${unread ? 'Unread. ' : ''}${item.title}. $sub',
      excludeSemantics: true,
      // Rows are plain links in the design, so they take the standard 0.965
      // press (0.98 is only for cards with a full-surface overlay link).
      child: BmsPressable(
        onTap: onTap,
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 14, vertical: compact ? 12 : 13),
          decoration: BoxDecoration(
            border: last ? null : Border(bottom: BorderSide(color: t.line)),
          ),
          child: Row(
            spacing: 12,
            children: [
              SmIconTile(
                icon: notificationIcon(item),
                tone: toneOf(item.tone),
                size: compact ? 36 : 40,
                radius: compact ? 12 : 13,
                iconSize: compact ? 17 : 19,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      item.title,
                      style: BmsType.bodySm.copyWith(
                        color: t.text,
                        fontWeight: unread
                            ? (compact ? FontWeight.w700 : FontWeight.w800)
                            : (compact ? FontWeight.w500 : FontWeight.w600),
                      ),
                    ),
                    Text(
                      sub,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              if (compact)
                dot
              else
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  spacing: 6,
                  children: [
                    Text(
                      BmsFormat.hm(item.createdAt),
                      style: BmsType.caption.copyWith(color: t.mute, fontSize: 11, fontWeight: FontWeight.w500),
                    ),
                    dot,
                  ],
                ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Opens a notification's target and marks it read.
typedef NotificationOpener = void Function(AppNotification n);

/// Card listing notification rows (clips the row hairlines).
class NotificationList extends StatelessWidget {
  const NotificationList({
    super.key,
    required this.items,
    required this.now,
    required this.onOpen,
    this.compact = false,
  });
  final List<AppNotification> items;
  final DateTime now;
  final NotificationOpener onOpen;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Container(
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        color: t.surf,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: t.line),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: items.isEmpty
            ? const _Empty()
            : Column(
                children: [
                  for (var i = 0; i < items.length; i++)
                    NotificationRow(
                      item: items[i],
                      now: now,
                      compact: compact,
                      last: i == items.length - 1,
                      onTap: () => onOpen(items[i]),
                    ),
                ],
              ),
      ),
    );
  }
}

class _Empty extends StatelessWidget {
  const _Empty();

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 16),
      child: Column(
        spacing: 8,
        children: [
          BmsIcon(BmsIcons.bell, size: 26, color: t.mute, strokeWidth: 1.9),
          Text('Nothing here yet', style: BmsType.bodySm.copyWith(color: t.mute)),
        ],
      ),
    );
  }
}
