import 'dart:math' as math;

import 'package:bms_core/bms_core.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/routes.dart';
import '../../../../core/rider_icons.dart';
import '../../../../core/rider_tokens.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/rider_widgets.dart';
import '../../domain/charge_spots.dart';
import '../../domain/charging_models.dart';
import '../cubit/charge_flow_cubit.dart';
import '../widgets/charge_chrome.dart';
import '../widgets/charge_flow_scope.dart';

/// Things to do nearby while charging (13f). Demo content from the artifact.
class _Idea {
  const _Idea(this.title, this.sub, this.icon, this.tone, {this.minutes});
  final String title;
  final String sub;
  final String icon;

  /// 0 lime, 1 blue, 2 amber.
  final int tone;

  /// How long it takes; "Fits ✓" when charging is done by then.
  final int? minutes;
}

const _ideas = [
  _Idea('Lulu Mall', 'Shopping · 400 m walk', RiderIcons.bag, 0),
  _Idea('PVR Cinemas · 12:30 show', 'Movie · 2 h 10 m · 650 m', RiderIcons.film, 1, minutes: 130),
  _Idea('Café Coffee Day', 'Coffee · 120 m', RiderIcons.coffee, 2),
];

/// 13f Charge · Charging, you’re free to go: live ring, time / energy /
/// cost, ideas nearby, notify at 100% and "Stop charging".
class ChargeSessionPage extends StatelessWidget {
  const ChargeSessionPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ChargeFlowCubit>();
    final s = context.watch<ChargeFlowCubit>().state;
    final session = s.session;
    if (session == null) return const SizedBox.shrink();
    final full = session.status == ChargingStatus.full || session.soc >= 100;
    final fullAt = cubit.now.add(session.timeToFull);
    return Scaffold(
      body: Stack(
        children: [
          Positioned.fill(
            child: SafeArea(
              bottom: false,
              child: ListView(
                padding: const EdgeInsets.fromLTRB(20, 10, 20, 200),
                children: [
                  FadeUp(child: ChargeStepHeader(header: 'Charging · ${session.stationName}', step: 4)),
                  const SizedBox(height: 14),
                  const FadeUp(step: 1, child: ChargeProgress(step: 4)),
                  const SizedBox(height: 14),
                  FadeUp(
                    step: 2,
                    child: Column(
                      children: [
                        _Ring(session: session),
                        const SizedBox(height: 4),
                        RiderPill(
                          label: full
                              ? 'Battery full · unplug when you’re ready'
                              : 'Full in ${chargeDuration(session.timeToFull)} · at ${BmsFormat.hm(fullAt)}',
                          weight: FontWeight.w700,
                          icon: full ? RiderIcons.check : null,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  FadeUp(
                    step: 3,
                    child: Row(
                      spacing: 8,
                      children: [
                        _Stat(value: chargeDuration(session.elapsed), label: 'charging'),
                        _Stat(value: '${session.energyKwh.toStringAsFixed(1)} kWh', label: 'energy'),
                        _Stat(value: BmsFormat.inr(session.costInr), label: 'so far'),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  FadeUp(step: 4, child: _FreeToGo(timeToFull: session.timeToFull)),
                  const SizedBox(height: 14),
                  FadeUp(
                    step: 5,
                    child: _NotifySwitch(
                      on: session.notifyAtFull,
                      onChanged: (v) => cubit.setNotify(notify: v),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 0,
            right: 0,
            bottom: 0,
            child: ChargeBottomBar(
              top: 14,
              children: [
                ChargeButton(
                  label: 'Stop charging · ${BmsFormat.inr(session.costInr)} so far',
                  loading: s.busy,
                  onPressed: () async {
                    if (await cubit.stop() && context.mounted) {
                      ChargeFlowScope.go(context, Routes.chargeUnplug, commit: true);
                    }
                  },
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _Ring extends StatelessWidget {
  const _Ring({required this.session});
  final ChargingSession session;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final r = context.rider;
    final pct = session.soc.round();
    return Semantics(
      label: 'Battery at $pct percent, ${session.rangeKm} kilometres of range',
      excludeSemantics: true,
      child: SizedBox.square(
        dimension: 210,
        child: Stack(
          alignment: Alignment.center,
          children: [
            Container(
              width: 190,
              height: 190,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(colors: [r.halo, r.halo.withValues(alpha: 0)]),
              ),
            ),
            TweenAnimationBuilder<double>(
              tween: Tween(end: session.soc / 100),
              duration: const Duration(milliseconds: 1200),
              curve: Curves.easeOutCubic,
              builder: (_, p, _) => CustomPaint(
                size: const Size.square(210),
                painter: _RingPainter(progress: p, track: t.surf2),
              ),
            ),
            Column(
              mainAxisSize: MainAxisSize.min,
              spacing: 2,
              children: [
                LoopAnimation(
                  duration: const Duration(milliseconds: 1400),
                  reverse: true,
                  still: 1,
                  builder: (_, v, child) => Opacity(opacity: 0.35 + 0.65 * v, child: child),
                  child: BmsIcon(RiderIcons.bolt, size: 22, color: t.accText),
                ),
                Text(
                  '$pct%',
                  style: TextStyle(
                    fontSize: 46,
                    height: 1,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -1.38,
                    color: t.text,
                  ),
                ),
                Text('${session.rangeKm} km range', style: TextStyle(fontSize: 13, color: t.mute)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.progress, required this.track});
  final double progress;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    // The artifact's 160-unit viewBox, r = 70, stroke 10, scaled to [size].
    final k = size.width / 160;
    final rect = Rect.fromCircle(center: size.center(Offset.zero), radius: 70 * k);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = bmsThin(10 * k)
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, 2 * math.pi, false, p..color = track);
    if (progress > 0) {
      paintBmsArc(
        canvas,
        rect,
        start: -math.pi / 2,
        sweep: 2 * math.pi * progress.clamp(0, 1),
        color: RiderColors.lime,
        stroke: bmsThin(10 * k),
        knob: true,
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.progress != progress || old.track != track;
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Expanded(
      child: MergeSemantics(
        child: RiderCard(
          radius: 18,
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                alignment: Alignment.centerLeft,
                child: Text(
                  value,
                  style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: t.text),
                ),
              ),
              Text(label, style: TextStyle(fontSize: 12, color: t.mute)),
            ],
          ),
        ),
      ),
    );
  }
}

class _FreeToGo extends StatelessWidget {
  const _FreeToGo({required this.timeToFull});
  final Duration timeToFull;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return RiderCard(
      radius: 22,
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          MergeSemantics(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 2,
              children: [
                Text(
                  'You’re free to go',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: t.text),
                ),
                Text(
                  'Your scooter is locked to the charger. We’ll ping you when it’s full.',
                  style: TextStyle(fontSize: 13, color: t.mute),
                ),
              ],
            ),
          ),
          for (final idea in _ideas) _IdeaRow(idea: idea, timeToFull: timeToFull),
        ],
      ),
    );
  }
}

class _IdeaRow extends StatelessWidget {
  const _IdeaRow({required this.idea, required this.timeToFull});
  final _Idea idea;
  final Duration timeToFull;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final (bg, fg) = switch (idea.tone) {
      1 => (t.infoBg, t.info),
      2 => (t.warnBg, t.warn),
      _ => (t.chip, t.accText),
    };
    final fits = idea.minutes == null || timeToFull.inMinutes <= idea.minutes!;
    return MergeSemantics(
      child: Row(
        children: [
          ChargeIconTile(icon: idea.icon, background: bg, foreground: fg, size: 40),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 1,
              children: [
                Text(
                  idea.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: t.text),
                ),
                Text(idea.sub, style: TextStyle(fontSize: 12, color: t.mute)),
              ],
            ),
          ),
          Text(
            fits ? 'Fits ✓' : 'Too long',
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: fits ? t.accText : t.warn),
          ),
        ],
      ),
    );
  }
}

class _NotifySwitch extends StatelessWidget {
  const _NotifySwitch({required this.on, required this.onChanged});
  final bool on;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Semantics(
      toggled: on,
      label: 'Notify me at 100% and 10 minutes before',
      excludeSemantics: true,
      child: BmsTap(
        onTap: () => onChanged(!on),
        radius: 20,
        color: t.surf,
        border: Border.all(color: t.line),
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    'Notify me at 100%',
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: t.text),
                  ),
                  Text('and 10 minutes before', style: TextStyle(fontSize: 12, color: t.mute)),
                ],
              ),
            ),
            AnimatedContainer(
              duration: BmsMotion.fast,
              width: 46,
              height: 28,
              padding: const EdgeInsets.all(3),
              alignment: on ? Alignment.centerRight : Alignment.centerLeft,
              decoration: BoxDecoration(
                color: on ? RiderColors.lime : t.surf2,
                borderRadius: BorderRadius.circular(999),
              ),
              child: Container(
                width: 22,
                height: 22,
                decoration: const BoxDecoration(color: RiderColors.white, shape: BoxShape.circle),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
