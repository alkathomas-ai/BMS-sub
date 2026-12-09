import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/rider_icons.dart';
import '../../../../core/rider_tokens.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/scooter_art.dart';

/// 00 Splash — brand hero with "Get started" / "Log in".
class WelcomePage extends StatelessWidget {
  const WelcomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final r = context.rider;
    return Scaffold(
      body: LayoutBuilder(
        builder: (context, box) {
          final w = box.maxWidth;
          final scale = w / 390;
          return Stack(
            children: [
              Positioned(
                left: -40 * scale,
                top: 110 * scale,
                child: Container(
                  width: 440 * scale,
                  height: 440 * scale,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    gradient: RadialGradient(colors: [r.spot, r.spot.withValues(alpha: 0)]),
                  ),
                ),
              ),
              // Ghost wordmark running down the right edge.
              Positioned(
                left: w - 6,
                top: 96,
                child: ExcludeSemantics(
                  child: Transform.rotate(
                    angle: 1.5708,
                    alignment: Alignment.topLeft,
                    child: Text(
                      'SNAPGO',
                      style: TextStyle(
                        fontSize: 112,
                        height: 1,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 4.5,
                        color: r.ghost,
                      ),
                    ),
                  ),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 16, 24, 34),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const FadeUp(
                        child: Row(
                          children: [SnapGoLogo(), SizedBox(width: 10), SnapGoWordmark()],
                        ),
                      ),
                      Expanded(
                        child: Center(
                          child: Stack(
                            alignment: Alignment.bottomCenter,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(bottom: 8),
                                child: Pedestal(width: (w - 48).clamp(0, 340), height: 70),
                              ),
                              Padding(
                                padding: const EdgeInsets.only(bottom: 36),
                                child: Bob(
                                  distance: -12,
                                  duration: const Duration(milliseconds: 1100),
                                  child: ScooterArt(width: (w - 60).clamp(0, 300)),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      FadeUp(
                        step: 6,
                        child: Semantics(
                          header: true,
                          child: Text.rich(
                            TextSpan(
                              children: [
                                const TextSpan(text: 'Ride further.\n'),
                                const TextSpan(
                                  text: 'Swap in ',
                                  style: TextStyle(fontWeight: FontWeight.w500),
                                ),
                                WidgetSpan(
                                  alignment: PlaceholderAlignment.baseline,
                                  baseline: TextBaseline.alphabetic,
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(horizontal: 8),
                                    decoration: BoxDecoration(
                                      color: RiderColors.lime,
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                    child: const Text(
                                      'seconds.',
                                      style: TextStyle(
                                        fontSize: 40,
                                        height: 1.04,
                                        fontStyle: FontStyle.italic,
                                        fontWeight: FontWeight.w800,
                                        color: RiderColors.ink,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            style: TextStyle(
                              fontSize: 40,
                              height: 1.04,
                              letterSpacing: -0.8,
                              fontStyle: FontStyle.italic,
                              fontWeight: FontWeight.w800,
                              color: t.text,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      FadeUp(
                        step: 7,
                        child: Text(
                          'Find a station, hold a charged pack and swap it in under a minute.',
                          style: TextStyle(fontSize: 15, height: 1.5, color: t.mute),
                        ),
                      ),
                      const SizedBox(height: 28),
                      FadeUp(
                        step: 9,
                        child: _GetStarted(onTap: () => context.go(Routes.signIn)),
                      ),
                      const SizedBox(height: 14),
                      FadeUp(
                        step: 11,
                        child: Center(
                          child: Text.rich(
                            TextSpan(
                              text: 'Already riding with us? ',
                              children: [
                                WidgetSpan(
                                  alignment: PlaceholderAlignment.baseline,
                                  baseline: TextBaseline.alphabetic,
                                  child: Semantics(
                                    button: true,
                                    child: GestureDetector(
                                      onTap: () => context.go(Routes.signIn),
                                      child: Text(
                                        'Log in',
                                        style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: t.text),
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            style: TextStyle(fontSize: 14, color: t.mute),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _GetStarted extends StatelessWidget {
  const _GetStarted({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final r = context.rider;
    return SizedBox(
      height: 58,
      child: BmsTap(
        onTap: onTap,
        radius: 999,
        color: r.btn,
        semanticLabel: 'Get started',
        padding: const EdgeInsets.fromLTRB(24, 6, 6, 6),
        child: Row(
          children: [
            Expanded(
              child: Text(
                'Get started',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: r.btnText),
              ),
            ),
            Container(
              width: 46,
              height: 46,
              decoration: const BoxDecoration(color: RiderColors.lime, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: const BmsIcon(RiderIcons.arrowRight, size: 18, color: RiderColors.ink, strokeWidth: 2.4),
            ),
          ],
        ),
      ),
    );
  }
}
