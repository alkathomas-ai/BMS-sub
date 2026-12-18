import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di.dart';
import '../../../../app/routes.dart';
import '../../../../core/stream_cubit.dart';
import '../../../../core/ui_feedback.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../work_orders/presentation/pages/work_order_detail_page.dart';
import '../cubit/stations_cubit.dart';
import '../widgets/station_status.dart';

/// Station contact shown on "Call station" (the backend has no station phone).
const _stationPhone = '+91 98470 00101';

/// SM Station detail (v2): header with state pill, 3 stats, battery bays by
/// cabinet with a selected-bay strip, chargers, and a pinned Call / New work
/// order bar.
class StationDetailPage extends StatefulWidget {
  const StationDetailPage({super.key, required this.stationId});
  final String stationId;

  @override
  State<StationDetailPage> createState() => _StationDetailPageState();
}

class _StationDetailPageState extends State<StationDetailPage> {
  late Stream<List<Station>> _stream;
  int _cab = 0;
  int? _bay;

  @override
  void initState() {
    super.initState();
    _stream = di<StationRepository>().watchStations();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return StreamBuilder<List<Station>>(
      stream: _stream,
      builder: (context, snap) {
        if (snap.hasError) {
          return SvcStatusPage(
            status: LoadStatus.error,
            error: errorMessage(snap.error!),
            onRetry: () => setState(() => _stream = di<StationRepository>().watchStations()),
          );
        }
        if (!snap.hasData) return const SvcStatusPage(status: LoadStatus.loading);
        final st = snap.data!.where((s) => s.id == widget.stationId).firstOrNull;
        if (st == null) return const SvcStatusPage(status: LoadStatus.ready, notFound: true);
        final cabs = st.cabinets;
        final cab = cabs.isEmpty ? null : cabs[_cab.clamp(0, cabs.length - 1)];
        final bays = cab?.bays ?? const <Bay>[];
        final selected =
            bays.where((b) => b.number == _bay).firstOrNull ?? bays.where(st.isLocked).firstOrNull ?? bays.firstOrNull;
        final status = stationStatus(t, st);
        final openWos = st.bays.where((b) => b.workOrderId != null).map((b) => b.workOrderId).toSet().length;
        return SvcScreen(
          bottomBar: Row(
            children: [
              Expanded(
                flex: 10,
                child: SvcSoftButton(
                  label: 'Call station',
                  icon: BmsIcons.phone,
                  height: 56,
                  radius: 18,
                  bordered: true,
                  background: t.surf,
                  onPressed: () => callOrMessage(context, _stationPhone),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                flex: 14,
                child: BmsButton(
                  label: 'New work order',
                  icon: 'M5 12h14M13 6l6 6-6 6',
                  height: 56,
                  radius: 18,
                  onPressed: () => context.push(Routes.smNewWorkOrder),
                ),
              ),
            ],
          ),
          children: [
            SvcHeaderRow(
              onBack: () => context.canPop() ? context.pop() : context.go(Routes.smStations),
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(st.name, style: SvcText.h1(20, t.text).copyWith(fontWeight: FontWeight.w700)),
                  Text(
                    st.area,
                    style: SvcText.s(12, color: t.mute),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
              trailing: [_StatePill(status: status)],
            ),
            Row(
              children: [
                Expanded(
                  child: _Stat(value: '${st.ready}', label: 'ready packs'),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _Stat(value: '${st.swapsToday}', label: 'swaps today'),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _Stat(value: '$openWos', label: 'open WO', color: openWos > 0 ? t.bad : t.text),
                ),
              ],
            ),
            BmsCard(
              radius: 24,
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text('Battery bays', style: SvcText.strong(15, t.text)),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          '${cabs.length} ${cabs.length == 1 ? 'cabinet' : 'cabinets'} · ${st.bays.length} bays',
                          style: SvcText.s(12, color: t.mute),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ],
                  ),
                  if (cabs.length > 1) ...[
                    const SizedBox(height: 14),
                    _CabinetTabs(
                      cabinets: cabs,
                      index: _cab.clamp(0, cabs.length - 1),
                      station: st,
                      onPick: (i) => setState(() {
                        _cab = i;
                        _bay = null;
                      }),
                    ),
                  ],
                  const SizedBox(height: 14),
                  if (bays.isEmpty)
                    const BmsEmptyState(title: 'No bays', icon: BmsIcons.bolt, tone: BmsTone.mute)
                  else
                    LayoutBuilder(
                      builder: (_, box) => Wrap(
                        runSpacing: 12,
                        children: [
                          for (final b in bays)
                            SizedBox(
                              width: box.maxWidth / 3,
                              child: _BayCell(
                                bay: b,
                                station: st,
                                selected: b.number == selected?.number,
                                onTap: () => setState(() => _bay = b.number),
                              ),
                            ),
                        ],
                      ),
                    ),
                  if (selected != null && cab != null) ...[
                    const SizedBox(height: 14),
                    _CurrentBay(bay: selected, station: st),
                  ],
                  const SizedBox(height: 14),
                  _Legend(station: st),
                ],
              ),
            ),
            Text('Chargers', style: SvcText.strong(15, t.text)),
            if (st.chargers.isEmpty)
              const BmsEmptyState(title: 'No chargers', icon: BmsIcons.bolt, tone: BmsTone.mute)
            else
              Column(
                children: [
                  for (final (i, c) in st.chargers.indexed) ...[
                    if (i > 0) const SizedBox(height: 8),
                    _ChargerRow(charger: c),
                  ],
                ],
              ),
          ],
        );
      },
    );
  }
}

