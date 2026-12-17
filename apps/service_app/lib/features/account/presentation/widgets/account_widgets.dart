import 'package:bms_auth/bms_auth.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di.dart';
import '../../../../core/format.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../notifications/presentation/cubit/notifications_cubit.dart';

/// Rider-style appearance sheet: Dark / Light / System, applied at once.
Future<void> showAppearance(BuildContext context) {
  final cubit = di<AppearanceCubit>();
  return showBmsAppearanceSheet(
    context,
    builder: (_) => BlocBuilder<AppearanceCubit, ThemeMode>(
      bloc: cubit,
      builder: (_, mode) => BmsAppearanceSheet(mode: mode, appName: 'BMS Service', onChanged: cubit.set),
    ),
  );
}

/// Appearance row (Light / Dark / System, persisted by [AppearanceCubit]);
/// opens the appearance sheet.
class AppearanceSection extends StatelessWidget {
  const AppearanceSection({super.key});

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      BlocBuilder<AppearanceCubit, ThemeMode>(
        bloc: di<AppearanceCubit>(),
        builder: (context, mode) => BmsAppearanceRow(mode: mode, onTap: () => showAppearance(context)),
      ),
    ],
  );
}

/// Sign out with a confirmation sheet; the router then shows Sign in.
class SignOutButton extends StatelessWidget {
  const SignOutButton({super.key, this.fullWidth = false});
  final bool fullWidth;

  Future<void> _confirm(BuildContext context) async {
    final ok = await showSvcSheet<bool>(
      context,
      builder: (ctx) => SvcSheetBody(
        title: 'Sign out?',
        subtitle: 'You’ll need a one-time code to sign in again.',
        children: [
          SvcDangerButton(label: 'Sign out', onPressed: () => Navigator.pop(ctx, true)),
          BmsButton.secondary(label: 'Cancel', height: 48, radius: 14, onPressed: () => Navigator.pop(ctx, false)),
        ],
      ),
    );
    if (ok ?? false) await di<AuthCubit>().signOut();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final button = SvcSoftButton(
      label: 'Sign out',
      icon: BmsIcons.logout,
      height: fullWidth ? 52 : 64,
      radius: fullWidth ? 16 : 18,
      background: t.surf,
      bordered: true,
      color: t.bad,
      fontSize: 15,
      onPressed: () => _confirm(context),
    );
    return fullWidth ? button : Center(child: SizedBox(width: 220, child: button));
  }
}

/// Notifications list card with unread dots and "Mark all read".
/// [onOpen] receives the tapped notification (after it is marked read).
class AccountNotifications extends StatelessWidget {
  const AccountNotifications({super.key, required this.onOpen, this.limit = 5});
  final void Function(String? deepLink) onOpen;
  final int limit;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return BlocProvider(
      create: (_) => NotificationsCubit(di<NotificationRepository>()),
      child: BlocBuilder<NotificationsCubit, NotificationsState>(
        builder: (context, s) {
          final c = context.read<NotificationsCubit>();
          final now = DateTime.now();
          final items = s.items.take(limit).toList();
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              SvcSection(
                label: 'Notifications · ${s.unread} unread',
                trailingWidget: s.unread == 0
                    ? null
                    : SvcSoftButton(
                        label: 'Mark all read',
                        onPressed: c.markAllRead,
                        height: 32,
                        radius: 10,
                        fontSize: 12,
                        color: t.accText,
                        background: Colors.transparent,
                      ),
              ),
              const SizedBox(height: 10),
              SvcAsync(
                status: s.status,
                error: s.error,
                onRetry: c.retry,
                builder: (_) => items.isEmpty
                    ? const BmsEmptyState(title: 'You’re all caught up', message: 'New notifications show up here.')
                    : BmsCard(
                        radius: 20,
                        padding: EdgeInsets.zero,
                        child: Column(
                          children: [
                            for (final (i, n) in items.indexed)
                              BmsPressable(
                                pressedScale: 0.98,
                                key: ValueKey(n.id),
                                onTap: () {
                                  c.markRead(n.id);
                                  onOpen(n.deepLink);
                                },
                                child: Container(
                                  padding: const EdgeInsets.all(14),
                                  decoration: BoxDecoration(
                                    border: i == items.length - 1 ? null : Border(bottom: BorderSide(color: t.line)),
                                  ),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Padding(
                                        padding: const EdgeInsets.only(top: 6),
                                        child: SvcDot(color: n.read ? Colors.transparent : t.acc),
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              n.title,
                                              style: SvcText.s(
                                                14,
                                                color: t.text,
                                                weight: n.read ? FontWeight.w500 : FontWeight.w700,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              '${SvcFormat.clockOrDay(n.createdAt, now)} · ${n.body}',
                                              style: SvcText.s(12, color: t.mute),
                                              maxLines: 2,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
