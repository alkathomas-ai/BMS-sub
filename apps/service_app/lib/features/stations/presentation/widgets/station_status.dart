import 'dart:math' as math;

import 'package:bms_maps/bms_maps.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:flutter/material.dart';

import '../cubit/stations_cubit.dart';

/// Cabinet-with-bolt pin glyph used by the v2 station markers and tiles.
const String kStationGlyph =
    'M9 3h6a3 3 0 0 1 3 3v12a3 3 0 0 1-3 3H9a3 3 0 0 1-3-3V6a3 3 0 0 1 3-3zM12.6 7.5l-2.4 4h3.6l-2.4 4';

/// v2 status colours for a station (SM Stations / Station): green = fine,
/// amber = needs a check, red = fault, blue = being built.
class StationStatus {
  const StationStatus(this.label, this.color, this.tint, {this.hot = false});
  final String label;
  final Color color;
  final Color tint;

  /// Pulses on the map.
  final bool hot;
}

Color stationOk(BmsTokens t) => t.hRing;

StationStatus stationStatus(BmsTokens t, Station s) {
  if (!s.isOnline) return StationStatus('Offline', t.warn, t.warnBg);
  final locked = s.lockedCount;
  if (locked > 0) return StationStatus(locked == 1 ? '1 fault' : '$locked faults', t.bad, t.badBg, hot: true);
  return StationStatus('All fine', stationOk(t), t.chip);
}

StationStatus stationBuildingStatus(BmsTokens t) => StationStatus('Installing', t.info, t.infoBg);

/// `2 cabinets · 12 bays · 2 chargers`.
String stationKitLine(Station s) {
  String n(int c, String one) => '$c ${c == 1 ? one : '${one}s'}';
  return '${n(s.cabinets.length, 'cabinet')} · ${n(s.bays.length, 'bay')} · ${n(s.chargers.length, 'charger')}';
}

/// Normalised (0..1) map positions: real lat/lng when every station has one,
/// otherwise a stable spread so pins never stack.
Map<String, Offset> stationMapPoints(List<Station> stations) {
  final withGeo = stations.where((s) => s.lat != null && s.lng != null).toList();
  final out = <String, Offset>{};
  if (withGeo.length == stations.length && withGeo.length > 1) {
    final lats = withGeo.map((s) => s.lat!);
    final lngs = withGeo.map((s) => s.lng!);
    final minLat = lats.reduce(math.min), maxLat = lats.reduce(math.max);
    final minLng = lngs.reduce(math.min), maxLng = lngs.reduce(math.max);
    double norm(double v, double lo, double hi) => hi - lo < 1e-9 ? 0.5 : 0.12 + 0.76 * (v - lo) / (hi - lo);
    for (final s in withGeo) {
      out[s.id] = Offset(norm(s.lng!, minLng, maxLng), 1 - norm(s.lat!, minLat, maxLat));
    }
    return out;
  }
  const spread = [
    Offset(0.28, 0.30),
    Offset(0.62, 0.55),
    Offset(0.45, 0.18),
    Offset(0.80, 0.28),
    Offset(0.36, 0.68),
    Offset(0.72, 0.80),
    Offset(0.14, 0.52),
    Offset(0.55, 0.40),
  ];
  for (final (i, s) in stations.indexed) {
    out[s.id] = spread[i % spread.length];
  }
  return out;
}

/// Where [s] is on the Google map (null without coordinates).
LatLng? stationPosition(Station s) => s.lat == null || s.lng == null ? null : LatLng(s.lat!, s.lng!);

/// Station 7 · Edappally, the site being onboarded (it has no `Station` yet).
const newSiteLatLng = LatLng(10.0261, 76.3086);
