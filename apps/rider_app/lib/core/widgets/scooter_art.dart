import 'package:flutter/material.dart';

import '../rider_tokens.dart';
import 'motion.dart';

/// Bundled product images (from the design artifacts).
abstract final class RiderImages {
  static const splashVehicle = 'assets/images/splash_vehicle.png';
  static const homeVehicle = 'assets/images/home_vehicle.png';
  static const accountVehicle = 'assets/images/account_vehicle.png';
  static const receiptVehicle = 'assets/images/swap_receipt_vehicle.png';
  static const swapFitPack = 'assets/images/swap_fit_pack.png';
  static const logo = 'assets/images/snapgo_logo.png';
}

/// Which product shot of the SnapGo S1 to show.
enum ScooterView {
  /// Side view, 340×252 (splash / welcome).
  side(RiderImages.splashVehicle, 340 / 252),

  /// Front three-quarter hero, 142×144 (home).
  hero(RiderImages.homeVehicle, 142 / 144),

  /// Rear three-quarter, 120×80 (account).
  rear(RiderImages.accountVehicle, 120 / 80),

  /// Front view, 66×82 (swap receipt).
  front(RiderImages.receiptVehicle, 66 / 82)
  ;

  const ScooterView(this.asset, this.aspect);
  final String asset;
  final double aspect;
}

/// SnapGo S1 product image, sized by [width] at the image's aspect ratio.
class ScooterArt extends StatelessWidget {
  const ScooterArt({super.key, this.width = 340, this.view = ScooterView.side});
  final double width;
  final ScooterView view;

  @override
  Widget build(BuildContext context) => Image.asset(
    view.asset,
    width: width,
    height: width / view.aspect,
    fit: BoxFit.contain,
    filterQuality: FilterQuality.medium,
    semanticLabel: 'SnapGo S1 scooter',
  );
}

/// Pedestal under the scooter: pulsing lime glow, base ellipse and ring.
class Pedestal extends StatelessWidget {
  const Pedestal({super.key, this.width = 340, this.height = 70, this.shadowColor});
  final double width;
  final double height;

  /// When set, a soft drop shadow in this colour is cast below the disc.
  final Color? shadowColor;

  @override
  Widget build(BuildContext context) {
    final r = context.rider;
    return LoopAnimation(
      duration: const Duration(milliseconds: 1600),
      reverse: true,
      still: 1,
      curve: Curves.easeInOut,
      builder: (_, v, _) => CustomPaint(
        size: Size(width, height),
        painter: _PedestalPainter(
          ped: r.ped,
          rim: r.pedRim,
          glow: 0.55 + 0.45 * v,
          scale: 1 + 0.05 * v,
          shadow: shadowColor,
        ),
      ),
    );
  }
}

class _PedestalPainter extends CustomPainter {
  _PedestalPainter({required this.ped, required this.rim, required this.glow, required this.scale, this.shadow});
  final Color? shadow;
  final Color ped;
  final Color rim;
  final double glow;
  final double scale;

  @override
  void paint(Canvas canvas, Size size) {
    final c = Offset(size.width / 2, size.height * 0.48);
    final glowRect = Rect.fromCenter(center: c, width: size.width * 0.94 * scale, height: size.height * 0.86 * scale);
    canvas.drawOval(
      glowRect,
      Paint()
        ..shader = RadialGradient(
          colors: [
            RiderColors.lime.withValues(alpha: 0.55 * glow),
            RiderColors.lime.withValues(alpha: 0),
          ],
        ).createShader(glowRect),
    );
    final shadow = this.shadow;
    if (shadow != null) {
      final disc = Rect.fromCenter(center: c, width: size.width * 0.8, height: size.height * 0.57);
      canvas.drawOval(
        disc.shift(Offset(0, size.height * 0.12)),
        Paint()
          ..color = shadow.withValues(alpha: 0.35 + 0.25 * glow)
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, size.height * 0.16),
      );
    }
    canvas
      ..drawOval(
        Rect.fromCenter(center: c, width: size.width * 0.8, height: size.height * 0.57),
        Paint()..color = ped,
      )
      ..drawOval(
        Rect.fromCenter(center: c, width: size.width * 0.8, height: size.height * 0.57),
        Paint()
          ..color = rim
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      )
      ..drawOval(
        Rect.fromCenter(center: c, width: size.width * 0.61, height: size.height * 0.31),
        Paint()
          ..color = RiderColors.lime.withValues(alpha: 0.55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5,
      );
  }

  @override
  bool shouldRepaint(_PedestalPainter old) => old.glow != glow || old.ped != ped || old.shadow != shadow;
}

/// SnapGo app logo (48×48 r14 on splash, 24×24 r7 on the wallet card).
class SnapGoLogo extends StatelessWidget {
  const SnapGoLogo({super.key, this.size = 48});
  final double size;

  @override
  Widget build(BuildContext context) => Container(
    width: size,
    height: size,
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(size * 14 / 48),
      boxShadow: const [BoxShadow(color: Color(0x380A0C0F), offset: Offset(0, 4), blurRadius: 12)],
    ),
    child: ClipRRect(
      borderRadius: BorderRadius.circular(size * 14 / 48),
      child: Image.asset(RiderImages.logo, width: size, height: size, fit: BoxFit.cover, excludeFromSemantics: true),
    ),
  );
}

/// "SNAPGO" italic wordmark with the coloured "GO".
class SnapGoWordmark extends StatelessWidget {
  const SnapGoWordmark({super.key, this.size = 24, this.color, this.goColor});
  final double size;
  final Color? color;
  final Color? goColor;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontStyle: FontStyle.italic,
      fontWeight: FontWeight.w900,
      fontSize: size,
      height: 1,
      letterSpacing: size * 0.01,
      color: color ?? Theme.of(context).colorScheme.onSurface,
    );
    return Text.rich(
      TextSpan(
        children: [
          const TextSpan(text: 'SNAP'),
          TextSpan(
            text: 'GO',
            style: TextStyle(color: goColor ?? context.rider.logoGo),
          ),
        ],
      ),
      style: style,
      semanticsLabel: 'SnapGo',
    );
  }
}
