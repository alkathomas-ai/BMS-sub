import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di.dart';
import '../../../../app/routes.dart';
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
  bool _assignNow = false;

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  Future<void> _create(NewWorkOrderCubit c) async {
    final wo = await c.create(_notes.text);
    if (wo == null || !mounted) return;
    context.pushReplacement(_assignNow ? Routes.smAssign(wo.id) : Routes.smCreated(wo.id));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return BlocBuilder<NewWorkOrderCubit, NewWorkOrderState>(
      builder: (context, s) {
        final c = context.read<NewWorkOrderCubit>();
        return SvcScreen(
          gap: 18,
          children: [
            SvcHeaderRow(
              close: true,
              onBack: () => context.canPop() ? context.pop() : context.go(Routes.smWorkOrders),
              title: Text('New work order', style: SvcText.h1(22, t.text)),
            ),
            if (s.status != LoadStatus.ready)
              SvcAsync(status: s.status, error: s.error, onRetry: c.retry, builder: (_) => const SizedBox.shrink())
            else ...[
              _Group(
                label: 'Station',
                // Content-sized (≥ 64 tall) so large text never clips.
                child: SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final (i, st) in s.stations.indexed) ...[
                          if (i > 0) const SizedBox(width: 8),
                          _StationCard(
                            station: st,
                            selected: st.id == s.stationId,
                            onTap: () => c.selectStation(st.id),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              _Group(
                label: 'Asset',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    SvcSegmented<AssetChoice>(
                      height: 40,
                      segments: const [(AssetChoice.bay, 'Cabinet bay'), (AssetChoice.charger, 'AC charger')],
                      value: s.kind,
                      onChanged: c.setKind,
                    ),
                    const SizedBox(height: 10),
                    if (s.kind == AssetChoice.bay)
                      _BayPicker(state: s, cubit: c)
                    else
                      _ChargerPicker(state: s, cubit: c),
                  ],
                ),
              ),
              _Group(
                label: 'Fault type',
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    for (final f in faultTypes)
                      SvcChoicePill(label: f, selected: s.fault == f, onTap: () => c.setFault(f)),
                  ],
                ),
              ),
              _Group(
                label: 'Priority',
                trailing: 'Due in ${s.priority.sla.inHours} h from now',
                child: Row(
                  children: [
                    for (final (i, p) in Priority.values.indexed) ...[
                      if (i > 0) const SizedBox(width: 8),
                      Expanded(
                        child: SvcRadioCard(
                          selected: s.priority == p,
                          radius: 16,
                          padding: const EdgeInsets.symmetric(horizontal: 12),
                          onTap: () => c.setPriority(p),
                          semanticLabel: p.label,
                          child: SizedBox(
                            height: 60,
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    SvcSwatch(color: priorityColor(t, p), size: 10),
                                    const SizedBox(width: 6),
                                    Text(p.label, style: SvcText.strong(14, t.text)),
                                  ],
                                ),
                                Text(
                                  '${p.sla.inHours} h',
                                  style: SvcText.s(11, color: t.mute, weight: FontWeight.w600),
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
              SvcRadioCard(
                selected: _assignNow,
                radius: 16,
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                onTap: () => setState(() => _assignNow = !_assignNow),
                semanticLabel: 'Assign an engineer now',
                child: Row(
                  children: [
                    BmsIconTile(
                      icon: BmsIcons.user,
                      size: 32,
                      radius: 16,
                      iconSize: 16,
                      background: t.surf2,
                      foreground: t.text,
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Assign an engineer now', style: SvcText.strong(14, t.text)),
                          Text('Optional · pick from your team after creating', style: SvcText.s(12, color: t.mute)),
                        ],
                      ),
                    ),
                    SvcRadio(selected: _assignNow),
                  ],
                ),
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
              BmsButton(
                key: const Key('create-lock-out'),
                label: 'Create and lock out',
                height: 56,
                radius: 18,
                loading: s.busy,
                onPressed: () => _create(c),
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
      const SizedBox(height: 10),
      child,
    ],
  );
}

class _StationCard extends StatelessWidget {
  const _StationCard({required this.station, required this.selected, required this.onTap});
  final Station station;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final fg = selected ? t.onAcc : t.text;
    return Semantics(
      selected: selected,
      button: true,
      label: '${station.name}, ${station.area}',
      excludeSemantics: true,
      child: SizedBox(
        width: 75,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Material(
              color: selected ? t.acc : t.surf,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(16),
                side: BorderSide(color: selected ? t.acc : t.line),
              ),
              child: InkWell(
                borderRadius: BorderRadius.circular(16),
                onTap: onTap,
                child: Container(
                  constraints: const BoxConstraints(minHeight: 64),
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      BmsIconTile(
                        icon: BmsIcons.pin,
                        size: 22,
                        radius: 8,
                        iconSize: 13,
                        background: selected ? const Color(0x1A0A0C0F) : t.chip,
                        foreground: selected ? t.onAcc : t.accText,
                      ),
                      const SizedBox(height: 4),
                      Text(station.name, style: SvcText.strong(13, fg), maxLines: 1, overflow: TextOverflow.ellipsis),
                      Text(
                        station.area.split(' · ').first,
                        style: SvcText.s(
                          10,
                          color: selected ? const Color(0xB30A0C0F) : t.mute,
                          weight: FontWeight.w600,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            if (selected)
              Positioned(
                top: -4,
                right: -4,
                child: Container(
                  width: 16,
                  height: 16,
                  decoration: const BoxDecoration(color: Color(0xFF0A0C0F), shape: BoxShape.circle),
                  child: const Center(
                    child: BmsIcon(BmsIcons.check, size: 10, color: Color(0xFFC8F560), strokeWidth: 3),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _BayPicker extends StatelessWidget {
  const _BayPicker({required this.state, required this.cubit});
  final NewWorkOrderState state;
  final NewWorkOrderCubit cubit;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final cab = state.station?.cabinets.where((c) => c.id == state.cabinetId).firstOrNull;
    final count = cab?.bays.length ?? 8;
    return BmsCard(
      radius: 20,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              SizedBox(
                width: 64,
                child: Text('Cabinet', style: SvcText.s(13, color: t.mute)),
              ),
              for (final id in state.cabinets) ...[
                _Toggle(label: id, selected: id == state.cabinetId, onTap: () => cubit.setCabinet(id)),
                const SizedBox(width: 8),
              ],
            ],
          ),
          const SizedBox(height: 12),
          SvcGrid(
            columns: 4,
            gap: 8,
            children: [
              for (var n = 1; n <= count; n++) _BayButton(n: n, state: state, onTap: () => cubit.setBay(n)),
            ],
          ),
        ],
      ),
    );
  }
}

class _Toggle extends StatelessWidget {
  const _Toggle({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final bg = selected ? (t.isDark ? t.text : t.acc) : t.surf;
    final fg = selected ? (t.isDark ? t.bg : t.onAcc) : t.text;
    return Semantics(
      selected: selected,
      button: true,
      child: Material(
        color: bg,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
          side: BorderSide(color: selected ? bg : t.line, width: 1.5),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: onTap,
          child: SizedBox.square(
            dimension: 44,
            child: Center(child: Text(label, style: SvcText.strong(14, fg))),
          ),
        ),
      ),
    );
  }
}

class _BayButton extends StatelessWidget {
  const _BayButton({required this.n, required this.state, required this.onTap});
  final int n;
  final NewWorkOrderState state;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final selected = state.bay == n;
    final pack = state.bayAt(n)?.pack?.id ?? 'Empty';
    return Semantics(
      selected: selected,
      button: true,
      label: 'Bay $n, $pack',
      excludeSemantics: true,
      child: Material(
        color: selected ? t.chip : t.surf,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: BorderSide(color: selected ? t.accText : t.line, width: 1.5),
        ),
        child: InkWell(
          borderRadius: BorderRadius.circular(14),
          onTap: onTap,
          child: Container(
            constraints: const BoxConstraints(minHeight: 52),
            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text('$n', style: SvcText.strong(14, t.text)),
                Text(
                  pack,
                  style: SvcText.s(10, color: selected ? t.accText : t.mute, weight: FontWeight.w600),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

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
            child: SvcRadioCard(
              selected: state.charger == ch,
              radius: 16,
              onTap: () => cubit.setCharger(ch),
              semanticLabel: ch,
              child: SizedBox(
                height: 36,
                child: Center(child: Text(ch, style: SvcText.strong(14, t.text))),
              ),
            ),
          ),
        ],
      ],
    );
  }
}
