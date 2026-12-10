import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/rider_icons.dart';
import '../../../../core/rider_tokens.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/rider_widgets.dart';
import '../../domain/swap_models.dart';
import '../cubit/swap_cubit.dart';
import '../widgets/swap_chrome.dart';

/// 07a2 Swap · Scan to unlock. The camera is simulated: the viewfinder
/// animates and "Scan QR" completes the scan (no camera plugin in the app yet).
class SwapScanPage extends StatefulWidget {
  const SwapScanPage({super.key});

  @override
  State<SwapScanPage> createState() => _SwapScanPageState();
}

class _SwapScanPageState extends State<SwapScanPage> {
  String _otp = '';

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<SwapCubit>();
    final state = context.watch<SwapCubit>().state;
    final method = state.method;
    final (label, icon) = switch (method) {
      UnlockMethod.qr => ('Scan QR', RiderIcons.qr),
      UnlockMethod.card => ('I’ve tapped my card', RiderIcons.card),
      UnlockMethod.nfc => ('Unlock with NFC', RiderIcons.nfc),
      UnlockMethod.otp => ('Unlock cabinet', RiderIcons.keypad),
    };
    final canSubmit = method != UnlockMethod.otp || _otp.length == 6;
    return SwapPageScaffold(
      title: 'Unlock the cabinet',
      subtitle: 'Scan the QR code on the cabinet screen, or tap your card, use NFC or enter the cabinet OTP.',
      onBack: cubit.backToIntro,
      fill: 1,
      body: [
        FadeUp(
          step: 3,
          child: RiderSegmented<UnlockMethod>(
            semanticLabel: 'Sign-in method',
            track: context.bms.surf2,
            height: 40,
            iconSize: 15,
            value: method,
            onChanged: cubit.selectMethod,
            segments: const [
              RiderSegment(UnlockMethod.qr, 'QR', icon: RiderIcons.qr),
              RiderSegment(UnlockMethod.card, 'Card', icon: RiderIcons.card),
              RiderSegment(UnlockMethod.nfc, 'NFC', icon: RiderIcons.nfc),
              RiderSegment(UnlockMethod.otp, 'OTP', icon: RiderIcons.keypad),
            ],
          ),
        ),
        FadeUp(
          step: 4,
          // At least 300 high; grows into the free space above the button.
          child: Stack(
            children: [
              const SizedBox(height: 300, width: double.infinity),
              Positioned.fill(
                child: switch (method) {
                  UnlockMethod.qr => const _Viewfinder(),
                  UnlockMethod.card => const _TapPanel(
                    icon: RiderIcons.card,
                    title: 'Tap your SnapGo card',
                    body: 'Hold your rider card flat against the reader under the cabinet screen.',
                  ),
                  UnlockMethod.nfc => const _TapPanel(
                    icon: RiderIcons.nfc,
                    title: 'Hold your phone to the reader',
                    body: 'Keep the back of your phone on the NFC mark until the cabinet beeps.',
                  ),
                  UnlockMethod.otp => _OtpPanel(onChanged: (v) => setState(() => _otp = v)),
                },
              ),
            ],
          ),
        ),
      ],
      bottom: FadeUp(
        step: 5,
        child: SwapPrimaryButton(
          label: label,
          icon: icon,
          loading: state.busy,
          onPressed: canSubmit ? () => cubit.scan(code: method == UnlockMethod.otp ? _otp : null) : null,
        ),
      ),
    );
  }
}

class _Viewfinder extends StatelessWidget {
  const _Viewfinder();

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final r = context.rider;
    return Semantics(
      label: 'QR scanner viewfinder. Point at the code on the cabinet screen.',
      child: Container(
        decoration: BoxDecoration(
          color: r.frame,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: t.line),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            for (final a in const [Alignment.topLeft, Alignment.topRight, Alignment.bottomLeft, Alignment.bottomRight])
              Align(
                alignment: a,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: _Corner(alignment: a, color: t.accText),
                ),
              ),
            Center(
              child: Opacity(opacity: 0.18, child: BmsIcon(RiderIcons.qr, size: 120, color: t.text)),
            ),
            LoopAnimation(
              duration: const Duration(milliseconds: 1200),
              reverse: true,
              curve: Curves.easeInOut,
              still: 0.5,
              builder: (_, v, _) => Align(
                alignment: Alignment(0, -1 + 2 * (0.14 + 0.68 * v)),
                child: Container(
                  margin: const EdgeInsets.symmetric(horizontal: 26),
                  height: 3,
                  decoration: BoxDecoration(
                    color: RiderColors.lime,
                    borderRadius: BorderRadius.circular(2),
                    boxShadow: const [BoxShadow(color: RiderColors.lime, blurRadius: 14)],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Corner extends StatelessWidget {
  const _Corner({required this.alignment, required this.color});
  final Alignment alignment;
  final Color color;

  @override
  Widget build(BuildContext context) =>
      CustomPaint(size: const Size.square(38), painter: _CornerPainter(alignment, color));
}

class _CornerPainter extends CustomPainter {
  _CornerPainter(this.alignment, this.color);
  final Alignment alignment;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    // Drawn for the top-left corner, then mirrored.
    canvas
      ..translate(alignment.x > 0 ? size.width : 0, alignment.y > 0 ? size.height : 0)
      ..scale(alignment.x > 0 ? -1 : 1, alignment.y > 0 ? -1 : 1);
    final path = Path()
      ..moveTo(2, size.height)
      ..lineTo(2, 14)
      ..arcToPoint(const Offset(14, 2), radius: const Radius.circular(12))
      ..lineTo(size.width, 2);
    canvas.drawPath(
      path,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 4,
    );
  }

  @override
  bool shouldRepaint(_CornerPainter old) => old.color != color;
}

class _TapPanel extends StatelessWidget {
  const _TapPanel({required this.icon, required this.title, required this.body});
  final String icon;
  final String title;
  final String body;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Container(
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: context.rider.frame,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: t.line),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Stack(
            alignment: Alignment.center,
            children: [
              PulseHalo(size: 72, color: t.chip, from: 1, to: 1.8),
              Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(color: t.chip, shape: BoxShape.circle),
                alignment: Alignment.center,
                child: BmsIcon(icon, size: 32, color: t.accText, strokeWidth: 2),
              ),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            title,
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: t.text),
          ),
          const SizedBox(height: 6),
          Text(
            body,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, height: 1.45, color: t.mute),
          ),
        ],
      ),
    );
  }
}

class _OtpPanel extends StatelessWidget {
  const _OtpPanel({required this.onChanged});
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return RiderCard(
      radius: 28,
      color: context.rider.frame,
      padding: const EdgeInsets.all(20),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Cabinet OTP',
            style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: t.text),
          ),
          const SizedBox(height: 6),
          Text(
            'Tap “Use OTP” on the cabinet screen and enter the 6-digit code it shows.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, height: 1.45, color: t.mute),
          ),
          const SizedBox(height: 18),
          BmsOtpField(onChanged: onChanged, autofocus: false),
        ],
      ),
    );
  }
}
