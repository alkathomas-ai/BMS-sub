import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/rider_icons.dart';
import '../../../../core/widgets/rider_widgets.dart';
import '../../../stations/presentation/widgets/station_widgets.dart' show MapSearchField;
import '../../domain/trip_plan.dart';

/// What the place picker returns: a place, or a request to pick on the map.
sealed class PlacePick {
  const PlacePick();
}

class PickedPlace extends PlacePick {
  const PickedPlace(this.place);
  final TripPlace place;
}

class PickOnMap extends PlacePick {
  const PickOnMap();
}

/// Search / suggestions / "Choose on map" sheet for a trip's start or
/// destination. Search filters the built-in Kochi places (UI only until a
/// places API is wired in).
Future<PlacePick?> showPlacePickerSheet(
  BuildContext context, {
  required String title,
  required TripPlace? current,
  bool offerCurrentLocation = false,
}) => showRiderSheet<PlacePick>(
  context,
  maxHeightFactor: 0.9,
  builder: (_) => PlacePickerSheet(title: title, current: current, offerCurrentLocation: offerCurrentLocation),
);

class PlacePickerSheet extends StatefulWidget {
  const PlacePickerSheet({super.key, required this.title, this.current, this.offerCurrentLocation = false});
  final String title;
  final TripPlace? current;
  final bool offerCurrentLocation;

  @override
  State<PlacePickerSheet> createState() => _PlacePickerSheetState();
}

class _PlacePickerSheetState extends State<PlacePickerSheet> {
  final _search = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _pick(PlacePick p) => Navigator.of(context).pop(p);

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final q = _query.trim().toLowerCase();
    final places = [
      for (final p in TripPlace.suggestions)
        if (q.isEmpty || p.name.toLowerCase().contains(q) || p.sub.toLowerCase().contains(q)) p,
    ];
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            header: true,
            child: Text(
              widget.title,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: t.text),
            ),
          ),
          const SizedBox(height: 12),
          MapSearchField(
            controller: _search,
            hint: 'Search a place in Kerala',
            shadow: false,
            onChanged: (v) => setState(() => _query = v),
          ),
          const SizedBox(height: 12),
          RiderCard(
            radius: 20,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: Column(
              children: [
                if (widget.offerCurrentLocation)
                  _PlaceRow(
                    icon: RiderIcons.crosshair,
                    title: 'Use current location',
                    sub: TripPlace.currentLocation.name,
                    accent: true,
                    selected: widget.current == TripPlace.currentLocation,
                    onTap: () => _pick(const PickedPlace(TripPlace.currentLocation)),
                  ),
                _PlaceRow(
                  icon: RiderIcons.map,
                  title: 'Choose on map',
                  sub: 'Drop a pin anywhere',
                  accent: true,
                  last: true,
                  onTap: () => _pick(const PickOnMap()),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Kicker(q.isEmpty ? 'Suggested places' : 'Results'),
          const SizedBox(height: 8),
          RiderCard(
            radius: 20,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            child: places.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 18),
                    child: Text(
                      'No places match “${_query.trim()}”. Try “Choose on map”.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 13, color: t.mute),
                    ),
                  )
                : Column(
                    children: [
                      for (final (i, p) in places.indexed)
                        _PlaceRow(
                          icon: RiderIcons.pin,
                          title: p.name,
                          sub: p.sub,
                          selected: p == widget.current,
                          last: i == places.length - 1,
                          onTap: () => _pick(PickedPlace(p)),
                        ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _PlaceRow extends StatelessWidget {
  const _PlaceRow({
    required this.icon,
    required this.title,
    required this.sub,
    required this.onTap,
    this.selected = false,
    this.accent = false,
    this.last = false,
  });

  final String icon;
  final String title;
  final String sub;
  final VoidCallback onTap;
  final bool selected;
  final bool accent;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Semantics(
      button: true,
      selected: selected,
      label: '$title, $sub',
      excludeSemantics: true,
      child: BmsPressable(
        key: ValueKey('place-$title'),
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        pressedScale: 0.98,
        child: Container(
          height: 54,
          decoration: BoxDecoration(
            border: last ? null : Border(bottom: BorderSide(color: t.line)),
          ),
          child: Row(
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: selected ? t.acc : (accent ? t.accText.withValues(alpha: 0.12) : t.surf2),
                  borderRadius: BorderRadius.circular(11),
                ),
                alignment: Alignment.center,
                child: BmsIcon(
                  icon,
                  size: 16,
                  color: selected ? t.onAcc : (accent ? t.accText : t.text),
                  strokeWidth: 2.2,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: accent ? t.accText : t.text),
                    ),
                    Text(
                      sub,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 12, color: t.mute),
                    ),
                  ],
                ),
              ),
              if (selected) BmsIcon(RiderIcons.check, size: 16, color: t.accText, strokeWidth: 2.6),
            ],
          ),
        ),
      ),
    );
  }
}
