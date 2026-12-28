import 'dart:async';

import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/ui/motion.dart';
import '../../../../core/ui/sm_controls.dart';
import '../../../../core/ui/sm_scaffold.dart';
import '../../../../core/ui/sm_states.dart';
import '../../../../core/view_status.dart';
import '../../domain/bay_command.dart';
import '../../domain/bay_view.dart';
import '../cubit/bay_control_cubit.dart';
import '../widgets/bay_cards.dart';
import '../widgets/command_sheet.dart';
import '../widgets/pack_hero.dart';

/// 05 Bay control — pack hero, fault card, linked work order, remote commands.
class BayControlPage extends StatelessWidget {
  const BayControlPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<BayControlCubit, BayControlState>(
      builder: (context, s) {
        final cubit = context.read<BayControlCubit>();
        final view = cubit.view;
        final stationName = s.station?.name ?? '';
        final header = FadeUp(
          child: SmDetailHeader(
            title: '${cubit.cabinetId} · Bay ${cubit.bayNumber}',
            subtitle: s.station == null ? null : '${s.station!.name} · ${s.station!.area.split(' · ').first}',
            backLabel: stationName.isEmpty ? 'Back' : 'Back to $stationName',
            onBack: () => context.canPop() ? context.pop() : context.go(Routes.station(cubit.stationId)),
            trailing: view == null
                ? null
                : SmTag(
                    label: view.stateChip.$1,
                    tone: view.stateChip.$2,
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    radius: 10,
                    fontSize: 12,
                  ),
          ),
        );
        if (view == null) {
          return SmScrollPage(
            gap: 14,
            header: header,
            children: [
              if (s.status == ViewStatus.error)
                SmError(message: s.error ?? 'Couldn’t load this bay.', onRetry: cubit.retry)
              else
                const SmLoading(count: 3, height: 120),
            ],
          );
        }
        return SmScrollPage(gap: 14, header: header, children: _body(context, cubit, view));
      },
    );
  }

  List<Widget> _body(BuildContext context, BayControlCubit cubit, BayView v) {
    final wo = v.activeWorkOrder ?? v.workOrder;
    final caseLocation = v.activeWorkOrder != null
        ? Routes.workOrder(v.activeWorkOrder!.id)
        : v.openIssue != null
        ? Routes.issue(v.openIssue!.id)
        : null;
    return [
      if (v.offline) OfflineBanner(stationName: v.station.name),
      FadeUp(index: 1, child: PackHero(bay: v.bay)),
      if (v.hasFault && !v.backInService)
        FadeUp(
          index: 2,
          child: FaultCard(
            view: v,
            onOpenCase: () {
              if (caseLocation != null) unawaited(context.push(caseLocation));
            },
            onReport: () => unawaited(
              context.push(
                Routes.reportFault(stationId: cubit.stationId, cabinetId: cubit.cabinetId, bay: cubit.bayNumber),
              ),
            ),
          ),
        ),
      if (v.doorRequested)
        FadeUp(
          index: 2,
          child: DoorRequestCard(
            engineer: v.activeWorkOrder!.assigneeName ?? 'The engineer',
            at: v.doorRequestedAt,
            onOpen: () => unawaited(_openDoorForEngineer(context, cubit, v)),
          ),
        ),
      if (wo != null && wo.status == WorkOrderStatus.closed)
        ServiceNote(
          title: '${wo.id} closed by ${v.serviceManager}${v.closedAt == null ? '' : ' · ${BmsFormat.hm(v.closedAt!)}'}',
          sub: 'Confirm the fix to put the bay back in service',
          onTap: () => unawaited(context.push(Routes.workOrder(wo.id))),
        )
      else if (v.backInService)
        ServiceNote(
          title: 'Bay ${v.bay.number} is back in service',
          sub: 'Riders can swap here again · ${BmsFormat.hm(wo!.confirmedAt!)}',
        ),
      FadeUp(
        index: 3,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 10,
          children: [
            const SmSectionLabel('Controls'),
            ControlsGrid(view: v, onCommand: (c) => unawaited(_run(context, cubit, v, c))),
          ],
        ),
      ),
    ];
  }

  String _target(BayView v) => '${v.station.name} · Cabinet ${v.bay.cabinetId} · Bay ${v.bay.number}';

  Future<void> _run(BuildContext context, BayControlCubit cubit, BayView v, BayCommand c) async {
    await showCommandSheet(
      context,
      label: c.label,
      target: _target(v),
      icon: c.icon,
      tone: c.tone,
      run: () => cubit.run(c),
    );
  }

