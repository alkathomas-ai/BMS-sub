import 'dart:math' as math;

import 'package:bms_auth/bms_auth.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/rider_icons.dart';
import '../../../../core/rider_tokens.dart';
import '../../../../core/ui_state.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/rider_widgets.dart';
import '../../../../core/widgets/scooter_art.dart';
import '../../domain/profile_models.dart';
import '../cubit/account_cubit.dart';
import '../widgets/appearance_sheet.dart';
import '../widgets/profile_sheets.dart';

/// 11 Account: profile, vehicle, plan, low-battery alerts, settings, sign out.
class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  void _back(BuildContext context) => context.canPop() ? context.pop() : context.go(Routes.home);

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Scaffold(
      body: BlocListener<AccountCubit, AccountState>(
        listenWhen: (a, b) => b.message != null && a.message != b.message,
        listener: (context, s) => showBmsToast(context, s.message!.text),
        child: SafeArea(
          child: BlocBuilder<AccountCubit, AccountState>(
            builder: (context, s) {
              final p = s.profile;
              return ListView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 28),
                children: [
                  FadeUp(
                    child: Row(
                      children: [
                        RiderBackButton(onTap: () => _back(context)),
                        Expanded(
                          child: Semantics(
                            header: true,
                            child: Text(
                              'Account',
                              textAlign: TextAlign.center,
                              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: t.text),
                            ),
                          ),
                        ),
                        RiderSquareButton(
                          icon: RiderIcons.pencil,
                          label: 'Edit profile',
                          strokeWidth: 2,
                          onTap: p == null ? null : () => showEditProfileSheet(context),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  if (p == null && s.status == LoadStatus.loading)
                    const BmsLoadingList(count: 4, itemHeight: 90)
                  else if (p == null)
                    BmsErrorState(
                      message: s.error ?? 'Something went wrong.',
                      onRetry: context.read<AccountCubit>().load,
                    )
                  else
                    ..._body(context, p),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  List<Widget> _body(BuildContext context, RiderProfile p) {
    const gap = SizedBox(height: 10);
    return [
      FadeUp(step: 1, child: _ProfileCard(rider: p.rider)),
      gap,
      FadeUp(step: 2, child: _VehicleCard(profile: p)),
      gap,
      const FadeUp(step: 3, child: _PlanCard()),
      gap,
      FadeUp(step: 4, child: _AlertsCard(levels: p.rider.alertLevels)),
      gap,
      FadeUp(step: 5, child: _SettingsRows(unread: p.rider.unreadNotifications)),
      const SizedBox(height: 18),
      const FadeUp(step: 5, child: _SignOut()),
    ];
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard({required this.rider});
  final Rider rider;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return RiderCard(
      radius: 26,
      shadow: true,
      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 14),
      child: Row(
        children: [
          SizedBox.square(
            dimension: 72,
            child: Stack(
              alignment: Alignment.center,
              children: [
                LoopAnimation(
                  duration: const Duration(seconds: 12),
                  builder: (_, v, _) => Transform.rotate(
                    angle: v * 2 * math.pi,
                    child: CustomPaint(size: const Size.square(72), painter: _OrbitPainter(t.accText)),
                  ),
                ),
                Container(
                  width: 58,
                  height: 58,
                  decoration: const BoxDecoration(color: RiderColors.lime, shape: BoxShape.circle),
                  alignment: Alignment.center,
                  child: Text(
                    rider.initials,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: RiderColors.ink),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  rider.fullName,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: t.text),
                ),
                const SizedBox(height: 4),
                Text(rider.phone, style: TextStyle(fontSize: 13, color: t.mute)),
                if (rider.kycVerified) ...[
                  const SizedBox(height: 8),
                  const RiderPill(
                    label: 'KYC verified',
                    icon: RiderIcons.shieldCheck,
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _OrbitPainter extends CustomPainter {
  _OrbitPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final r = size.width / 2 * 34 / 36;
    final rect = Rect.fromCircle(center: size.center(Offset.zero), radius: r);
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2
      ..strokeCap = StrokeCap.round;
    final circumference = 2 * math.pi * r;
    const dash = 40.0;
    const gapLen = 14.0;
    for (var d = 0.0; d < circumference; d += dash + gapLen) {
      canvas.drawArc(rect, d / r, math.min(dash, circumference - d) / r, false, p);
    }
  }

  @override
  bool shouldRepaint(_OrbitPainter old) => old.color != color;
}

class _VehicleCard extends StatelessWidget {
  const _VehicleCard({required this.profile});
  final RiderProfile profile;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final v = profile.vehicle;
    return RiderCard(
      radius: 24,
      padding: const EdgeInsets.fromLTRB(8, 6, 14, 6),
      onTap: () => showVehicleDetailsSheet(context, profile),
      semanticLabel: 'My vehicle, ${v.model}, ${v.registration}',
      child: Row(
        children: [
          const SizedBox(
            width: 120,
            height: 80,
            // The account image carries its own pedestal.
            child: ScooterArt(width: 120, view: ScooterView.rear),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Kicker('My vehicle'),
                const SizedBox(height: 3),
                Text(
                  v.model,
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: t.text),
                ),
                const SizedBox(height: 3),
                Text(
                  '${v.registration} · ${v.active ? 'Active' : 'Inactive'}',
                  style: TextStyle(fontSize: 12, color: t.mute),
                ),
              ],
            ),
          ),
          BmsIcon(RiderIcons.chevronRight, size: 18, color: t.mute),
        ],
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard();

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return RiderCard(
      radius: 22,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      onTap: () => context.go(Routes.wallet),
      semanticLabel: 'Monthly plan, switch',
      child: Row(
        children: [
          Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(color: t.chip, borderRadius: BorderRadius.circular(14)),
            alignment: Alignment.center,
            child: BmsIcon(RiderIcons.calendar, size: 20, color: t.accText),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Monthly plan',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: t.text),
                ),
                Text('Unlimited swaps · renews monthly', style: TextStyle(fontSize: 12, color: t.mute)),
              ],
            ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            decoration: BoxDecoration(color: t.acc, borderRadius: BorderRadius.circular(12)),
            child: const Text(
              'Switch',
              style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: RiderColors.ink),
            ),
          ),
        ],
      ),
    );
  }
}

class _AlertsCard extends StatelessWidget {
  const _AlertsCard({required this.levels});
  final List<int> levels;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final cubit = context.read<AccountCubit>();
    return RiderCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(color: t.chip, borderRadius: BorderRadius.circular(11)),
                alignment: Alignment.center,
                child: BmsIcon(RiderIcons.batteryH, size: 17, color: t.accText),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Low-battery alerts',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: t.text),
                    ),
                    Text(
                      'Pick up to ${Rider.maxAlertLevels} levels',
                      style: TextStyle(fontSize: 12, color: t.mute),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              for (final l in levels) ...[
                Expanded(
                  child: _chip(
                    context,
                    '$l%',
                    on: true,
                    label: 'Alert at $l percent',
                    onTap: () => cubit.toggleAlert(l),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              if (levels.length < Rider.maxAlertLevels)
                Expanded(
                  child: _chip(context, '+', on: false, label: 'Add an alert level', onTap: cubit.addAlert),
                )
              else
                const Spacer(),
              for (var i = levels.length + 1; i < Rider.maxAlertLevels; i++) ...[
                const SizedBox(width: 8),
                const Spacer(),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _chip(
    BuildContext context,
    String text, {
    required bool on,
    required String label,
    required VoidCallback onTap,
  }) {
    final t = context.bms;
    return Semantics(
      button: true,
      toggled: on,
      label: label,
      excludeSemantics: true,
      child: SizedBox(
        height: 40,
        child: BmsTap(
          onTap: onTap,
          radius: 12,
          color: on ? t.acc : Colors.transparent,
          border: Border.all(color: on ? t.acc : t.line),
          child: Center(
            child: Text(
              text,
              style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: on ? RiderColors.ink : t.mute),
            ),
          ),
        ),
      ),
    );
  }
}

class _SettingsRows extends StatelessWidget {
  const _SettingsRows({required this.unread});
  final int unread;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final mode = context.watch<AppearanceCubit>().state;
    final modeLabel = switch (mode) {
      ThemeMode.dark => 'Dark',
      ThemeMode.light => 'Light',
      ThemeMode.system => 'System',
    };
    final rows = <(String, String, String?, int?, VoidCallback)>[
      (RiderIcons.moon, 'Appearance', modeLabel, null, () => showAppearanceSheet(context)),
      (RiderIcons.bell, 'Notifications', null, unread, () => context.go(Routes.support)),
      (RiderIcons.wallet, 'Wallet and payments', null, null, () => context.go(Routes.wallet)),
      (RiderIcons.headset, 'Help and support', null, null, () => context.go(Routes.support)),
    ];
    return RiderCard(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const RiderDivider(),
            Semantics(
              button: true,
              label: [rows[i].$2, ?rows[i].$3, if ((rows[i].$4 ?? 0) > 0) '${rows[i].$4} unread'].join(', '),
              excludeSemantics: true,
              child: BmsPressable(
                pressedScale: 0.98,
                key: ValueKey(rows[i].$2),
                onTap: rows[i].$5,
                child: SizedBox(
                  height: 52,
                  child: Row(
                    children: [
                      BmsIcon(rows[i].$1, size: 20, color: t.accText, strokeWidth: 1.9),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          rows[i].$2,
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w500, color: t.text),
                        ),
                      ),
                      if (rows[i].$3 != null) ...[
                        Text(rows[i].$3!, style: TextStyle(fontSize: 13, color: t.mute)),
                        const SizedBox(width: 8),
                      ],
                      if ((rows[i].$4 ?? 0) > 0) ...[
                        Container(
                          constraints: const BoxConstraints(minWidth: 22),
                          height: 22,
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          decoration: BoxDecoration(color: t.acc, borderRadius: BorderRadius.circular(11)),
                          alignment: Alignment.center,
                          child: Text(
                            '${rows[i].$4}',
                            style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: RiderColors.ink),
                          ),
                        ),
                        const SizedBox(width: 8),
                      ],
                      BmsIcon(RiderIcons.chevronRight, size: 16, color: t.mute),
                    ],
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

class _SignOut extends StatelessWidget {
  const _SignOut();

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return SizedBox(
      height: 52,
      child: BmsTap(
        radius: 18,
        border: Border.all(color: t.line),
        semanticLabel: 'Sign out',
        onTap: () async {
          final auth = context.read<AuthCubit>();
          final ok = await showBmsConfirm(
            context,
            title: 'Sign out?',
            message: 'You’ll need your phone number and a one-time code to sign back in.',
            confirmLabel: 'Sign out',
            destructive: true,
          );
          if (ok) await auth.signOut();
        },
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            BmsIcon(RiderIcons.logout, size: 18, color: t.bad),
            const SizedBox(width: 8),
            Text(
              'Sign out',
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: t.bad),
            ),
          ],
        ),
      ),
    );
  }
}
