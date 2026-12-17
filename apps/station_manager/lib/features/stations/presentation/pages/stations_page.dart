import 'dart:async';

import 'package:bms_auth/bms_auth.dart';
import 'package:bms_core/bms_core.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/icons.dart';
import '../../../../core/ui/motion.dart';
import '../../../../core/ui/sm_controls.dart';
import '../../../../core/ui/sm_scaffold.dart';
import '../../../../core/ui/sm_states.dart';
import '../../../../core/ui/sm_tokens.dart';
import '../../../../core/ui/sm_type.dart';
import '../../../../core/view_status.dart';
import '../../domain/station_health.dart';
import '../cubit/stations_cubit.dart';
import '../widgets/station_card.dart';

/// Filter-lines glyph for the "All" segment (StationsV2 mockup).
const _allIcon = 'M4 6h16M7 12h10M10 18h4';

/// Stations tab (brief §3.2): title + search, 4 count tiles, a segmented
/// filter (All / Faults / Low / Offline) and the station cards.
class StationsPage extends StatefulWidget {
  const StationsPage({super.key});

  @override
  State<StationsPage> createState() => _StationsPageState();
}

class _StationsPageState extends State<StationsPage> {
  bool _searching = false;

  void _toggleSearch(StationsCubit cubit) {
    setState(() => _searching = !_searching);
    if (!_searching) cubit.setQuery('');
  }

  @override
  Widget build(BuildContext context) {
    final now = GetIt.I<Clock>().now();
    return BlocBuilder<StationsCubit, StationsState>(
      builder: (context, s) {
        final cubit = context.read<StationsCubit>();
        final visible = s.visible;
        return SmScrollPage(
          bottomPadding: SmScrollPage.navPadding,
          children: [
            FadeUp(
              child: SmRootTitle(
                title: 'My stations',
                subtitle: s.status == ViewStatus.ready ? _note(context, s.stations.length) : null,
                trailing: BmsIconButton(
                  icon: _searching ? BmsIcons.close : SmIcons.search,
                  semanticLabel: _searching ? 'Close search' : 'Search stations',
                  onPressed: () => _toggleSearch(cubit),
                ),
              ),
            ),
            if (_searching)
              BmsTextField(
                key: const Key('stations-search'),
                label: 'Search stations',
                hint: 'Name or area',
                icon: SmIcons.search,
                autofocus: true,
                initialValue: s.query,
                textInputAction: TextInputAction.search,
                onChanged: cubit.setQuery,
              ),
            if (s.status == ViewStatus.ready) ...[
              FadeUp(
                index: 1,
                child: _Summary(kpis: FleetKpis.of(s.stations), onFilter: cubit.setFilter),
              ),
              FadeUp(
                index: 2,
                child: SmSegmented<StationFilter>(
                  semanticLabel: 'Filter stations',
                  value: s.filter,
                  onChanged: cubit.setFilter,
                  segments: const [
                    SmSegment(StationFilter.all, 'All', icon: _allIcon),
                    SmSegment(StationFilter.faults, 'Faults', icon: BmsIcons.alert),
                    SmSegment(StationFilter.low, 'Low', icon: BmsIcons.box),
                    SmSegment(StationFilter.offline, 'Offline', icon: SmIcons.wifiOff),
                  ],
                ),
              ),
            ],
            FadeUp(
              index: 3,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 10,
                children: switch (s.status) {
                  ViewStatus.loading => [const SmLoading(count: 3, height: 110)],
                  ViewStatus.error => [
                    SmError(message: s.error ?? 'Couldn’t load your stations.', onRetry: cubit.retry),
                  ],
                  ViewStatus.ready when s.stations.isEmpty => [
                    const SmEmpty(message: 'No stations are assigned to you yet.', icon: BmsIcons.cabinet),
                  ],
                  ViewStatus.ready when visible.isEmpty => [
                    SmEmpty(
                      message: s.query.trim().isNotEmpty
                          ? 'No stations match “${s.query.trim()}”.'
                          : 'No stations match this filter.',
                      icon: SmIcons.search,
                    ),
                  ],
                  ViewStatus.ready => [
                    for (final st in visible)
                      StationCard(station: st, now: now, onTap: () => unawaited(context.push(Routes.station(st.id)))),
                  ],
                },
              ),
            ),
          ],
        );
      },
    );
  }

  String _note(BuildContext context, int n) {
    final org = context.read<AuthCubit>().state.user?.organisation;
    final stations = n == 1 ? '1 station' : '$n stations';
    return org == null ? stations : '$stations · $org';
  }
}

/// "All stations summary" card (Stations v2): one white card split into four
/// centred columns (Ready / Charging / Faults / Offline), each a tinted icon
/// circle, the count and a label, separated by hairlines. Faults and Offline
/// also set the matching filter.
class _Summary extends StatelessWidget {
  const _Summary({required this.kpis, required this.onFilter});
  final FleetKpis kpis;
  final ValueChanged<StationFilter> onFilter;

  @override
  Widget build(BuildContext context) {
    final sm = context.sm;
    final t = context.bms;
    final cols = [
      _Col(value: kpis.ready, label: 'Ready', icon: BmsIcons.battery, color: sm.linkText),
      _Col(value: kpis.charging, label: 'Charging', icon: BmsIcons.bolt, color: sm.charging),
      _Col(
        value: kpis.faulted,
        label: 'Faults',
        icon: BmsIcons.alert,
        color: sm.fault,
        valueColor: kpis.faulted > 0 ? sm.fault : t.text,
        onTap: () => onFilter(StationFilter.faults),
      ),
      _Col(
        value: kpis.offline,
        label: 'Offline',
        icon: SmIcons.wifiOff,
        color: t.mute,
        neutral: true,
        valueColor: t.text,
        onTap: () => onFilter(StationFilter.offline),
      ),
    ];
    return Semantics(
      container: true,
      label: 'All stations summary',
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 6),
        decoration: BoxDecoration(
          color: t.surf,
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: t.line),
        ),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (var i = 0; i < cols.length; i++) ...[
                if (i > 0) VerticalDivider(width: 1, thickness: 1, color: t.line),
                Expanded(child: cols[i]),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _Col extends StatelessWidget {
  const _Col({
    required this.value,
    required this.label,
    required this.icon,
    required this.color,
    this.valueColor,
    this.neutral = false,
    this.onTap,
  });
  final int value;
  final String label;
  final String icon;
  final Color color;
  final Color? valueColor;

  /// Grey circle (Offline) instead of a tint of [color].
  final bool neutral;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final body = Column(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: 6,
      children: [
        Container(
          width: 32,
          height: 32,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: neutral ? context.sm.track : context.smTint(color),
          ),
          child: BmsIcon(icon, size: 16, color: color, strokeWidth: 2.2),
        ),
        Text(
          '$value',
          maxLines: 1,
          style: SmType.metric(18).copyWith(color: valueColor ?? color, height: 1),
        ),
        Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: BmsType.caption.copyWith(color: t.mute, fontSize: 11, height: 1),
        ),
      ],
    );
    return Semantics(
      button: onTap != null,
      label: '$value $label${onTap != null ? ', show ${label.toLowerCase()}' : ''}',
      excludeSemantics: true,
      child: onTap == null
          ? Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: body)
          : BmsTap(
              onTap: onTap,
              radius: 14,
              child: Padding(padding: const EdgeInsets.symmetric(horizontal: 4), child: body),
            ),
    );
  }
}
