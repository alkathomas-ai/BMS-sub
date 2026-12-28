import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';

import '../../../core/icons.dart';

/// Filters on the station's Activity tab.
enum ActivityFilter {
  all('All'),
  swaps('Swaps'),
  faults('Faults'),
  commands('Commands')
  ;

  const ActivityFilter(this.label);
  final String label;
}

/// One line on the station's Activity timeline.
class ActivityEvent {
  const ActivityEvent({
    required this.kind,
    required this.title,
    required this.subtitle,
    required this.icon,
    required this.tone,
    required this.at,
  });

  final ActivityFilter kind;
  final String title;
  final String subtitle;
  final String icon;
  final BmsTone tone;
  final DateTime at;

  /// Swaps, raised alerts and commands sent from this device, newest first.
  static List<ActivityEvent> build({
    required List<SwapRecord> swaps,
    required List<Alert> alerts,
    required List<DeviceCommand> commands,
    ActivityFilter filter = ActivityFilter.all,
    int limit = 40,
  }) {
    final all = <ActivityEvent>[
      for (final s in swaps)
        ActivityEvent(
          kind: ActivityFilter.swaps,
          title: switch (s.status) {
            SwapStatus.completed => 'Swap completed${_at(s.bayLabel)}',
            SwapStatus.rejected => 'Swap rejected${s.reason == null ? '' : ' · ${s.reason}'}',
            SwapStatus.interrupted => 'Swap interrupted${_at(s.bayLabel)}',
          },
          subtitle: [
            BmsFormat.hm(s.at),
            s.vehicle,
            if (s.status == SwapStatus.completed && s.amount > 0) '₹${s.amount}',
          ].join(' · '),
          icon: s.status == SwapStatus.completed ? SmIcons.refresh : BmsIcons.close,
          tone: switch (s.status) {
            SwapStatus.completed => BmsTone.ok,
            SwapStatus.rejected => BmsTone.warn,
            SwapStatus.interrupted => BmsTone.bad,
          },
          at: s.at,
        ),
      for (final a in alerts)
        ActivityEvent(
          kind: ActivityFilter.faults,
          title: '${a.code == null ? '' : '${a.code} '}${a.title}${a.location.isEmpty ? '' : ' · ${a.location}'}',
          subtitle: [BmsFormat.hm(a.raisedAt), if (a.workOrderId != null) '${a.workOrderId} raised'].join(' · '),
          icon: a.title.toLowerCase().contains('temp') ? SmIcons.thermometer : SmIcons.alertTriangle,
          tone: a.severity == AlertSeverity.critical ? BmsTone.bad : BmsTone.warn,
          at: a.raisedAt,
        ),
      for (final c in commands)
        ActivityEvent(
          kind: ActivityFilter.commands,
          title:
              '${c.type.label}${c.cabinetId == null ? '' : ' · ${c.cabinetId}${c.bayNumber == null ? '' : ' Bay ${c.bayNumber}'}'}',
          subtitle: [
            BmsFormat.hm(c.issuedAt),
            'by you',
            switch (c.status) {
              CommandStatus.pending => 'sending',
              CommandStatus.acknowledged => 'acknowledged',
              CommandStatus.failed => c.error ?? 'failed',
            },
          ].join(' · '),
          icon: SmIcons.unlock,
          tone: c.status == CommandStatus.failed ? BmsTone.bad : BmsTone.info,
          at: c.issuedAt,
        ),
    ]..sort((a, b) => b.at.compareTo(a.at));
    return [
      for (final e in all)
        if (filter == ActivityFilter.all || e.kind == filter) e,
    ].take(limit).toList();
  }

  static String _at(String? bay) => bay == null || bay.isEmpty ? '' : ' · $bay';
}
