import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/rider_icons.dart';
import '../../../../core/rider_tokens.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/pack_glyph.dart';
import '../../../../core/widgets/rider_widgets.dart';
import '../../domain/swap_machine.dart';
import '../../domain/swap_models.dart';
import '../cubit/swap_cubit.dart';

/// Shared layout of the swap screens (spec §3.07): header, 5-segment
/// progress, title block, content and bottom actions.
class SwapPageScaffold extends StatelessWidget {
  const SwapPageScaffold({
    super.key,
    required this.title,
    required this.subtitle,
    required this.body,
    this.bottom,
    this.onBack,
    this.gap = 16,
    this.fill,
  });

  final String title;

  /// Supports `**bold**` spans.
  final String subtitle;
  final List<Widget> body;
  final Widget? bottom;

  /// Shows the back button (07a–07d); otherwise the "Cabinet open" chip.
  final VoidCallback? onBack;
  final double gap;

  /// Index into [body] of the widget that stretches to take the free height
  /// above [bottom], so short steps don't leave a blank gap. That widget
  /// must cope with a tight height (and still report an intrinsic height).
  final int? fill;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final s = context.watch<SwapCubit>().state;
    final status = s.swapStatus ?? SwapStatus.intro;
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, box) => SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 10, 20, 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: box.maxHeight - 34),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    FadeUp(
                      child: SwapHeader(
                        stationName: s.session?.stationName ?? '',
                        step: SwapMachine.stepOf(status),
                        onBack: onBack,
                        cabinetOpen: SwapMachine.cabinetOpen(status),
                      ),
                    ),
                    SizedBox(height: gap),
                    FadeUp(step: 1, child: SwapProgress(step: SwapMachine.stepOf(status))),
                    SizedBox(height: gap),
                    FadeUp(
                      step: 2,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Semantics(
                            header: true,
                            child: Text(
                              title,
                              style: TextStyle(
                                fontSize: 26,
                                height: 1.15,
                                fontWeight: FontWeight.w900,
                                letterSpacing: -0.52,
                                color: t.text,
                              ),
                            ),
                          ),
                          const SizedBox(height: 6),
                          RichCopy(subtitle, style: TextStyle(fontSize: 14, height: 1.45, color: t.mute)),
                        ],
                      ),
                    ),
                    for (var i = 0; i < body.length; i++) ...[
                      SizedBox(height: gap),
                      if (i == fill) Expanded(child: body[i]) else body[i],
                    ],
                    if (bottom != null) ...[if (fill == null) const Spacer(), SizedBox(height: gap), bottom!],
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SwapHeader extends StatelessWidget {
  const SwapHeader({
    super.key,
    required this.stationName,
    required this.step,
    this.onBack,
    this.cabinetOpen = false,
  });

  final String stationName;
  final int step;
  final VoidCallback? onBack;
  final bool cabinetOpen;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 44),
      child: Row(
        children: [
          if (onBack != null)
            RiderBackButton(onTap: onBack!)
          else if (cabinetOpen)
            const RiderPill(
              label: 'Cabinet open',
              icon: RiderIcons.unlock,
              weight: FontWeight.w800,
              padding: EdgeInsets.symmetric(horizontal: 12, vertical: 9),
            )
          else
            const SizedBox(width: 44),
          Expanded(
            child: Text(
              'Swap at $stationName',
              textAlign: TextAlign.center,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w800, color: t.text),
            ),
          ),
          ConstrainedBox(
            constraints: const BoxConstraints(minWidth: 44),
            child: Text(
              'Step $step of 5',
              textAlign: TextAlign.right,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: t.mute),
            ),
          ),
        ],
      ),
    );
  }
}

