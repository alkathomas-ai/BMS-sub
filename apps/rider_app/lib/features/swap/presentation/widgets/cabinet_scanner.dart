import 'dart:async';
import 'dart:io' show Platform;

import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../../../../core/rider_icons.dart';
import '../../../../core/rider_tokens.dart';
import '../../../../core/widgets/motion.dart';
import '../../domain/cabinet_qr.dart';

/// The QR viewfinder on 07a2 "Unlock the cabinet".
///
/// With [useCamera] on (the default in the app) it shows the live back camera
/// via `mobile_scanner` and reports each SnapGo cabinet code it reads through
/// [onCode]. Codes that aren't SnapGo cabinet codes show a hint instead. With
/// it off (widget tests, where there is no camera plugin) it shows the
/// animated placeholder only.
class CabinetScanner extends StatefulWidget {
  const CabinetScanner({required this.onCode, this.paused = false, this.onUseOtp, super.key});

  /// A parsed cabinet code and the raw text it came from.
  final void Function(CabinetQr qr, String raw) onCode;

  /// True while a scanned code is being checked: detections are ignored.
  final bool paused;

  /// "Can’t scan? Use the OTP" link under the viewfinder (camera mode only).
  final VoidCallback? onUseOtp;

  /// Whether to open the camera. Off under `flutter test`; tests may flip it.
  static bool useCamera = kIsWeb || !Platform.environment.containsKey('FLUTTER_TEST');

  @override
  State<CabinetScanner> createState() => _CabinetScannerState();
}

class _CabinetScannerState extends State<CabinetScanner> {
  MobileScannerController? _controller;
  String? _lastRaw;
  DateTime _lastAt = DateTime(0);
  String? _hint;

  /// The same code is reported at most once every this often.
  static const _repeatAfter = Duration(seconds: 3);

  @override
  void initState() {
    super.initState();
    if (CabinetScanner.useCamera) {
      _controller = MobileScannerController(
        detectionSpeed: DetectionSpeed.noDuplicates,
        formats: const [BarcodeFormat.qrCode],
      );
    }
  }

  @override
  void didUpdateWidget(CabinetScanner old) {
    super.didUpdateWidget(old);
    // After a rejected code, let the rider scan the same code again.
    if (old.paused && !widget.paused) _lastRaw = null;
  }

  @override
  void dispose() {
    _controller?.dispose();
    super.dispose();
  }

  void _onDetect(BarcodeCapture capture) {
    if (widget.paused) return;
    for (final b in capture.barcodes) {
      final raw = b.rawValue;
      if (raw == null || raw.isEmpty) continue;
      final now = DateTime.now();
      if (raw == _lastRaw && now.difference(_lastAt) < _repeatAfter) return;
      _lastRaw = raw;
      _lastAt = now;
      final qr = CabinetQr.parse(raw);
      if (qr == null) {
        setState(() => _hint = 'That isn’t a SnapGo cabinet code');
        return;
      }
      setState(() => _hint = null);
      unawaited(HapticFeedback.mediumImpact());
      widget.onCode(qr, raw);
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final r = context.rider;
    final controller = _controller;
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
            if (controller != null)
              Positioned.fill(
                child: MobileScanner(
                  controller: controller,
                  onDetect: _onDetect,
                  errorBuilder: (context, error) => _CameraError(error: error, onUseOtp: widget.onUseOtp),
                ),
              )
            else
              Center(
                child: Opacity(opacity: 0.18, child: BmsIcon(RiderIcons.qr, size: 120, color: t.text)),
              ),
            for (final a in const [Alignment.topLeft, Alignment.topRight, Alignment.bottomLeft, Alignment.bottomRight])
              Align(
                alignment: a,
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: _Corner(alignment: a, color: controller != null ? RiderColors.lime : t.accText),
                ),
              ),
            IgnorePointer(
              child: LoopAnimation(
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
            ),
            if (controller != null)
              Positioned(
                left: 16,
                right: 16,
                bottom: 14,
                child: _Caption(
                  text: widget.paused ? 'Checking the cabinet…' : _hint ?? 'Point at the QR on the cabinet screen',
                  warn: _hint != null && !widget.paused,
                  onUseOtp: widget.paused ? null : widget.onUseOtp,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Caption extends StatelessWidget {
  const _Caption({required this.text, required this.warn, this.onUseOtp});
  final String text;
  final bool warn;
  final VoidCallback? onUseOtp;

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: 12.5,
      fontWeight: FontWeight.w600,
      color: warn ? RiderColors.amber : RiderColors.white,
    );
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(color: const Color(0xB3000000), borderRadius: BorderRadius.circular(999)),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            child: Text(text, style: style, textAlign: TextAlign.center),
          ),
        ),
        if (onUseOtp != null)
          TextButton(
            onPressed: onUseOtp,
            style: TextButton.styleFrom(foregroundColor: RiderColors.white),
            child: const Text('Can’t scan? Use the cabinet OTP', style: TextStyle(fontSize: 12.5)),
          ),
      ],
    );
  }
}

class _CameraError extends StatelessWidget {
  const _CameraError({required this.error, this.onUseOtp});
  final MobileScannerException error;
  final VoidCallback? onUseOtp;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final (title, body) = switch (error.errorCode) {
      MobileScannerErrorCode.permissionDenied => (
        'Camera access is off',
        'Allow camera access for SnapGo in Settings, or unlock with the cabinet OTP.',
      ),
      MobileScannerErrorCode.unsupported => (
        'No camera found',
        'This device can’t scan codes. Unlock with your card, NFC or the cabinet OTP.',
      ),
      _ => ('Camera unavailable', 'We couldn’t start the camera. Try again, or use the cabinet OTP.'),
    };
    return ColoredBox(
      color: context.rider.frame,
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            BmsIcon(RiderIcons.qr, size: 40, color: t.mute),
            const SizedBox(height: 14),
            Text(
              title,
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: t.text),
            ),
            const SizedBox(height: 6),
            Text(
              body,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 13, height: 1.45, color: t.mute),
            ),
            if (onUseOtp != null) ...[
              const SizedBox(height: 10),
              TextButton(onPressed: onUseOtp, child: const Text('Use the cabinet OTP')),
            ],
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
