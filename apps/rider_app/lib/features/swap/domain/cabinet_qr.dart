import 'package:equatable/equatable.dart';

/// What the QR code on a cabinet screen carries:
/// `snapgo://cabinet/<stationId>/<cabinetId>`, e.g.
/// `snapgo://cabinet/kaloor-hub/C1`.
///
/// The app only checks the shape of the code; the backend decides whether the
/// cabinet belongs to the swap's station (see `SwapRepository.unlock`).
class CabinetQr extends Equatable {
  const CabinetQr(this.stationId, this.cabinetId);

  static const scheme = 'snapgo';
  static const host = 'cabinet';

  final String stationId;
  final String cabinetId;

  /// Null when [raw] isn't a SnapGo cabinet code.
  static CabinetQr? parse(String raw) {
    final uri = Uri.tryParse(raw.trim());
    if (uri == null || uri.scheme.toLowerCase() != scheme || uri.host.toLowerCase() != host) return null;
    final segs = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    if (segs.length != 2) return null;
    return CabinetQr(segs[0], segs[1].toUpperCase());
  }

  String encode() => '$scheme://$host/$stationId/$cabinetId';

  @override
  List<Object?> get props => [stationId, cabinetId];
}
