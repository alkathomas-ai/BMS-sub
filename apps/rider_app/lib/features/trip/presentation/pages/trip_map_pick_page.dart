import 'package:bms_maps/bms_maps.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/config/maps_config.dart';
import '../../../../core/rider_icons.dart';
import '../../../../core/rider_tokens.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/rider_widgets.dart';
import '../../../stations/presentation/widgets/kochi_map.dart';
import '../../../stations/presentation/widgets/stations_map.dart' show riderMapStyle;
import '../../domain/trip_plan.dart';
import '../widgets/trip_widgets.dart';

/// Arguments for [TripMapPickPage] (GoRouter `extra`).
class TripMapPickArgs {
  const TripMapPickArgs({required this.title, this.initial});
  final String title;
  final TripPlace? initial;
}

/// "Choose on map": pan the map under a fixed centre pin, then confirm.
/// Pops with the [TripPlace] under the pin.
///
/// Uses the Google map when the build has a Maps key, otherwise the stylised
/// Kochi map (pan and zoom, positions approximated from its geometry). There
/// is no reverse geocoding yet: the place is named after the nearest known
/// place, with its coordinates underneath.
class TripMapPickPage extends StatefulWidget {
  const TripMapPickPage({super.key, required this.args, this.useGoogleMaps = riderGoogleMapsEnabled});
  final TripMapPickArgs args;
  final bool useGoogleMaps;

  @override
  State<TripMapPickPage> createState() => _TripMapPickPageState();
}

class _TripMapPickPageState extends State<TripMapPickPage> {
  late LatLng _target = _start;
  bool _moving = false;

  LatLng get _start {
    final p = widget.args.initial ?? TripPlace.currentLocation;
    return LatLng(p.lat, p.lng);
  }

  TripPlace get _place {
    final here = TripPlace(name: '', lat: _target.latitude, lng: _target.longitude);
    final known = [TripPlace.currentLocation, ...TripPlace.suggestions];
    known.sort((a, b) => here.roadKmTo(a).compareTo(here.roadKmTo(b)));
    final near = known.first;
    final coords = '${_target.latitude.toStringAsFixed(4)}, ${_target.longitude.toStringAsFixed(4)}';
    return TripPlace(
      name: here.roadKmTo(near) <= 2 ? 'Near ${near.name}' : 'Pinned location',
      sub: coords,
      lat: _target.latitude,
      lng: _target.longitude,
    );
  }

  void _moved(LatLng p) => setState(() {
    _target = p;
    _moving = true;
  });

