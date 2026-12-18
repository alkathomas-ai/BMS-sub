import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di.dart';
import '../../../../app/routes.dart';
import '../../../../core/svc_icons.dart';
import '../../../../core/widgets/widgets.dart';
import '../../data/onboarding_repository.dart';
import '../cubit/onboarding_cubit.dart';
import 'onboarding_tracker.dart';

/// Route for the SM screen that matches the request's current stage (spec §2.3).
String onboardingRouteFor(OnboardingRequest r) =>
    r.needsManager && r.stage != OnboardingStage.siteReview ? Routes.smOnboardingAssign : Routes.smOnboarding;

/// "Step 3 of 10 · assign site inspection" etc.
String onboardingCaption(OnboardingRequest r) {
  if (r.rejected) return 'Rejected · ${r.rejectedReason}';
  final what = switch (r.stage) {
    OnboardingStage.siteInspection when r.siteEngineerId == null => 'assign site inspection',
    OnboardingStage.siteInspection => '${r.siteEngineerName?.split(' ').first} inspecting',
    OnboardingStage.siteReview => 'your review',
    OnboardingStage.hardwareDelivered => 'assign installation',
    OnboardingStage.installation => '${r.installEngineerName?.split(' ').first} installing',
    _ => r.stage.label.toLowerCase(),
  };
  return 'Step ${(onboardingNowStep(r) + 1).clamp(1, 10)} of 10 · $what';
}

/// SM Home onboarding card ("New station · Station7") with an 8-segment bar.
class OnboardingHomeCard extends StatelessWidget {
  const OnboardingHomeCard({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => OnboardingCubit(di<OnboardingRepository>()),
    child: BlocBuilder<OnboardingCubit, OnboardingState>(
      builder: (context, s) {
        final r = s.request;
        if (r == null || r.stage == OnboardingStage.live) return const SizedBox.shrink();
        final t = context.bms;
        return _DashedCard(
          onTap: () => context.push(onboardingRouteFor(r)),
          child: Row(
            children: [
              BmsIconTile(
                icon: BmsIcons.pin,
                size: 52,
                radius: 16,
                iconSize: 24,
                background: t.chip,
                foreground: t.accText,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'New station · ${onboardingStationLabel(r.stationName)}',
                      style: SvcText.s(15, color: t.text, weight: FontWeight.w600),
                    ),
                    const SizedBox(height: 8),
                    OnboardingSegments(step: (onboardingNowStep(r) + 1).clamp(1, 10)),
                    const SizedBox(height: 6),
                    Text(onboardingCaption(r), style: SvcText.s(12, color: t.mute)),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              BmsIcon(BmsIcons.chevron, size: 18, color: t.mute),
            ],
          ),
        );
      },
    ),
  );
}

/// Work orders "Station onboarding" card.
class OnboardingListCard extends StatelessWidget {
  const OnboardingListCard({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => OnboardingCubit(di<OnboardingRepository>()),
    child: BlocBuilder<OnboardingCubit, OnboardingState>(
      builder: (context, s) {
        final r = s.request;
        if (r == null || r.stage == OnboardingStage.live) return const SizedBox.shrink();
        final t = context.bms;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const SvcSection(label: 'Station onboarding'),
            const SizedBox(height: 10),
            _DashedCard(
              radius: 20,
              onTap: () => context.push(onboardingRouteFor(r)),
              child: Row(
                children: [
                  BmsIconTile(
                    icon: SvcIcons.pinPlus,
                    size: 40,
                    radius: 12,
                    iconSize: 20,
                    background: t.chip,
                    foreground: t.accText,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${onboardingStationLabel(r.stationName)} · ${r.area}', style: SvcText.strong(15, t.text)),
                        Text(
                          '${r.stage.label} · step ${(onboardingNowStep(r) + 1).clamp(1, 10)} of 10',
                          style: SvcText.s(12, color: t.mute),
                        ),
                      ],
                    ),
                  ),
                  BmsIcon(BmsIcons.chevron, size: 18, color: t.mute),
                ],
              ),
            ),
          ],
        );
      },
    ),
  );
}

/// N-segment onboarding progress: done `t.hRing`, current `t.accText`, rest `t.surf2`.
class OnboardingSegments extends StatelessWidget {
  const OnboardingSegments({super.key, required this.step, this.total = 10});
  final int step;
  final int total;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Semantics(
      label: 'Step $step of $total',
      child: Row(
        children: [
          for (var i = 1; i <= total; i++) ...[
            if (i > 1) const SizedBox(width: 3),
            Expanded(
              child: Container(
                height: 5,
                decoration: BoxDecoration(
                  color: i < step ? t.hRing : (i == step ? t.accText : t.surf2),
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

/// Card with a 1px dashed `t.accLine` border.
class _DashedCard extends StatelessWidget {
  const _DashedCard({required this.child, this.onTap, this.radius = 22});
  final Widget child;
  final VoidCallback? onTap;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return CustomPaint(
      foregroundPainter: DashedBorderPainter(color: t.accLine, radius: radius),
      child: BmsPressable(
        pressedScale: 0.98,
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        decoration: BoxDecoration(color: t.surf),
        child: Padding(padding: const EdgeInsets.all(14), child: child),
      ),
    );
  }
}

/// Paints a dashed rounded-rectangle border.
class DashedBorderPainter extends CustomPainter {
  DashedBorderPainter({required this.color, this.radius = 20, this.width = 1});
  final Color color;
  final double radius;
  final double width;

  @override
  void paint(Canvas canvas, Size size) {
    final rrect = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)).deflate(width / 2);
    final path = Path()..addRRect(rrect);
    final dashed = Path();
    for (final m in path.computeMetrics()) {
      var d = 0.0;
      while (d < m.length) {
        dashed.addPath(m.extractPath(d, d + 5), Offset.zero);
        d += 9;
      }
    }
    canvas.drawPath(
      dashed,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = width,
    );
  }

  @override
  bool shouldRepaint(DashedBorderPainter old) => old.color != color || old.radius != radius;
}
