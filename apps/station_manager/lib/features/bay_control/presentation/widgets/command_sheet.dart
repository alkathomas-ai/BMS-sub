import 'dart:async';
import 'dart:math' as math;

import 'package:bms_core/bms_core.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/icons.dart';
import '../../../../core/ui/motion.dart';
import '../../../../core/ui/sm_controls.dart';
import '../../../../core/ui/sm_sheet.dart';
import '../../../../core/ui/sm_type.dart';
import '../cubit/command_cubit.dart';

/// Opens the confirm → pending → done / failed sheet for a remote command.
/// Completes with true once the controller acknowledged it.
Future<bool> showCommandSheet(
  BuildContext context, {
  required String label,
  required String target,
  required String icon,
  required BmsTone tone,
  required Future<Result<Object?>> Function() run,
}) async {
  var acknowledged = false;
  await showSmSheet<void>(
    context,
    builder: (_) => BlocProvider(
      create: (_) => CommandCubit(run),
      child: BlocConsumer<CommandCubit, CommandState>(
        listener: (_, s) => acknowledged = s.phase == CommandPhase.ok,
        builder: (ctx, s) => PopScope(
          canPop: s.phase != CommandPhase.pending,
          child: AnimatedSize(
            duration: BmsMotion.fast,
            child: _CommandBody(label: label, target: target, icon: icon, tone: tone, state: s),
          ),
        ),
      ),
    ),
  );
  return acknowledged;
}

class _CommandBody extends StatelessWidget {
  const _CommandBody({
    required this.label,
    required this.target,
    required this.icon,
    required this.tone,
    required this.state,
  });
  final String label;
  final String target;
  final String icon;
  final BmsTone tone;
  final CommandState state;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final cubit = context.read<CommandCubit>();
    final muted = BmsType.meta.copyWith(color: t.mute, fontWeight: FontWeight.w500);
    final title = SmType.section.copyWith(color: t.text);
    switch (state.phase) {
      case CommandPhase.confirm:
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 14,
          children: [
            SmSheetTitle(
              title: '$label?',
              subtitle: target,
              leading: SmIconTile(icon: icon, tone: tone, size: 48, radius: 15, iconSize: 24),
            ),
            Text(
              'The controller has 15 seconds to confirm. If it doesn’t, nothing changes and you can retry.',
              style: muted.copyWith(height: 1.45),
            ),
            SmPrimaryButton(label: 'Send command', onPressed: () => unawaited(cubit.send())),
          ],
        );
      case CommandPhase.pending:
        return Semantics(
          liveRegion: true,
          label: '$label pending',
          child: Column(
            spacing: 12,
            children: [
              const _CountdownRing(),
              Text('$label · pending', style: title.copyWith(fontSize: 18)),
              Text('Waiting up to 15 s for the controller', style: muted),
              const SizedBox(height: 8),
            ],
          ),
        );
      case CommandPhase.ok:
        final secs = ((state.latency?.inMilliseconds ?? 0) / 1000).clamp(0.1, 15).toStringAsFixed(1);
        return Semantics(
          liveRegion: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              Center(
                child: Container(
                  width: 84,
                  height: 84,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(color: t.acc, shape: BoxShape.circle),
                  child: BmsIcon(BmsIcons.check, size: 40, color: t.onAcc, strokeWidth: 2.6),
                ),
              ),
              Text('$label · done', textAlign: TextAlign.center, style: title),
              Text(
                'Acknowledged by the controller in $secs s${state.commandId == null ? '' : ' · ${state.commandId}'}',
                textAlign: TextAlign.center,
                style: muted,
              ),
              SmPrimaryButton(label: 'Done', onPressed: () => Navigator.of(context).pop()),
            ],
          ),
        );
      case CommandPhase.fail:
        return Semantics(
          liveRegion: true,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 14,
            children: [
              SmSheetTitle(
                title: '$label didn’t go through',
                subtitle: state.error,
                leading: const SmIconTile(
                  icon: BmsIcons.close,
                  tone: BmsTone.bad,
                  size: 48,
                  radius: 15,
                  iconSize: 24,
                  stroke: 2.4,
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                decoration: BoxDecoration(color: t.surf2, borderRadius: BorderRadius.circular(12)),
                child: Row(
                  spacing: 8,
                  children: [
                    BmsIcon(BmsIcons.shield, size: 15, color: t.mute, strokeWidth: 1.9),
                    Expanded(
                      child: Text(
                        'Nothing changed on the bay, so retrying is safe.',
                        style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
                      ),
                    ),
                  ],
                ),
              ),
              Row(
                spacing: 10,
                children: [
                  Expanded(
                    flex: 10,
                    child: SmSecondaryButton(label: 'Cancel', onPressed: () => Navigator.of(context).pop()),
                  ),
                  Expanded(
                    flex: 14,
                    child: SmPrimaryButton(
                      label: 'Retry',
                      icon: BmsIcons.cycle,
                      onPressed: () => unawaited(cubit.send()),
                    ),
                  ),
                ],
              ),
            ],
          ),
        );
    }
  }
}

/// 104px ring counting down 15 s with a spinning arc in the centre.
class _CountdownRing extends StatefulWidget {
  const _CountdownRing();

  @override
  State<_CountdownRing> createState() => _CountdownRingState();
}

class _CountdownRingState extends State<_CountdownRing> with TickerProviderStateMixin {
  late final AnimationController _count = AnimationController(vsync: this, duration: const Duration(seconds: 15));
  late final AnimationController _spin = AnimationController(vsync: this, duration: const Duration(seconds: 1));

  @override
  void dispose() {
    _count.dispose();
    _spin.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    if (!reduceMotion(context)) {
      if (!_count.isAnimating && _count.value == 0) unawaited(_count.forward());
      if (!_spin.isAnimating) _spin.repeat();
    }
    return SizedBox.square(
      dimension: 104,
      child: AnimatedBuilder(
        animation: _count,
        builder: (_, child) => CustomPaint(painter: _RingPainter(1 - _count.value, t.surf2, t.accText), child: child),
        child: Center(
          child: RotationTransition(
            turns: _spin,
            child: BmsIcon(SmIcons.spinnerArc, size: 28, color: t.accText, strokeWidth: 2.6),
          ),
        ),
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter(this.remaining, this.track, this.color);
  final double remaining;
  final Color track;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final scale = size.width / 100;
    final rect = Rect.fromCircle(center: size.center(Offset.zero), radius: 44 * scale);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = bmsThin(8 * scale)
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 0, math.pi * 2, false, p..color = track);
    if (remaining > 0) {
      paintBmsArc(
        canvas,
        rect,
        start: -math.pi / 2,
        sweep: math.pi * 2 * remaining,
        color: color,
        stroke: bmsThin(8 * scale),
      );
    }
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.remaining != remaining || old.color != color;
}
