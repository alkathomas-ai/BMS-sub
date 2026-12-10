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
import '../../../../core/tone.dart';
import '../../../../core/ui_feedback.dart';
import '../../../../core/widgets/widgets.dart';
import '../cubit/work_order_detail_cubit.dart';
import '../widgets/engineer_option.dart';
import '../widgets/wo_summary_card.dart';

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
        return SvcScreen(
          bottomBar: open
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (sel != null)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          BmsIcon(BmsIcons.bell, size: 14, color: t.mute),
                          const SizedBox(width: 6),
                          Flexible(
                            child: Text(
                              '${SvcFormat.first(sel.name)} gets a notification and the job in My jobs',
                              style: SvcText.s(12, color: t.mute),
                            ),
                          ),
                        ],
                      ),
                    const SizedBox(height: 8),
                    BmsButton(
                      label: sel == null ? 'Pick an engineer' : 'Assign ${SvcFormat.first(sel.name)}',
                      icon: BmsIcons.user,
                      height: 54,
                      radius: 16,
                      loading: s.busy,
                      onPressed: sel == null ? null : () => _assign(c, sel),
                    ),
                  ],
                )
              : BmsButton(
                  label: 'View work order',
                  icon: BmsIcons.wo,
                  height: 54,
                  radius: 16,
                  onPressed: () => context.pushReplacement(Routes.smWorkOrder(wo.id)),
                ),
          children: [
            SvcHeaderRow(
              onBack: () => context.canPop() ? context.pop() : context.go(Routes.smHome),
              title: Text('Assign engineer', style: SvcText.h1(22, t.text)),
            ),
            WoSummaryCard(
              workOrder: wo,
              now: now,
              onTap: () => context.push(Routes.smWorkOrder(wo.id)),
            ),
            if (!open)
              SvcStatusStrip(
                title: wo.assigneeName == null
                    ? '${wo.id} is ${wo.status.label.toLowerCase()}'
                    : 'Already with ${wo.assigneeName}',
                subtitle: 'Use Reassign on the work order to change the engineer.',
                icon: BmsIcons.alert,
                tone: BmsTone.info,
              ),
            if (open) ...[
              _TeamMap(state: s, stationName: wo.asset.stationName, onPick: c.select),
              SvcSection(
                label: 'Your team',
                trailingWidget: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    BmsIcon(BmsIcons.nav, size: 12, color: t.mute),
                    const SizedBox(width: 4),
                    Text('Nearest first', style: SvcText.s(12, color: t.mute)),
                  ],
                ),
              ),
              for (final e in s.engineers)
                EngineerOption(
                  engineer: e,
                  selected: e.id == s.selectedEngineerId,
                  bestFit: e.id == s.bestFitId,
                  sub: engineerSub(e, const []),
                  onTap: () => c.select(e.id),
                ),
            ],
          ],
        );
      },
    );
  }
}

class _TeamMap extends StatelessWidget {
  const _TeamMap({required this.state, required this.stationName, required this.onPick});
  final WorkOrderDetailState state;
  final String stationName;
  final ValueChanged<String> onPick;

  static const _pins = [Offset(232, 38), Offset(96, 64), Offset(40, 150), Offset(290, 156)];
  static const _routes = [
    [Offset(252, 58), Offset(262, 120), Offset(200, 108), Offset(182, 104)],
    [Offset(116, 84), Offset(132, 102), Offset(160, 102)],
    [Offset(60, 160), Offset(130, 102), Offset(160, 102)],
    <Offset>[],
  ];

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final engineers = state.engineers.take(4).toList();
    final selIdx = engineers.indexWhere((e) => e.id == state.selectedEngineerId);
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: t.line),
      ),
      child: SvcMap(
        height: 210,
        canvas: const Size(350, 210),
        roads: const [
          MapLine([Offset(-10, 150), Offset(130, 100), Offset(360, 125)], 12),
          MapLine([Offset(100, -10), Offset(150, 220)], 9),
          MapLine([Offset(250, -10), Offset(275, 220)], 7),
          MapLine([Offset(-10, 45), Offset(360, 60)], 6),
        ],
        route: selIdx >= 0 && _routes[selIdx].isNotEmpty ? _routes[selIdx] : null,
        children: [
          MapPin(
            at: const Offset(180, 102),
            child: Container(
              decoration: BoxDecoration(color: t.bad, borderRadius: BorderRadius.circular(14)),
              child: Center(child: BmsIcon(BmsIcons.bolt, size: 20, color: t.onBad)),
            ),
          ),
          MapPin(
            at: const Offset(180, 142),
            size: const Size(80, 22),
            child: Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: t.surf,
                  borderRadius: BorderRadius.circular(8),
                  boxShadow: const [BoxShadow(color: Color(0x220A0C0F), blurRadius: 6, offset: Offset(0, 2))],
                ),
                child: Text(stationName, style: SvcText.strong(11, t.text)),
              ),
            ),
          ),
          for (final (i, e) in engineers.indexed)
            MapPin(
              at: _pins[i],
              child: Semantics(
                button: true,
                label: 'Select ${e.name}',
                excludeSemantics: true,
                child: BmsPressable(
                  key: ValueKey(e.id),
                  onTap: e.availability == EngineerAvailability.offline ? null : () => onPick(e.id),
                  child: Opacity(
                    opacity: e.availability == EngineerAvailability.offline ? 0.45 : 1,
                    child: Container(
                      padding: const EdgeInsets.all(2),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: t.surf,
                        border: Border.all(
                          color: i == selIdx ? t.acc : availabilityColors(t, e.availability).$1,
                          width: 2.5,
                        ),
                      ),
                      child: SvcAvatar(
                        initials: SvcFormat.initials(e.name),
                        size: 31,
                        highlighted: i == selIdx,
                        fontSize: 11,
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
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
