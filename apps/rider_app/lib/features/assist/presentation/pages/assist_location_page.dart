import 'dart:async';

import 'package:bms_maps/bms_maps.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/rider_icons.dart';
import '../../../../core/rider_tokens.dart';
import '../../../../core/widgets/rider_widgets.dart';
import '../../../stations/presentation/widgets/stations_map.dart' show riderMapStyle;
import '../../domain/assist_models.dart';

/// Where help should come to, as picked on the Google map.
typedef AssistPick = ({LatLng at, String landmark});

/// Pick the spot on a Google map: drag the map under the centre pin, add a
/// landmark, confirm. Pops an [AssistPick], or null when closed.
class AssistLocationPage extends StatefulWidget {
  const AssistLocationPage({super.key, required this.initial, this.landmark = ''});

  final LatLng initial;
  final String landmark;

  /// Opens the picker over the current screen.
  static Future<AssistPick?> open(BuildContext context, {required LatLng initial, String landmark = ''}) =>
      Navigator.of(context).push<AssistPick>(
        MaterialPageRoute(
          builder: (_) => AssistLocationPage(initial: initial, landmark: landmark),
        ),
      );

  @override
  State<AssistLocationPage> createState() => _AssistLocationPageState();
}

class _AssistLocationPageState extends State<AssistLocationPage> {
  late LatLng _centre = widget.initial;
  late final _landmark = TextEditingController(text: widget.landmark);
  BmsMapController? _map;

  @override
  void dispose() {
    _landmark.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final r = context.rider;
    final top = MediaQuery.paddingOf(context).top;
    return Scaffold(
      resizeToAvoidBottomInset: false,
      body: Stack(
        children: [
          Positioned.fill(
            child: Semantics(
              label: 'Map. Drag to place the pin on where you are',
              container: true,
              child: BmsMap(
                initialTarget: widget.initial,
                initialZoom: 16,
                style: riderMapStyle(r),
                padding: EdgeInsets.only(top: top + 60, bottom: 250 + MediaQuery.viewInsetsOf(context).bottom),
                captureGestures: true,
                showBuildings: false,
                onMapCreated: (c) => _map = c,
                onCameraMove: (at) => _centre = at,
                onCameraIdle: () => setState(() {}),
              ),
            ),
          ),
          // The pin sits at the centre of the visible map; the map's padding
          // keeps that centre above the bottom card.
          Positioned.fill(
            child: IgnorePointer(
              child: Padding(
                padding: EdgeInsets.only(top: top + 60, bottom: 250 + MediaQuery.viewInsetsOf(context).bottom),
                child: const Center(child: _CentrePin()),
              ),
            ),
          ),
          Positioned(
            left: 20,
            top: top + 10,
            child: RiderBackButton(onTap: () => Navigator.of(context).pop()),
          ),
          Positioned(
            right: 20,
            top: top + 10,
            child: RiderSquareButton(
              icon: RiderIcons.crosshair,
              label: 'Go to my location',
              onTap: () {
                _centre = assistHere;
                unawaited(_map?.moveTo(assistHere, zoom: 16));
                setState(() {});
              },
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 16 + MediaQuery.paddingOf(context).bottom + MediaQuery.viewInsetsOf(context).bottom,
            child: Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: t.surf,
                borderRadius: BorderRadius.circular(24),
                boxShadow: const [BoxShadow(color: Color(0x40000000), offset: Offset(0, 18), blurRadius: 40)],
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 12,
                children: [
                  Row(
                    spacing: 12,
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(color: t.surf2, borderRadius: BorderRadius.circular(13)),
                        alignment: Alignment.center,
                        child: BmsIcon(RiderIcons.pinSimple, size: 18, color: t.text, strokeWidth: 2),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Semantics(
                              header: true,
                              child: Text(
                                'Where are you?',
                                style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: t.text),
                              ),
                            ),
                            Text(
                              'Pin ${assistCoords(_centre)} · drag the map to move it',
                              style: TextStyle(fontSize: 12, color: t.mute),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  BmsTextField(
                    label: 'Landmark (optional)',
                    hint: 'Next to the petrol pump, hazard lights on',
                    controller: _landmark,
                    maxLength: 80,
                  ),
                  BmsButton(
                    label: 'Confirm location',
                    icon: RiderIcons.check,
                    height: 52,
                    radius: 16,
                    onPressed: () => Navigator.of(context).pop((at: _centre, landmark: _landmark.text.trim())),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The pin fixed over the map centre; its tip is the chosen spot.
class _CentrePin extends StatelessWidget {
  const _CentrePin();

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return ExcludeSemantics(
      child: Transform.translate(
        // Lift the 44 px pin so its tip, not its middle, is on the centre.
        offset: const Offset(0, -22),
        child: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            color: RiderColors.lime,
            shape: BoxShape.circle,
            border: Border.all(color: t.surf, width: 3),
            boxShadow: const [BoxShadow(color: Color(0x4D000000), offset: Offset(0, 4), blurRadius: 10)],
          ),
          alignment: Alignment.center,
          child: const BmsIcon(RiderIcons.pinSimple, size: 20, color: RiderColors.ink, strokeWidth: 2.4),
        ),
      ),
    );
  }
}
