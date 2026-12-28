import 'package:equatable/equatable.dart';

/// What the QR code on a cabinet screen carries:
///
/// `snapgo://cabinet/<stationId>/<cabinetId>?lat=<lat>&lng=<lng>&token=<token>`
///
/// e.g. `snapgo://cabinet/kaloor-hub/C1?lat=9.9975&lng=76.3005&token=a1b2c3`.
///
/// * `lat` / `lng` — where the cabinet is, so the backend can check the rider
///   is physically at the station.
/// * `token` — a short-lived, one-off value the cabinet screen rotates; the
///   backend rejects a stale or replayed code (a photo of an old QR).
///
/// All three are optional on parse, so older plain codes
/// (`snapgo://cabinet/kaloor-hub/C1`) still scan. The app only checks the shape
/// of the code; the backend decides whether the cabinet belongs to the swap's
/// station and whether the token is valid (see `SwapRepository.unlock`).
class CabinetQr extends Equatable {
  const CabinetQr(this.stationId, this.cabinetId, {this.lat, this.lng, this.token});

  static const scheme = 'snapgo';
  static const host = 'cabinet';

  final String stationId;
  final String cabinetId;

  /// Cabinet location (degrees). Both set or both null.
  final double? lat;
  final double? lng;

  /// One-off token printed by the cabinet screen. Null on a plain code.
  final String? token;

  bool get hasLocation => lat != null && lng != null;

  /// Null when [raw] isn't a SnapGo cabinet code.
  static CabinetQr? parse(String raw) {
    final uri = Uri.tryParse(raw.trim());
    if (uri == null || uri.scheme.toLowerCase() != scheme || uri.host.toLowerCase() != host) return null;
    final segs = uri.pathSegments.where((s) => s.isNotEmpty).toList();
    if (segs.length != 2) return null;

    final q = uri.queryParameters;
    final lat = double.tryParse(q['lat'] ?? '');
    final lng = double.tryParse(q['lng'] ?? '');
    final hasLoc = lat != null && lng != null && lat >= -90 && lat <= 90 && lng >= -180 && lng <= 180;
    final token = q['token']?.trim();
    return CabinetQr(
      segs[0],
      segs[1].toUpperCase(),
      lat: hasLoc ? lat : null,
      lng: hasLoc ? lng : null,
      token: (token == null || token.isEmpty) ? null : token,
    );
  }

  String encode() {
    final params = <String, String>{
      if (hasLocation) 'lat': lat!.toString(),
      if (hasLocation) 'lng': lng!.toString(),
      if (token != null) 'token': token!,
    };
    return Uri(
      scheme: scheme,
      host: host,
      pathSegments: [stationId, cabinetId],
      queryParameters: params.isEmpty ? null : params,
    ).toString();
  }

  @override
  List<Object?> get props => [stationId, cabinetId, lat, lng, token];
}
