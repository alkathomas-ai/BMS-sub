/// Fault vocabulary shared by the Station Manager and Service apps
/// (the artifacts' `F` map and ReportFault fault types).
abstract final class FaultCatalog {
  /// Fault types a Station Manager can pick when reporting a bay.
  static const bayFaults = [
    'Cell over-temp',
    'Door won’t open',
    'Comms loss',
    'Pack not detected',
    'Physical damage',
    'Other',
  ];

  /// Fault types for a charger.
  static const chargerFaults = ['No output', 'Connector damaged', 'Payment error', 'Other'];

  /// Fault title → icon key (`BmsIcons.byKey`). Unknown titles → `wrench`.
  static const iconKey = <String, String>{
    'Cell over-temperature': 'temp',
    'Cell over-temp': 'temp',
    'Door lock fault': 'lock',
    'Door lock won’t release': 'lock',
    'Door lock cycles slowly': 'lock',
    'Door won’t open': 'lock',
    'Comms loss': 'signal',
    'Comms loss on bay': 'signal',
    'Charger no output': 'plug',
    'No output': 'plug',
    'Connector damaged': 'link',
    'Payment error': 'dots',
    'Pack not detected': 'battery',
    'Physical damage': 'alert',
    'Fan failure': 'fan',
    'Fan noise, high cabinet temp': 'fan',
    'Loose connector': 'link',
    'Loose DC connector': 'link',
    'Firmware bug': 'cpu',
    'Firmware bug, BMS reboot loop': 'cpu',
    'Worn latch': 'latch',
    'Worn latch, Bay 2': 'latch',
    'Power supply': 'power',
    'Water ingress': 'drop',
    'Other': 'dots',
    'Quarterly cabinet check': 'shield',
  };

  static String iconFor(String title) => iconKey[title] ?? 'wrench';

  /// Known controller fault codes.
  static const codes = {'BMS_E12': 'Cell over-temperature'};
}