class SwapProgress extends StatelessWidget {
  const SwapProgress({super.key, required this.step});
  final int step;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Semantics(
      label: 'Step $step of 5',
      child: Row(
        children: [
          for (var i = 0; i < 5; i++) ...[
            if (i > 0) const SizedBox(width: 5),
            Expanded(
              child: AnimatedContainer(
                duration: BmsMotion.medium,
                height: 5,
                decoration: BoxDecoration(
                  color: i < step ? t.acc : t.surf2,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Primary swap CTA (56 high, radius 18, lime).
class SwapPrimaryButton extends StatelessWidget {
  const SwapPrimaryButton({super.key, required this.label, this.icon, this.onPressed, this.loading = false});
  final String label;
  final String? icon;
  final VoidCallback? onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) =>
      BmsButton(label: label, icon: icon, onPressed: onPressed, loading: loading, height: 56, radius: 18);
}

/// Secondary swap button (surface + border, optional red label).
class SwapSecondaryButton extends StatelessWidget {
  const SwapSecondaryButton({super.key, required this.label, this.onPressed, this.danger = false});
  final String label;
  final VoidCallback? onPressed;
  final bool danger;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return SizedBox(
      height: 56,
      child: BmsTap(
        onTap: onPressed,
        radius: 18,
        color: t.surf,
        border: Border.all(color: t.line),
        semanticLabel: label,
        child: Center(
          child: Text(
            label,
            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: danger ? t.bad : t.text),
          ),
        ),
      ),
    );
  }
}

/// Two-button row: 1fr | 1.6fr.
class SwapButtonRow extends StatelessWidget {
  const SwapButtonRow({super.key, required this.secondary, required this.primary});
  final Widget secondary;
  final Widget primary;

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(flex: 10, child: secondary),
      const SizedBox(width: 10),
      Expanded(flex: 16, child: primary),
    ],
  );
}

/// Eligibility checklist card (07b / 07c / 07d).
class ChecklistCard extends StatelessWidget {
  const ChecklistCard({super.key, required this.checks, this.expand = false});
  final List<EligibilityCheck> checks;

  /// Spread the rows over a tight height (see [SwapPageScaffold.fill]).
  final bool expand;

  static String iconFor(CheckType t) => switch (t) {
    CheckType.accountActive => RiderIcons.user,
    CheckType.kycVerified => RiderIcons.idCard,
    CheckType.planActive => RiderIcons.calendarAlt,
    CheckType.noUnpaidDues => RiderIcons.wallet,
    CheckType.vehicleActive => RiderIcons.scooterSmall,
  };

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return RiderCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: Column(
        children: [
          for (var i = 0; i < checks.length; i++) ...[
            if (i > 0) const RiderDivider(),
            _maybeExpand(
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Semantics(
                  label: '${checks[i].type.label}, ${_statusWord(checks[i])}',
                  excludeSemantics: true,
                  child: Row(
                    children: [
                      Container(
                        width: 36,
                        height: 36,
                        decoration: BoxDecoration(color: t.surf2, borderRadius: BorderRadius.circular(12)),
                        alignment: Alignment.center,
                        child: BmsIcon(iconFor(checks[i].type), size: 17, color: t.text, strokeWidth: 2.2),
                      ),
                      const SizedBox(width: 12),
                      Expanded(child: _title(context, checks[i])),
                      CheckBadge(status: checks[i].status),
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

  Widget _maybeExpand(Widget row) => expand ? Expanded(child: Center(child: row)) : row;

  static String _statusWord(EligibilityCheck c) => switch (c.status) {
    CheckStatus.passed => 'passed',
    CheckStatus.failed => 'failed${c.detail == null ? '' : ', ${c.detail}'}',
    CheckStatus.checking => 'checking',
    CheckStatus.pending => 'pending',
  };

  Widget _title(BuildContext context, EligibilityCheck c) {
    final t = context.bms;
    final sub = switch (c.status) {
      CheckStatus.checking => Text('Checking…', style: TextStyle(fontSize: 12, color: t.mute)),
      CheckStatus.failed when c.detail != null => Text(
        c.detail!,
        style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: t.bad),
      ),
      _ => null,
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          c.type.label,
          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: t.text),
        ),
        ?sub,
      ],
    );
  }
}

/// 26 px status circle: pass (lime check), checking (3 dots), pending, fail (red ×).
class CheckBadge extends StatelessWidget {
  const CheckBadge({super.key, required this.status});
  final CheckStatus status;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return SizedBox.square(
      dimension: 26,
      child: switch (status) {
        CheckStatus.passed => _Pop(
          child: Container(
            decoration: BoxDecoration(color: t.acc, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: const BmsIcon(RiderIcons.check, size: 14, color: RiderColors.ink, strokeWidth: 3),
          ),
        ),
        CheckStatus.failed => _Pop(
          child: Container(
            decoration: BoxDecoration(color: t.bad, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: const BmsIcon(RiderIcons.close, size: 13, color: RiderColors.white, strokeWidth: 3),
          ),
        ),
        CheckStatus.checking => const _Dots(),
        CheckStatus.pending => Container(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: t.surf2, width: 2),
          ),
        ),
      },
    );
  }
}

class _Pop extends StatelessWidget {
  const _Pop({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: reduceMotion(context) ? 1 : 0.4, end: 1),
    duration: const Duration(milliseconds: 500),
    curve: Curves.elasticOut,
    builder: (_, v, c) => Transform.scale(scale: v, child: c),
    child: child,
  );
}

class _Dots extends StatelessWidget {
  const _Dots();
  @override
  Widget build(BuildContext context) {
    final c = context.bms.accText;
    return LoopAnimation(
      duration: const Duration(milliseconds: 1200),
      still: 0.5,
      builder: (_, v, _) => Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < 3; i++) ...[
            if (i > 0) const SizedBox(width: 3),
            Opacity(
              opacity: 0.3 + 0.7 * (1 - ((v - i * 0.2) % 1 - 0.5).abs() * 2).clamp(0, 1),
              child: Container(
                width: 5,
                height: 5,
                decoration: BoxDecoration(color: c, shape: BoxShape.circle),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// Pack card on 07e / 07g: large glyph with bouncing arrow + pack details.
class PackCard extends StatelessWidget {
  const PackCard({
    super.key,
    required this.kicker,
    required this.packId,
    required this.detail,
    required this.soc,
    required this.returning,
  });

  final String kicker;
  final String packId;
  final String detail;
  final int soc;

  /// Arrow points down into the cabinet when returning, up when taking.
  final bool returning;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final arrow = BmsIcon(
      returning ? RiderIcons.arrowDown : RiderIcons.arrowUp,
      size: 20,
      color: t.accText,
      strokeWidth: 2.6,
    );
    return RiderCard(
      child: Row(
        children: [
          SizedBox(
            width: 64,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (!returning) Bob(distance: -8, child: arrow),
                LargePackGlyph(segments: packSegments(context, soc)),
                if (returning) Bob(child: arrow),
              ],
            ),
          ),
          const SizedBox(width: 18),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  kicker,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, letterSpacing: 0.7, color: t.mute),
                ),
                const SizedBox(height: 4),
                Text(
                  packId,
                  style: TextStyle(fontSize: 22, fontWeight: FontWeight.w900, color: t.text),
                ),
                const SizedBox(height: 2),
                Text(
                  detail,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: returning ? FontWeight.w500 : FontWeight.w800,
                    color: returning ? t.mute : t.accText,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Five-segment fill for a state of charge: low packs light one warn segment.
List<Color?> packSegments(BuildContext context, int soc) {
  final t = context.bms;
  if (soc < 25) return [t.warn, null, null, null, null];
  final filled = (soc / 20).ceil().clamp(1, 5);
  return [for (var i = 0; i < 5; i++) i < filled ? t.acc : null];
}

/// Cabinet door diagram (07e / 07g): dark header bar, 2×4 doors with LEDs,
/// the target door lit lime.
class CabinetDiagram extends StatelessWidget {
  const CabinetDiagram({
    super.key,
    required this.cabinetId,
    required this.locationHint,
    required this.target,
    required this.leds,
    required this.footer,
    required this.pickup,
    this.expand = false,
  });

  /// Grow the door rows over a tight height (see [SwapPageScaffold.fill]).
  final bool expand;

  final String cabinetId;
  final String locationHint;
  final int target;

  /// LED colour per door 1–8 (target ignored).
  final List<Color> leds;
  final String footer;
  final bool pickup;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final r = context.rider;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: r.frame,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: t.line),
      ),
      child: Column(
        children: [
          Container(
            height: 44,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            decoration: BoxDecoration(color: RiderColors.cabinetBar, borderRadius: BorderRadius.circular(12)),
            child: Row(
              children: [
                Text(
                  'Cabinet $cabinetId',
                  style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w900, color: RiderColors.nearWhite),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    locationHint,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(fontSize: 12, color: RiderColors.muteOnDark),
                  ),
                ),
                Container(
                  width: 8,
                  height: 8,
                  decoration: const BoxDecoration(color: RiderColors.lime, shape: BoxShape.circle),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          for (var row = 0; row < 4; row++) ...[
            if (row > 0) const SizedBox(height: 8),
            _rowFlex(
              Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var col = 0; col < 2; col++) ...[
                    if (col > 0) const SizedBox(width: 8),
                    Expanded(child: _door(context, row * 2 + col + 1)),
                  ],
                ],
              ),
            ),
          ],
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(color: t.acc, borderRadius: BorderRadius.circular(3)),
              ),
              const SizedBox(width: 6),
              Text(
                footer,
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: t.accText),
              ),
              const Spacer(),
              Text(
                '+1 other cabinet at this station',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w800, color: t.mute),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _rowFlex(Widget row) => expand ? Expanded(child: row) : IntrinsicHeight(child: row);

  Widget _door(BuildContext context, int n) {
    final t = context.bms;
    final r = context.rider;
    if (n == target) {
      return LoopAnimation(
        duration: const Duration(milliseconds: 900),
        reverse: true,
        still: 1,
        builder: (_, v, child) => Container(
          constraints: const BoxConstraints(minHeight: 46),
          decoration: BoxDecoration(
            color: t.acc,
            borderRadius: BorderRadius.circular(10),
            boxShadow: [BoxShadow(color: RiderColors.lime.withValues(alpha: 0.55), blurRadius: 10 * v)],
          ),
          child: child,
        ),
        child: Semantics(
          label: '${pickup ? 'Pick up from' : 'Return to'} bay $n, door open',
          excludeSemantics: true,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              BmsIcon(pickup ? RiderIcons.arrowUp : RiderIcons.arrowDown, size: 15, color: RiderColors.ink),
              const SizedBox(width: 4),
              Text(
                'Bay $n',
                style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w900, color: RiderColors.ink),
              ),
            ],
          ),
        ),
      );
    }
    return Container(
      constraints: const BoxConstraints(minHeight: 46),
      decoration: BoxDecoration(
        color: r.door,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: t.line),
      ),
      child: Stack(
        children: [
          Positioned(
            left: 10,
            top: 6,
            child: Text(
              '$n',
              style: TextStyle(fontSize: 10, fontWeight: FontWeight.w900, color: t.mute),
            ),
          ),
          Positioned(
            left: 12,
            right: 18,
            top: 21,
            child: Container(
              height: 4,
              decoration: BoxDecoration(color: r.slot, borderRadius: BorderRadius.circular(2)),
            ),
          ),
          Positioned(
            right: 7,
            top: 7,
            child: Container(
              width: 6,
              height: 6,
              decoration: BoxDecoration(color: leds[n - 1], shape: BoxShape.circle),
            ),
          ),
        ],
      ),
    );
  }
}
