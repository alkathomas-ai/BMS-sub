import 'dart:async';

import 'package:bms_core/bms_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/ui/motion.dart';
import '../../../../core/ui/sm_controls.dart';
import '../../../../core/ui/sm_scaffold.dart';
import '../../../../core/ui/sm_states.dart';
import '../../../../core/view_status.dart';
import '../cubit/notifications_cubit.dart';
import '../widgets/notification_row.dart';
import '../widgets/open_notification.dart';

/// 15 Notifications — inbox with filters and mark-all-read.
class NotificationsPage extends StatelessWidget {
  const NotificationsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final now = GetIt.I<Clock>().now();
    return BlocBuilder<NotificationsCubit, NotificationsState>(
      builder: (context, s) {
        final cubit = context.read<NotificationsCubit>();
        return SmScrollPage(
          gap: 14,
          children: [
            FadeUp(
              child: SmDetailHeader(
                title: 'Notifications',
                subtitle: '${s.unread} unread · today',
                backLabel: 'Back to stations',
                onBack: () => context.canPop() ? context.pop() : context.go(Routes.stations),
                trailing: SmSecondaryButton(
                  label: 'Mark all read',
                  height: 40,
                  radius: 12,
                  expand: false,
                  onPressed: s.unread == 0 ? null : () => unawaited(cubit.markAllRead()),
                ),
              ),
            ),
            FadeUp(
              index: 1,
              child: SmPillRow<NotificationFilter>(
                value: s.filter,
                onChanged: cubit.setFilter,
                items: const [
                  (NotificationFilter.all, 'All', null),
                  (NotificationFilter.workOrders, 'Work orders', null),
                  (NotificationFilter.alerts, 'Alerts', null),
                  (NotificationFilter.inventory, 'Inventory', null),
                ],
              ),
            ),
            FadeUp(
              index: 2,
              child: switch (s.status) {
                ViewStatus.loading => const SmLoading(count: 4, height: 66),
                ViewStatus.error => SmError(message: s.error ?? 'Couldn’t load notifications.', onRetry: cubit.retry),
                ViewStatus.ready => NotificationList(
                  items: s.visible,
                  now: now,
                  onOpen: (n) => openNotification(context, n),
                ),
              },
            ),
          ],
        );
      },
    );
  }
}
