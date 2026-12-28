import 'dart:async';

import 'package:bms_auth/bms_auth.dart';
import 'package:bms_core/bms_core.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../../core/dialer.dart';
import '../../../../core/ui/motion.dart';
import '../../../../core/ui/sm_controls.dart';
import '../../../../core/ui/sm_scaffold.dart';
import '../../../notifications/presentation/cubit/notifications_cubit.dart';
import '../../../notifications/presentation/widgets/notification_row.dart';
import '../../../notifications/presentation/widgets/open_notification.dart';
import '../../../stations/presentation/cubit/stations_cubit.dart';
import '../../domain/team_directory.dart';
import '../cubit/connection_cubit.dart';
import '../cubit/notification_prefs_cubit.dart';
import '../widgets/account_widgets.dart';

/// 12 Account — profile, Service Manager, connection, preferences, inbox, sign out.
class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  Future<void> _signOut(BuildContext context) async {
    final auth = context.read<AuthCubit>();
    final ok = await showBmsConfirm(
      context,
      title: 'Sign out?',
      message: 'You’ll stop getting alerts for your stations on this phone until you sign in again.',
      confirmLabel: 'Sign out',
      destructive: true,
    );
    if (ok) await auth.signOut();
  }

  Future<void> _call(BuildContext context, TeamContact c) async {
    final msg = await GetIt.I<PhoneDialer>().call(c.phone, name: c.firstName);
    if (context.mounted) showBmsToast(context, msg);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final now = GetIt.I<Clock>().now();
    final sm = GetIt.I<TeamDirectory>().serviceManager;
    final user = context.select((AuthCubit c) => c.state.user);
    final stations = context.select((StationsCubit c) => c.state.stations);
    final connection = context.watch<ConnectionCubit>().state;
    final prefs = context.watch<NotificationPrefsCubit>().state;
    final notes = context.watch<NotificationsCubit>().state;
    final theme = context.watch<AppearanceCubit>().state;
    return SmScrollPage(
      bottomPadding: SmScrollPage.navPadding,
      header: const FadeUp(child: SmRootTitle(title: 'Account')),
      children: [
        if (user != null)
          FadeUp(
            index: 1,
            child: ProfileHero(user: user, stations: stations),
          ),
        FadeUp(
          index: 2,
          child: ServiceManagerCard(contact: sm, onCall: () => unawaited(_call(context, sm))),
        ),
        FadeUp(index: 3, child: ConnectionStatus(connection: connection)),
        FadeUp(
          index: 4,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              const SmSectionLabel('Notify me about'),
              NotifyCard(
                prefs: prefs,
                onToggle: (topic) => unawaited(context.read<NotificationPrefsCubit>().toggle(topic)),
              ),
            ],
          ),
        ),
        FadeUp(
          index: 4,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              const SmSectionLabel('Appearance'),
              SmSegmented<ThemeMode>(
                height: 44,
                value: theme,
                onChanged: (m) => unawaited(context.read<AppearanceCubit>().set(m)),
                segments: const [
                  SmSegment(ThemeMode.light, 'Light'),
                  SmSegment(ThemeMode.dark, 'Dark'),
                  SmSegment(ThemeMode.system, 'System'),
                ],
              ),
            ],
          ),
        ),
        FadeUp(
          index: 5,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 10,
            children: [
              SmSectionLabel(
                notes.unread == 0 ? 'Notifications' : 'Notifications · ${notes.unread} unread',
                trailing: notes.unread == 0
                    ? null
                    : BmsTap(
                        onTap: () => unawaited(context.read<NotificationsCubit>().markAllRead()),
                        radius: 8,
                        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                        child: Text(
                          'Mark all read',
                          style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w700),
                        ),
                      ),
              ),
              NotificationList(
                items: notes.items.take(4).toList(),
                now: now,
                compact: true,
                onOpen: (n) => openNotification(context, n),
              ),
            ],
          ),
        ),
        FadeUp(
          index: 5,
          child: Center(
            child: BmsTap(
              onTap: () => unawaited(_signOut(context)),
              radius: 18,
              color: t.surf,
              border: Border.all(color: t.line),
              child: SizedBox(
                width: 220,
                height: 64,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 8,
                  children: [
                    BmsIcon(BmsIcons.logout, size: 18, color: t.bad, strokeWidth: 1.9),
                    Text(
                      'Sign out',
                      style: BmsType.body.copyWith(color: t.bad, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
