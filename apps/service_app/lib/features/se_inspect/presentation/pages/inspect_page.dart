import 'dart:math' as math;

import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/svc_icons.dart';
import '../../../../core/widgets/widgets.dart';
import '../cubit/inspect_cubit.dart';

/// SE 04 Battery inspection (SM-UI-v2).
/// Grows a fixed tile height with the user's text scale.
double _ts(BuildContext c, double v) => MediaQuery.textScalerOf(c).scale(v);

class InspectPage extends StatelessWidget {
  const InspectPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(create: (_) => InspectCubit(), child: const _InspectView());
}

class _InspectView extends StatelessWidget {
  const _InspectView();

  /// Shown once the button's check has been seen: confirm, then leave.
  void _recorded(BuildContext context, InspectCubit c) {
    final s = c.state;
    showBmsToast(
      context,
      s.flagsPack ? 'Inspection recorded · ${s.packId} flagged for the Inventory Manager' : 'Inspection recorded',
    );
    context.canPop() ? context.pop() : context.go(Routes.seJobs);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return BlocBuilder<InspectCubit, InspectState>(
      builder: (context, s) {
        final c = context.read<InspectCubit>();
        return SvcScreen(
          gap: 12,
          bottomBar: BmsActionButton(
            label: 'Save · attach to WO-1042',
            successLabel: 'Recorded',
            height: 56,
            radius: 18,
            onPressed: () async {
              c.record();
              return true;
            },
            onSuccess: () => _recorded(context, c),
          ),
          children: [
            SvcHeaderRow(
              onBack: () => context.canPop() ? context.pop() : context.go(Routes.seJobs),
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'YOU INSPECT · PACK ${s.packId}',
                    style: SvcText.s(12, color: t.accText, weight: FontWeight.w700),
                  ),
                  Text('Battery inspection', style: SvcText.h1(20, t.text)),
                ],
              ),
            ),
            const _CellsCard(temps: InspectState.cellTemps),
            IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(child: _HealthCard(soh: s.soh)),
                  const SizedBox(width: 8),
                  const Expanded(child: _SpreadCard()),
                ],
              ),
            ),
            Text('Your verdict', style: SvcText.strong(14, t.text)),
            Row(
              children: [
                for (final (i, v) in Verdict.values.indexed) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: _VerdictOption(verdict: v, selected: s.verdict == v, onTap: () => c.setVerdict(v)),
                  ),
                ],
              ],
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.baseline,
              textBaseline: TextBaseline.alphabetic,
              children: [
                Text('Pack photos', style: SvcText.strong(14, t.text)),
                Text('${s.photos} added', style: SvcText.s(12, color: t.mute)),
              ],
            ),
            Row(
              children: [
                for (var i = 0; i < s.photos; i++) ...[
                  Expanded(child: _PhotoDone(n: i + 1)),
                  const SizedBox(width: 8),
                ],
                Expanded(
                  child: _DashedAction(
                    label: 'Camera',
                    icon: SvcIcons.cameraAlt,
                    semantic: 'Take photo',
                    border: t.line,
                    onTap: s.photos < 2 ? c.addPhoto : null,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _DashedAction(
                    label: 'Upload',
                    icon: 'M12 16V4M7 9l5-5 5 5M4 15v3a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2v-3',
                    semantic: 'Upload photo',
                    border: t.line2,
                    onTap: s.photos < 2 ? c.addPhoto : null,
                  ),
                ),
                for (var i = s.photos; i < 2; i++) ...[const SizedBox(width: 8), const Expanded(child: SizedBox())],
              ],
            ),
          ],
        );
      },
    );
  }
}

class _CellsCard extends StatelessWidget {
  const _CellsCard({required this.temps});
  final List<int> temps;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final hottest = temps.reduce(math.max);
    return Semantics(
      container: true,
      label: '${temps.length} cells, cell ${temps.indexOf(hottest) + 1} is hottest at $hottest degrees',
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: t.surf,
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: t.line),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Flexible(child: Text('Cells inside pack temperatures', style: SvcText.strong(14, t.text))),
                Text('${temps.length} cells · °C', style: SvcText.s(12, color: t.mute)),
              ],
            ),
            const SizedBox(height: 10),
            GridView(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 4,
                mainAxisSpacing: 6,
                crossAxisSpacing: 6,
                mainAxisExtent: _ts(context, 44),
              ),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                for (final (i, v) in temps.indexed)
                  Container(
                    decoration: BoxDecoration(
                      color: v >= 55 ? t.bad : (v >= 42 ? t.warnBg : t.surf2),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          '$v',
                          style: SvcText.s(
                            13,
                            color: v >= 55 ? t.onBad : (v >= 42 ? t.warn : t.text),
                            weight: FontWeight.w800,
                            height: 1.1,
                          ),
                        ),
                        Text(
                          'C${i + 1}',
                          style: SvcText.s(
                            9,
                            color: v >= 55 ? t.onBad : (v >= 42 ? t.warn : t.text),
                            weight: FontWeight.w700,
                            height: 1.1,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 10),
            DefaultTextStyle(
              style: SvcText.s(11, color: t.mute, weight: FontWeight.w700),
              child: Wrap(
                spacing: 14,
                runSpacing: 4,
                children: [
                  _Legend(color: t.surf2, label: 'Normal'),
                  _Legend(color: t.warnBg, border: t.warn, label: 'Warm 42°+'),
                  _Legend(color: t.bad, label: 'Hot 55°+'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label, this.border});
  final Color color;
  final Color? border;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 10,
        height: 10,
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(3),
          border: border == null ? null : Border.all(color: border!),
        ),
      ),
      const SizedBox(width: 5),
      Text(label),
    ],
  );
}