  void _idle() => setState(() => _moving = false);

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final top = MediaQuery.paddingOf(context).top;
    final place = _place;
    return Scaffold(
      backgroundColor: context.rider.map,
      body: Stack(
        children: [
          Positioned.fill(
            child: widget.useGoogleMaps
                ? BmsMap(
                    initialTarget: _start,
                    initialZoom: 15,
                    style: riderMapStyle(context.rider),
                    captureGestures: true,
                    showBuildings: false,
                    // Equal top / bottom padding keeps the camera centre on the
                    // screen centre (under the pin) while the Google logo
                    // stays clear of the confirm card.
                    padding: const EdgeInsets.symmetric(vertical: 200),
                    onCameraMove: _moved,
                    onCameraIdle: _idle,
                  )
                : _StylisedPicker(onMove: _moved, onIdle: _idle),
          ),
          // Centre pin: lifts while the map moves, drops when it settles.
          Positioned.fill(
            child: IgnorePointer(
              child: Center(
                child: AnimatedSlide(
                  duration: BmsMotion.fast,
                  offset: Offset(0, _moving ? -0.62 : -0.5),
                  child: const _Pin(),
                ),
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            top: top + 10,
            child: FadeUp(
              dy: -12,
              child: Row(
                children: [
                  RiderSquareButton(
                    icon: RiderIcons.chevronLeft,
                    label: 'Back',
                    bordered: false,
                    onTap: () => context.pop(),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Container(
                      height: 44,
                      padding: const EdgeInsets.symmetric(horizontal: 14),
                      decoration: BoxDecoration(
                        color: t.surf,
                        borderRadius: BorderRadius.circular(14),
                        boxShadow: const [BoxShadow(color: Color(0x1F0A0C0F), offset: Offset(0, 6), blurRadius: 16)],
                      ),
                      alignment: Alignment.centerLeft,
                      child: Semantics(
                        header: true,
                        child: Text(
                          widget.args.title,
                          style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: t.text),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          Positioned(
            left: 16,
            right: 16,
            bottom: 16 + MediaQuery.paddingOf(context).bottom,
            child: FadeUp(
              dy: 24,
              child: RiderCard(
                radius: 24,
                shadow: true,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Kicker('Pinned location'),
                    const SizedBox(height: 8),
                    Semantics(
                      liveRegion: true,
                      child: Row(
                        children: [
                          Container(
                            width: 38,
                            height: 38,
                            decoration: BoxDecoration(color: t.surf2, borderRadius: BorderRadius.circular(12)),
                            alignment: Alignment.center,
                            child: BmsIcon(RiderIcons.pin, size: 17, color: t.text, strokeWidth: 2.2),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  _moving ? 'Moving…' : place.name,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: t.text),
                                ),
                                Text(place.sub, style: TextStyle(fontSize: 12, color: t.mute)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    TripPrimaryButton(
                      label: 'Confirm location',
                      icon: RiderIcons.check,
                      onTap: () => context.pop(place),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Pin extends StatelessWidget {
  const _Pin();

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      width: 44,
      height: 60,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: RiderColors.lime,
              shape: BoxShape.circle,
              border: Border.all(color: RiderColors.white, width: 4),
              boxShadow: const [BoxShadow(color: Color(0x330A0C0F), offset: Offset(0, 6), blurRadius: 14)],
            ),
            alignment: Alignment.center,
            child: const BmsIcon(RiderIcons.pin, size: 18, color: RiderColors.ink, strokeWidth: 2.4),
          ),
          Positioned(
            top: 42,
            child: Container(width: 4, height: 14, color: RiderColors.cabinetBar),
          ),
        ],
      ),
    ),
  );
}

/// Pan / zoom over the stylised Kochi map; reports the (approximate) real
/// position under the screen centre.
class _StylisedPicker extends StatefulWidget {
  const _StylisedPicker({required this.onMove, required this.onIdle});
  final ValueChanged<LatLng> onMove;
  final VoidCallback onIdle;

  @override
  State<_StylisedPicker> createState() => _StylisedPickerState();
}

class _StylisedPickerState extends State<_StylisedPicker> {
  final _controller = TransformationController();
  Size _viewport = Size.zero;

  static const _designHeight = 476.0;

  // Two anchors on the stylised map (design space → WGS84): the rider dot
  // (Town Hall) and Kaloor Hub. Positions are interpolated linearly.
  static const _a = (x: 150.0, y: 262.0, lat: 9.9918, lng: 76.2885);
  static const _b = (x: 210.0, y: 190.0, lat: 9.9975, lng: 76.3005);

  LatLng _centre() {
    final scene = _controller.toScene(_viewport.center(Offset.zero));
    // KochiMap paints its design space with BoxFit.cover, centred.
    final scale = [
      _viewport.width / KochiMap.designWidth,
      _viewport.height / _designHeight,
    ].reduce((a, b) => a > b ? a : b);
    final dx = (_viewport.width - KochiMap.designWidth * scale) / 2;
    final dy = (_viewport.height - _designHeight * scale) / 2;
    final x = (scene.dx - dx) / scale, y = (scene.dy - dy) / scale;
    return LatLng(
      _a.lat + (y - _a.y) * (_b.lat - _a.lat) / (_b.y - _a.y),
      _a.lng + (x - _a.x) * (_b.lng - _a.lng) / (_b.x - _a.x),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (_, c) {
      _viewport = c.biggest;
      return InteractiveViewer(
        transformationController: _controller,
        minScale: 1,
        maxScale: 3,
        boundaryMargin: const EdgeInsets.all(120),
        onInteractionUpdate: (_) => widget.onMove(_centre()),
        onInteractionEnd: (_) => widget.onIdle(),
        child: const KochiMap(stations: []),
      );
    },
  );
}
