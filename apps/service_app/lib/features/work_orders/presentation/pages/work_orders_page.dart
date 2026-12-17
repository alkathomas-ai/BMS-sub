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
import '../../../onboarding/presentation/widgets/onboarding_card.dart';
import '../../domain/wo_filters.dart';
import '../cubit/work_orders_cubit.dart';
import '../widgets/wo_list_card.dart';

/// Route for tapping a work order in SM lists: Resolved → Verify, else detail.
String smRouteForWorkOrder(WorkOrder wo) =>
    wo.status == WorkOrderStatus.resolved ? Routes.smVerify(wo.id) : Routes.smWorkOrder(wo.id);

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

class _WorkOrdersView extends StatelessWidget {
  const _WorkOrdersView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WorkOrdersCubit, WorkOrdersState>(
      builder: (context, s) {
        final c = context.read<WorkOrdersCubit>();
        final now = di<Clock>().now();
        final list = s.visible;
        return SvcScreen(
          tab: true,
          children: [
            Row(
              children: [
                const Expanded(
                  child: SvcLargeTitle(overline: 'Kochi region', title: 'Work orders'),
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
            _MainTabs(state: s, onTap: c.setTab),
            if (s.tab == WoTab.open) _SubChips(state: s, onTap: c.setGroup),
            if ((s.tab == WoTab.open && s.group == null) || s.tab == WoTab.all) const OnboardingListCard(),
            SvcSection(label: s.listLabel),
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
                          if (i > 0) const SizedBox(height: 10),
                          WoListCard(workOrder: wo, now: now, onTap: () => context.push(smRouteForWorkOrder(wo))),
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

class _MainTabs extends StatelessWidget {
  const _MainTabs({required this.state, required this.onTap});
  final WorkOrdersState state;
  final ValueChanged<WoTab> onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    (String, Color) iconOf(WoTab tab) => switch (tab) {
      WoTab.open => (BmsIcons.alert, t.bad),
      WoTab.toVerify => (BmsIcons.shield, t.accText),
      WoTab.closed => (BmsIcons.check, t.mute),
      WoTab.all => (SvcIcons.list, t.mute),
    };
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: t.surf,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: t.line),
        boxShadow: const [BoxShadow(color: Color(0x0A0A0C0F), offset: Offset(0, 1), blurRadius: 2)],
      ),
      child: Row(
        children: [
          for (final (i, tab) in WoTab.values.indexed) ...[
            if (i > 0) const SizedBox(width: 4),
            Expanded(
              child: Semantics(
                selected: state.tab == tab,
                button: true,
                label: '${tab.label}, ${state.count(tab)}',
                excludeSemantics: true,
                child: BmsPressable(
                  style: BmsPressStyle.filter, // filters keep their established press
                  key: ValueKey(tab),
                  onTap: () => onTap(tab),
                  borderRadius: BorderRadius.circular(16),
                  child: Container(
                    constraints: const BoxConstraints(minHeight: 58),
                    padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
                    decoration: BoxDecoration(
                      color: state.tab == tab ? t.acc : Colors.transparent,
                      borderRadius: BorderRadius.circular(16),
                      boxShadow: state.tab == tab
                          ? const [BoxShadow(color: Color(0x404A6A00), offset: Offset(0, 2), blurRadius: 8)]
                          : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            BmsIcon(iconOf(tab).$1, size: 14, color: state.tab == tab ? t.onAcc : iconOf(tab).$2),
                            const SizedBox(width: 4),
                            Text(
                              '${state.count(tab)}',
                              style: SvcText.h1(18, state.tab == tab ? t.onAcc : t.text).copyWith(height: 1),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          tab.label,
                          style: SvcText.s(11, color: state.tab == tab ? t.onAcc : t.mute, weight: FontWeight.w600),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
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

class _SubChips extends StatelessWidget {
  const _SubChips({required this.state, required this.onTap});
  final WorkOrdersState state;
  final ValueChanged<String?> onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final counts = state.groups;
    final chips = <(String?, String, Color, int)>[
      (null, 'All open', t.mute, state.count(WoTab.open)),
      ('Unassigned', 'Unassigned', t.bad, counts['Unassigned']!),
      ('Assigned', 'Assigned', t.info, counts['Assigned']!),
      ('Repairing', 'Repairing', t.accText, counts['Repairing']!),
      ('Escalated', 'Escalated', t.warn, counts['Escalated']!),
    ];
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      clipBehavior: Clip.none,
      child: Row(
        children: [
          for (final (i, (key, label, dot, n)) in chips.indexed) ...[
            if (i > 0) const SizedBox(width: 8),
            _SubChip(label: label, dot: dot, count: n, selected: state.group == key, onTap: () => onTap(key)),
          ],
        ],
      ),
    );
  }
}

class _SubChip extends StatelessWidget {
  const _SubChip({
    required this.label,
    required this.dot,
    required this.count,
    required this.selected,
    required this.onTap,
  });
  final String label;
  final Color dot;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Semantics(
      selected: selected,
      button: true,
      child: BmsPressable(
        onTap: onTap,
        borderRadius: BorderRadius.circular(999),
        decoration: BoxDecoration(
          color: selected ? t.acc : t.surf,
          border: Border.fromBorderSide(BorderSide(color: selected ? t.acc : t.line)),
        ),
        child: SizedBox(
          height: 38,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SvcSwatch(color: selected ? t.onAcc : dot),
                const SizedBox(width: 6),
                Text(
                  label,
                  style: SvcText.s(13, color: selected ? t.onAcc : t.text, weight: FontWeight.w600),
                ),
                const SizedBox(width: 6),
                Text(
                  '$count',
                  style: SvcText.s(12, color: selected ? t.onAcc : t.mute, weight: FontWeight.w800),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