class _HealthCard extends StatelessWidget {
  const _HealthCard({required this.soh});
  final int soh;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: t.surf,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: t.line),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 58,
            height: 58,
            child: CustomPaint(
              painter: _RingPainter(value: soh / 100, track: t.surf2, color: t.text),
              child: Center(
                child: Text(
                  '$soh%',
                  style: SvcText.s(14, color: t.text, weight: FontWeight.w800),
                ),
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text('Health', style: SvcText.strong(13, t.text)),
                Text('below 80% target', style: SvcText.s(11, color: t.mute)),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.value, required this.track, required this.color});
  final double value;
  final Color track;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final w = 9 * size.width / 76;
    final r = Rect.fromCircle(center: size.center(Offset.zero), radius: 32 * size.width / 76);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = bmsThin(w)
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(r, 0, math.pi * 2, false, p..color = track);
    paintBmsArc(
      canvas,
      r,
      start: -math.pi / 2,
      sweep: math.pi * 2 * value,
      color: color,
      stroke: bmsThin(w),
      knob: true,
    );
  }

  @override
  bool shouldRepaint(_RingPainter o) => o.value != value || o.track != track || o.color != color;
}

class _SpreadCard extends StatelessWidget {
  const _SpreadCard();

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: t.surf,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: t.line),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Voltage spread', style: SvcText.strong(13, t.text)),
          const SizedBox(height: 6),
          Container(
            height: 10,
            decoration: BoxDecoration(color: t.surf2, borderRadius: BorderRadius.circular(5)),
            child: FractionallySizedBox(
              alignment: const Alignment(-0.1, 0),
              widthFactor: 0.46,
              child: DecoratedBox(
                decoration: BoxDecoration(color: t.text, borderRadius: BorderRadius.circular(5)),
              ),
            ),
          ),
          const SizedBox(height: 6),
          Text('3.41–3.68 V · 270 mV', style: SvcText.s(11, color: t.mute)),
        ],
      ),
    );
  }
}

class _VerdictOption extends StatelessWidget {
  const _VerdictOption({required this.verdict, required this.selected, required this.onTap});
  final Verdict verdict;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final (icon, fg) = switch (verdict) {
      Verdict.ok => (BmsIcons.check, t.accText),
      Verdict.maintenance => ('M3 17h2l2-6h7l3 6h4', t.warn),
      Verdict.damaged => (BmsIcons.close, t.bad),
    };
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      button: true,
      label: verdict.label,
      excludeSemantics: true,
      child: BmsPressable(
        key: ValueKey(verdict),
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        decoration: BoxDecoration(
          color: t.surf,
          border: Border.fromBorderSide(BorderSide(color: selected ? t.accText : t.line, width: 2)),
        ),
        child: SizedBox(
          height: _ts(context, 64),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 26,
                height: 26,
                decoration: BoxDecoration(color: t.surf2, shape: BoxShape.circle),
                child: Center(child: BmsIcon(icon, size: 14, color: fg)),
              ),
              const SizedBox(height: 4),
              Text(
                verdict.label,
                style: SvcText.s(12, color: t.text, weight: FontWeight.w800),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PhotoDone extends StatelessWidget {
  const _PhotoDone({required this.n});
  final int n;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Container(
      height: _ts(context, 68),
      decoration: BoxDecoration(color: t.surf2, borderRadius: BorderRadius.circular(16)),
      child: Stack(
        children: [
          Center(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                BmsIcon(SvcIcons.cameraAlt, size: 18, color: t.mute),
                const SizedBox(height: 4),
                Text(
                  'Photo $n',
                  style: SvcText.s(11, color: t.text, weight: FontWeight.w700),
                ),
              ],
            ),
          ),
          Positioned(
            right: 5,
            top: 5,
            child: Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(color: t.acc, shape: BoxShape.circle),
              child: Center(child: BmsIcon(BmsIcons.check, size: 10, color: t.onAcc)),
            ),
          ),
        ],
      ),
    );
  }
}

class _DashedAction extends StatelessWidget {
  const _DashedAction({
    required this.label,
    required this.icon,
    required this.semantic,
    required this.border,
    required this.onTap,
  });
  final String label;
  final String icon;
  final String semantic;
  final Color border;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Semantics(
      button: true,
      label: semantic,
      excludeSemantics: true,
      child: BmsPressable(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        decoration: BoxDecoration(
          color: t.surf,
          border: Border.fromBorderSide(BorderSide(color: border, width: 1.5)),
        ),
        child: SizedBox(
          height: _ts(context, 68),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              BmsIcon(icon, size: 22, color: t.text),
              const SizedBox(height: 4),
              Text(
                label,
                style: SvcText.s(11, color: t.text, weight: FontWeight.w800),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
