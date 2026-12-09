import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';

/// Main tabs of SM 02 Work orders.
enum WoTab {
  open('Open'),
  toVerify('To verify'),
  closed('Closed'),
  all('All')
  ;

  const WoTab(this.label);
  final String label;

  bool includes(WorkOrderStatus s) => switch (this) {
    WoTab.open => s.isOpen && s != WorkOrderStatus.resolved,
    WoTab.toVerify => s == WorkOrderStatus.resolved,
    WoTab.closed => !s.isOpen,
    WoTab.all => true,
  };
}

/// Open sub-groups (spec §5.1): Unassigned / Assigned / Repairing / Escalated.
const openGroups = ['Unassigned', 'Assigned', 'Repairing', 'Escalated'];

String groupOf(WorkOrderStatus s) => WorkOrderWorkflow.smGroup(s);

/// Sort: overdue / soonest due first for open work, newest first otherwise.
List<WorkOrder> sortForList(Iterable<WorkOrder> items) {
  final list = items.toList();
  list.sort((a, b) {
    if (a.status.isOpen && b.status.isOpen) return a.dueAt.compareTo(b.dueAt);
    if (a.status.isOpen != b.status.isOpen) return a.status.isOpen ? -1 : 1;
    return b.createdAt.compareTo(a.createdAt);
  });
  return list;
}

/// Counts per open sub-group.
Map<String, int> groupCounts(Iterable<WorkOrder> items) {
  final m = {for (final g in openGroups) g: 0};
  for (final w in items.where((w) => WoTab.open.includes(w.status))) {
    final g = groupOf(w.status);
    if (m.containsKey(g)) m[g] = m[g]! + 1;
  }
  return m;
}
