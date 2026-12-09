import 'package:bms_shared/bms_shared.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di.dart';
import '../../../../app/routes.dart';
import '../../../../core/svc_icons.dart';
import '../../../../core/ui_feedback.dart';
import '../../../../core/widgets/widgets.dart';
import '../cubit/stations_cubit.dart';
import '../widgets/station_widgets.dart';

/// SM 09 Stations (nav visible, Home tab active).
class StationsPage extends StatelessWidget {
  const StationsPage({super.key});

  @override
  Widget build(BuildContext context) =>
      BlocProvider(create: (_) => StationsCubit(di<StationRepository>()), child: const _StationsView());
}

class _StationsView extends StatelessWidget {
  const _StationsView();

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return BlocBuilder<StationsCubit, StationsState>(
      builder: (context, s) {
        final c = context.read<StationsCubit>();
        final list = s.visible;
        final searching = s.query.trim().isNotEmpty;
        return SvcScreen(
          tab: true,
          children: [
            SvcHeaderRow(
              onBack: () => context.canPop() ? context.pop() : context.go(Routes.smHome),
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Stations', style: SvcText.h1(24, t.text)),
                  Text('${s.stations.length} in Kochi region', style: SvcText.s(13, color: t.mute)),
                ],
              ),
            ),
            TextField(
              key: const Key('stations-search'),
              onChanged: c.search,
              style: SvcText.s(15, color: t.text),
              cursorColor: t.accText,
              decoration: InputDecoration(
                hintText: 'Search by station or area',
                hintStyle: SvcText.s(15, color: t.mute),
                filled: true,
                fillColor: t.surf,
                prefixIcon: Padding(
                  padding: const EdgeInsets.only(left: 14, right: 10),
                  child: BmsIcon(SvcIcons.search, size: 18, color: t.mute),
                ),
                prefixIconConstraints: const BoxConstraints(minWidth: 0),
                contentPadding: const EdgeInsets.symmetric(vertical: 15),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: t.line),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: t.line),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide(color: t.accText, width: 1.5),
                ),
              ),
            ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  for (final (i, f) in StationFilter.values.indexed) ...[
                    if (i > 0) const SizedBox(width: 8),
                    SvcChoicePill(
                      label: f.label,
                      count: s.count(f),
                      selected: s.filter == f,
                      onTap: () => c.setFilter(f),
                    ),
                  ],
                ],
              ),
            ),
            if (s.status == LoadStatus.ready) _BaySummary(state: s),
            SvcSection(
              label: searching
                  ? 'Results'
                  : switch (s.filter) {
                      StationFilter.attention => 'Needs attention · worst first',
                      StationFilter.all => 'All stations',
                      StationFilter.healthy => 'Healthy stations',
                    },
            ),
            SvcAsync(
              status: s.status,
              error: s.error,
              onRetry: c.retry,
              builder: (_) => list.isEmpty
                  ? BmsEmptyState(
                      title: searching ? 'No stations match “${s.query.trim()}”.' : 'No stations here',
                      icon: SvcIcons.search,
                      tone: BmsTone.mute,
                    )
                  : Column(
                      children: [
                        for (final (i, st) in list.indexed) ...[
                          if (i > 0) const SizedBox(height: 10),
                          StationRow(station: st, onTap: () => context.go(Routes.smWorkOrders)),
                        ],
                      ],
                    ),
            ),
          ],
        );
      },
    );
  }
}

class _BaySummary extends StatelessWidget {
  const _BaySummary({required this.state});
  final StationsState state;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final total = state.totalBays == 0 ? 1 : state.totalBays;
    return BmsCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SvcSection(label: 'All bays · ${state.totalBays}', trailing: 'across ${state.stations.length} stations'),
          const SizedBox(height: 10),
          ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: SizedBox(
              height: 10,
              child: Row(
                children: [
                  Expanded(
                    flex: (state.liveBays * 1000 / total).round().clamp(1, 1000),
                    child: ColoredBox(color: t.hRing),
                  ),
                  const SizedBox(width: 2),
                  Expanded(
                    flex: (state.lockedBays * 1000 / total).round().clamp(20, 1000),
                    child: ColoredBox(color: t.bad),
                  ),
                  const SizedBox(width: 2),
                  Expanded(
                    flex: (state.emptyBays * 1000 / total).round().clamp(15, 1000),
                    child: ColoredBox(color: t.line2),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          Text.rich(
            TextSpan(
              children: [
                TextSpan(text: '${state.liveBays}', style: SvcText.strong(12, t.text)),
                const TextSpan(text: ' live · '),
                TextSpan(text: '${state.lockedBays}', style: SvcText.strong(12, t.bad)),
                const TextSpan(text: ' locked · '),
                TextSpan(text: '${state.emptyBays}', style: SvcText.strong(12, t.text)),
                const TextSpan(text: ' empty'),
              ],
            ),
            style: SvcText.s(12, color: t.mute),
          ),
        ],
      ),
    );
  }
}
