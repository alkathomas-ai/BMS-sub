import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di.dart';
import '../../../../app/routes.dart';
import '../../../../core/format.dart';
import '../../../../core/svc_icons.dart';
import '../../../../core/tone.dart';
import '../../../../core/ui_feedback.dart';
import '../../../../core/widgets/widgets.dart';
import '../cubit/work_order_detail_cubit.dart';
import '../widgets/engineer_option.dart';
import '../widgets/wo_detail_widgets.dart';
import '../widgets/wo_sheets.dart';
import '../widgets/wo_timeline.dart';
import 'work_order_detail_page.dart' show callOrMessage;

/// SM 01a Assign engineer: map, team radio list, success overlay.
class AssignEngineerPage extends StatelessWidget {
  const AssignEngineerPage({super.key, required this.workOrderId});
  final String workOrderId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => WorkOrderDetailCubit(workOrderId, di<WorkOrderRepository>(), di<EngineerRepository>()),
    child: const FeedbackListener<WorkOrderDetailCubit, WorkOrderDetailState>(child: _AssignView()),
  );
}

class _AssignView extends StatefulWidget {
  const _AssignView();

  @override
  State<_AssignView> createState() => _AssignViewState();
}

class _AssignViewState extends State<_AssignView> {
  Engineer? _assigned;

  Future<void> _assign(WorkOrderDetailCubit c, Engineer e) async {
    final wo = await c.assign(e.id);
    if (wo != null && mounted) setState(() => _assigned = e);
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WorkOrderDetailCubit, WorkOrderDetailState>(
      builder: (context, s) {
        final c = context.read<WorkOrderDetailCubit>();
        final wo = s.workOrder;
        if (s.status != LoadStatus.ready || wo == null || !s.found) {
          return SvcStatusPage(status: s.status, error: s.error, onRetry: c.retry, notFound: !s.found);
        }
        if (_assigned != null) return _Success(workOrder: wo, engineer: _assigned!);
        final t = context.bms;
        final now = di<Clock>().now();
        final open = wo.status == WorkOrderStatus.unassigned;
        final sel = s.selected;
        final assignee = s.engineers.where((e) => e.id == wo.assigneeId).firstOrNull;
        final pad = MediaQuery.paddingOf(context);
        return Scaffold(
          backgroundColor: t.bg,
          body: Stack(
            children: [
              Positioned(
                left: 0,
                right: 0,
                top: 0,
                height: _mapHeight,
                child: _TeamMap(state: s, stationName: wo.asset.stationName, bayLabel: _bayLabel(wo), onPick: c.select),
              ),
              Positioned(
                left: 20,
                top: pad.top + 10,
                child: BmsIconButton(
                  icon: BmsIcons.back,
                  semanticLabel: 'Back',
                  onPressed: () => context.canPop() ? context.pop() : context.go(Routes.smHome),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                top: _mapHeight - 56,
                bottom: 0,
                child: Container(
                  decoration: BoxDecoration(
                    color: t.bg,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                    boxShadow: const [BoxShadow(color: Color(0x1A000000), blurRadius: 30, offset: Offset(0, -12))],
                  ),
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(20, 18, 20, 110 + pad.bottom),
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: Semantics(
                              header: true,
                              child: Text(
                                open ? 'Assign engineer for ${wo.id}' : '${wo.id} ${wo.status.label.toLowerCase()}',
                                style: SvcText.h1(20, t.text).copyWith(fontWeight: FontWeight.w800),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ),
                          if (!open) ...[const SizedBox(width: 10), WoStatusChip(status: wo.status, header: true)],
                        ],
                      ),
                      const SizedBox(height: 10),
                      WoProgress8(
                        step: WorkOrderWorkflow.smStep(wo.status),
                        label: smStepLabel(wo.status),
                        hold: wo.status == WorkOrderStatus.onHold,
                      ),
                      const SizedBox(height: 10),
                      _JobStrip(workOrder: wo, now: now, open: open),
                      const SizedBox(height: 10),
                      if (open)
                        for (final e in s.engineers) ...[
                          EngineerOption(
                            engineer: e,
                            selected: e.id == s.selectedEngineerId,
                            bestFit: e.id == s.bestFitId,
                            sub: engineerSub(e, const []),
                            onTap: () => c.select(e.id),
                          ),
                          const SizedBox(height: 8),
                        ]
                      else if (wo.assigneeName != null)
                        _AssignedBlock(workOrder: wo, engineer: assignee),
                    ],
                  ),
                ),
              ),
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: open
                    ? Padding(
                        padding: EdgeInsets.fromLTRB(20, 0, 20, pad.bottom > 16 ? pad.bottom + 12 : 28),
                        child: BmsButton(
                          label: sel == null ? 'Pick an engineer' : 'Assign ${sel.name}',
                          trailingIcon: BmsIcons.nav,
                          height: 56,
                          radius: 18,
                          loading: s.busy,
                          onPressed: sel == null ? null : () => _assign(c, sel),
                        ),
                      )
                    : SvcBottomBar(child: _AssignedBar(state: s)),
              ),
            ],
          ),
        );
      },
    );
  }

  static String _bayLabel(WorkOrder wo) =>
      wo.asset.bayNumber == null ? wo.asset.stationName : '${wo.asset.stationName} · Bay ${wo.asset.bayNumber}';

  static const double _mapHeight = 340;
}

