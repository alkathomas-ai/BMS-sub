import 'dart:math' as math;

import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/format.dart';
import '../../../../core/rider_icons.dart';
import '../../../../core/rider_tokens.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/rider_widgets.dart';
import '../../../stations/domain/station_models.dart';
import '../../../stations/presentation/widgets/navigate_to_station.dart';
import '../cubit/reservation_cubit.dart';

/// 06 Reservation: 15-minute pack hold with countdown ring.
class ReservationPage extends StatelessWidget {
  const ReservationPage({super.key});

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
    final cubit = context.read<ReservationCubit>();
    return Scaffold(
      body: SafeArea(
        child: BlocConsumer<ReservationCubit, ReservationState>(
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
                            'Pack reserved',
                            textAlign: TextAlign.center,
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: t.text),
                          ),
                        ),
                      ),
                      const SizedBox(width: 44),
                    ],
                  ),
                ),
                Expanded(
                  child: switch (s.phase) {
                    HoldPhase.loading => Center(
                      child: Semantics(
                        label: 'Reserving a pack',
                        child: CircularProgressIndicator(color: t.accText),
                      ),
                    ),
                    HoldPhase.failure => Center(
                      child: BmsErrorState(
                        title: 'Couldn’t hold a pack',
                        message: s.error ?? '',
                        onRetry: cubit.load,
                      ),
                    ),
                    _ => _Hold(state: s),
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

class _Hold extends StatelessWidget {
  const _Hold({required this.state});
  final ReservationState state;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final r = context.rider;
    final cubit = context.read<ReservationCubit>();
    final rsv = state.reservation!;
    final active = state.phase == HoldPhase.active;
    return ListView(
      padding: const EdgeInsets.only(top: 18),
      children: [
        FadeUp(step: 1, child: _Countdown(state: state)),
        const SizedBox(height: 18),
        FadeUp(
          step: 2,
          child: RiderCard(
            radius: 24,
            child: Column(
              children: [
                Row(
                  children: [
                    Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(color: t.acc, borderRadius: BorderRadius.circular(14)),
                      alignment: Alignment.center,
                      child: const RiderFilledIcon.bolt(size: 20, color: RiderColors.ink),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            rsv.title,
                            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: t.text),
                          ),
                          Text(rsv.packLine, style: TextStyle(fontSize: 13, color: t.mute)),
                        ],
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                const RiderDivider(),
                const SizedBox(height: 14),
                Row(
                  children: [
                    BmsIcon(RiderIcons.bell, size: 16, color: t.mute),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        active
                            ? 'We’ll remind you when ${Reservation.reminderAt.inMinutes} minutes are left.'
                            : state.phase == HoldPhase.expired
                            ? 'Your hold ended and was marked as a no-show.'
                            : 'You cancelled this hold. The pack is back in the cabinet.',
                        style: TextStyle(fontSize: 13, color: t.mute),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 18),
        FadeUp(
          step: 3,
          child: RiderCard(
            radius: 20,
            dashed: true,
            borderColor: r.lineStrong,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
            child: Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(color: t.surf2, borderRadius: BorderRadius.circular(12)),
                  alignment: Alignment.center,
                  child: BmsIcon(RiderIcons.calendar, size: 18, color: t.text),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Charger slot',
                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: t.text),
                      ),
                      Text(
                        rsv.chargerSlot ?? 'None booked · 1 pack + 1 slot allowed',
                        style: TextStyle(fontSize: 12, color: t.mute),
                      ),
                    ],
                  ),
                ),
                Semantics(
                  button: true,
                  label: 'Book a charger slot',
                  excludeSemantics: true,
                  child: BmsPressable(
                    onTap: () => context.push(Routes.station(rsv.stationId)),
                    child: Padding(
                      padding: const EdgeInsets.all(6),
                      child: Text(
                        'Book',
                        style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: t.accText),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 14),
        FadeUp(
          step: 4,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                BmsIcon(RiderIcons.clock, size: 15, color: r.noteIcon),
                const SizedBox(width: 8),
                Expanded(
                  child: RichCopy(
                    'Arrive before the timer ends. If you’re late, your pack is released and the booking is '
                    'marked as a **no-show**.',
                    style: TextStyle(fontSize: 12, height: 1.45, color: t.mute),
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),
        FadeUp(
          step: 4,
          child: active ? _ActiveActions(state: state) : _EndedActions(onReserve: cubit.load),
        ),
      ],
    );
  }
}

class _ActiveActions extends StatelessWidget {
  const _ActiveActions({required this.state});
  final ReservationState state;

  /// Directions to the held station in Google Maps.
  Future<void> _navigate(BuildContext context) async {
    final station = await context.read<ReservationCubit>().station();
    if (!context.mounted) return;
    if (station == null) return showBmsToast(context, 'Couldn’t load the station');
    await navigateToStation(context, station);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final cubit = context.read<ReservationCubit>();
    final stationId = state.reservation!.stationId;
    return Column(
      children: [
        BmsButton(
          label: 'I’m at the station',
          icon: RiderIcons.scan,
          height: 58,
          radius: 20,
          onPressed: () => context.go(Routes.swapStart(stationId, from: Routes.reserve(stationId))),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: SizedBox(
                height: 50,
                child: BmsTap(
                  onTap: () => _navigate(context),
                  radius: 18,
                  color: t.surf,
                  border: Border.all(color: t.line),
                  semanticLabel: 'Navigate',
                  child: Center(
                    child: Text(
                      'Navigate',
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: t.text),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: SizedBox(
                height: 50,
                child: BmsTap(
                  onTap: state.cancelling ? null : () => _cancel(context, cubit),
                  radius: 18,
                  border: Border.all(color: t.line),
                  semanticLabel: 'Cancel hold',
                  child: Center(
                    child: state.cancelling
                        ? SizedBox.square(
                            dimension: 18,
                            child: CircularProgressIndicator(strokeWidth: 2, color: t.bad),
                          )
                        : Text(
                            'Cancel hold',
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: t.bad),
                          ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Future<void> _cancel(BuildContext context, ReservationCubit cubit) async {
    final ok = await showBmsConfirm(
      context,
      title: 'Cancel this hold?',
      message: 'Your reserved pack goes back to the cabinet for other riders.',
      confirmLabel: 'Cancel hold',
      cancelLabel: 'Keep it',
      destructive: true,
    );
    if (!ok) return;
    final done = await cubit.cancel();
    if (done && context.mounted) context.go(Routes.home);
  }
}

class _EndedActions extends StatelessWidget {
  const _EndedActions({required this.onReserve});
  final VoidCallback onReserve;

  @override
  Widget build(BuildContext context) => Column(
    children: [
      BmsButton(label: 'Reserve again', icon: RiderIcons.bookmark, height: 58, radius: 20, onPressed: onReserve),
      const SizedBox(height: 10),
      BmsButton.secondary(label: 'Back to home', height: 50, onPressed: () => context.go(Routes.home)),
    ],
  );
}

class _Countdown extends StatelessWidget {
  const _Countdown({required this.state});
  final ReservationState state;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final r = context.rider;
    return Semantics(
      label: 'Held for ${RiderFormat.countdown(state.remaining)} minutes remaining',
      excludeSemantics: true,
      child: SizedBox(
        height: 290,
        child: Stack(
          alignment: Alignment.center,
          children: [
            LoopAnimation(
              duration: const Duration(milliseconds: 1500),
              reverse: true,
              curve: Curves.easeInOut,
              still: 1,
              builder: (_, v, _) => Transform.scale(
                scale: 1 + 0.06 * v,
                child: Opacity(
                  opacity: 0.5 + 0.4 * v,
                  child: Container(
                    width: 250,
                    height: 250,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      boxShadow: [BoxShadow(color: r.glow, blurRadius: 30, spreadRadius: 10)],
                    ),
                  ),
                ),
              ),
            ),
            LoopAnimation(
              duration: const Duration(seconds: 20),
              builder: (_, v, _) => Transform.rotate(
                angle: v * 2 * math.pi,
                child: CustomPaint(size: const Size.square(270), painter: _DottedRingPainter(t.line)),
              ),
            ),
            TweenAnimationBuilder<double>(
              tween: Tween(end: state.fraction),
              duration: const Duration(seconds: 1),
              builder: (_, v, _) => CustomPaint(
                size: const Size.square(230),
                painter: _HoldRingPainter(progress: v, track: r.ringTrack),
              ),
            ),
            Container(
              width: 170,
              height: 170,
              decoration: BoxDecoration(
                color: t.surf,
                shape: BoxShape.circle,
                border: Border.all(color: t.line),
                boxShadow: const [BoxShadow(color: Color(0x1A0A0C0F), offset: Offset(0, 18), blurRadius: 40)],
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    'HELD FOR',
                    style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, letterSpacing: 0.96, color: t.mute),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    RiderFormat.countdown(state.remaining),
                    style: TextStyle(
                      fontSize: 48,
                      height: 1,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -1.9,
                      color: t.text,
                      fontFeatures: const [FontFeature.tabularFigures()],
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text('min remaining', style: TextStyle(fontSize: 13, color: t.mute)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _DottedRingPainter extends CustomPainter {
  _DottedRingPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    const radius = 128.0 * 270 / 270;
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    const step = 10 / radius; // dash 2 + gap 8
    for (var a = 0.0; a < 2 * math.pi; a += step) {
      canvas.drawArc(Rect.fromCircle(center: c, radius: radius), a, 2 / radius, false, p);
    }
  }

  @override
  bool shouldRepaint(_DottedRingPainter old) => old.color != color;
}

class _HoldRingPainter extends CustomPainter {
  _HoldRingPainter({required this.progress, required this.track});
  final double progress;
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(center: size.center(Offset.zero), radius: 100);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = bmsThin(14)
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, 2 * math.pi, false, p..color = track);
    if (progress > 0) {
      paintBmsArc(
        canvas,
        rect,
        start: -math.pi / 2,
        sweep: 2 * math.pi * progress,
        color: RiderColors.lime,
        stroke: bmsThin(14),
        knob: true,
      );
    }
  }

  @override
  bool shouldRepaint(_HoldRingPainter old) => old.progress != progress || old.track != track;
}