<<<<<<< Updated upstream
  Future<void> _openDoorForEngineer(BuildContext context, BayControlCubit cubit, BayView v) async {
    await showCommandSheet(
      context,
      label: BayCommand.door.label,
      target: _target(v),
      icon: BayCommand.door.icon,
      tone: BayCommand.door.tone,
      run: cubit.openDoorForEngineer,
=======
  Future<void> _more(BuildContext context, BayControlCubit cubit, BayView v) => showBayMoreSheet(
    context,
    v,
    BayMoreActions(
      onLock: v.enabled(BayCommand.lock)
          ? () => unawaited(_command(context, cubit, v, BayCommand.lock, 'Lock bay'))
          : null,
      onUnlock: v.enabled(BayCommand.back)
          ? () => unawaited(_command(context, cubit, v, BayCommand.back, 'Unlock bay'))
          : null,
      onHistory: () => unawaited(context.push(Routes.workOrders)),
      onMessage: _messageAction(context, v),
      onReport: () => _report(context, cubit),
    ),
  );
}

/// The two buttons at the bottom: secondary (white) and primary (lime).
class _Buttons extends StatelessWidget {
  const _Buttons({required this.view, required this.cubit});
  final BayView view;
  final BayControlCubit cubit;

  @override
  Widget build(BuildContext context) {
    final v = view;
    Widget secondary(String label, String icon, VoidCallback? onTap) =>
        SmSecondaryButton(label: label, icon: icon, height: 52, onPressed: onTap);
    Widget primary(String label, String icon, VoidCallback? onTap) =>
        SmPrimaryButton(label: label, icon: icon, height: 52, onPressed: onTap);
    VoidCallback? cmd(BayCommand c, String label) =>
        v.enabled(c) ? () => unawaited(BayControlPage._command(context, cubit, v, c, label)) : null;
    final lock = v.bay.lockedOut
        ? secondary('Unlock bay', SmIcons.unlock, cmd(BayCommand.back, 'Unlock bay'))
        : secondary('Lock bay', SmIcons.lockClosed, cmd(BayCommand.lock, 'Lock bay'));
    final report = primary('Report issue', BmsIcons.flag, () => BayControlPage._report(context, cubit));

    final (Widget a, Widget b) = switch (v.screen) {
      BayScreen.faultNew => (
        v.bay.lockedOut
            ? secondary('Bay locked', SmIcons.lockClosed, null)
            : secondary('Lock bay', SmIcons.lockClosed, cmd(BayCommand.lock, 'Lock bay')),
        primary('Report fault', BmsIcons.wo, () => BayControlPage._report(context, cubit)),
      ),
      BayScreen.fixInProgress => (
        secondary('Message', SmIcons.chat, BayControlPage._messageAction(context, v)),
        primary(
          v.activeWorkOrder == null && v.bay.workOrderId == null
              ? 'View report'
              : v.activeWorkOrder?.status == WorkOrderStatus.closed
              ? 'Confirm fix'
              : 'Work order',
          BmsIcons.wo,
          () => BayControlPage._openCase(context, v),
        ),
      ),
      // There is no pause-charging command on the controller yet, so the
      // charging state keeps Lock bay (which also stops the charge).
      BayScreen.charging => (lock, report),
      BayScreen.reserved => (
        secondary('Release hold', BmsIcons.close, cmd(BayCommand.release, 'Release hold')),
        report,
      ),
      BayScreen.ready || BayScreen.empty => (lock, report),
    };
    return Row(
      spacing: 10,
      children: [
        Expanded(child: a),
        Expanded(child: b),
      ],
>>>>>>> Stashed changes
    );
  }
}
