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
import '../../../../core/svc_icons.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../onboarding/data/onboarding_repository.dart';
import '../../../onboarding/presentation/cubit/onboarding_cubit.dart';
import '../../../onboarding/presentation/widgets/onboarding_card.dart';
import '../../domain/wo_filters.dart';
import '../cubit/work_orders_cubit.dart';
import '../widgets/wo_list_card.dart';

/// Route for tapping a work order in SM lists, as on the SM 02 board:
/// Unassigned → Assign engineer (SM 05), Resolved / To verify → Verify and
/// close (SM 06), everything else → the work order (SM 04).
String smRouteForWorkOrder(WorkOrder wo) => switch (wo.status) {
  WorkOrderStatus.unassigned => Routes.smAssign(wo.id),
  WorkOrderStatus.resolved => Routes.smVerify(wo.id),
  _ => Routes.smWorkOrder(wo.id),
};

/// SM 02 Work orders (tab).
class WorkOrdersPage extends StatelessWidget {
  const WorkOrdersPage({super.key, this.initialGroup});
  final String? initialGroup;

  @override
  Widget build(BuildContext context) => BlocProvider(
    key: ValueKey(initialGroup),
    create: (_) => WorkOrdersCubit(di<WorkOrderRepository>(), initialGroup: initialGroup),
    child: const _WorkOrdersView(),
  );
}

class _WorkOrdersView extends StatefulWidget {
  const _WorkOrdersView();

  @override
  State<_WorkOrdersView> createState() => _WorkOrdersViewState();
}

class _WorkOrdersViewState extends State<_WorkOrdersView> {
  /// v2 work-type toggle: repairs board vs station onboarding.
  bool _onboarding = false;

