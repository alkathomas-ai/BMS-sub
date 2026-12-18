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
import '../../../../core/tone.dart';
import '../../../../core/ui_feedback.dart';
import '../../../../core/widgets/widgets.dart';
import '../cubit/new_work_order_cubit.dart';

/// SM 06 New work order.
class NewWorkOrderPage extends StatelessWidget {
  const NewWorkOrderPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => NewWorkOrderCubit(di<StationRepository>(), di<WorkOrderRepository>()),
    child: const FeedbackListener<NewWorkOrderCubit, NewWorkOrderState>(child: _NewView()),
  );
}

class _NewView extends StatefulWidget {
  const _NewView();

  @override
  State<_NewView> createState() => _NewViewState();
}

class _NewViewState extends State<_NewView> {
  final _notes = TextEditingController();

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<void> _create(NewWorkOrderCubit c) async {
    final wo = await c.create(_notes.text);
    if (wo == null || !mounted) return;
    context.pushReplacement(Routes.smAssign(wo.id));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return BlocBuilder<NewWorkOrderCubit, NewWorkOrderState>(
      builder: (context, s) {
        final c = context.read<NewWorkOrderCubit>();
        final ready = s.status == LoadStatus.ready;
        return SvcScreen(
          gap: 12,
          bottomBar: ready
              ? BmsButton(
                  key: const Key('create-lock-out'),
                  label: 'Create · pick an engineer',
                  trailingIcon: SvcIcons.arrowRight,
                  height: 56,
                  radius: 18,
                  loading: s.busy,
                  onPressed: () => _create(c),
                )
              : null,
          children: [
            SvcHeaderRow(
              onBack: () => context.canPop() ? context.pop() : context.go(Routes.smWorkOrders),
              title: Semantics(
                header: true,
                child: Text('New work order', style: SvcText.h1(20, t.text).copyWith(fontWeight: FontWeight.w800)),
              ),
            ),
            if (!ready)
              SvcAsync(status: s.status, error: s.error, onRetry: c.retry, builder: (_) => const SizedBox.shrink())
            else ...[
              const SvcSection(label: 'Station'),
              _StationTabs(state: s, onPick: c.selectStation),
              _AssetCard(state: s, cubit: c),
              _Group(
                label: 'Fault type',
                child: SvcGrid(
                  columns: 3,
                  gap: 8,
                  children: [
                    for (final f in faultTypes)
                      _FaultTile(fault: f, selected: s.fault == f, onTap: () => c.setFault(f)),
                  ],
                ),
              ),
              _Group(
                label: 'Priority',
                trailing: 'Due in ${s.priority.sla.inHours} h from now',
                child: _PriorityTabs(selected: s.priority, onPick: c.setPriority),
              ),
              SvcTextArea(
                label: 'Notes for the engineer',
                controller: _notes,
                hint: 'What did the rider or alert report?',
              ),
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: t.warnBg, borderRadius: BorderRadius.circular(18)),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BmsIcon(BmsIcons.lock, size: 18, color: t.warn),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          children: [
                            const TextSpan(text: 'Creating this work order '),
                            TextSpan(text: 'locks out ${s.assetLabel}', style: SvcText.strong(13, t.text)),
                            const TextSpan(text: '. Riders can’t use it until the work order is closed.'),
                          ],
                        ),
                        style: SvcText.s(13, color: t.text, height: 1.45),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _Group extends StatelessWidget {
  const _Group({required this.label, required this.child, this.trailing});
  final String label;
  final Widget child;
  final String? trailing;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      SvcSection(label: label, trailing: trailing),
      const SizedBox(height: 8),
      child,
    ],
  );
}

/// "1 fault" / "Offline" / "All fine" caption under a station tab.
(String, Color) _stationHealth(BmsTokens t, Station st) {
  if (!st.isOnline) return ('Offline', t.mute);
  final f = st.faulted;
  if (f > 0) return ('$f fault${f > 1 ? 's' : ''}', t.bad);
  return ('All fine', t.accText);
}

/// v2 station picker: one bordered strip, equal-width tabs with a health dot.
class _StationTabs extends StatelessWidget {
  const _StationTabs({required this.state, required this.onPick});
  final NewWorkOrderState state;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final stations = state.stations;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: t.surf,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: t.line),
      ),
      child: LayoutBuilder(
        builder: (context, box) {
          final n = stations.length;
          final w = n <= 4 ? (box.maxWidth - 4.0 * (n - 1)) / (n == 0 ? 1 : n) : (box.maxWidth - 12) / 4;
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                for (final (i, st) in stations.indexed) ...[
                  if (i > 0) const SizedBox(width: 4),
                  SizedBox(
                    width: w,
                    child: _StationTab(station: st, selected: st.id == state.stationId, onTap: () => onPick(st.id)),
                  ),
                ],
              ],
            ),
          );
        },
      ),
    );
  }
}

