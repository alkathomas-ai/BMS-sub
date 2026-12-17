import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';

import '../../../core/icons.dart';

/// Summary status shown on station cards ("2 faults", "Healthy", …).
enum StationHealth {
  offline('Offline', BmsTone.mute, SmIcons.wifiOff),
  faults('Faults', BmsTone.bad, BmsIcons.alert),
  lowStock('Low stock', BmsTone.warn, BmsIcons.box),
  healthy('Healthy', BmsTone.ok, BmsIcons.check)
  ;

  const StationHealth(this.label, this.tone, this.icon);
  final String label;
  final BmsTone tone;
  final String icon;

  static StationHealth of(Station s) {
    if (!s.isOnline) return offline;
    if (s.faulted > 0) return faults;
    if (isLowStock(s)) return lowStock;
    return healthy;
  }

  /// "Low" (Stations filter and the Low stock pill): an online station with
  /// fewer than a quarter of its bays holding a ready pack, e.g. 3 of 16.
  static bool isLowStock(Station s) {
    final bays = s.bays.length;
    return s.isOnline && bays > 0 && s.ready * 4 < bays;
  }

  /// Chip text, e.g. `2 faults`.
  static String labelFor(Station s) {
    final h = of(s);
    if (h == faults) return s.faulted == 1 ? '1 fault' : '${s.faulted} faults';
    return h.label;
  }
}

/// Stations tab filter (brief §3.2). A station can match more than one
/// (e.g. faults and low stock).
enum StationFilter {
  all('All'),
  faults('Faults'),
  low('Low'),
  offline('Offline')
  ;

  const StationFilter(this.label);
  final String label;

  bool matches(Station s) => switch (this) {
    all => true,
    faults => s.isOnline && s.faulted > 0,
    low => StationHealth.isLowStock(s),
    offline => !s.isOnline,
  };
}

/// Fleet KPIs across the online stations (offline data is stale), plus the
/// number of offline stations.
class FleetKpis {
  const FleetKpis({
    required this.ready,
    required this.charging,
    required this.faulted,
    required this.swaps,
    this.offline = 0,
  });

  factory FleetKpis.of(Iterable<Station> stations) {
    final online = stations.where((s) => s.isOnline);
    int sum(int Function(Station) f) => online.fold(0, (a, s) => a + f(s));
    return FleetKpis(
      ready: sum((s) => s.ready),
      charging: sum((s) => s.charging),
      faulted: sum((s) => s.faulted),
      swaps: sum((s) => s.swapsToday),
      offline: stations.where((s) => !s.isOnline).length,
    );
  }

  final int ready;
  final int charging;
  final int faulted;
  final int swaps;
  final int offline;
}

/// Alert banner sub-line, e.g. `2 bay faults at Station1 · 1 station offline`.
String alertSummary(List<Alert> alerts, Map<String, String> stationNames) {
  final bay = alerts.where((a) => a.bayNumber != null).toList();
  final offline = alerts.where((a) => a.source == AlertSource.heartbeat).length;
  final other = alerts.length - bay.length - offline;
  final parts = <String>[];
  if (bay.isNotEmpty) {
    final at = {for (final a in bay) a.stationId};
    final where = at.length == 1 ? ' at ${stationNames[at.first] ?? at.first}' : '';
    parts.add('${bay.length} bay ${bay.length == 1 ? 'fault' : 'faults'}$where');
  }
  if (offline > 0) parts.add('$offline ${offline == 1 ? 'station' : 'stations'} offline');
  if (other > 0) parts.add('$other other');
  return parts.join(' · ');
}
