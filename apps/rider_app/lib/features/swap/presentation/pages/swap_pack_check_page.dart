import 'dart:math' as math;

import 'package:bms_core/bms_core.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/rider_icons.dart';
import '../../../../core/rider_tokens.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/pack_glyph.dart';
import '../../../../core/widgets/rider_widgets.dart';
import '../../domain/swap_models.dart';
import '../cubit/swap_cubit.dart';
import '../widgets/swap_chrome.dart';
import '../widgets/swap_flow_scope.dart';

/// 07f Swap · Checking pack. Auto-advances when the cabinet accepts the pack.
/// The rejected state is not in the artifacts; it reuses the locked banner style.
class SwapPackCheckPage extends StatelessWidget {
  const SwapPackCheckPage({super.key});

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SwapCubit>();
    final state = context.watch<SwapCubit>().state;
    final s = state.session!;
    final rejected = s.status == SwapStatus.packRejected;
    return SwapPageScaffold(
      title: rejected ? 'We couldn’t accept this pack' : 'Checking your pack',
      subtitle: rejected
          ? 'Take the pack back out of **${s.returnBay.label}** and try again.'
          : 'The cabinet is reading ${s.returnedPack.id}. This only takes a moment.',
      body: [
        if (rejected)
          FadeUp(step: 3, child: _RejectedBanner(reason: s.rejectionReason ?? 'The cabinet could not read the pack.'))
        else
          FadeUp(step: 3, child: _Spinner(soc: s.returnedPack.soc)),
        FadeUp(step: 4, child: _Readout(pack: s.returnedPack)),
      ],
      bottom: rejected
          ? FadeUp(
              step: 5,
              child: SwapButtonRow(
                secondary: SwapSecondaryButton(
                  label: 'Cancel swap',
                  danger: true,
                  onPressed: () => confirmCancelSwap(context, cubit),
                ),
                primary: SwapPrimaryButton(
                  label: 'Try again',
                  icon: RiderIcons.history,
                  loading: state.busy,
                  onPressed: cubit.openCabinet,
                ),
              ),
            )
          : null,
    );
  }
}

class _Spinner extends StatelessWidget {
  const _Spinner({required this.soc});
  final int soc;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Semantics(
      label: 'Reading pack',
      child: SizedBox(
        height: 220,
        child: Center(
          child: SizedBox.square(
            dimension: 200,
            child: Stack(
              alignment: Alignment.center,
              children: [
                LoopAnimation(
                  duration: const Duration(seconds: 1),
                  builder: (_, v, _) => Transform.rotate(
                    angle: v * 2 * math.pi,
                    child: CustomPaint(size: const Size.square(200), painter: _ArcPainter(t.surf2)),
                  ),
                ),
                LargePackGlyph(segments: packSegments(context, soc)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ArcPainter extends CustomPainter {
  _ArcPainter(this.track);
  final Color track;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(center: size.center(Offset.zero), radius: size.width / 2 * 78 / 85);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = bmsThin(8 * size.width / 170)
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, 2 * math.pi, false, p..color = track);
    paintBmsArc(
      canvas,
      rect,
      start: -math.pi / 2,
      sweep: math.pi / 2,
      color: RiderColors.lime,
      stroke: bmsThin(8 * size.width / 170),
      knob: true,
    );
  }

  @override
  bool shouldRepaint(_ArcPainter old) => old.track != track;
}

class _Readout extends StatelessWidget {
  const _Readout({required this.pack});
  final PackInfo pack;

  @override
  Widget build(BuildContext context) {
    final rows = [
      (RiderIcons.idCard, 'Pack ID', pack.id),
      (RiderIcons.bolt, 'Charge', '${pack.soc}%'),
      (RiderIcons.thermometer, 'Temperature', pack.tempC == null ? '—' : BmsFormat.celsius(pack.tempC!)),
    ];
    final t = context.bms;
    return RiderCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const RiderDivider(),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 12),
              child: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(color: t.surf2, borderRadius: BorderRadius.circular(11)),
                    alignment: Alignment.center,
                    child: BmsIcon(rows[i].$1, size: 16, color: t.text),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      rows[i].$2,
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: t.text),
                    ),
                  ),
                  Text(
                    rows[i].$3,
                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w800, color: t.text),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _RejectedBanner extends StatelessWidget {
  const _RejectedBanner({required this.reason});
  final String reason;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(color: t.badBg, borderRadius: BorderRadius.circular(18)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(color: t.bad, borderRadius: BorderRadius.circular(10)),
              alignment: Alignment.center,
              child: const BmsIcon(RiderIcons.alertMark, size: 16, color: RiderColors.white, strokeWidth: 2.6),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Pack not accepted',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: t.bad),
                  ),
                  const SizedBox(height: 2),
                  Text(reason, style: TextStyle(fontSize: 13, height: 1.4, color: t.mute)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