class _JobStrip extends StatelessWidget {
  const _JobStrip({required this.workOrder, required this.now, required this.open});
  final WorkOrder workOrder;
  final DateTime now;
  final bool open;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final wo = workOrder;
    final sub = open ? (wo.description ?? 'Due ${SvcFormat.due(wo, now)}') : 'Due ${SvcFormat.due(wo, now)}';
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: t.surf,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: t.line),
      ),
      child: Row(
        children: [
          BmsIconTile(icon: SvcIcons.fault(wo.title), tone: BmsTone.bad, size: 34, radius: 11, iconSize: 17),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '${wo.title} · ${wo.asset.shortLabel == wo.asset.stationName ? wo.asset.stationName : wo.asset.label}',
                  style: SvcText.strong(13, t.text),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                Text(
                  sub,
                  style: SvcText.s(11, color: t.mute),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
            decoration: BoxDecoration(color: t.surf2, borderRadius: BorderRadius.circular(8)),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvcSwatch(color: priorityColor(t, wo.priority), size: 8),
                const SizedBox(width: 5),
                Text(
                  wo.priority.label,
                  style: SvcText.s(11, color: t.text, weight: FontWeight.w800),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Assigned state (v2): engineer card with Call / Open WO and a short log.
class _AssignedBlock extends StatelessWidget {
  const _AssignedBlock({required this.workOrder, required this.engineer});
  final WorkOrder workOrder;
  final Engineer? engineer;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final wo = workOrder;
    final assignedAt = wo.events.where((e) => e.title.contains('ssigned to')).lastOrNull?.at;
    final km = engineer?.distanceKm;
    final log = wo.events.reversed.take(2).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SvcSection(label: 'Assigned engineer'),
        const SizedBox(height: 8),
        BmsCard(
          radius: 20,
          child: Column(
            children: [
              Row(
                children: [
                  SvcAvatar(initials: SvcFormat.initials(wo.assigneeName!), size: 44, highlighted: true),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(wo.assigneeName!, style: SvcText.strong(16, t.text)),
                        Text(
                          [
                            if (km != null) '${BmsFormat.km(km)} from ${wo.asset.stationName}',
                            if (assignedAt != null) 'notified ${BmsFormat.hm(assignedAt)}',
                          ].join(' · '),
                          style: SvcText.s(12, color: t.mute),
                        ),
                      ],
                    ),
                  ),
                  SvcStatusChip(
                    label: wo.status == WorkOrderStatus.assigned ? 'Waiting to accept' : wo.status.label,
                    tone: wo.status == WorkOrderStatus.assigned ? BmsTone.ok : statusTone(wo.status),
                    compact: true,
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  Expanded(
                    child: SvcSoftButton(
                      label: 'Call',
                      icon: BmsIcons.phone,
                      height: 44,
                      radius: 14,
                      onPressed: engineer == null ? null : () => callOrMessage(context, engineer!.phone),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: SvcSoftButton(
                      label: 'Open WO',
                      icon: BmsIcons.wo,
                      height: 44,
                      radius: 14,
                      onPressed: () => context.push(Routes.smWorkOrder(wo.id)),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        for (final (i, e) in log.indexed)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Row(
              children: [
                SvcDot(color: i == 0 ? t.accText : t.mute, size: 8),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    '${e.title} · ${BmsFormat.hm(e.at)}',
                    style: SvcText.s(12, color: t.mute),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _AssignedBar extends StatelessWidget {
  const _AssignedBar({required this.state});
  final WorkOrderDetailState state;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final wo = state.workOrder!;
    final c = context.read<WorkOrderDetailCubit>();
    if (wo.assigneeName == null || !wo.status.isOpen) {
      return BmsButton(
        label: 'View work order',
        icon: BmsIcons.wo,
        height: 54,
        radius: 16,
        onPressed: () => context.pushReplacement(Routes.smWorkOrder(wo.id)),
      );
    }
    final busy = state.busy;
    return Row(
      children: [
        Expanded(
          child: SvcColumnButton(
            label: 'Reassign',
            icon: SvcIcons.swap,
            onPressed: state.can(WorkOrderAction.reassign) && !busy
                ? () async {
                    final id = await showReassignSheet(context, workOrder: wo, engineers: state.engineers);
                    if (id != null) await c.reassign(id);
                  }
                : null,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: SvcColumnButton(
            label: 'Priority',
            icon: BmsIcons.flag,
            onPressed: state.can(WorkOrderAction.changePriority) && !busy
                ? () async {
                    final p = await showPrioritySheet(context, wo.priority);
                    if (p != null && p != wo.priority) await c.changePriority(p);
                  }
                : null,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: SvcColumnButton(
            label: 'Escalate',
            icon: BmsIcons.arrowUp,
            color: t.bad,
            onPressed: state.can(WorkOrderAction.escalate) && !busy
                ? () async {
                    final r = await showWoEscalateSheet(context, wo);
                    if (r != null) await c.escalate(r);
                  }
                : null,
          ),
        ),
      ],
    );
  }
}

class _TeamMap extends StatelessWidget {
  const _TeamMap({required this.state, required this.stationName, required this.bayLabel, required this.onPick});
  final WorkOrderDetailState state;
  final String stationName;
  final String bayLabel;
  final ValueChanged<String> onPick;

  // Chip centres in the 390 x 340 map canvas (v2 layout: nearest closest to the station).
  static const _pins = [Offset(172, 180), Offset(335, 228), Offset(70, 266)];
  static const _station = Offset(198, 130);
  static const _routeVia = [Offset(176, 150), Offset(188, 138)];

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final engineers = state.engineers.where((e) => e.availability != EngineerAvailability.offline).take(3).toList();
    final selIdx = engineers.indexWhere((e) => e.id == state.selectedEngineerId);
    return SvcMap(
      height: 340,
      radius: 0,
      canvas: const Size(390, 340),
      roads: const [
        MapLine([Offset(-10, 190), Offset(120, 150), Offset(400, 175)], 14),
        MapLine([Offset(130, -10), Offset(165, 350)], 10),
        MapLine([Offset(290, -10), Offset(315, 350)], 8),
        MapLine([Offset(-10, 70), Offset(400, 90)], 7),
        MapLine([Offset(-10, 280), Offset(400, 262)], 6),
      ],
      route: selIdx >= 0 ? [_pins[selIdx], ..._routeVia, _station] : null,
      children: [
        MapPin(
          at: _station,
          size: const Size(34, 34),
          child: Container(
            decoration: BoxDecoration(
              color: t.bad,
              shape: BoxShape.circle,
              border: Border.all(color: t.surf, width: 3),
              boxShadow: [BoxShadow(color: t.bad.withValues(alpha: 0.4), blurRadius: 12, offset: const Offset(0, 4))],
            ),
            child: const Center(child: BmsIcon(BmsIcons.bolt, size: 15, color: Colors.white, strokeWidth: 2.2)),
          ),
        ),
        MapPin(
          at: const Offset(268, 104),
          size: const Size(130, 24),
          child: Align(
            alignment: Alignment.centerLeft,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
              decoration: BoxDecoration(
                color: t.surf,
                borderRadius: BorderRadius.circular(8),
                boxShadow: const [BoxShadow(color: Color(0x290A0C0F), blurRadius: 10, offset: Offset(0, 4))],
              ),
              child: Text(
                bayLabel,
                style: SvcText.s(11, color: t.text, weight: FontWeight.w800),
                maxLines: 1,
              ),
            ),
          ),
        ),
        for (final (i, e) in engineers.indexed)
          MapPin(
            at: _pins[i],
            size: const Size(96, 32),
            child: Semantics(
              button: true,
              label: 'Select ${e.name}',
              excludeSemantics: true,
              child: Center(
                child: FittedBox(
                  child: BmsPressable(
                    key: ValueKey(e.id),
                    onTap: () => onPick(e.id),
                    borderRadius: BorderRadius.circular(999),
                    decoration: BoxDecoration(
                      color: t.surf,
                      border: i == selIdx ? Border.all(color: t.accText, width: 2) : null,
                      boxShadow: const [BoxShadow(color: Color(0x2E000000), blurRadius: 12, offset: Offset(0, 4))],
                    ),
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(3, 3, 8, 3),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Container(
                            width: 24,
                            height: 24,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(color: i == selIdx ? t.acc : t.surf2, shape: BoxShape.circle),
                            child: Text(
                              SvcFormat.initials(e.name),
                              style: SvcText.s(
                                9,
                                color: i == selIdx ? t.onAcc : t.text,
                                weight: FontWeight.w800,
                                height: 1,
                              ),
                            ),
                          ),
                          const SizedBox(width: 4),
                          Text(
                            '${((e.distanceKm ?? 0) * 5).clamp(3, 45).round()} min',
                            style: SvcText.s(11, color: t.text, weight: FontWeight.w800),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

class _Success extends StatelessWidget {
  const _Success({required this.workOrder, required this.engineer});
  final WorkOrder workOrder;
  final Engineer engineer;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final first = SvcFormat.first(engineer.name);
    return SvcResultView(
      title: '$first is on it',
      body: '${workOrder.id} is now in $first’s jobs. You’ll be told when they accept.',
      actions: [
        BmsButton(
          label: 'Back to home',
          icon: BmsIcons.home,
          height: 54,
          radius: 16,
          onPressed: () => context.go(Routes.smHome),
        ),
        BmsButton.secondary(
          label: 'View work order',
          icon: BmsIcons.wo,
          height: 48,
          radius: 14,
          onPressed: () => context.pushReplacement(Routes.smWorkOrder(workOrder.id)),
        ),
      ],
      children: [
        BmsCard(
          child: Row(
            children: [
              SvcAvatar(initials: SvcFormat.initials(engineer.name), size: 46, ring: t.hRing),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(engineer.name, style: SvcText.strong(15, t.text)),
                    if (engineer.distanceKm != null)
                      Text(
                        '${BmsFormat.km(engineer.distanceKm!)} from ${workOrder.asset.stationName}',
                        style: SvcText.s(12, color: t.mute),
                      ),
                  ],
                ),
              ),
              const SvcStatusChip(label: 'Assigned', tone: BmsTone.info),
            ],
          ),
        ),
      ],
    );
  }
}
