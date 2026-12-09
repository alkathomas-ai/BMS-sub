import 'dart:math' as math;

import 'package:bms_core/bms_core.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/format.dart';
import '../../../../core/rider_icons.dart';
import '../../../../core/rider_tokens.dart';
import '../../../../core/ui_state.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/rider_widgets.dart';
import '../../domain/charging_models.dart';
import '../cubit/charging_cubit.dart';

/// 12 Charging session: live plug-in charging at a station charger.
class ChargingPage extends StatelessWidget {
  const ChargingPage({super.key});

  void _back(BuildContext context) {
    final nav = Navigator.of(context);
    if (nav.canPop()) {
      nav.pop();
    } else {
      context.go(Routes.home);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final cubit = context.read<ChargingCubit>();
    return Scaffold(
      body: SafeArea(
        child: BlocConsumer<ChargingCubit, ChargingState>(
          listenWhen: (a, b) => b.message != null && a.message?.id != b.message!.id,
          listener: (context, s) => showBmsToast(context, s.message!.text),
          builder: (context, s) => Padding(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                FadeUp(
                  child: Row(
                    children: [
                      RiderBackButton(onTap: () => _back(context)),
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(
                            'Charging',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: t.text),
                          ),
                        ),
                      ),
                      const RiderPill(
                        label: 'Live',
                        weight: FontWeight.w700,
                        padding: EdgeInsets.symmetric(horizontal: 11, vertical: 7),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: switch (s.status) {
                    LoadStatus.loading => Center(
                      child: Semantics(
                        label: 'Connecting to the charger',
                        child: CircularProgressIndicator(color: t.accText),
                      ),
                    ),
                    LoadStatus.failure => Center(
                      child: BmsErrorState(
                        title: 'Couldn’t start charging',
                        message: s.error ?? '',
                        onRetry: cubit.start,
                      ),
                    ),
                    LoadStatus.ready => _Session(state: s),
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Session extends StatelessWidget {
  const _Session({required this.state});
  final ChargingState state;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final cubit = context.read<ChargingCubit>();
    final s = state.session!;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(
          child: ListView(
            padding: const EdgeInsets.only(top: 14),
            children: [
              FadeUp(
                step: 1,
                child: RiderSegmented<ChargingMode>(
                  semanticLabel: 'Charging mode',
                  track: t.surf,
                  bordered: true,
                  padding: 4,
                  radius: 18,
                  innerRadius: 14,
                  height: 50,
                  fontSize: 14,
                  shadow: false,
                  selectedColor: t.acc,
                  selectedText: RiderColors.ink,
                  value: s.mode,
                  onChanged: cubit.setMode,
                  segments: [for (final m in ChargingMode.values) RiderSegment(m, m.title, sub: m.sub)],
                ),
              ),
              const SizedBox(height: 14),
              FadeUp(step: 2, child: _Ring(session: s)),
              const SizedBox(height: 14),
              FadeUp(
                step: 3,
                child: Row(
                  children: [
                    for (final (i, (icon, value, label)) in [
                      (RiderIcons.clock, RiderFormat.hoursMinutes(s.timeToFull), 'to full'),
                      (RiderIcons.bolt, '+${s.energyAddedKwh.toStringAsFixed(1)} kWh', 'added'),
                      (RiderIcons.road, '${s.rangeAtFullKm} km', 'range at full'),
                    ].indexed) ...[
                      if (i > 0) const SizedBox(width: 10),
                      Expanded(
                        child: _StatTile(icon: icon, value: value, label: label),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 14),
              FadeUp(step: 4, child: _ChargerCard(session: s)),
              const SizedBox(height: 14),
              FadeUp(
                step: 5,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Row(
                    children: [
                      BmsIcon(RiderIcons.bell, size: 18, color: t.accText),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Text(
                          'Notify me when it reaches 100%',
                          style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: t.text),
                        ),
                      ),
                      Switch(
                        value: s.notifyAtFull,
                        onChanged: (v) => cubit.setNotify(notify: v),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        FadeUp(
          step: 5,
          child: SizedBox(
            height: 56,
            child: BmsTap(
              onTap: state.stopping ? null : () => _stop(context, cubit),
              radius: 18,
              border: Border.all(color: t.bad, width: 1.5),
              semanticLabel: 'Stop charging',
              child: Center(
                child: state.stopping
                    ? SizedBox.square(dimension: 18, child: CircularProgressIndicator(strokeWidth: 2, color: t.bad))
                    : Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Container(
                            width: 12,
                            height: 12,
                            decoration: BoxDecoration(color: t.bad, borderRadius: BorderRadius.circular(2)),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            'Stop charging',
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: t.bad),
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

  Future<void> _stop(BuildContext context, ChargingCubit cubit) async {
    final ok = await showBmsConfirm(
      context,
      title: 'Stop charging?',
      message: 'The session ends now and the energy used is charged to your wallet.',
      confirmLabel: 'Stop charging',
      cancelLabel: 'Keep charging',
      destructive: true,
    );
    if (!ok) return;
    final stopped = await cubit.stop();
    if (stopped == null || !context.mounted) return;
    showBmsToast(context, 'Charging stopped · ${BmsFormat.inr(stopped.costInr)} charged to wallet');
    context.go(Routes.home);
  }
}

class _Ring extends StatelessWidget {
  const _Ring({required this.session});
  final ChargingSession session;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final r = context.rider;
    final soc = session.soc.round();
    return Semantics(
      label: 'Battery at $soc percent, ${session.statusLabel}',
      excludeSemantics: true,
      child: SizedBox(
        height: 262,
        child: Stack(
          alignment: Alignment.center,
          children: [
            LoopAnimation(
              duration: const Duration(milliseconds: 1500),
              reverse: true,
              curve: Curves.easeInOut,
              still: 1,
              builder: (_, v, _) => Opacity(
                opacity: 0.5 + 0.5 * v,
                child: Transform.scale(
                  scale: 0.96 + 0.08 * v,
                  child: Container(
                    width: 250,
                    height: 250,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: RadialGradient(colors: [r.halo, r.halo.withValues(alpha: 0)]),
                    ),
                  ),
                ),
              ),
            ),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: reduceMotion(context) ? session.soc / 100 : 0, end: session.soc / 100),
              duration: const Duration(milliseconds: 1800),
              curve: Curves.easeOutCubic,
              builder: (_, p, _) => LoopAnimation(
                duration: const Duration(milliseconds: 1600),
                builder: (_, flow, _) => CustomPaint(
                  size: const Size.square(240),
                  painter: _ChargeRingPainter(progress: p, track: t.surf2, flow: flow),
                ),
              ),
            ),
            Container(
              width: 176,
              height: 176,
              decoration: BoxDecoration(
                color: t.surf,
                shape: BoxShape.circle,
                border: Border.all(color: t.line),
                boxShadow: const [BoxShadow(color: Color(0x1F000000), offset: Offset(0, 20), blurRadius: 40)],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  LoopAnimation(
                    duration: const Duration(milliseconds: 700),
                    reverse: true,
                    builder: (_, v, child) => Transform.scale(scale: 1 + 0.15 * v, child: child),
                    child: RiderFilledIcon.bolt(size: 26, color: t.accText),
                  ),
                  Text.rich(
                    TextSpan(
                      children: [
                        TextSpan(text: '$soc'),
                        const TextSpan(text: '%', style: TextStyle(fontSize: 22)),
                      ],
                    ),
                    style: TextStyle(fontSize: 46, height: 1, fontWeight: FontWeight.w800, color: t.text),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    session.statusLabel,
                    style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: t.mute),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ChargeRingPainter extends CustomPainter {
  _ChargeRingPainter({required this.progress, required this.track, required this.flow});
  final double progress;
  final Color track;

  /// 0–1 phase of the energy-flow dashes.
  final double flow;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(center: size.center(Offset.zero), radius: 100);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 14
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, 2 * math.pi, false, p..color = track);
    if (progress <= 0) return;
    final sweep = 2 * math.pi * progress;
    canvas.drawArc(rect, -math.pi / 2, sweep, false, p..color = RiderColors.lime);
    // Energy flow: 6-unit dashes every 60 units along the arc, moving forward.
    final dash = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round
      ..color = const Color(0x8CFFFFFF);
    const radius = 100.0;
    for (var d = flow * 60; d < sweep * radius; d += 60) {
      final start = -math.pi / 2 + d / radius;
      final len = math.min(6 / radius, sweep - d / radius);
      if (len > 0) canvas.drawArc(rect, start, len, false, dash);
    }
  }

  @override
  bool shouldRepaint(_ChargeRingPainter old) => old.progress != progress || old.flow != flow || old.track != track;
}

class _StatTile extends StatelessWidget {
  const _StatTile({required this.icon, required this.value, required this.label});
  final String icon;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return RiderCard(
      radius: 18,
      padding: const EdgeInsets.all(12),
      semanticLabel: '$value $label',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          BmsIcon(icon, size: 18, color: t.accText),
          const SizedBox(height: 8),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: t.text),
          ),
          Text(label, style: TextStyle(fontSize: 11, color: t.mute)),
        ],
      ),
    );
  }
}

class _ChargerCard extends StatelessWidget {
  const _ChargerCard({required this.session});
  final ChargingSession session;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return RiderCard(
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          // Port illustration stands in for the artifact's port photo.
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(14),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFF2A2F37), Color(0xFF0E1013)],
              ),
            ),
            alignment: Alignment.center,
            child: const BmsIcon(RiderIcons.plug, size: 24, color: RiderColors.lime),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${session.stationName} · ${session.chargerName}',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: t.text),
                ),
                Text(
                  '${session.connector} plug · ${_kw(session.mode.powerKw)} kW · Connected',
                  style: TextStyle(fontSize: 12, color: t.mute),
                ),
              ],
            ),
          ),
          LoopAnimation(
            duration: const Duration(milliseconds: 1200),
            builder: (_, v, _) => Row(
              children: [
                for (var i = 0; i < 3; i++) ...[
                  if (i > 0) const SizedBox(width: 3),
                  Opacity(
                    opacity: 0.35 + 0.65 * (1 - ((v - i * 0.2) % 1 - 0.5).abs() * 2).clamp(0.0, 1.0),
                    child: Container(
                      width: 5,
                      height: 18,
                      decoration: BoxDecoration(color: t.accText, borderRadius: BorderRadius.circular(2)),
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }

  static String _kw(double v) => v % 1 == 0 ? v.toStringAsFixed(0) : v.toStringAsFixed(1);
}
