import 'package:bms_auth/bms_auth.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di.dart';
import '../../../../app/routes.dart';
import '../../../../core/format.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../work_orders/presentation/pages/work_order_detail_page.dart';
import '../widgets/account_widgets.dart';

/// Escalation contact for the Kochi region: the Super Admin at head office.
/// The backend has no directory entry for this person yet, so the number is
/// the design's head-office line.
const _escalationName = 'Super Admin';
const _escalationPhone = '+91 98470 00100';

/// SM Account (tab, v2): profile card with Engineers / Stations tiles,
/// escalation contact, notifications, settings and sign out.
class SmAccountPage extends StatelessWidget {
  const SmAccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final user = di<AuthCubit>().state.user;
    final name = user?.name ?? 'Service Manager';
    return SvcScreen(
      tab: true,
      gap: 12,
      children: [
        Text('Account', style: SvcText.h1(26, t.text).copyWith(fontWeight: FontWeight.w800)),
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
                    background: const Color(0xFFC8F560),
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
                        Text('${user?.region ?? 'Kochi'} region', style: SvcText.s(13, color: t.mute)),
                        if (user != null) Text(user.phone, style: SvcText.s(13, color: t.mute)),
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
                      builder: (_, snap) => _CountTile(
                        value: snap.hasData ? '${snap.data!.length}' : '–',
                        label: 'Engineers',
                        onTap: () => context.go(Routes.smTeam),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: StreamBuilder<List<Station>>(
                      stream: di<StationRepository>().watchStations(),
                      builder: (_, snap) => _CountTile(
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
          semanticLabel: 'Escalation contact, $_escalationName, Head office',
          child: Row(
            children: [
              const BmsIconTile(icon: BmsIcons.arrowUp, tone: BmsTone.bad, size: 40, radius: 12, iconSize: 18),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Escalation contact', style: SvcText.s(12, color: t.mute)),
                    Text(_escalationName, style: SvcText.strong(15, t.text)),
                    Text('Head office · 98470 00100', style: SvcText.s(12, color: t.mute)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Semantics(
                button: true,
                label: 'Call $_escalationName',
                excludeSemantics: true,
                child: BmsPressable(
                  key: const Key('escalation-call'),
                  onTap: () => callOrMessage(context, _escalationPhone),
                  borderRadius: BorderRadius.circular(14),
                  decoration: BoxDecoration(color: t.acc),
                  child: SizedBox(
                    width: 44,
                    height: 44,
                    child: Center(child: BmsIcon(BmsIcons.phone, size: 18, color: t.onAcc)),
                  ),
                ),
              ),
            ],
          ),
        ),
        const AccountSettingsCard(),
        const SignOutButton(),
      ],
    );
  }
}

class _CountTile extends StatelessWidget {
  const _CountTile({required this.value, required this.label, this.onTap});
  final String value;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Semantics(
      button: true,
      label: '$value $label',
      excludeSemantics: true,
      child: BmsPressable(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        decoration: BoxDecoration(color: t.bg),
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      value,
                      style: SvcText.s(22, color: t.text, weight: FontWeight.w800),
                    ),
                    Text(label, style: SvcText.s(12, color: t.mute)),
                  ],
                ),
              ),
              BmsIcon(BmsIcons.chevron, size: 16, color: t.mute, strokeWidth: 2.2),
            ],
          ),
        ),
      ),
    );
  }
}
