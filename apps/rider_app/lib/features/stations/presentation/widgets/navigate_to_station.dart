import 'package:bms_maps/bms_maps.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/widgets.dart';

import '../../domain/station_models.dart';

/// "Navigate": opens two-wheeler directions to [station] in Google Maps (the
/// app when installed, otherwise the browser). Uses the station's
/// coordinates, or its name and address when it has none.
Future<void> navigateToStation(BuildContext context, RiderStation station) async {
  final ok = await BmsDirections.open(
    destination: station.hasLocation ? LatLng(station.lat!, station.lng!) : null,
    query: '${station.name}, ${station.address}',
  );
  if (!ok && context.mounted) showBmsToast(context, 'Couldn’t open Google Maps');
}
