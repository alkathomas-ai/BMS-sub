import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../app/routes.dart';
import '../../../../core/rider_icons.dart';
import '../../../../core/rider_tokens.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/rider_widgets.dart';
import '../../domain/assist_models.dart';
import '../cubit/assist_cubit.dart';
import '../widgets/assist_flow_scope.dart';
import '../widgets/assist_map.dart';

/// Dials the emergency number. Tests replace this.
@visibleForTesting
Future<bool> Function(Uri uri) assistLauncher = launchUrl;

/// Road assistance: where the rider is, SOS, and what happened.
class AssistHomePage extends StatelessWidget {
  const AssistHomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final cubit = context.read<AssistCubit>();
    final s = context.watch<AssistCubit>().state;
    final vehicle = s.vehicle;
    void back() => AssistFlowScope.back(context, null);
    return AssistBackScope(
      onBack: back,
      child: Scaffold(
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
            children: [
              FadeUp(
                child: Row(
                  children: [
                    RiderBackButton(onTap: back),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Semantics(
                            header: true,
                            child: Text(
                              'Road assistance',
                              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: t.text),
                            ),
                          ),
                          Text('Help reaches you wherever you stop', style: TextStyle(fontSize: 12, color: t.mute)),
                        ],
                      ),
                    ),
                    const RiderPill(
                      label: '24×7',
                      weight: FontWeight.w700,
                      padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    ),
                  ],
                ),
              ),
              if (s.requested) ...[
                const SizedBox(height: 14),
                FadeUp(
                  step: 1,
                  child: RiderCard(
                    radius: 20,
                    color: t.chip,
                    borderColor: t.accLine,
                    semanticLabel: 'Request ${s.requestId} in progress. Track it',
                    onTap: () => context.go(Routes.assistTrack),
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                    child: Row(
                      spacing: 12,
                      children: [
                        BlinkDot(color: t.accText),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Help is on the way',
                                style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: t.text),
                              ),
                              Text('Request ${s.requestId} · track it', style: TextStyle(fontSize: 12, color: t.mute)),
                            ],
                          ),
                        ),
                        BmsIcon(RiderIcons.chevronRight, size: 16, color: t.mute, strokeWidth: 2.2),
                      ],
                    ),
                  ),
                ),
              ],
              const SizedBox(height: 14),
              FadeUp(
                step: 1,
                child: RiderCard(
                  padding: EdgeInsets.zero,
                  child: Column(
                    children: [
                      ClipRRect(
                        borderRadius: const BorderRadius.vertical(top: Radius.circular(21)),
                        child: SizedBox(
                          height: 120,
                          child: AssistMap(here: s.location, semanticLabel: 'Your location on the map'),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 8,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    s.locationLabel,
                                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: t.text),
                                  ),
                                ),
                                Text('GPS ±8 m', style: TextStyle(fontSize: 12, color: t.mute)),
                              ],
                            ),
                            if (vehicle != null)
                              Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  _Chip('${vehicle.model} · ${vehicle.registration}'),
                                  if (s.pack != null)
                                    _Chip(
                                      'Battery ${s.pack!.soc}%',
                                      color: s.pack!.soc < 15 ? t.bad : null,
                                      bg: s.pack!.soc < 15 ? t.badBg : null,
                                    ),
                                ],
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 14),
              const FadeUp(step: 2, child: _SosCard()),
              const SizedBox(height: 18),
              const FadeUp(step: 3, child: Kicker('What happened?')),
              const SizedBox(height: 8),
              FadeUp(
                step: 3,
                child: GridView.count(
                  crossAxisCount: 2,
                  mainAxisSpacing: 10,
                  crossAxisSpacing: 10,
                  childAspectRatio: 2.2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    for (final i in AssistIssue.values)
                      _IssueTile(
                        issue: i,
                        onTap: () {
                          cubit.pickIssue(i);
                          context.go(Routes.assistRequest);
                        },
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              FadeUp(
                step: 4,
                child: RiderCard(
                  radius: 18,
                  padding: const EdgeInsets.symmetric(horizontal: 14),
                  onTap: () => context.go(Routes.support),
                  semanticLabel: 'Talk to rider support',
                  child: SizedBox(
                    height: 52,
                    child: Row(
                      spacing: 10,
                      children: [
                        BmsIcon(RiderIcons.headset, size: 18, color: t.accText, strokeWidth: 2),
                        Expanded(
                          child: Text(
                            'Talk to rider support',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: t.text),
                          ),
                        ),
                        BmsIcon(RiderIcons.chevronRight, size: 16, color: t.mute, strokeWidth: 2.2),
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

class _Chip extends StatelessWidget {
  const _Chip(this.label, {this.color, this.bg});
  final String label;
  final Color? color;
  final Color? bg;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
      decoration: BoxDecoration(color: bg ?? t.surf2, borderRadius: BorderRadius.circular(9)),
      child: Text(
        label,
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: color ?? t.text),
      ),
    );
  }
}

class _SosCard extends StatelessWidget {
  const _SosCard();

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
      decoration: BoxDecoration(
        color: t.badBg,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: t.bad.withValues(alpha: 0.25)),
      ),
      child: Row(
        spacing: 12,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Accident or injury?',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: t.bad),
                ),
                Text('Calls 112 for emergency services.', style: TextStyle(fontSize: 12, color: t.text)),
              ],
            ),
          ),
          BmsTap(
            onTap: () => _confirm(context),
            radius: 32,
            color: const Color(0xFFB42727),
            semanticLabel: 'SOS, call emergency services',
            child: const SizedBox.square(
              dimension: 64,
              child: Center(
                child: Text(
                  'SOS',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.6,
                    color: RiderColors.white,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _confirm(BuildContext context) => showRiderSheet<void>(
    context,
    builder: (ctx) {
      final t = ctx.bms;
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Call emergency services?',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: t.text),
            ),
            const SizedBox(height: 4),
            Text(
              'This dials 112. Only use it for an accident or injury. For a breakdown, request help below.',
              style: TextStyle(fontSize: 13, color: t.mute),
            ),
            const SizedBox(height: 16),
            Row(
              spacing: 10,
              children: [
                Expanded(
                  child: BmsButton.secondary(label: 'Cancel', height: 50, onPressed: () => Navigator.of(ctx).pop()),
                ),
                Expanded(
                  child: BmsButton(
                    label: 'Call 112',
                    icon: RiderIcons.phone,
                    height: 50,
                    onPressed: () async {
                      Navigator.of(ctx).pop();
                      var ok = false;
                      try {
                        ok = await assistLauncher(Uri(scheme: 'tel', path: '112'));
                      } on Exception {
                        ok = false;
                      }
                      if (!ok && context.mounted) showBmsToast(context, 'Couldn’t start the call. Dial 112.');
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      );
    },
  );
}

class _IssueTile extends StatelessWidget {
  const _IssueTile({required this.issue, required this.onTap});
  final AssistIssue issue;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final (bg, fg) = issue.accent
        ? (t.acc, t.onAcc)
        : issue.critical
        ? (t.badBg, t.bad)
        : (t.surf2, t.text);
    return BmsTap(
      onTap: onTap,
      radius: 20,
      color: t.surf,
      border: Border.all(color: t.line),
      padding: const EdgeInsets.all(12),
      semanticLabel: issue.label,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
            alignment: Alignment.center,
            child: BmsIcon(issue.icon, size: 17, color: fg, strokeWidth: 2),
          ),
          Text(
            issue.label,
            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: t.text),
          ),
        ],
      ),
    );
  }
}
