import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/svc_icons.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../onboarding/data/onboarding_repository.dart';
import '../../../onboarding/presentation/widgets/onboarding_card.dart';
import '../../../onboarding/presentation/widgets/onboarding_tracker.dart';
import '../cubit/stations_cubit.dart';
import '../widgets/station_map.dart';
import '../widgets/station_status.dart';
import '../widgets/station_widgets.dart';

/// Opens the full-screen stations map (v2 "Stations map" dialog).
Future<void> showStationsMap(
  BuildContext context, {
  required List<Station> stations,
  OnboardingRequest? newSite,
}) => Navigator.of(context, rootNavigator: true).push(
  PageRouteBuilder<void>(
    opaque: true,
    transitionDuration: const Duration(milliseconds: 300),
    pageBuilder: (_, _, _) => StationsMapPage(stations: stations, newSite: newSite),
    transitionsBuilder: (_, a, _, child) => FadeTransition(opacity: a, child: child),
  ),
);

enum _MapFilter { all, attention, newSites }

/// Full-screen map: search box, filter chips, labelled pins and a bottom
/// card for the selected station with "Open station".
class StationsMapPage extends StatefulWidget {
  const StationsMapPage({super.key, required this.stations, this.newSite});
  final List<Station> stations;
  final OnboardingRequest? newSite;

  @override
  State<StationsMapPage> createState() => _StationsMapPageState();
}

