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
import '../../../../core/tone.dart';
import '../../../../core/widgets/widgets.dart';
import '../cubit/notifications_cubit.dart';

/// Icon + tone for a notification row. Icons follow the Station app's
/// inbox (by kind, then wording); the tone comes from the notification.
(String, BmsTone) notificationLook(AppNotification n) {
  final t = n.title.toLowerCase();
  final icon = switch (n.kind) {
    NotificationKind.workOrder =>
      t.contains('confirm') || t.contains('closed') || t.contains('fixed')
          ? BmsIcons.shield
          : t.contains('resolved') || t.contains('repair done') || t.contains('verify')
          ? BmsIcons.check
          : t.contains('on site')
          ? BmsIcons.pin
          : t.contains('on the way')
          ? BmsIcons.nav
          : t.contains('asked') || t.contains('replied')
          ? BmsIcons.msg
          : t.contains('opened') || t.contains('needs') || t.contains('reopened') || t.contains('issue')
          ? BmsIcons.latch
          : t.contains('assigned') || t.contains('new job')
          ? BmsIcons.user
          : t.contains('escalated') || t.contains('overdue')
          ? BmsIcons.clock
          : t.contains('can’t fix') || t.contains("can't fix") || t.contains('on hold')
          ? BmsIcons.alert
          : BmsIcons.wo,
    NotificationKind.alert =>
      t.contains('offline')
          ? BmsIcons.signal
          : t.contains('temperature')
          ? BmsIcons.temp
          : t.contains('overdue')
          ? BmsIcons.clock
          : BmsIcons.alert,
    NotificationKind.inventory =>
      t.contains('on its way')
          ? BmsIcons.truck
          : t.contains('approved')
          ? BmsIcons.check
          : BmsIcons.box,
    NotificationKind.swap || NotificationKind.account || NotificationKind.system => BmsIcons.bell,
  };
  return (icon, toneOf(n.tone));
}

/// SM 10 Notifications (no nav bar).
class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key, this.role = UserRole.serviceManager});

  /// Decides where the back button and the row links go.
  final UserRole role;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => NotificationsCubit(di<NotificationRepository>()),
    child: _NotificationsView(role: role),
  );
}

class _NotificationsView extends StatelessWidget {
  const _NotificationsView({required this.role});
  final UserRole role;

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
              onBack: () => context.canPop()
                  ? context.pop()
                  : context.go(role == UserRole.serviceEngineer ? Routes.seHome : Routes.smHome),
              title: Text('Notifications', style: SvcText.h1(22, t.text)),
              trailing: [
                Text(
                  '${s.unread} new',
                  style: SvcText.s(13, color: t.mute, weight: FontWeight.w700),
                ),
              ],
            ),
            _FilterSegments(selected: s.filter, onTap: c.setFilter),
            Align(
              alignment: Alignment.centerRight,
              child: SvcSoftButton(
                key: const Key('mark-all-read'),
                label: 'Mark all read',
                onPressed: s.unread == 0 ? null : c.markAllRead,
                height: 36,
                radius: 12,
                fontSize: 12,
                background: t.surf,
                bordered: true,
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
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final (label, items) in _byDay(list, now))
                          Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Text(
                                  label.toUpperCase(),
                                  style: SvcText.s(
                                    12,
                                    color: t.mute,
                                    weight: FontWeight.w800,
                                  ).copyWith(letterSpacing: 0.72),
                                ),
                              ),
                              for (final n in items)
                                _Row(
                                  notification: n,
                                  now: now,
                                  onTap: () {
                                    c.markRead(n.id).ignore();
                                    final route = appRouteFor(n.deepLink, role);
                                    if (route != null) context.push(route).ignore();
                                  },
                                ),
                            ],
                          ),
                      ],
                    ),
            ),
          ],
        );
      },
    );
  }
}

/// Groups (already newest-first) notifications under Today / Yesterday / date.
List<(String, List<AppNotification>)> _byDay(List<AppNotification> list, DateTime now) {
  final out = <(String, List<AppNotification>)>[];
  for (final n in list) {
    final label = SvcFormat.day(n.createdAt, now);
    if (out.isNotEmpty && out.last.$1 == label) {
      out.last.$2.add(n);
    } else {
      out.add((label, [n]));
    }
  }
  return out;
}

