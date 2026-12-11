import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/rider_icons.dart';
import '../../../../core/rider_tokens.dart';
import '../../../../core/ui_state.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/rider_widgets.dart';
import '../../domain/station_models.dart';
import '../cubit/stations_cubit.dart';
import '../widgets/navigate_to_station.dart';
import '../widgets/station_widgets.dart';
import '../widgets/stations_map.dart';

/// 04b Full-screen map with search, filter chips, zoom controls and the
/// selected-station card.
class StationsMapPage extends StatefulWidget {
  const StationsMapPage({super.key, this.initialSelection});
  final String? initialSelection;

  @override
  State<StationsMapPage> createState() => _StationsMapPageState();
}

class _StationsMapPageState extends State<StationsMapPage> {
  final _search = TextEditingController();
  double _zoom = 1;

  /// Bumped by the "centre" control so the Google map re-centres even when
  /// the zoom is already 1.
  int _center = 0;

  @override
  void initState() {
    super.initState();
    final id = widget.initialSelection;
    if (id != null) context.read<StationsCubit>().select(id);
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _exit() => popOr(context, () => context.go(Routes.stations));

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<StationsCubit>();
    final top = MediaQuery.paddingOf(context).top;
    return Scaffold(
      backgroundColor: context.rider.map,
      body: BlocConsumer<StationsCubit, StationsState>(
        listenWhen: (a, b) => a.status != b.status && b.status == LoadStatus.failure,
        listener: (context, s) => showBmsToast(context, s.error ?? 'Couldn’t load stations.'),
        builder: (context, s) {
          final selected = s.selected;
          return Stack(
            children: [
              Positioned.fill(
                child: TweenAnimationBuilder<double>(
                  tween: Tween(begin: reduceMotion(context) ? 1 : 0, end: 1),
                  duration: const Duration(milliseconds: 1200),
                  curve: BmsMotion.emphasized,
                  builder: (_, v, child) => Opacity(
                    opacity: 0.4 + 0.6 * v,
                    child: Transform.scale(scale: 1.15 - 0.15 * v, child: child),
                  ),
                  child: StationsMap(
                    stations: s.visible,
                    designHeight: 844,
                    scaleY: 1.2,
                    offsetY: 70,
                    zoom: _zoom,
                    centerRequest: _center,
                    interactive: true,
                    // Clear of the search / filter header and the selected card.
                    mapPadding: EdgeInsets.only(top: top + 104, bottom: selected != null ? 240 : 0),
                    selectedId: selected?.id,
                    showTooltip: true,
                    onPinTap: (st) => cubit.select(st.id),
                  ),
                ),
              ),
              Positioned(
                left: 16,
                right: 16,
                top: top + 10,
                child: FadeUp(
                  dy: -16,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          MapButton(icon: RiderIcons.collapse, label: 'Exit full-screen', onTap: _exit),
                          const SizedBox(width: 10),
                          Expanded(
                            child: MapSearchField(
                              controller: _search,
                              hint: 'Search area or station',
                              shadow: false,
                              onChanged: cubit.search,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      SingleChildScrollView(
                        scrollDirection: Axis.horizontal,
                        child: Row(
                          children: [
                            for (final f in StationFilter.values) ...[
                              if (f.index > 0) const SizedBox(width: 8),
                              _FilterChip(filter: f, selected: s.filter == f, onTap: () => cubit.setFilter(f)),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Positioned(
                right: 16,
                top: top + 330,
                child: FadeUp(
                  dy: -16,
                  child: _ZoomStack(
                    onIn: () => setState(() => _zoom = (_zoom + 0.25).clamp(1, 2)),
                    onOut: () => setState(() => _zoom = (_zoom - 0.25).clamp(0.75, 2)),
                    onCenter: () {
                      setState(() {
                        _zoom = 1;
                        _center++;
                      });
                      showBmsToast(context, 'Centred on your location');
                    },
                  ),
                ),
              ),
              if (s.status == LoadStatus.loading)
                const Positioned(left: 16, right: 16, bottom: 28, child: BmsSkeleton(height: 190, radius: 28)),
              if (s.status == LoadStatus.failure)
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 28,
                  child: RiderCard(
                    radius: 28,
                    child: BmsErrorState(message: s.error ?? '', onRetry: cubit.load),
                  ),
                ),
              if (s.status == LoadStatus.ready && selected != null)
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 28,
                  child: SafeArea(
                    top: false,
                    child: FadeUp(
                      step: 6,
                      dy: 24,
                      child: _SelectedCard(station: selected, onList: _exit),
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.filter, required this.selected, required this.onTap});
  final StationFilter filter;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final r = context.rider;
    final fg = selected ? r.chipOnText : context.bms.text;
    return Semantics(
      selected: selected,
      button: true,
      label: filter.label,
      excludeSemantics: true,
      child: SizedBox(
        height: 36,
        child: MapGlass(
          radius: 999,
          color: selected ? r.chipOn : r.bar,
          child: Material(
            type: MaterialType.transparency,
            child: BmsPressable(
              style: BmsPressStyle.filter, // filters keep their established press
              key: ValueKey(filter),
              borderRadius: BorderRadius.circular(18),
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    BmsIcon(filterIcon(filter), size: 14, color: fg, strokeWidth: 2.2),
                    const SizedBox(width: 6),
                    Text(
                      filter.label,
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: fg),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ZoomStack extends StatelessWidget {
  const _ZoomStack({required this.onIn, required this.onOut, required this.onCenter});
  final VoidCallback onIn;
  final VoidCallback onOut;
  final VoidCallback onCenter;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    Widget b(String icon, String label, VoidCallback onTap) => Semantics(
      button: true,
      label: label,
      excludeSemantics: true,
      child: BmsPressable(
        onTap: onTap,
        child: SizedBox.square(
          dimension: 46,
          child: Center(child: BmsIcon(icon, size: 18, color: t.text)),
        ),
      ),
    );
    final divider = Container(width: 46, height: 1, color: t.line);
    return MapGlass(
      radius: 16,
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            b(RiderIcons.plus, 'Zoom in', onIn),
            divider,
            b(RiderIcons.minus, 'Zoom out', onOut),
            divider,
            b(RiderIcons.navigate, 'Center on my location', onCenter),
          ],
        ),
      ),
    );
  }
}

class _SelectedCard extends StatelessWidget {
  const _SelectedCard({required this.station, required this.onList});
  final RiderStation station;
  final VoidCallback onList;

  @override
  Widget build(BuildContext context) {
    final r = context.rider;
    final s = station;
    final canReserve = s.hasSwap && s.packsReady > 0;
    final features = [
      (RiderIcons.bolt, '${s.packsReady}', 'packs ready'),
      (RiderIcons.plug, '${s.chargersFree}', 'chargers free'),
      (RiderIcons.pinSimple, '${s.distanceKm.toStringAsFixed(1)}km', 'distance'),
      (RiderIcons.clock, '${s.etaMin} min', 'ride time'),
    ];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: r.card,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: context.bms.line),
        boxShadow: const [BoxShadow(color: Color(0x40000000), offset: Offset(0, 30), blurRadius: 60)],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: s.hasSwap ? RiderColors.lime : RiderColors.amber,
                  borderRadius: BorderRadius.circular(16),
                ),
                alignment: Alignment.center,
                child: s.hasSwap
                    ? const RiderFilledIcon.bolt(size: 22, color: RiderColors.ink)
                    : const BmsIcon(RiderIcons.plug, size: 22, color: RiderColors.ink),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      s.name,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: r.cardText),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      children: [
                        Container(
                          width: 6,
                          height: 6,
                          decoration: BoxDecoration(color: reachColor(context, s.reach), shape: BoxShape.circle),
                        ),
                        const SizedBox(width: 6),
                        Text(
                          '${s.isOpen ? 'Open' : 'Closed'} · ${s.reach.label}',
                          style: TextStyle(fontSize: 12, color: r.cardMute),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox.square(
                dimension: 40,
                child: BmsTap(
                  onTap: onList,
                  radius: 20,
                  color: r.cardTint,
                  semanticLabel: 'Show list',
                  child: Center(child: BmsIcon(RiderIcons.list, size: 18, color: r.cardText)),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (var i = 0; i < features.length; i++) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: Semantics(
                    label: '${features[i].$2} ${features[i].$3}',
                    excludeSemantics: true,
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 9),
                      decoration: BoxDecoration(color: r.cardTint, borderRadius: BorderRadius.circular(14)),
                      child: Column(
                        children: [
                          BmsIcon(features[i].$1, size: 16, color: r.cardAcc, strokeWidth: 2.2),
                          const SizedBox(height: 5),
                          Text(
                            features[i].$2,
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: r.cardText),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                flex: 10,
                child: SizedBox(
                  height: 50,
                  child: BmsTap(
                    onTap: () => navigateToStation(context, s),
                    radius: 16,
                    color: r.cardTint,
                    semanticLabel: 'Navigate',
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        BmsIcon(RiderIcons.navigate, size: 16, color: r.cardText),
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            'Navigate',
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: r.cardText),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 14,
                child: BmsButton(
                  label: canReserve ? 'Reserve pack' : 'Charge here',
                  icon: canReserve ? RiderIcons.bookmark : RiderIcons.plug,
                  height: 50,
                  radius: 16,
                  onPressed: () => context.push(canReserve ? Routes.reserve(s.id) : Routes.charging(s.id)),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