class _StationsMapPageState extends State<StationsMapPage> {
  _MapFilter _filter = _MapFilter.all;
  String _query = '';
  String? _selected;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final q = _query.trim().toLowerCase();
    final all = widget.stations;
    final nsite = widget.newSite;
    final stations = all.where((s) {
      if (_filter == _MapFilter.newSites) return false;
      if (_filter == _MapFilter.attention && !s.needsAttention) return false;
      return q.isEmpty || s.name.toLowerCase().contains(q) || s.area.toLowerCase().contains(q);
    }).toList();
    final showNew =
        nsite != null &&
        _filter != _MapFilter.attention &&
        (q.isEmpty || nsite.stationName.toLowerCase().contains(q) || nsite.area.toLowerCase().contains(q));
    final points = stationMapPoints(all);
    final sel = stations.where((s) => s.id == _selected).firstOrNull ?? stations.firstOrNull;
    final selectNew = showNew && (_selected == nsite.id || sel == null);
    final sites = [
      for (final s in stations)
        StationMapSite(
          id: s.id,
          name: s.name,
          at: points[s.id]!,
          position: stationPosition(s),
          color: stationStatus(t, s).color,
          hot: stationStatus(t, s).hot,
          onTap: () => setState(() => _selected = s.id),
        ),
      if (showNew)
        StationMapSite(
          id: nsite.id,
          name: onboardingStationLabel(nsite.stationName),
          at: const Offset(0.14, 0.78),
          position: newSiteLatLng,
          color: t.info,
          onTap: () => setState(() => _selected = nsite.id),
        ),
    ];
    final counts = {
      _MapFilter.all: all.length + (nsite != null ? 1 : 0),
      _MapFilter.attention: all.where((s) => s.needsAttention).length,
      _MapFilter.newSites: nsite != null ? 1 : 0,
    };
    final defs = [
      (_MapFilter.all, 'All', SvcIcons.list, t.mute),
      (_MapFilter.attention, 'Need Attention', BmsIcons.alert, t.bad),
      (_MapFilter.newSites, 'New sites', SvcIcons.pinPlus, t.info),
    ];
    return Scaffold(
      backgroundColor: t.map,
      body: Semantics(
        label: 'Stations map',
        child: Stack(
          children: [
            Positioned.fill(
              child: StationMap(
                radius: 0,
                labels: true,
                interactive: true,
                mapPadding: EdgeInsets.only(top: MediaQuery.paddingOf(context).top + 150, bottom: 250),
                sites: sites,
                selectedId: selectNew ? nsite.id : sel?.id,
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              top: MediaQuery.paddingOf(context).top + 8,
              child: Column(
                children: [
                  _MapSearchBar(
                    shown: sites.length,
                    total: counts[_MapFilter.all]!,
                    onChanged: (v) => setState(() => _query = v),
                    onCollapse: () => Navigator.of(context).maybePop(),
                  ),
                  const SizedBox(height: 10),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          for (final (i, d) in defs.indexed) ...[
                            if (i > 0) const SizedBox(width: 6),
                            Semantics(
                              button: true,
                              selected: _filter == d.$1,
                              child: BmsPressable(
                                onTap: () => setState(() {
                                  _filter = d.$1;
                                  _selected = null;
                                }),
                                borderRadius: BorderRadius.circular(999),
                                decoration: BoxDecoration(
                                  color: _filter == d.$1 ? t.acc : t.surf,
                                  boxShadow: const [
                                    BoxShadow(color: Color(0x290A0C0F), blurRadius: 12, offset: Offset(0, 4)),
                                  ],
                                ),
                                child: Container(
                                  height: 34,
                                  padding: const EdgeInsets.symmetric(horizontal: 12),
                                  child: Row(
                                    children: [
                                      BmsIcon(
                                        d.$3,
                                        size: 13,
                                        color: _filter == d.$1 ? t.onAcc : d.$4,
                                        strokeWidth: 2.4,
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        d.$2,
                                        style: SvcText.s(
                                          12,
                                          color: _filter == d.$1 ? t.onAcc : t.text,
                                          weight: FontWeight.w700,
                                        ),
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        '${counts[d.$1]}',
                                        style: SvcText.s(
                                          12,
                                          color: (_filter == d.$1 ? t.onAcc : t.text).withValues(alpha: 0.7),
                                          weight: FontWeight.w800,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Positioned(
              left: 16,
              right: 16,
              bottom: MediaQuery.paddingOf(context).bottom + 20,
              child: selectNew
                  ? _SelectedCard(
                      glyph: StationGlyphTile(status: stationBuildingStatus(t)),
                      name: onboardingStationLabel(nsite.stationName),
                      sub: nsite.area,
                      pill: StationStatePill(status: stationBuildingStatus(t)),
                      counts: [
                        StationCount(value: '${nsite.cabinets * 6}', label: 'bays', color: t.info),
                        StationCount(value: '${nsite.batteries}', label: 'packs'),
                        const StationCount(value: '0', label: 'swaps'),
                        StationCount(value: '—', label: 'live in', color: t.mute),
                      ],
                      onOpen: () => context.push(onboardingRouteFor(nsite)),
                    )
                  : sel == null
                  ? const SizedBox.shrink()
                  : _SelectedCard(
                      glyph: StationGlyphTile(status: stationStatus(t, sel)),
                      name: sel.name,
                      sub: sel.area,
                      pill: StationStatePill(status: stationStatus(t, sel)),
                      counts: [
                        StationCount(value: '${sel.ready}', label: 'ready', color: stationOk(t)),
                        StationCount(value: '${sel.charging}', label: 'charging', color: t.info),
                        StationCount(
                          value: '${sel.lockedCount}',
                          label: 'need you',
                          color: sel.lockedCount > 0 ? t.bad : t.text,
                        ),
                        StationCount(value: '${sel.swapsToday}', label: 'swaps today'),
                      ],
                      onOpen: () => context.push(Routes.smStation(sel.id)),
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SelectedCard extends StatelessWidget {
  const _SelectedCard({
    required this.glyph,
    required this.name,
    required this.sub,
    required this.pill,
    required this.counts,
    required this.onOpen,
  });
  final Widget glyph;
  final String name;
  final String sub;
  final Widget pill;
  final List<Widget> counts;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: t.surf,
        borderRadius: BorderRadius.circular(22),
        boxShadow: const [BoxShadow(color: Color(0x380A0C0F), blurRadius: 40, offset: Offset(0, 18))],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              glyph,
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(name, style: SvcText.strong(16, t.text)),
                    Text(sub, style: SvcText.s(12, color: t.mute)),
                  ],
                ),
              ),
              pill,
            ],
          ),
          const SizedBox(height: 12),
          StationCountStrip(counts: counts.cast<StationCount>()),
          const SizedBox(height: 12),
          BmsButton(label: 'Open station', icon: SvcIcons.arrowRight, height: 48, radius: 14, onPressed: onOpen),
        ],
      ),
    );
  }
}

/// Floating search for the full-screen map: a pill that lights up with the
/// accent when focused, a clear button, a live "shown / total" chip and a
/// round button that collapses the map.
class _MapSearchBar extends StatefulWidget {
  const _MapSearchBar({required this.shown, required this.total, required this.onChanged, required this.onCollapse});
  final int shown;
  final int total;
  final ValueChanged<String> onChanged;
  final VoidCallback onCollapse;

  @override
  State<_MapSearchBar> createState() => _MapSearchBarState();
}

class _MapSearchBarState extends State<_MapSearchBar> {
  final _controller = TextEditingController();
  final _focus = FocusNode();

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _controller.dispose();
    _focus.dispose();
    super.dispose();
  }

  void _clear() {
    _controller.clear();
    widget.onChanged('');
    setState(() {});
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final focused = _focus.hasFocus;
    final filtered = widget.shown != widget.total;
    const shadow = [BoxShadow(color: Color(0x330A0C0F), blurRadius: 24, offset: Offset(0, 8))];
    return Row(
      spacing: 10,
      children: [
        Expanded(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: 52,
            padding: const EdgeInsets.only(left: 16, right: 8),
            decoration: BoxDecoration(
              color: t.surf,
              borderRadius: BorderRadius.circular(26),
              border: Border.all(color: focused ? t.acc : t.line, width: focused ? 2 : 1),
              boxShadow: shadow,
            ),
            child: Row(
              spacing: 10,
              children: [
                BmsIcon(SvcIcons.search, size: 19, color: focused ? t.accText : t.mute, strokeWidth: 2.2),
                Expanded(
                  child: TextField(
                    key: const Key('stations-search'),
                    controller: _controller,
                    focusNode: _focus,
                    onChanged: (v) {
                      widget.onChanged(v);
                      setState(() {});
                    },
                    textInputAction: TextInputAction.search,
                    style: SvcText.s(15, color: t.text, weight: FontWeight.w600),
                    cursorColor: t.accText,
                    decoration: InputDecoration(
                      isDense: true,
                      filled: false,
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      hintText: 'Search station or area',
                      hintStyle: SvcText.s(15, color: t.mute, weight: FontWeight.w500),
                      contentPadding: EdgeInsets.zero,
                    ),
                  ),
                ),
                if (_controller.text.isNotEmpty)
                  Semantics(
                    button: true,
                    label: 'Clear search',
                    child: BmsPressable(
                      onTap: _clear,
                      borderRadius: BorderRadius.circular(999),
                      decoration: BoxDecoration(color: t.surf2),
                      child: SizedBox.square(
                        dimension: 28,
                        child: Center(child: BmsIcon(BmsIcons.close, size: 13, color: t.text, strokeWidth: 2.6)),
                      ),
                    ),
                  ),
                Semantics(
                  label: '${widget.shown} of ${widget.total} stations shown',
                  excludeSemantics: true,
                  child: Container(
                    height: 30,
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: filtered ? t.acc : t.surf2,
                      borderRadius: BorderRadius.circular(15),
                    ),
                    child: Text(
                      filtered ? '${widget.shown}/${widget.total}' : '${widget.total}',
                      style: SvcText.s(12, color: filtered ? t.onAcc : t.mute, weight: FontWeight.w800),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
        Semantics(
          button: true,
          label: 'Collapse map',
          excludeSemantics: true,
          child: BmsPressable(
            onTap: widget.onCollapse,
            borderRadius: BorderRadius.circular(26),
            decoration: BoxDecoration(
              color: t.surf,
              boxShadow: shadow,
              border: Border.all(color: t.line),
            ),
            child: SizedBox.square(
              dimension: 52,
              child: Center(
                child: BmsIcon('M4 14h6v6M20 10h-6V4M14 10l7-7M3 21l7-7', size: 19, color: t.text, strokeWidth: 2),
              ),
            ),
          ),
        ),
      ],
    );
  }
}