/// v2 filter: one segmented track with an icon per filter.
class _FilterSegments extends StatelessWidget {
  const _FilterSegments({required this.selected, required this.onTap});
  final NotificationFilter selected;
  final ValueChanged<NotificationFilter> onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    (String, Color) look(NotificationFilter f) => switch (f) {
      NotificationFilter.all => ('M4 6h16M4 12h16M4 18h10', t.text),
      NotificationFilter.issue => ('M12 3l10 18H2zM12 10v4M12 17.5v.5', t.bad),
      NotificationFilter.wo => (
        'M9 3h6v3H9zM9 4.5H6a1 1 0 0 0-1 1V20a1 1 0 0 0 1 1h12a1 1 0 0 0 1-1V5.5a1 1 0 0 0-1-1h-3M9 12h6M9 16h4',
        t.info,
      ),
      NotificationFilter.esc => ('M12 19V5M5 12l7-7 7 7', t.warn),
    };
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(color: t.surf2, borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          for (final (i, f) in NotificationFilter.values.indexed) ...[
            if (i > 0) const SizedBox(width: 2),
            Expanded(
              child: Semantics(
                selected: selected == f,
                button: true,
                label: f.label,
                excludeSemantics: true,
                child: BmsPressable(
                  style: BmsPressStyle.filter,
                  onTap: () => onTap(f),
                  borderRadius: BorderRadius.circular(11),
                  decoration: BoxDecoration(
                    color: selected == f ? t.surf : Colors.transparent,
                    boxShadow: selected == f
                        ? const [BoxShadow(color: Color(0x140A0C0F), offset: Offset(0, 2), blurRadius: 8)]
                        : null,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 52),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 7),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          BmsIcon(look(f).$1, size: 16, color: selected == f ? look(f).$2 : t.mute),
                          const SizedBox(height: 3),
                          SizedBox(
                            width: double.infinity,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                f.label,
                                maxLines: 1,
                                style: SvcText.s(
                                  12,
                                  color: selected == f ? t.text : t.mute,
                                  weight: selected == f ? FontWeight.w700 : FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({required this.notification, required this.now, required this.onTap});
  final AppNotification notification;
  final DateTime now;
  final VoidCallback onTap;

  /// Quick-action pill for unread items that need a decision.
  static String? _action(AppNotification n) {
    if (n.read) return null;
    final title = n.title.toLowerCase();
    if (title.contains('resolved') || title.contains('verify') || title.contains('fixed')) return 'Verify now';
    if (notificationType(n) == NotificationFilter.issue && title.contains('issue')) return 'Review issue';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final n = notification;
    final (icon, tone) = notificationLook(n);
    final action = _action(n);
    return Semantics(
      button: true,
      label: '${n.read ? '' : 'Unread. '}${n.title}',
      excludeSemantics: true,
      child: BmsPressable(
        pressedScale: 0.98,
        onTap: onTap,
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SizedBox(
                width: 40,
                child: Column(
                  children: [
                    BmsIconTile(icon: icon, tone: tone, size: 40, radius: 13, iconSize: 19, strokeWidth: 1.9),
                    Expanded(
                      child: Container(width: 2, constraints: const BoxConstraints(minHeight: 12), color: t.line),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(bottom: 14),
                  child: Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: t.surf,
                      borderRadius: BorderRadius.circular(18),
                      border: Border.all(color: t.line),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Text(
                                n.title,
                                style: SvcText.s(
                                  14,
                                  color: t.text,
                                  weight: n.read ? FontWeight.w500 : FontWeight.w800,
                                ).copyWith(height: 1.3),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(SvcFormat.clockOrDay(n.createdAt, now), style: SvcText.s(11, color: t.mute)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          n.body,
                          style: SvcText.s(
                            12,
                            color: n.read ? t.mute : t.text,
                            weight: n.read ? FontWeight.w500 : FontWeight.w600,
                          ),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        if (action != null) ...[
                          const SizedBox(height: 6),
                          Container(
                            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                            decoration: BoxDecoration(color: t.acc, borderRadius: BorderRadius.circular(9)),
                            child: Text(
                              action,
                              style: SvcText.s(12, color: t.onAcc, weight: FontWeight.w800),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
