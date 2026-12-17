import 'dart:async';
import 'dart:io' show Platform;

import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:mobile_scanner/mobile_scanner.dart';

import '../rider_icons.dart';
import '../rider_tokens.dart';
import 'motion.dart';

/// Live QR viewfinder shared by the swap (07a2, cabinet codes) and charge
/// (13d, charger codes) flows.
///
/// With [useCamera] on (the default in the app) it shows the back camera via
/// `mobile_scanner` and hands each code it reads to [onRaw]; when [onRaw]
/// returns false the code isn't one we accept and [invalidHint] is shown.
/// With it off (widget tests, where there is no camera plugin) it shows the
/// animated placeholder only.
class QrScanner extends StatefulWidget {
  const QrScanner({
    required this.onRaw,
    required this.noun,
    required this.fallbackLabel,
    this.paused = false,
    this.onUseFallback,
    super.key,
  });

  /// Handles a scanned code; returns false when it isn't a code we accept.
  final bool Function(String raw) onRaw;

  /// What the code is on: "cabinet", "charger".
  final String noun;

  /// The other way to unlock, e.g. "cabinet OTP", "charger code".
  final String fallbackLabel;

  /// True while a scanned code is being checked: detections are ignored.
  final bool paused;

  /// "Can’t scan? Use the …" link under the viewfinder (camera mode only).
  final VoidCallback? onUseFallback;

  String get semanticLabel => 'QR scanner viewfinder. Point at the code on the $noun.';
  String get prompt => 'Point at the QR on the $noun';
  String get checkingText => 'Checking the $noun…';
  String get invalidHint => 'That isn’t a SnapGo $noun code';

  /// Whether to open the camera. Off under `flutter test`; tests may flip it.
  static bool useCamera = kIsWeb || !Platform.environment.containsKey('FLUTTER_TEST');

  @override
  State<QrScanner> createState() => _QrScannerState();
}

class _QrScannerState extends State<QrScanner> {
  MobileScannerController? _controller;
  String? _lastRaw;
  DateTime _lastAt = DateTime(0);
  String? _hint;

  /// The same code is reported at most once every this often.
  static const _repeatAfter = Duration(seconds: 3);

  @override
  void initState() {
    super.initState();
    if (QrScanner.useCamera) {
      _controller = MobileScannerController(
        detectionSpeed: DetectionSpeed.noDuplicates,
        formats: const [BarcodeFormat.qrCode],
      );
    }
  }

  @override
  void didUpdateWidget(QrScanner old) {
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
      if (!widget.onRaw(raw)) {
        setState(() => _hint = widget.invalidHint);
        return;
      }
      setState(() => _hint = null);
      unawaited(HapticFeedback.mediumImpact());
      return;
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final r = context.rider;
    final controller = _controller;
    return Semantics(
      label: widget.semanticLabel,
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
                  errorBuilder: (context, error) => _CameraError(
                    error: error,
                    noun: widget.noun,
                    fallbackLabel: widget.fallbackLabel,
                    onUseOtp: widget.onUseFallback,
                  ),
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
                  text: widget.paused ? widget.checkingText : _hint ?? widget.prompt,
                  warn: _hint != null && !widget.paused,
                  onUseOtp: widget.paused ? null : widget.onUseFallback,
                  fallbackLabel: widget.fallbackLabel,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _Caption extends StatelessWidget {
  const _Caption({required this.text, required this.warn, required this.fallbackLabel, this.onUseOtp});
  final String text;
  final bool warn;
  final String fallbackLabel;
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
            child: Text('Can’t scan? Use the $fallbackLabel', style: const TextStyle(fontSize: 12.5)),
          ),
      ],
    );
  }
}

class _CameraError extends StatelessWidget {
  const _CameraError({required this.error, required this.noun, required this.fallbackLabel, this.onUseOtp});
  final MobileScannerException error;

  /// What the code is on ("cabinet", "charger").
  final String noun;
  final String fallbackLabel;
  final VoidCallback? onUseOtp;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final (title, body) = switch (error.errorCode) {
      MobileScannerErrorCode.permissionDenied => (
        'Camera access is off',
        'Allow camera access for SnapGo in Settings, or unlock with the $fallbackLabel.',
      ),
      MobileScannerErrorCode.unsupported => (
        'No camera found',
        'This device can’t scan codes. Unlock with the $fallbackLabel instead.',
      ),
      _ => ('Camera unavailable', 'We couldn’t start the $noun camera. Try again, or use the $fallbackLabel.'),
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
              TextButton(onPressed: onUseOtp, child: Text('Use the $fallbackLabel')),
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
