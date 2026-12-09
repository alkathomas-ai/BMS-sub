import 'package:bms_auth/bms_auth.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di.dart';
import '../../../../app/routes.dart';
import '../../../../core/deep_links.dart';
import '../../../../core/format.dart';
import '../../../../core/widgets/widgets.dart';
import '../widgets/account_widgets.dart';

/// Escalation contact for the Kochi region. The design leaves "[Name] · [Phone]"
/// as a placeholder; the Super Admin is Kiran Das elsewhere in the designs and
/// the backend has no directory entry (or phone) for that person yet.
const _escalationName = 'Kiran Das';

/// SM 08 Account (tab).
class SmAccountPage extends StatelessWidget {
  const SmAccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final user = di<AuthCubit>().state.user;
    final name = user?.name ?? 'Service Manager';
    return SvcScreen(
      tab: true,
      children: [
        const SvcLargeTitle(title: 'Account'),
        BmsHeroCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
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
                          'Service Manager · ${user?.region ?? 'Kochi'} region',
                          style: SvcText.s(13, color: t.hSub),
                        ),
                        if (user != null) Text(user.phone, style: SvcText.s(13, color: t.hMute)),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: StreamBuilder<List<Engineer>>(
                      stream: di<EngineerRepository>().watchEngineers(),
                      builder: (_, snap) => _HeroTile(
                        value: snap.hasData ? '${snap.data!.length}' : '–',
                        label: 'Engineers',
                        onTap: () => context.go(Routes.smTeam),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: StreamBuilder<List<Station>>(
                      stream: di<StationRepository>().watchStations(),
                      builder: (_, snap) => _HeroTile(
                        value: snap.hasData ? '${snap.data!.length}' : '–',
                        label: 'Stations',
                        onTap: () => context.go(Routes.smStations),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        BmsCard(
          radius: 20,
          padding: const EdgeInsets.all(14),
          semanticLabel: 'Escalation contact, Super Admin, $_escalationName',
          child: Row(
            children: [
              const BmsIconTile(icon: BmsIcons.arrowUp, tone: BmsTone.bad, size: 40, radius: 12, iconSize: 18),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Escalation contact', style: SvcText.s(12, color: t.mute)),
                    Text('Super Admin', style: SvcText.strong(15, t.text)),
                    Text(_escalationName, style: SvcText.s(13, color: t.mute)),
                  ],
                ),
              ),
            ],
          ),
        ),
        AccountNotifications(
          onOpen: (link) {
            final route = appRouteFor(link, UserRole.serviceManager);
            if (route != null) context.push(route).ignore();
          },
        ),
        const AppearanceSection(),
        const SignOutButton(),
      ],
    );
  }
}

class _HeroTile extends StatelessWidget {
  const _HeroTile({required this.value, required this.label, this.onTap});
  final String value;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Material(
      color: t.hTint,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(value, style: SvcText.h1(22, t.hText)),
              Text(label, style: SvcText.s(12, color: t.hSub)),
            ],
          ),
        ),
      ),
    );
  }
}
