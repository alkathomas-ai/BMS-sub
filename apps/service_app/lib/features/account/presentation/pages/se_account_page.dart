import 'package:bms_auth/bms_auth.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di.dart';
import '../../../../core/deep_links.dart';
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
        final me = s.me;
        final skills = (me?.skills.isNotEmpty ?? false) ? me!.skills : _defaultSkills;
        final phone = me?.phone ?? user?.phone ?? '';
        return SvcScreen(
          tab: true,
          children: [
            const SvcLargeTitle(title: 'Account'),
            BmsHeroCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      SvcAvatar(
                        initials: SvcFormat.initials(name),
                        size: 56,
                        background: const Color(0xFFC8F560),
                        foreground: t.onAcc,
                        fontSize: 19,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(name, style: SvcText.strong(19, t.hText)),
                            Text(
                              'Service Engineer · ${user?.region ?? 'Kochi'} region',
                              style: SvcText.s(13, color: t.hSub),
                            ),
                            Text(phone, style: SvcText.s(13, color: t.hMute)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  Wrap(
                    spacing: 6,
                    runSpacing: 6,
                    children: [
                      for (final k in skills)
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                          decoration: BoxDecoration(color: t.hTint, borderRadius: BorderRadius.circular(999)),
                          child: Text(
                            k,
                            style: SvcText.s(12, color: t.hText, weight: FontWeight.w600),
                          ),
                        ),
                    ],
                  ),
                ],
              ),
            ),
            const SvcSection(label: 'Availability'),
            BmsHeroCard(
              padding: const EdgeInsets.all(12),
              child: AvailabilityToggle(value: s.availability, onChanged: c.setAvailability),
            ),
            BmsCard(
              radius: 20,
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
              child: Column(
                children: [
                  const SvcKvRow(divider: false, label: 'Reports to', value: 'Vikram'),
                  const SvcKvRow(label: 'Stations', value: 'Station1 – Station5'),
                  SvcKvRow(label: 'Base', value: me?.base ?? 'Kaloor depot'),
                  const SvcKvRow(label: 'Shift', value: '08:00 – 17:00, Mon – Sat'),
                ],
              ),
            ),
            AccountNotifications(
              onOpen: (link) {
                final route = appRouteFor(link, UserRole.serviceEngineer);
                if (route != null) context.push(route);
              },
            ),
            const AppearanceSection(),
            const SignOutButton(fullWidth: true),
          ],
        );
      },
    );
  }
}
