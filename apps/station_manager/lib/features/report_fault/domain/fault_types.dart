import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';

/// A "What’s wrong?" tile.
class FaultType {
  const FaultType(this.label, this.icon, this.tone, {String? title}) : title = title ?? label;

  /// Tile label (e.g. `Cell over-temp`).
  final String label;

  /// Canonical fault title sent to the backend (becomes the work-order title).
  final String title;
  final String icon;
  final BmsTone tone;

  static const bay = [
    FaultType('Cell over-temp', BmsIcons.temp, BmsTone.bad, title: 'Cell over-temperature'),
    FaultType('Door won’t open', BmsIcons.lock, BmsTone.warn),
    FaultType('Comms loss', BmsIcons.signal, BmsTone.info),
    FaultType('Pack not detected', BmsIcons.battery, BmsTone.info),
    FaultType('Physical damage', BmsIcons.alert, BmsTone.bad),
    FaultType(otherLabel, BmsIcons.dots, BmsTone.mute),
  ];

  static const charger = [
    FaultType('No output', BmsIcons.power, BmsTone.bad, title: 'Charger no output'),
    FaultType('Connector damaged', BmsIcons.plug, BmsTone.warn),
    FaultType('Payment error', BmsIcons.close, BmsTone.info),
    FaultType(otherLabel, BmsIcons.dots, BmsTone.mute),
  ];

  /// The free-text tile: picking it asks for a title.
  static const otherLabel = 'Other';

  static List<FaultType> forKind(AssetKind k) => k == AssetKind.charger ? charger : bay;

  /// Pre-selects a type from a controller fault code.
  static String? labelForCode(String? code) => switch (code) {
    'BMS_E12' => 'Cell over-temp',
    'DOOR_LOCK' => 'Door won’t open',
    _ => null,
  };
}

/// Due-time copy for priorities.
String dueLabel(Priority p) => 'Due in ${p.sla.inHours} h';
