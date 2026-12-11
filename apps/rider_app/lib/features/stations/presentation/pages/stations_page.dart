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
import '../widgets/station_widgets.dart';
import '../widgets/stations_map.dart';

/// 04 Stations: map with route + pins on top, filterable station list below.
class StationsPage extends StatefulWidget {
  const StationsPage({super.key});

  @override
  State<StationsPage> createState() => _StationsPageState();
}

class _StationsPageState extends State<StationsPage> {
  final _search = TextEditingController();

  /// "Use my location": clears the search and filter, refreshes the nearby
  /// list (the loading state shows while it runs) and says how many matched.
  Future<void> _nearMe(StationsCubit cubit) async {
    _search.clear();
    cubit
      ..search('')
      ..setFilter(StationFilter.all);
    await cubit.load();
    if (!mounted) return;
    final n = cubit.state.visible.length;
    showBmsToast(
      context,
      cubit.state.status == LoadStatus.ready
          ? 'Showing $n station${n == 1 ? '' : 's'} near you'
          : 'Couldn’t refresh nearby stations',
    );
  }

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  void _open(RiderStation s) => context.push(Routes.station(s.id));

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final cubit = context.read<StationsCubit>();
    final top = MediaQuery.paddingOf(context).top;
    return Scaffold(
      body: BlocBuilder<StationsCubit, StationsState>(
        builder: (context, s) => RefreshIndicator(
          color: t.accText,
          onRefresh: cubit.load,
          child: ListView(
            padding: const EdgeInsets.only(bottom: BmsNavBar.reservedHeight),
            children: [
              SizedBox(
                height: 476,
                child: Stack(
                  children: [
                    Positioned.fill(
                      child: StationsMap(
                        stations: s.stations,
                        selectedId: s.selectedId,
                        showTooltip: s.selectedId != null,
                        onPinTap: _open,
                        mapPadding: EdgeInsets.only(top: top + 64),
                      ),
                    ),
                    Positioned(
                      left: 16,
                      right: 16,
                      top: top + 10,
                      child: FadeUp(
                        child: Row(
                          children: [
                            Expanded(
                              child: MapSearchField(
                                controller: _search,
                                hint: 'Search stations',
                                onChanged: cubit.search,
                              ),
                            ),
                            const SizedBox(width: 10),
                            MapButton(
                              icon: RiderIcons.crosshair,
                              label: 'Use my location',
                              onTap: () => _nearMe(cubit),
                            ),
                          ],
                        ),
                      ),
                    ),
                    Positioned(
                      left: 16,
                      top: 384,
                      child: FadeUp(
                        step: 1,
                        child: MapButton(
                          icon: RiderIcons.expand,
                          label: 'Full-screen map',
                          onTap: () => context.push(Routes.map),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Transform.translate(
                offset: const Offset(0, -28),
                child: Container(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 0),
                  decoration: BoxDecoration(
                    color: t.bg,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(30)),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Center(child: SheetHandle()),
                      const SizedBox(height: 14),
                      FadeUp(
                        step: 1,
                        child: RiderSegmented<StationFilter>(
                          semanticLabel: 'Filter stations',
                          track: context.rider.track,
                          value: s.filter,
                          onChanged: cubit.setFilter,
                          segments: [
                            for (final f in StationFilter.values) RiderSegment(f, f.label, icon: filterIcon(f)),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      ..._list(context, s),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _list(BuildContext context, StationsState s) {
    final cubit = context.read<StationsCubit>();
    switch (s.status) {
      case LoadStatus.loading:
        return const [BmsLoadingList(count: 3)];
      case LoadStatus.failure:
        return [BmsErrorState(message: s.error ?? 'Couldn’t load stations.', onRetry: cubit.load)];
      case LoadStatus.ready:
        final visible = s.visible;
        if (visible.isEmpty) {
          return [
            BmsEmptyState(
              title: 'No stations match',
              message: 'Try another filter or search.',
              icon: RiderIcons.pinSimple,
              tone: BmsTone.mute,
              actionLabel: 'Show all stations',
              onAction: () {
                _search.clear();
                cubit
                  ..search('')
                  ..setFilter(StationFilter.all);
              },
            ),
          ];
        }
        return [
          for (var i = 0; i < visible.length; i++) ...[
            if (i > 0) const SizedBox(height: 10),
            FadeUp(
              step: (2 + i).clamp(2, 6),
              child: StationRow(station: visible[i], onTap: () => _open(visible[i])),
            ),
          ],
        ];
    }
  }
}
