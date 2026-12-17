import 'package:flutter/widgets.dart';

import '../../../../core/widgets/qr_scanner.dart';
import '../../domain/cabinet_qr.dart';

/// The QR viewfinder on 07a2 "Unlock the cabinet": a [QrScanner] that only
/// accepts SnapGo cabinet codes and reports them through [onCode].
class CabinetScanner extends StatelessWidget {
  const CabinetScanner({required this.onCode, this.paused = false, this.onUseOtp, super.key});

  /// A parsed cabinet code and the raw text it came from.
  final void Function(CabinetQr qr, String raw) onCode;

  /// True while a scanned code is being checked: detections are ignored.
  final bool paused;

  /// "Can’t scan? Use the cabinet OTP" link under the viewfinder.
  final VoidCallback? onUseOtp;

  /// Whether to open the camera (see [QrScanner.useCamera]).
  static bool get useCamera => QrScanner.useCamera;

  @override
  Widget build(BuildContext context) => QrScanner(
    noun: 'cabinet',
    fallbackLabel: 'cabinet OTP',
    paused: paused,
    onUseFallback: onUseOtp,
    onRaw: (raw) {
      final qr = CabinetQr.parse(raw);
      if (qr == null) return false;
      onCode(qr, raw);
      return true;
    },
  );
}
