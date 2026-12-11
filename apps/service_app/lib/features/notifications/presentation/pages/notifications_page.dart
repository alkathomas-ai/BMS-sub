import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di.dart';
import '../../../../app/routes.dart';
import '../../../../core/deep_links.dart';
import '../../../../core/format.dart';
import '../../../../core/widgets/widgets.dart';
import '../cubit/notifications_cubit.dart';

/// Icon + tone for a notification row (spec §4.12 table).
(String, BmsTone) notificationLook(AppNotification n) {
  final title = n.title.toLowerCase();
  if (title.contains('overdue') || title.contains('escalat')) return (BmsIcons.arrowUp, BmsTone.bad);
  if (title.contains('can’t fix') || title.contains("can't fix") || title.contains('on hold')) {
    return (BmsIcons.alert, BmsTone.warn);
  }
  if (title.contains('resolved') || title.contains('verify')) return (BmsIcons.shield, BmsTone.ok);
  if (title.contains('declined')) return (BmsIcons.close, BmsTone.warn);
  if (title.contains('accepted') || title.contains('confirmed')) return (BmsIcons.check, BmsTone.info);
  if (title.contains('replied')) return (BmsIcons.msg, BmsTone.info);
  if (title.contains('issue')) return (BmsIcons.temp, BmsTone.bad);
  return (BmsIcons.bell, BmsTone.info);
}

/// SM 10 Notifications (no nav bar).
class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocProvider(create: (_) => NotificationsCubit(di<NotificationRepository>()), child: const _NotificationsView());
}

class _NotificationsView extends StatelessWidget {
  const _NotificationsView();

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return BlocBuilder<NotificationsCubit, NotificationsState>(
      builder: (context, s) {
        final c = context.read<NotificationsCubit>();
        final now = di<Clock>().now();
        final list = s.visible;
        return SvcScreen(
          gap: 14,
          children: [
            SvcHeaderRow(
              onBack: () => context.canPop() ? context.pop() : context.go(Routes.smHome),
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Notifications', style: SvcText.h1(22, t.text)),
                  Text('${s.unread} unread · today', style: SvcText.s(13, color: t.mute)),
                ],
              ),
              trailing: [
                OutlinedButton(
                  key: const Key('mark-all-read'),
                  onPressed: s.unread == 0 ? null : c.markAllRead,
                  style: OutlinedButton.styleFrom(
                    minimumSize: const Size(0, 40),
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    backgroundColor: t.surf,
                    side: BorderSide(color: t.line),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                    foregroundColor: t.text,
                  ),
                  child: Text(
                    'Mark all read',
                    style: SvcText.strong(12, s.unread == 0 ? t.mute : t.text),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final (i, f) in NotificationFilter.values.indexed) ...[
                    if (i > 0) const SizedBox(width: 8),
                    SvcChoicePill(label: f.label, selected: s.filter == f, onTap: () => c.setFilter(f)),
                  ],
                ],
              ),
            ),
            SvcAsync(
              status: s.status,
              error: s.error,
              onRetry: c.retry,
              builder: (_) => list.isEmpty
                  ? BmsEmptyState(
                      title: s.filter == NotificationFilter.all
                          ? 'You’re all caught up'
                          : 'Nothing in ${s.filter.label}',
                      message: 'New notifications show up here.',
                      icon: BmsIcons.bell,
                      tone: BmsTone.mute,
                    )
                  : BmsCard(
                      radius: 22,
                      padding: EdgeInsets.zero,
                      child: Column(
                        children: [
                          for (final (i, n) in list.indexed)
                            _Row(
                              notification: n,
                              now: now,
                              last: i == list.length - 1,
                              onTap: () {
                                c.markRead(n.id).ignore();
                                final route = appRouteFor(n.deepLink, UserRole.serviceManager);
                                if (route != null) context.push(route).ignore();
                              },
                            ),
                        ],
                      ),
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.notification, required this.now, required this.last, required this.onTap});
  final AppNotification notification;
  final DateTime now;
  final bool last;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final n = notification;
    final (icon, tone) = notificationLook(n);
    return Semantics(
      button: true,
      label: '${n.read ? '' : 'Unread. '}${n.title}',
      excludeSemantics: true,
      child: BmsPressable(
        pressedScale: 0.98,
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 13),
          decoration: BoxDecoration(
            border: last ? null : Border(bottom: BorderSide(color: t.line)),
          ),
          child: Row(
            children: [
              BmsIconTile(icon: icon, tone: tone, size: 40, radius: 13, iconSize: 19),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      n.title,
                      style: SvcText.s(14, color: t.text, weight: n.read ? FontWeight.w600 : FontWeight.w800),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      n.body,
                      style: SvcText.s(12, color: t.mute),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(SvcFormat.clockOrDay(n.createdAt, now), style: SvcText.s(11, color: t.mute)),
                  const SizedBox(height: 6),
                  SvcDot(color: n.read ? Colors.transparent : t.accText),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
