import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di.dart';
import '../../../../app/routes.dart';
import '../../../../core/svc_icons.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../onboarding/data/onboarding_repository.dart';
import '../../../onboarding/presentation/cubit/onboarding_cubit.dart';
import '../../../onboarding/presentation/widgets/onboarding_card.dart';
import '../../../onboarding/presentation/widgets/onboarding_tracker.dart';
import '../cubit/stations_cubit.dart';
import '../widgets/station_map.dart';
import '../widgets/station_status.dart';
import '../widgets/station_widgets.dart';
import 'stations_map_page.dart';

/// SM Stations tab (v2): total pill, mini map, All / Need attention / New
/// sites tabs and one card per station.
class StationsPage extends StatelessWidget {
  const StationsPage({super.key});

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(create: (_) => StationsCubit(di<StationRepository>())),
      BlocProvider(create: (_) => OnboardingCubit(di<OnboardingRepository>())),
    ],
    child: const _StationsView(),
  );
}

enum _Tab { all, attention, newSites }

class _StationsView extends StatefulWidget {
  const _StationsView();

  @override
  State<_StationsView> createState() => _StationsViewState();
}

class _StationsViewState extends State<_StationsView> {
  _Tab _tab = _Tab.all;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final s = context.watch<StationsCubit>().state;
    final c = context.read<StationsCubit>();
    final onb = context.watch<OnboardingCubit>().state.request;
    final newSite = onb != null && onb.stage != OnboardingStage.live && !onb.rejected ? onb : null;
    final attention = s.stations.where((x) => x.needsAttention).toList();
    final shown = switch (_tab) {
      _Tab.all => [...s.stations]..sort((a, b) => b.lockedCount.compareTo(a.lockedCount)),
      _Tab.attention => [...attention]..sort((a, b) => b.lockedCount.compareTo(a.lockedCount)),
      _Tab.newSites => const <Station>[],
    };
    final showNew = newSite != null && _tab != _Tab.attention;
    final counts = {
      _Tab.all: s.stations.length + (newSite != null ? 1 : 0),
      _Tab.attention: attention.length,
      _Tab.newSites: newSite != null ? 1 : 0,
    };
    final points = stationMapPoints(s.stations);
    final sites = [
      for (final st in s.stations)
        StationMapSite(
          id: st.id,
          name: st.name,
          at: points[st.id]!,
          position: stationPosition(st),
          color: stationStatus(t, st).color,
          hot: stationStatus(t, st).hot,
          onTap: () => context.push(Routes.smStation(st.id)),
        ),
      if (newSite != null)
        StationMapSite(
          id: newSite.id,
          name: onboardingStationLabel(newSite.stationName),
          at: const Offset(0.14, 0.78),
          position: newSiteLatLng,
          color: t.info,
          onTap: () => context.push(onboardingRouteFor(newSite)),
        ),
    ];
    return SvcScreen(
      tab: true,
      gap: 14,
      children: [
        Row(
          children: [
            Expanded(
              child: Text('Stations', style: SvcText.h1(26, t.text).copyWith(fontWeight: FontWeight.w800)),
            ),
            Container(
              height: 32,
              padding: const EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: t.surf,
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: t.line),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvcDot(color: t.accText, size: 7),
                  const SizedBox(width: 6),
                  Text.rich(
                    TextSpan(
                      children: [
                        const TextSpan(text: 'Total '),
                        TextSpan(text: '${counts[_Tab.all]}', style: SvcText.strong(12, t.text)),
                      ],
                    ),
                    style: SvcText.s(12, color: t.mute, weight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ],
        ),
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(24),
            border: Border.all(color: t.line),
          ),
          child: StationMap(
            key: const Key('stations-map'),
            height: 220,
            radius: 24,
            sites: sites,
            children: [
              const Positioned(right: 10, top: 10, child: StationMapLegend()),
              Positioned(
                left: 10,
                bottom: 10,
                child: Semantics(
                  button: true,
                  label: 'Full screen map',
                  child: BmsPressable(
                    onTap: () => showStationsMap(context, stations: s.stations, newSite: newSite),
                    borderRadius: BorderRadius.circular(12),
                    decoration: BoxDecoration(
                      color: t.surf,
                      boxShadow: const [BoxShadow(color: Color(0x24000000), blurRadius: 12, offset: Offset(0, 4))],
                    ),
                    child: SizedBox(
                      height: 36,
                      width: 40,
                      child: Center(child: BmsIcon('M15 3h6v6M9 21H3v-6M21 3l-7 7M3 21l7-7', size: 15, color: t.text)),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        _FilterTabs(
          tab: _tab,
          counts: counts,
          onPick: (v) => setState(() => _tab = v),
        ),
        SvcAsync(
          status: s.status,
          error: s.error,
          onRetry: c.retry,
          builder: (_) {
            final cards = <Widget>[
              for (final st in shown) StationCard(station: st, onTap: () => context.push(Routes.smStation(st.id))),
              if (showNew) _NewSiteCard(request: newSite),
            ];
            if (cards.isEmpty) {
              return BmsEmptyState(
                title: _tab == _Tab.attention ? 'No stations need attention' : 'No stations here',
                icon: SvcIcons.search,
                tone: BmsTone.mute,
              );
            }
            return Column(
              children: [
                for (final (i, w) in cards.indexed) ...[if (i > 0) const SizedBox(height: 10), w],
              ],
            );
          },
        ),
      ],
    );
  }
}

class _FilterTabs extends StatelessWidget {
  const _FilterTabs({required this.tab, required this.counts, required this.onPick});
  final _Tab tab;
  final Map<_Tab, int> counts;
  final ValueChanged<_Tab> onPick;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final defs = [
      (_Tab.all, 'All', SvcIcons.list, t.mute),
      (_Tab.attention, 'Need Attention', BmsIcons.alert, t.bad),
      (_Tab.newSites, 'New sites', SvcIcons.pinPlus, t.info),
    ];
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: t.surf,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: t.line),
      ),
      child: Row(
        children: [
          for (final (i, d) in defs.indexed) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(
              child: Semantics(
                selected: tab == d.$1,
                button: true,
                label: d.$2,
                child: BmsPressable(
                  key: ValueKey(d.$2),
                  onTap: () => onPick(d.$1),
                  borderRadius: BorderRadius.circular(16),
                  decoration: BoxDecoration(
                    color: tab == d.$1 ? t.acc : Colors.transparent,
                    boxShadow: tab == d.$1
                        ? const [BoxShadow(color: Color(0x404A6A00), blurRadius: 8, offset: Offset(0, 2))]
                        : null,
                  ),
                  child: SizedBox(
                    height: 52,
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            BmsIcon(d.$3, size: 13, color: tab == d.$1 ? t.onAcc : d.$4, strokeWidth: 2.4),
                            const SizedBox(width: 5),
                            Text(
                              '${counts[d.$1]}',
                              style: SvcText.s(17, color: tab == d.$1 ? t.onAcc : t.text, weight: FontWeight.w700),
                            ),
                          ],
                        ),
                        const SizedBox(height: 3),
                        Text(
                          d.$2,
                          maxLines: 1,
                          style: SvcText.s(11, color: tab == d.$1 ? t.onAcc : t.mute, weight: FontWeight.w600),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// The station being onboarded, shown in the All / New sites lists.
class _NewSiteCard extends StatelessWidget {
  const _NewSiteCard({required this.request});
  final OnboardingRequest request;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final r = request;
    final st = stationBuildingStatus(t);
    return BmsCard(
      radius: 22,
      padding: const EdgeInsets.all(14),
      onTap: () => context.push(onboardingRouteFor(r)),
      semanticLabel: '${r.stationName}, ${r.area}, ${st.label}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              StationGlyphTile(status: st),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(onboardingStationLabel(r.stationName), style: SvcText.strong(16, t.text)),
                    const SizedBox(height: 2),
                    Text(r.area, style: SvcText.s(12, color: t.mute)),
                  ],
                ),
              ),
              StationStatePill(status: st),
            ],
          ),
          const SizedBox(height: 12),
          StationCountStrip(
            counts: [
              StationCount(value: '${r.cabinets * 6}', label: 'bays', color: t.info),
              StationCount(value: '${r.batteries}', label: 'packs'),
              const StationCount(value: '0', label: 'swaps'),
              StationCount(value: '—', label: 'live in', color: t.mute),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Installing · ${r.cabinets} cabinets · ${onboardingCaption(r)}',
                  style: SvcText.s(12, color: t.mute),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text('Open station', style: SvcText.strong(12, t.text)),
              const SizedBox(width: 4),
              BmsIcon(BmsIcons.chevron, size: 14, color: t.text, strokeWidth: 2.4),
            ],
          ),
        ],
      ),
    );
  }
}
