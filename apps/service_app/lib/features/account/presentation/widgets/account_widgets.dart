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

/// v2 compact notifications card: "Notifications · N new · See all" header and
/// the latest [limit] items with unread dots. [onSeeAll] opens the full list;
/// [onOpen] receives a tapped notification's deep link (after marking read).
class AccountNotificationsCard extends StatelessWidget {
  const AccountNotificationsCard({super.key, required this.onOpen, this.onSeeAll, this.limit = 2});
  final void Function(String? deepLink) onOpen;
  final VoidCallback? onSeeAll;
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
          return BmsCard(
            radius: 20,
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 4),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                BmsPressable(
                  onTap: onSeeAll,
                  borderRadius: BorderRadius.circular(8),
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      children: [
                        Expanded(child: Text('Notifications', style: SvcText.strong(14, t.text))),
                        Text(
                          '${s.unread} new · See all',
                          style: SvcText.s(12, color: t.accText, weight: FontWeight.w700),
                        ),
                        const SizedBox(width: 4),
                        BmsIcon(BmsIcons.chevron, size: 14, color: t.accText, strokeWidth: 2.4),
                      ],
                    ),
                  ),
                ),
                SvcAsync(
                  status: s.status,
                  error: s.error,
                  onRetry: c.retry,
                  builder: (_) => items.isEmpty
                      ? Padding(
                          padding: const EdgeInsets.only(bottom: 10),
                          child: Text('You’re all caught up', style: SvcText.s(13, color: t.mute)),
                        )
                      : Column(
                          children: [
                            for (final n in items)
                              BmsPressable(
                                key: ValueKey(n.id),
                                pressedScale: 0.98,
                                onTap: () {
                                  c.markRead(n.id);
                                  onOpen(n.deepLink);
                                },
                                child: Container(
                                  padding: const EdgeInsets.symmetric(vertical: 9),
                                  decoration: BoxDecoration(
                                    border: Border(top: BorderSide(color: t.line)),
                                  ),
                                  child: Row(
                                    children: [
                                      SvcDot(color: n.read ? Colors.transparent : t.accText),
                                      const SizedBox(width: 10),
                                      Expanded(
                                        child: Column(
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              n.title,
                                              style: SvcText.s(
                                                13,
                                                color: t.text,
                                                weight: n.read ? FontWeight.w500 : FontWeight.w700,
                                              ),
                                              maxLines: 1,
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                            Text(
                                              '${SvcFormat.clockOrDay(n.createdAt, now)} · ${n.body}',
                                              style: SvcText.s(11, color: t.mute),
                                              maxLines: 1,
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
              ],
            ),
          );
        },
      ),
    );
  }
}

/// v2 settings card: Appearance row (shows the current mode, opens the
/// appearance sheet) and a Help row.
class AccountSettingsCard extends StatelessWidget {
  const AccountSettingsCard({super.key, this.onHelp});
  final VoidCallback? onHelp;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    Widget row(String icon, String label, {String? value, required VoidCallback? onTap, bool last = false}) =>
        BmsPressable(
          onTap: onTap,
          pressedScale: 0.99,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            height: 54,
            decoration: BoxDecoration(
              border: last ? null : Border(bottom: BorderSide(color: t.line)),
            ),
            child: Row(
              children: [
                BmsIcon(icon, size: 20, color: t.text, strokeWidth: 1.9),
                const SizedBox(width: 12),
                Expanded(
                  child: Text(
                    label,
                    style: SvcText.s(15, color: t.text, weight: FontWeight.w600),
                  ),
                ),
                if (value != null) ...[
                  Text(value, style: SvcText.s(12, color: t.mute)),
                  const SizedBox(width: 6),
                ],
                BmsIcon(BmsIcons.chevron, size: 16, color: t.mute, strokeWidth: 2.2),
              ],
            ),
          ),
        );
    return BmsCard(
      radius: 20,
      padding: const EdgeInsets.symmetric(horizontal: 14),
      child: Column(
        children: [
          BlocBuilder<AppearanceCubit, ThemeMode>(
            bloc: di<AppearanceCubit>(),
            builder: (context, mode) => Semantics(
              button: true,
              label: 'Appearance, ${bmsAppearanceLabel(mode)}',
              excludeSemantics: true,
              child: row(
                'M12 3a9 9 0 1 0 9 9 7 7 0 0 1-9-9z',
                'Appearance',
                value: bmsAppearanceLabel(mode),
                onTap: () => showAppearance(context),
              ),
            ),
          ),
          Semantics(
            button: true,
            label: 'Help',
            excludeSemantics: true,
            child: row(
              'M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18zM9.5 9.5a2.5 2.5 0 1 1 3.5 2.3c-.6.3-1 .8-1 1.5M12 17h.01',
              'Help',
              onTap: onHelp,
              last: true,
            ),
          ),
        ],
      ),
    );
  }
}
