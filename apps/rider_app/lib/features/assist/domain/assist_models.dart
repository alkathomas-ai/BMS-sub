import 'package:bms_maps/bms_maps.dart';

import '../../../core/rider_icons.dart';

/// What went wrong, as picked on the road-assistance home.
enum AssistIssue {
  batteryOut('Battery ran out', RiderIcons.batteryH, _Tone.lime),
  flatTyre('Flat tyre', RiderIcons.crosshair, _Tone.grey),
  wontStart('Won’t start', RiderIcons.bolt, _Tone.grey),
  batteryWarning('Battery warning', RiderIcons.thermometer, _Tone.red),
  minorCrash('Minor crash', RiderIcons.alertMark, _Tone.grey),
  other('Something else', RiderIcons.dots, _Tone.grey)
  ;

  const AssistIssue(this.label, this.icon, this._tone);
  final String label;
  final String icon;
  final _Tone _tone;

  bool get accent => _tone == _Tone.lime;
  bool get critical => _tone == _Tone.red;

  /// Issues a charged pack can fix on the spot.
  bool get isBattery => this == batteryOut || this == batteryWarning || this == wontStart;

  /// How help can reach the rider for this issue.
  List<AssistOption> get options =>
      isBattery ? const [AssistOption.pack, AssistOption.tow] : const [AssistOption.mechanic, AssistOption.tow];
}

enum _Tone { lime, grey, red }

/// A way help reaches the rider.
enum AssistOption {
  pack(
    'Bring me a charged pack',
    'An engineer swaps it where you are',
    18,
    'In your plan',
    RiderIcons.batteryH,
    'Battery swapped on the spot',
  ),
  mechanic(
    'Send a mechanic',
    'A technician fixes it where you are',
    25,
    'Pay after repair',
    RiderIcons.scooterSmall,
    'Repair done on the spot',
  ),
  tow(
    'Tow to nearest station',
    'Kaloor Hub · 3 km',
    45,
    'Pay at station',
    RiderIcons.road,
    'Scooter at Kaloor Hub',
  )
  ;

  const AssistOption(this.label, this.sub, this.etaMin, this.cost, this.icon, this.doneLabel);
  final String label;
  final String sub;
  final int etaMin;
  final String cost;
  final String icon;

  /// The timeline step after "On the way".
  final String doneLabel;

  String get eta => '~$etaMin min';
}

/// The request timeline, in order.
enum AssistStage { received, assigned, onTheWay, fixed, rolling }

/// A service engineer assigned to a request (mock).
class AssistEngineer {
  const AssistEngineer({required this.name, required this.initials, required this.van});
  final String name;
  final String initials;
  final String van;

  static const joseph = AssistEngineer(name: 'Joseph Mathew', initials: 'JM', van: 'van KL-07-T-118');
}

/// Where the rider is stopped (demo position until device location is wired).
const assistHere = LatLng(9.9918, 76.2885);
const assistHereLabel = 'Town Hall, Ernakulam North';

/// Where the engineer's van starts, relative to the rider (about 4 km away).
LatLng assistVanStartFor(LatLng at) => LatLng(at.latitude + 0.0162, at.longitude + 0.0295);

/// `9.9918, 76.2885`.
String assistCoords(LatLng at) => '${at.latitude.toStringAsFixed(4)}, ${at.longitude.toStringAsFixed(4)}';