class _StatePill extends StatelessWidget {
  const _StatePill({required this.status});
  final StationStatus status;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
    decoration: BoxDecoration(color: status.tint, borderRadius: BorderRadius.circular(999)),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SvcDot(color: status.color, size: 7),
        const SizedBox(width: 6),
        Flexible(
          child: Text(
            status.label,
            style: SvcText.strong(12, status.color),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    ),
  );
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label, this.color});
  final String value;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return BmsCard(
      radius: 18,
      padding: const EdgeInsets.all(12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: SvcText.strong(20, color ?? t.text)),
          Text(label, style: SvcText.s(12, color: t.mute)),
        ],
      ),
    );
  }
}

class _CabinetTabs extends StatelessWidget {
  const _CabinetTabs({required this.cabinets, required this.index, required this.station, required this.onPick});
  final List<Cabinet> cabinets;
  final int index;
  final Station station;
  final ValueChanged<int> onPick;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(color: t.surf2, borderRadius: BorderRadius.circular(12)),
      child: Row(
        children: [
          for (final (i, c) in cabinets.indexed) ...[
            if (i > 0) const SizedBox(width: 2),
            Expanded(
              child: Semantics(
                button: true,
                selected: i == index,
                child: BmsPressable(
                  onTap: () => onPick(i),
                  borderRadius: BorderRadius.circular(9),
                  decoration: BoxDecoration(
                    color: i == index ? (t.isDark ? const Color(0xFF2A2F37) : Colors.white) : Colors.transparent,
                    boxShadow: i == index
                        ? const [BoxShadow(color: Color(0x1F000000), blurRadius: 4, offset: Offset(0, 1))]
                        : null,
                  ),
                  child: SizedBox(
                    height: 34,
                    child: Center(
                      child: Text(
                        _cabLabel(c, station),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: SvcText.s(
                          13,
                          color: i == index ? t.text : t.mute,
                          weight: i == index ? FontWeight.w700 : FontWeight.w600,
                        ),
                      ),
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

  String _cabLabel(Cabinet c, Station s) {
    final ready = c.bays.where((b) => b.state == BayState.ready && !s.isLocked(b)).length;
    final faults = c.bays.where(s.isLocked).length;
    return '${c.id} · $ready ready${faults > 0 ? ' · $faults fault' : ''}';
  }
}

enum _BayKind { ready, charging, fault, empty }

_BayKind _kind(Station s, Bay b) {
  if (s.isLocked(b)) return _BayKind.fault;
  return switch (b.state) {
    BayState.empty => _BayKind.empty,
    BayState.charging => _BayKind.charging,
    _ => _BayKind.ready,
  };
}

String _kindLabel(_BayKind k) => switch (k) {
  _BayKind.ready => 'Ready',
  _BayKind.charging => 'Charging',
  _BayKind.fault => 'Fault',
  _BayKind.empty => 'Empty',
};

class _BayCell extends StatelessWidget {
  const _BayCell({required this.bay, required this.station, required this.selected, required this.onTap});
  final Bay bay;
  final Station station;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final k = _kind(station, bay);
    final casing = switch (k) {
      _BayKind.fault => t.bad,
      _BayKind.empty => t.line2,
      _ => t.casing,
    };
    final soc = bay.pack?.soc ?? 0;
    final lit = switch (k) {
      _BayKind.ready || _BayKind.fault => 5,
      _BayKind.charging => (soc / 20).ceil().clamp(1, 5),
      _BayKind.empty => 0,
    };
    final nn = bay.number.toString().padLeft(2, '0');
    return Semantics(
      button: true,
      selected: selected,
      label: 'Bay $nn: ${_kindLabel(k)}',
      excludeSemantics: true,
      child: BmsPressable(
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        decoration: BoxDecoration(
          color: selected ? t.bg : Colors.transparent,
          border: selected ? Border.all(color: t.accText, width: 2) : null,
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(0, 8, 0, 6),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 46,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Column(
                      children: [
                        Container(
                          width: 46 * 0.42,
                          height: 6,
                          decoration: BoxDecoration(
                            color: casing,
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
                          ),
                        ),
                        Container(
                          height: 82,
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: t.surf,
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(color: casing, width: 2.5),
                          ),
                          child: Column(
                            verticalDirection: VerticalDirection.up,
                            children: [
                              for (var j = 0; j < 5; j++) ...[
                                if (j > 0) const SizedBox(height: 2),
                                Expanded(
                                  child: DecoratedBox(
                                    decoration: BoxDecoration(
                                      borderRadius: BorderRadius.circular(3),
                                      color: j < lit
                                          ? switch (k) {
                                              _BayKind.fault => t.bad.withValues(alpha: 0.3),
                                              _BayKind.charging => t.acc.withValues(alpha: 0.55),
                                              _ => t.acc,
                                            }
                                          : null,
                                      border: k == _BayKind.empty ? Border.all(color: t.emptySlot, width: 1) : null,
                                    ),
                                    child: const SizedBox.expand(),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (k == _BayKind.charging)
                      const Positioned.fill(
                        top: 6,
                        child: Center(
                          child: BmsIcon(BmsIcons.bolt, size: 18, color: Color(0xFF0A0C0F)),
                        ),
                      ),
                    if (k == _BayKind.fault)
                      Positioned(
                        right: -5,
                        top: 0,
                        child: Container(
                          width: 18,
                          height: 18,
                          decoration: BoxDecoration(
                            color: t.bad,
                            shape: BoxShape.circle,
                            border: Border.all(color: t.surf, width: 2),
                          ),
                          child: const Center(
                            child: BmsIcon('M12 5v9M12 19v.5', size: 9, color: Colors.white, strokeWidth: 3.4),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 6),
              Text(
                nn,
                style: SvcText.s(
                  10,
                  color: k == _BayKind.fault ? t.bad : (k == _BayKind.empty ? t.mute : t.text),
                  weight: FontWeight.w800,
                ).copyWith(letterSpacing: 0.4),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CurrentBay extends StatelessWidget {
  const _CurrentBay({required this.bay, required this.station});
  final Bay bay;
  final Station station;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final k = _kind(station, bay);
    final nn = bay.number.toString().padLeft(2, '0');
    final pack = bay.pack;
    final title = '${bay.cabinetId} · Bay $nn · ${_kindLabel(k)}';
    final sub = switch (k) {
      _BayKind.empty => 'No pack in bay · waiting for return',
      _BayKind.fault =>
        '${pack?.id ?? 'No pack'}${pack != null ? ' · ${pack.tempC.round()} °C' : ''}'
            '${bay.workOrderId != null ? ' · ${bay.workOrderId}' : ''}',
      _BayKind.charging => '${pack?.id ?? 'Pack'} · ${pack?.soc ?? 0}% · charging',
      _BayKind.ready =>
        '${pack?.id ?? 'Pack'} · ${pack?.soc ?? 100}%'
            '${pack != null ? ' · ${pack.tempC.round()} °C · health ${pack.soh}%' : ''}',
    };
    final (act, onAct) = switch (k) {
      _BayKind.fault when bay.workOrderId != null => (
        'Open WO',
        () => context.push(Routes.smWorkOrder(bay.workOrderId!)),
      ),
      _BayKind.empty || _BayKind.fault => ('New WO', () => context.push(Routes.smNewWorkOrder)),
      _ => ('Bay history', () => context.go(Routes.smWorkOrders)),
    };
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: k == _BayKind.fault ? t.badBg : t.bg,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: SvcText.strong(14, t.text)),
                const SizedBox(height: 2),
                Text(
                  sub,
                  style: SvcText.s(12, color: t.mute),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          BmsPressable(
            onTap: onAct,
            borderRadius: BorderRadius.circular(10),
            decoration: BoxDecoration(
              color: t.surf,
              border: Border.all(color: t.line),
            ),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: SizedBox(
                height: 34,
                child: Center(child: Text(act, style: SvcText.strong(12, t.text))),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend({required this.station});
  final Station station;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final kinds = station.bays.map((b) => _kind(station, b)).toList();
    int n(_BayKind k) => kinds.where((x) => x == k).length;
    Widget item(String label, Color? fill, {Border? border}) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: fill, borderRadius: BorderRadius.circular(3), border: border),
        ),
        const SizedBox(width: 5),
        Text(label, style: SvcText.s(11, color: t.mute)),
      ],
    );
    return Wrap(
      spacing: 12,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Text('Station total', style: SvcText.strong(11, t.text)),
        item('Ready ${n(_BayKind.ready)}', t.acc),
        item('Charging ${n(_BayKind.charging)}', t.acc.withValues(alpha: 0.45)),
        item('Fault ${n(_BayKind.fault)}', t.bad),
        item('Empty ${n(_BayKind.empty)}', null, border: Border.all(color: t.line2, width: 1.5)),
      ],
    );
  }
}

class _ChargerRow extends StatelessWidget {
  const _ChargerRow({required this.charger});
  final Charger charger;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final c = charger;
    final fast = c.powerKw >= 20;
    final (stateLabel, stateColor) = switch (c.state) {
      ChargerState.available => ('Free', t.accText),
      ChargerState.charging => ('In use', t.warn),
      ChargerState.faulted => ('Fault', t.bad),
      ChargerState.offline => ('Offline', t.mute),
    };
    final kw = c.powerKw == c.powerKw.roundToDouble() ? c.powerKw.round().toString() : c.powerKw.toString();
    return BmsCard(
      radius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: c.state == ChargerState.available ? t.chip : t.surf2,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Center(
              child: Text(
                fast ? 'DC' : 'AC',
                style: SvcText.strong(12, c.state == ChargerState.available ? t.accText : t.text),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${fast ? 'Fast' : 'Normal'} charger · ${c.connector}',
                  style: SvcText.strong(14, t.text),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text('${c.name} · $kw kW', style: SvcText.s(12, color: t.mute)),
              ],
            ),
          ),
          Text(stateLabel, style: SvcText.strong(12, stateColor)),
        ],
      ),
    );
  }
}