  /// v2 board filter; null = derived from the route's initial group.
  _Board? _board;

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WorkOrdersCubit, WorkOrdersState>(
      builder: (context, s) {
        final c = context.read<WorkOrdersCubit>();
        final now = di<Clock>().now();
        final board = _board ?? _Board.fromState(s);
        final list = sortForList(s.items.where(board.includes));
        return SvcScreen(
          tab: true,
          children: [
            Row(
              children: [
                const Expanded(
                  child: SvcLargeTitle(overline: 'SERVICE MANAGER', title: 'Work orders', size: 22),
                ),
                BmsButton(
                  label: 'New',
                  icon: BmsIcons.plus,
                  expand: false,
                  height: 44,
                  radius: 14,
                  onPressed: () => context.push(Routes.smNewWorkOrder),
                ),
              ],
            ),
            _ModeToggle(
              onboarding: _onboarding,
              repairs: s.items.length,
              onChanged: (v) => setState(() => _onboarding = v),
            ),
            if (_onboarding)
              const OnboardingListCard()
            else ...[
              _BoardTabs(items: s.items, selected: board, onTap: (b) => setState(() => _board = b)),
            ],
            if (!_onboarding)
              SvcAsync(
                status: s.status,
                error: s.error,
                onRetry: c.retry,
                builder: (_) => list.isEmpty
                    ? BmsEmptyState(
                        title: 'Nothing here',
                        message: s.tab == WoTab.toVerify
                            ? 'No resolved work waiting for you.'
                            : 'No work orders match this filter.',
                        icon: BmsIcons.check,
                      )
                    : Column(
                        children: [
                          for (final (i, wo) in list.indexed) ...[
                            if (i > 0) const SizedBox(height: 8),
                            WoListCard(
                              workOrder: wo,
                              now: now,
                              onTap: () => context.push(smRouteForWorkOrder(wo)),
                              onAssign: () => context.push(Routes.smAssign(wo.id)),
                            ),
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

/// v2 board filters, layered over the cubit's items.
enum _Board {
  forYou('For you'),
  engineers('Engineers'),
  escalated('Escalated'),
  closed('Closed'),
  all('All')
  ;

  const _Board(this.label);
  final String label;

  static _Board fromState(WorkOrdersState s) {
    if (s.tab == WoTab.toVerify) return forYou;
    if (s.tab == WoTab.closed) return closed;
    if (s.tab == WoTab.all) return all;
    return switch (s.group) {
      'Unassigned' => forYou,
      'Assigned' || 'Repairing' => engineers,
      'Escalated' => escalated,
      _ => all,
    };
  }

  bool includes(WorkOrder w) => switch (this) {
    forYou => w.status == WorkOrderStatus.unassigned || w.status == WorkOrderStatus.resolved,
    engineers => const {
      WorkOrderStatus.assigned,
      WorkOrderStatus.accepted,
      WorkOrderStatus.enRoute,
      WorkOrderStatus.onSite,
      WorkOrderStatus.reopened,
      WorkOrderStatus.repairing,
    }.contains(w.status),
    escalated => w.status == WorkOrderStatus.escalated || w.status == WorkOrderStatus.onHold,
    closed => !w.status.isOpen,
    all => true,
  };
}

class _BoardTabs extends StatelessWidget {
  const _BoardTabs({required this.items, required this.selected, required this.onTap});
  final List<WorkOrder> items;
  final _Board selected;
  final ValueChanged<_Board> onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    (String, Color) look(_Board b) => switch (b) {
      _Board.forYou => ('M20 21a8 8 0 0 0-16 0M12 13a5 5 0 1 0 0-10 5 5 0 0 0 0 10z', t.accText),
      _Board.engineers => (
        'M14.7 6.3a4 4 0 0 0-5.4 5.4L3 18l3 3 6.3-6.3a4 4 0 0 0 5.4-5.4l-2.6 2.6-2.4-.6-.6-2.4z',
        t.info,
      ),
      _Board.escalated => ('M12 19V5M5 12l7-7 7 7', t.warn),
      _Board.closed => ('M5 12l5 5L20 7', t.mute),
      _Board.all => (SvcIcons.list, t.mute),
    };
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: t.surf,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: t.line),
      ),
      child: Row(
        children: [
          for (final (i, b) in _Board.values.indexed) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(
              child: Builder(
                builder: (context) {
                  final on = selected == b;
                  final n = items.where(b.includes).length;
                  return Semantics(
                    selected: on,
                    button: true,
                    label: '${b.label}, $n',
                    excludeSemantics: true,
                    child: BmsPressable(
                      style: BmsPressStyle.filter,
                      key: ValueKey(b),
                      onTap: () => onTap(b),
                      borderRadius: BorderRadius.circular(16),
                      child: Container(
                        constraints: const BoxConstraints(minHeight: 58),
                        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
                        decoration: BoxDecoration(
                          color: on ? t.acc : Colors.transparent,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  BmsIcon(look(b).$1, size: 13, color: on ? t.onAcc : look(b).$2, strokeWidth: 2.4),
                                  const SizedBox(width: 4),
                                  Text('$n', style: SvcText.h1(18, on ? t.onAcc : t.text).copyWith(height: 1)),
                                ],
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              b.label,
                              style: SvcText.s(11, color: on ? t.onAcc : t.mute, weight: FontWeight.w600),
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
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
      ),
    );
  }
}

/// v2 "Repairs | Onboarding" segmented toggle with count badges.
class _ModeToggle extends StatelessWidget {
  const _ModeToggle({required this.onboarding, required this.repairs, required this.onChanged});
  final bool onboarding;
  final int repairs;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    Widget seg(bool value, String label, String icon, Widget count) {
      final on = onboarding == value;
      return Expanded(
        child: Semantics(
          selected: on,
          button: true,
          label: label,
          excludeSemantics: true,
          child: BmsPressable(
            style: BmsPressStyle.filter,
            onTap: () => onChanged(value),
            borderRadius: BorderRadius.circular(12),
            decoration: BoxDecoration(
              color: on ? t.surf : Colors.transparent,
              boxShadow: on ? const [BoxShadow(color: Color(0x1A0A0C0F), offset: Offset(0, 2), blurRadius: 8)] : null,
            ),
            child: SizedBox(
              height: 40,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  BmsIcon(icon, size: 16, color: on ? t.text : t.mute, strokeWidth: 2.1),
                  const SizedBox(width: 7),
                  Flexible(
                    child: Text(
                      label,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: SvcText.s(13, color: on ? t.text : t.mute, weight: FontWeight.w700),
                    ),
                  ),
                  const SizedBox(width: 7),
                  count,
                ],
              ),
            ),
          ),
        ),
      );
    }

    Widget badge(String n, bool on) => Container(
      constraints: const BoxConstraints(minWidth: 20),
      height: 20,
      padding: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(color: on ? t.acc : t.surf, borderRadius: BorderRadius.circular(10)),
      alignment: Alignment.center,
      child: Text(
        n,
        style: SvcText.s(11, color: on ? t.onAcc : t.mute, weight: FontWeight.w800),
      ),
    );

    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(color: t.surf2, borderRadius: BorderRadius.circular(16)),
      child: BlocProvider(
        create: (_) => OnboardingCubit(di<OnboardingRepository>()),
        child: BlocBuilder<OnboardingCubit, OnboardingState>(
          builder: (context, os) {
            final live = os.request != null && os.request!.stage != OnboardingStage.live;
            return Row(
              children: [
                seg(false, 'Repairs', BmsIcons.wrench, badge('$repairs', !onboarding)),
                const SizedBox(width: 4),
                seg(true, 'Onboarding', SvcIcons.pinPlus, badge(live ? '1' : '0', onboarding)),
              ],
            );
          },
        ),
      ),
    );
  }
}

/// New → Assigned → Repairing → Verify → Closed hint line.
// class _FlowStrip extends StatelessWidget {
//   const _FlowStrip();

//   @override
//   Widget build(BuildContext context) {
//     final t = context.bms;
//     final style = SvcText.s(11, color: t.mute, weight: FontWeight.w600);
//     return Wrap(
//       crossAxisAlignment: WrapCrossAlignment.center,
//       runSpacing: 4,
//       children: [
//         for (final (i, label) in WoListCard.stages.indexed) ...[
//           if (i > 0)
//             Padding(
//               padding: const EdgeInsets.symmetric(horizontal: 6),
//               child: Text('→', style: style),
//             ),
//           Text(label, style: style),
//         ],
//       ],
//     );
//   }
// }