class _StationTab extends StatelessWidget {
  const _StationTab({required this.station, required this.selected, required this.onTap});
  final Station station;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final (sub, dot) = _stationHealth(t, station);
    final fg = selected ? t.onAcc : t.text;
    return Semantics(
      selected: selected,
      button: true,
      label: '${station.name}, ${station.area}',
      excludeSemantics: true,
      child: BmsPressable(
        key: ValueKey(station.id),
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        decoration: BoxDecoration(color: selected ? t.acc : Colors.transparent),
        child: Container(
          constraints: const BoxConstraints(minHeight: 52),
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                station.name,
                style: SvcText.strong(14, fg).copyWith(height: 1),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const SizedBox(height: 3),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  SvcDot(color: selected ? t.onAcc : dot, size: 6),
                  const SizedBox(width: 4),
                  Flexible(
                    child: Text(
                      sub,
                      style: SvcText.s(11, color: selected ? t.onAcc : t.mute, weight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Bay state mapped to the v2 legend (Ready / Charging / Needs check / Fault / Empty).
enum _BayLook { ready, charging, warn, fault, empty }

_BayLook _look(Bay? b) {
  if (b == null) return _BayLook.empty;
  return switch (b.state) {
    BayState.ready => _BayLook.ready,
    BayState.charging => _BayLook.charging,
    BayState.reserved => _BayLook.warn,
    BayState.faulted => _BayLook.fault,
    BayState.empty => _BayLook.empty,
  };
}

(String, Color, Color) _lookStyle(BmsTokens t, _BayLook l) => switch (l) {
  _BayLook.ready => ('Ready', t.accText, t.chip),
  _BayLook.charging => ('Charging', t.accText, t.chip),
  _BayLook.warn => ('Needs check', t.warn, t.warnBg),
  _BayLook.fault => ('Fault', t.bad, t.badBg),
  _BayLook.empty => ('Empty', t.mute, t.surf2),
};

class _AssetCard extends StatelessWidget {
  const _AssetCard({required this.state, required this.cubit});
  final NewWorkOrderState state;
  final NewWorkOrderCubit cubit;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final bay = state.kind == AssetChoice.bay;
    final cur = bay ? _lookStyle(t, _look(state.bayAt(state.bay))) : null;
    final charger = state.station?.chargers.where((c) => c.name == state.charger).firstOrNull;
    final chState = charger == null ? null : _chargerStyle(t, charger);
    final label = bay
        ? '${state.cabinetId} · Bay ${state.bay} · ${cur!.$1}'
        : '${state.charger} · ${chState?.$1 ?? 'Ready'}';
    final pillBg = bay ? cur!.$3 : (chState?.$3 ?? t.chip);
    final pillFg = bay ? cur!.$2 : (chState?.$2 ?? t.accText);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: t.surf,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: t.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _KindTabs(kind: state.kind, onPick: cubit.setKind),
          const SizedBox(height: 8),
          if (bay) ...[
            const SvcSection(label: 'Cabinet'),
            const SizedBox(height: 8),
            Row(
              children: [
                for (final (i, id) in state.cabinets.indexed) ...[
                  if (i > 0) const SizedBox(width: 8),
                  Expanded(
                    child: _CabinetTab(
                      id: id,
                      station: state.station,
                      selected: id == state.cabinetId,
                      onTap: () => cubit.setCabinet(id),
                    ),
                  ),
                ],
              ],
            ),
            const SizedBox(height: 8),
          ],
          Row(
            children: [
              Expanded(child: SvcSection(label: bay ? 'Tap the bay' : 'Pick the charger')),
              const SizedBox(width: 8),
              Flexible(
                flex: 2,
                child: Container(
                  padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                  decoration: BoxDecoration(color: pillBg, borderRadius: BorderRadius.circular(999)),
                  child: Text(
                    label,
                    style: SvcText.s(12, color: pillFg, weight: FontWeight.w800),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (bay) _BayGrid(state: state, cubit: cubit) else _ChargerPicker(state: state, cubit: cubit),
        ],
      ),
    );
  }
}

class _KindTabs extends StatelessWidget {
  const _KindTabs({required this.kind, required this.onPick});
  final AssetChoice kind;
  final ValueChanged<AssetChoice> onPick;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    Widget tab(AssetChoice k, String label, String icon) {
      final on = kind == k;
      return Expanded(
        child: Semantics(
          selected: on,
          button: true,
          label: label,
          excludeSemantics: true,
          child: BmsPressable(
            onTap: () => onPick(k),
            borderRadius: BorderRadius.circular(11),
            decoration: BoxDecoration(color: on ? t.surf2 : Colors.transparent),
            child: SizedBox(
              height: 38,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  BmsIcon(icon, size: 15, color: on ? t.text : t.mute),
                  const SizedBox(width: 6),
                  Flexible(
                    child: Text(
                      label,
                      style: SvcText.s(14, color: on ? t.text : t.mute, weight: FontWeight.w600),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: t.bg, borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          tab(AssetChoice.bay, 'Cabinet bay', BmsIcons.cabinet),
          tab(AssetChoice.charger, 'AC charger', BmsIcons.plug),
        ],
      ),
    );
  }
}

class _CabinetTab extends StatelessWidget {
  const _CabinetTab({required this.id, required this.station, required this.selected, required this.onTap});
  final String id;
  final Station? station;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final cab = station?.cabinets.where((c) => c.id == id).firstOrNull;
    final bays = cab?.bays ?? const <Bay>[];
    final fault = bays.where((b) => b.state == BayState.faulted).length;
    final warn = bays.where((b) => b.state == BayState.reserved).length;
    final ready = bays.where((b) => b.state == BayState.ready).length;
    final (sub, dot) = fault > 0
        ? ('$fault fault', t.bad)
        : warn > 0
        ? ('$warn check${warn > 1 ? 's' : ''}', t.warn)
        : ('$ready ready', t.accText);
    return Semantics(
      selected: selected,
      button: true,
      label: 'Cabinet $id',
      excludeSemantics: true,
      child: BmsPressable(
        key: ValueKey(id),
        onTap: onTap,
        borderRadius: BorderRadius.circular(14),
        decoration: BoxDecoration(
          color: selected ? t.acc : t.surf,
          border: Border.all(color: selected ? t.acc : t.line, width: 1.5),
        ),
        child: Container(
          height: 48,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(
            children: [
              Text(
                id,
                style: SvcText.s(16, color: selected ? t.onAcc : t.text, weight: FontWeight.w800),
              ),
              const SizedBox(width: 10),
              SvcDot(color: selected ? t.onAcc : dot, size: 6),
              const SizedBox(width: 5),
              Flexible(
                child: Text(
                  sub,
                  style: SvcText.s(12, color: selected ? t.onAcc : t.mute, weight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BayGrid extends StatelessWidget {
  const _BayGrid({required this.state, required this.cubit});
  final NewWorkOrderState state;
  final NewWorkOrderCubit cubit;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final cab = state.station?.cabinets.where((c) => c.id == state.cabinetId).firstOrNull;
    final count = cab?.bays.length ?? 8;
    Widget legend(String l, Color c) => Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 7,
          height: 7,
          decoration: BoxDecoration(color: c, borderRadius: BorderRadius.circular(2)),
        ),
        const SizedBox(width: 4),
        Text(
          l,
          style: SvcText.s(11, color: t.mute, weight: FontWeight.w600),
        ),
      ],
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.fromLTRB(4, 10, 4, 8),
          decoration: BoxDecoration(color: t.bg, borderRadius: BorderRadius.circular(14)),
          child: SvcGrid(
            columns: 6,
            gap: 6,
            children: [
              for (var n = 1; n <= count; n++)
                _BayCell(n: n, bay: state.bayAt(n), selected: state.bay == n, onTap: () => cubit.setBay(n)),
            ],
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 12,
          runSpacing: 4,
          children: [
            legend('Ready', t.acc),
            legend('Charging', t.acc.withValues(alpha: 0.45)),
            legend('Needs check', t.warn),
            legend('Fault', t.bad),
            legend('Empty', t.emptySlot.withValues(alpha: 0.4)),
          ],
        ),
      ],
    );
  }
}

/// One illustrated bay: casing nub, bordered slot with 5 level segments, bay number.
class _BayCell extends StatelessWidget {
  const _BayCell({required this.n, required this.bay, required this.selected, required this.onTap});
  final int n;
  final Bay? bay;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final look = _look(bay);
    final pack = bay?.pack?.id ?? 'Empty';
    final casing = switch (look) {
      _BayLook.fault => t.bad,
      _BayLook.warn => t.warn,
      _BayLook.empty => t.line2,
      _ => t.casing,
    };
    final segColor = switch (look) {
      _BayLook.ready => t.acc,
      _BayLook.charging => t.acc.withValues(alpha: 0.45),
      _BayLook.fault => t.bad.withValues(alpha: 0.3),
      _BayLook.warn => t.warn.withValues(alpha: 0.35),
      _BayLook.empty => Colors.transparent,
    };
    final badge = look == _BayLook.fault || look == _BayLook.warn;
    return Semantics(
      selected: selected,
      button: true,
      label: 'Bay $n, $pack',
      excludeSemantics: true,
      child: BmsPressable(
        key: ValueKey(n),
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        decoration: BoxDecoration(
          color: selected ? t.surf : Colors.transparent,
          border: Border.all(color: selected ? t.accText : Colors.transparent, width: 2),
        ),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(0, 6, 0, 4),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                width: 36,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Column(
                      children: [
                        Container(
                          width: 15,
                          height: 5,
                          decoration: BoxDecoration(
                            color: casing,
                            borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
                          ),
                        ),
                        Container(
                          height: 62,
                          padding: const EdgeInsets.all(3),
                          decoration: BoxDecoration(
                            color: t.surf,
                            borderRadius: BorderRadius.circular(8),
                            border: Border.all(color: casing, width: 2.5),
                          ),
                          child: Column(
                            children: [
                              for (var j = 0; j < 5; j++)
                                Expanded(
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: segColor,
                                      borderRadius: BorderRadius.circular(2),
                                      border: look == _BayLook.empty ? Border.all(color: t.emptySlot) : null,
                                    ),
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    if (look == _BayLook.charging)
                      const Positioned.fill(
                        top: 5,
                        child: Center(child: BmsIcon(BmsIcons.bolt, size: 14, color: Color(0xFF0A0C0F))),
                      ),
                    if (badge)
                      Positioned(
                        right: -6,
                        top: 0,
                        child: Container(
                          width: 16,
                          height: 16,
                          decoration: BoxDecoration(
                            color: look == _BayLook.fault ? t.bad : t.warn,
                            shape: BoxShape.circle,
                            border: Border.all(color: t.surf, width: 2),
                          ),
                          child: const Center(
                            child: BmsIcon('M12 5v9M12 19v.5', size: 8, color: Colors.white, strokeWidth: 3.6),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 5),
              Text(
                n.toString().padLeft(2, '0'),
                style: SvcText.s(
                  10,
                  color: selected ? t.text : (look == _BayLook.fault ? t.bad : t.mute),
                  weight: FontWeight.w800,
                  height: 1,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

(String, Color, Color) _chargerStyle(BmsTokens t, Charger c) => switch (c.state) {
  ChargerState.available => ('Ready', t.accText, t.chip),
  ChargerState.charging => ('Charging', t.info, t.infoBg),
  ChargerState.faulted => ('No output', t.bad, t.badBg),
  ChargerState.offline => ('Offline', t.mute, t.surf2),
};

class _ChargerPicker extends StatelessWidget {
  const _ChargerPicker({required this.state, required this.cubit});
  final NewWorkOrderState state;
  final NewWorkOrderCubit cubit;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Row(
      children: [
        for (final (i, ch) in state.chargers.indexed) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: Builder(
              builder: (context) {
                final obj = state.station?.chargers.where((c) => c.name == ch).firstOrNull;
                final (label, fg, bg) = obj == null ? ('Ready', t.accText, t.chip) : _chargerStyle(t, obj);
                final on = state.charger == ch;
                return Semantics(
                  selected: on,
                  button: true,
                  label: ch,
                  excludeSemantics: true,
                  child: BmsPressable(
                    onTap: () => cubit.setCharger(ch),
                    borderRadius: BorderRadius.circular(16),
                    decoration: BoxDecoration(
                      color: on ? t.surf : t.bg,
                      border: Border.all(color: on ? t.accText : t.line, width: 1.5),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(12),
                      child: Row(
                        children: [
                          BmsIconTile(
                            icon: BmsIcons.plug,
                            size: 36,
                            radius: 11,
                            iconSize: 18,
                            background: bg,
                            foreground: fg,
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  ch,
                                  style: SvcText.strong(14, t.text),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  label,
                                  style: SvcText.s(11, color: fg, weight: FontWeight.w600),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ],
    );
  }
}

const _faultShort = {
  'Cell over-temperature': 'Overheating',
  'Door lock fault': 'Door stuck',
  'Comms loss': 'Comms loss',
  'Pack not detected': 'No pack',
  'Charger no output': 'Not charging',
  'Other': 'Other',
};

class _FaultTile extends StatelessWidget {
  const _FaultTile({required this.fault, required this.selected, required this.onTap});
  final String fault;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Semantics(
      selected: selected,
      button: true,
      label: fault,
      excludeSemantics: true,
      child: BmsPressable(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        decoration: BoxDecoration(
          color: t.surf,
          border: Border.all(color: selected ? t.accText : t.line, width: 1.5),
        ),
        child: SizedBox(
          height: 74,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 30,
                height: 30,
                decoration: BoxDecoration(
                  color: selected ? t.accText.withValues(alpha: 0.10) : t.bg,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Center(child: BmsIcon(SvcIcons.fault(fault), size: 17, color: selected ? t.accText : t.text)),
              ),
              const SizedBox(height: 6),
              Text(
                _faultShort[fault] ?? fault,
                style: SvcText.s(12, color: t.text, weight: FontWeight.w700, height: 1),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _PriorityTabs extends StatelessWidget {
  const _PriorityTabs({required this.selected, required this.onPick});
  final Priority selected;
  final ValueChanged<Priority> onPick;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: t.surf2, borderRadius: BorderRadius.circular(14)),
      child: Row(
        children: [
          for (final (i, p) in Priority.values.indexed) ...[
            if (i > 0) const SizedBox(width: 6),
            Expanded(
              child: Semantics(
                selected: selected == p,
                button: true,
                label: p.label,
                excludeSemantics: true,
                child: BmsPressable(
                  onTap: () => onPick(p),
                  borderRadius: BorderRadius.circular(11),
                  decoration: BoxDecoration(color: selected == p ? t.surf : Colors.transparent),
                  child: SizedBox(
                    height: 38,
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        SvcDot(color: priorityColor(t, p), size: 8),
                        const SizedBox(width: 6),
                        Text(
                          p.label,
                          style: SvcText.s(13, color: t.text, weight: FontWeight.w800),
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
