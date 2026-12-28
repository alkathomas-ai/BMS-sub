import 'dart:async';

import 'package:bms_models/bms_models.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/icons.dart';
import '../../../../core/ui/motion.dart';
import '../../../../core/ui/sm_controls.dart';
import '../../../../core/ui/sm_scaffold.dart';
import '../../../../core/ui/sm_states.dart';
import '../../../../core/view_status.dart';
import '../../domain/bay_command.dart';
import '../../domain/bay_view.dart';
import '../cubit/bay_control_cubit.dart';
import '../widgets/bay_cards.dart';
import '../widgets/bay_hero.dart';
import '../widgets/bay_more_sheet.dart';
import '../widgets/bay_sections.dart';
import '../widgets/command_sheet.dart';

/// Bay screen (brief §3.4): one layout — header with ⋯, hero, three reading
/// tiles, a chart, a state section and two buttons — in four states (fault
/// not reported, fix in progress, ready, charging) plus reserved and empty.
///
/// The Station Manager never opens the bay door: the engineer does that from
/// the Service app, and it shows here only as a timeline entry.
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
            title: 'Bay ${cubit.bayNumber} · ${cabinetName(cubit.cabinetId)}',
            subtitle: s.station == null ? null : '${s.station!.name} · ${s.station!.area.split(' · ').first}',
            backLabel: stationName.isEmpty ? 'Back' : 'Back to $stationName',
            onBack: () => context.canPop() ? context.pop() : context.go(Routes.station(cubit.stationId)),
            onMore: view == null ? null : () => unawaited(_more(context, cubit, view)),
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
    final screen = v.screen;
    final wo = v.workOrder;
    final section = switch (screen) {
      BayScreen.faultNew => null, // shown right under the hero
      BayScreen.fixInProgress => FixInProgressCard(view: v, onOpen: () => _openCase(context, v)),
      BayScreen.charging => ChargingTiles(view: v),
      BayScreen.ready || BayScreen.reserved => RecentSwapsCard(view: v),
      BayScreen.empty => null,
    };
    final children = <Widget>[
      if (v.offline) OfflineBanner(stationName: v.station.name),
      BayHero(view: v),
      if (screen == BayScreen.faultNew) NotReportedCard(view: v),
      if (v.backInService && wo?.confirmedAt != null)
        ServiceNote(
          title: 'Bay ${v.bay.number} is back in service',
          sub: '${wo!.id} confirmed · riders can swap here again',
        ),
      if (screen != BayScreen.empty) ...[BayReadings(view: v), BayChartCard(view: v)],
      ?section,
      _Buttons(view: v, cubit: cubit),
    ];
    return [for (var i = 0; i < children.length; i++) FadeUp(index: i + 1, child: children[i])];
  }

  static String _target(BayView v) => '${v.station.name} · Cabinet ${v.bay.cabinetId} · Bay ${v.bay.number}';

  static Future<void> _command(BuildContext context, BayControlCubit cubit, BayView v, BayCommand c, String label) =>
      showCommandSheet(
        context,
        label: label,
        target: _target(v),
        icon: c.icon,
        tone: c.tone,
        run: () => cubit.run(c),
      );

  static void _report(BuildContext context, BayControlCubit cubit) => unawaited(
    context.push(Routes.reportFault(stationId: cubit.stationId, cabinetId: cubit.cabinetId, bay: cubit.bayNumber)),
  );

  /// Work order (or the report while no work order exists yet).
  static void _openCase(BuildContext context, BayView v) {
    final id = v.activeWorkOrder?.id ?? v.bay.workOrderId;
    if (id != null) {
      unawaited(context.push(Routes.workOrder(id)));
    } else if (v.openIssue != null) {
      unawaited(context.push(Routes.issue(v.openIssue!.id)));
    }
  }

  static VoidCallback? _messageAction(BuildContext context, BayView v) {
    final id = v.activeWorkOrder?.id ?? v.bay.workOrderId;
    if (id != null) return () => unawaited(context.push(Routes.workOrderMessages(id)));
    final issue = v.openIssue;
    if (issue != null) return () => unawaited(context.push(Routes.issueMessages(issue.id)));
    return null;
  }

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
    );
  }
}
