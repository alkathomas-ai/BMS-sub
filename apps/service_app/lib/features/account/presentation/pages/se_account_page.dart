import 'package:bms_auth/bms_auth.dart';
import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di.dart';
import '../../../../core/format.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../se_jobs/presentation/cubit/my_jobs_cubit.dart';
import '../../../se_jobs/presentation/widgets/availability_toggle.dart';
import '../widgets/account_widgets.dart';

/// Skills shown when the engineer profile has none.
const _defaultSkills = ['BMS diagnostics', 'Cabinet electrical', 'Door locks', 'AC chargers'];

/// SE 07 Account (tab).
class SeAccountPage extends StatelessWidget {
  const SeAccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    final user = di<AuthCubit>().state.user;
    return BlocProvider(
      create: (_) => MyJobsCubit(
        userId: user?.id ?? '',
        workOrders: di<WorkOrderRepository>(),
        engineers: di<EngineerRepository>(),
        notifications: di<NotificationRepository>(),
      ),
      child: FeedbackListener<MyJobsCubit, MyJobsState>(child: _SeAccountView(user: user)),
    );
  }
}

class _SeAccountView extends StatelessWidget {
  const _SeAccountView({required this.user});
  final AppUser? user;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return BlocBuilder<MyJobsCubit, MyJobsState>(
      builder: (context, s) {
        final c = context.read<MyJobsCubit>();
        final name = user?.name ?? 'Engineer';
        final skills = (s.me?.skills.isNotEmpty ?? false) ? s.me!.skills : _defaultSkills;
        final now = di<Clock>().now();
        return SvcScreen(
          tab: true,
          gap: 12,
          children: [
            Text('Account', style: SvcText.h1(26, t.text).copyWith(fontWeight: FontWeight.w800)),
            // Profile + this week
            BmsCard(
              radius: 28,
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      SvcAvatar(
                        initials: SvcFormat.initials(name),
                        size: 56,
                        background: t.acc,
                        foreground: t.onAcc,
                        fontSize: 19,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(name, style: SvcText.strong(19, t.text)),
                            const SizedBox(height: 2),
                            Text(
                              'Service Engineer · ${user?.region ?? 'Kochi'}',
                              style: SvcText.s(13, color: t.mute),
                            ),
                            if (user != null) Text(user!.phone, style: SvcText.s(13, color: t.mute)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  Row(
                    spacing: 8,
                    children: [
                      Expanded(
                        child: _StatTile(value: '${s.doneThisWeek(now)}', label: 'Done this week'),
                      ),
                      Expanded(
                        child: _StatTile(value: '${s.inProgressCount}', label: 'In progress'),
                      ),
                      Expanded(
                        child: _StatTile(value: '${s.todoCount}', label: 'To do'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            // Availability (backs the Works list)
            BmsCard(
              radius: 20,
              padding: const EdgeInsets.all(12),
              child: AvailabilityToggle(value: s.availability, onChanged: c.setAvailability),
            ),
            // Skills
            BmsCard(
              radius: 20,
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Skills', style: SvcText.strong(14, t.text)),
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final k in skills)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
                          decoration: BoxDecoration(color: t.bg, borderRadius: BorderRadius.circular(12)),
                          child: Text(
                            k,
                            style: SvcText.s(12.5, color: t.text, weight: FontWeight.w700),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            // Who to call
            BmsCard(
              radius: 20,
              padding: const EdgeInsets.all(14),
              child: Column(
                children: [
                  _Contact(
                    initials: 'SM',
                    name: 'Service Manager',
                    role: 'Assigns and checks your jobs · 8:00 to 20:00',
                    bg: t.acc,
                    fg: t.onAcc,
                    onCall: () => showBmsToast(context, 'Calling your Service Manager · 8:00 to 20:00'),
                  ),
                  Divider(height: 24, color: t.line),
                  _Contact(
                    initials: 'ST',
                    name: 'Station Manager',
                    role: 'Confirms the fix at the station',
                    bg: t.warnBg,
                    fg: t.warn,
                    onCall: () => showBmsToast(context, 'Calling the Station Manager'),
                  ),
                ],
              ),
            ),
            AccountSettingsCard(onHelp: () => showBmsToast(context, 'Calling your Service Manager · 8:00 to 20:00')),
            const SignOutButton(fullWidth: true),
          ],
        );
      },
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Semantics(
      label: '$value $label',
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(color: t.bg, borderRadius: BorderRadius.circular(16)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: SvcText.s(22, color: t.text, weight: FontWeight.w800),
            ),
            Text(
              label,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: SvcText.s(11.5, color: t.mute),
            ),
          ],
        ),
      ),
    );
  }
}

class _Contact extends StatelessWidget {
  const _Contact({
    required this.initials,
    required this.name,
    required this.role,
    required this.bg,
    required this.fg,
    required this.onCall,
  });
  final String initials;
  final String name;
  final String role;
  final Color bg;
  final Color fg;
  final VoidCallback onCall;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Row(
      children: [
        SvcAvatar(initials: initials, size: 44, background: bg, foreground: fg, fontSize: 14),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name, style: SvcText.strong(15, t.text)),
              Text(role, style: SvcText.s(12, color: t.mute)),
            ],
          ),
        ),
        const SizedBox(width: 8),
        Semantics(
          button: true,
          label: 'Call $name',
          excludeSemantics: true,
          child: BmsPressable(
            onTap: onCall,
            borderRadius: BorderRadius.circular(14),
            decoration: BoxDecoration(color: t.surf2),
            child: SizedBox(
              width: 44,
              height: 44,
              child: Center(child: BmsIcon(BmsIcons.phone, size: 18, color: t.text)),
            ),
          ),
        ),
      ],
    );
  }
}
