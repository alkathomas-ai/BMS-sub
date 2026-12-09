import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';

import '../../../core/ui/sm_timeline.dart';

/// What the sticky bottom bar of Work order detail offers.
enum CaseAction {
  backToAlerts,
  openMessages,
  messageEngineer,
  viewBay,
  openDoor,
  confirmOrNotFixed,
  viewBayAfterConfirm,
}

/// Banner shown under the bay row.
sealed class CaseBanner {
  const CaseBanner();
}

/// A3: the Service Manager asked a question.
class QuestionBanner extends CaseBanner {
  const QuestionBanner({required this.from, required this.text, required this.at});
  final String from;
  final String text;
  final DateTime? at;
}

/// A10: the engineer needs the bay door open.
class DoorBanner extends CaseBanner {
  const DoorBanner({required this.engineer, required this.asset, required this.at});
  final String engineer;
  final String asset;
  final DateTime? at;
}

/// "Not fixed" → reopened.
class ReopenedBanner extends CaseBanner {
  const ReopenedBanner({required this.reason, required this.to});
  final String reason;
  final String to;
}

/// Engineer card copy.
class EngineerCard {
  const EngineerCard({required this.name, required this.id, required this.sub, required this.tag, required this.tone});
  final String name;
  final String? id;
  final String sub;
  final String tag;
  final BmsTone tone;
}

/// Presentation model for the issue → work-order lifecycle as the Station
/// Manager sees it (spec §3.13 / §4.2). Built from live data, so the screen
/// follows Workflow A as the Service Manager and engineer act.
class CaseView {
  CaseView({
    required this.issue,
    required this.workOrder,
    required this.messages,
    required this.alert,
    required this.serviceManager,
    required this.myUserId,
    required this.now,
  }) : assert(issue != null || workOrder != null, 'A case needs an issue or a work order');

  final Issue? issue;
  final WorkOrder? workOrder;
  final List<ChatMessage> messages;
  final Alert? alert;

  /// Service Manager's first name.
  final String serviceManager;
  final String myUserId;
  final DateTime now;

  WorkOrder? get wo => workOrder;
  AssetRef get asset => wo?.asset ?? issue!.asset;
  String get title => wo?.title ?? issue!.faultType;
  String? get engineerFirst => wo?.assigneeName?.split(' ').first;
  String get eng => engineerFirst ?? 'The engineer';
  String? get threadId => wo?.threadId ?? issue?.threadId;
  int get messageCount => messages.length;

  /// `Bay 4` / `Charger 1` (used in copy like "Return Bay 4 to service").
  String get assetShort => asset.kind == AssetKind.bay ? 'Bay ${asset.bayNumber}' : asset.shortLabel;

  bool get _doorPending =>
      wo != null && wo!.doorRequested && !wo!.doorOpened && WorkOrderWorkflow.keepsBayLocked(wo!.status);

  bool get _reopenedByMe =>
      wo?.status == WorkOrderStatus.reopened && wo!.events.any((e) => e.title.startsWith('Not fixed'));

  String get idLabel {
    if (wo != null) return '${wo!.id} · ${asset.stationName} · ${wo!.priority.label}';
    return 'Issue · ${asset.stationName} · sent ${BmsFormat.hm(issue!.createdAt)}';
  }

  /// Header chip.
  (String, BmsTone) get chip {
    final w = wo;
    if (w == null) {
      return switch (issue!.status) {
        IssueStatus.open => ('Sent', BmsTone.info),
        IssueStatus.asked => ('Needs reply', BmsTone.warn),
        IssueStatus.ready => ('Reviewing', BmsTone.info),
        IssueStatus.converted => ('Work order', BmsTone.info),
        IssueStatus.returned => ('Returned', BmsTone.mute),
      };
    }
    if (_doorPending) return ('Repairing', BmsTone.warn);
    return switch (w.status) {
      WorkOrderStatus.unassigned => ('New', BmsTone.info),
      WorkOrderStatus.repairing || WorkOrderStatus.onHold => (w.status.label, BmsTone.warn),
      WorkOrderStatus.resolved || WorkOrderStatus.closed || WorkOrderStatus.confirmed => (w.status.label, BmsTone.ok),
      WorkOrderStatus.reopened || WorkOrderStatus.escalated => (w.status.label, BmsTone.bad),
      WorkOrderStatus.cancelled => (w.status.label, BmsTone.mute),
      _ => (w.status.label, BmsTone.info),
    };
  }

  /// Hero: (icon, headline, subline, pulse).
  (String, String, String, bool) get hero {
    final w = wo;
    if (w == null) {
      final i = issue!;
      return switch (i.status) {
        IssueStatus.open => (
          BmsIcons.wo,
          'Issue sent',
          'Waiting for $serviceManager to review · ${BmsFormat.hm(i.createdAt)}',
          false,
        ),
        IssueStatus.asked => (
          BmsIcons.msg,
          'Question from $serviceManager',
          'Reply so he can create the work order',
          true,
        ),
        IssueStatus.ready => (BmsIcons.msg, 'Reply sent', '$serviceManager is creating the work order', false),
        IssueStatus.converted => (BmsIcons.wo, 'Work order created', 'Opening it…', false),
        IssueStatus.returned => (
          BmsIcons.cycle,
          'Returned by $serviceManager',
          i.returnReason ?? 'No work order needed · the bay is unlocked',
          false,
        ),
      };
    }
    if (_doorPending) return (BmsIcons.wrench, '$eng is repairing', 'Needs the bay door open', true);
    final at = asset.stationName;
    return switch (w.status) {
      WorkOrderStatus.unassigned => (
        BmsIcons.wo,
        '${w.id} created',
        '${w.priority.label} · due ${BmsFormat.hm(w.dueAt)} · finding an engineer',
        false,
      ),
      WorkOrderStatus.assigned => (BmsIcons.user, '${w.assigneeName} assigned', 'Waiting for $eng to accept', false),
      WorkOrderStatus.accepted => (
        BmsIcons.check,
        '$eng accepted',
        '${_eventTime('Accepted') ?? ''}${_eventTime('Accepted') == null ? '' : ' · '}getting ready to travel',
        false,
      ),
      WorkOrderStatus.enRoute => (
        BmsIcons.nav,
        '$eng is on the way',
        [
          if (w.etaMinutes != null) 'ETA ${w.etaMinutes} min',
          if (w.distanceKm != null) '${BmsFormat.km(w.distanceKm!)} from $at',
        ].join(' · '),
        false,
      ),
      WorkOrderStatus.onSite => (
        BmsIcons.pin,
        '$eng is at $at',
        'Arrived ${_eventTime('Arrived on site') ?? ''}'.trim(),
        false,
      ),
      WorkOrderStatus.repairing => (
        BmsIcons.wrench,
        '$eng is repairing',
        w.doorOpened ? 'Door opened · working on $assetShort' : 'Working on $assetShort',
        false,
      ),
      WorkOrderStatus.onHold => (BmsIcons.clock, '$eng paused the repair', w.holdReason ?? 'On hold', false),
      WorkOrderStatus.resolved => (
        BmsIcons.check,
        'Resolved by $eng',
        '${w.resolution?.summary ?? 'Repaired'} · $serviceManager is checking it',
        false,
      ),
      WorkOrderStatus.closed => (
        BmsIcons.shield,
        'Closed by $serviceManager',
        'Please confirm $assetShort works',
        false,
      ),
      WorkOrderStatus.confirmed => (BmsIcons.check, 'Resolution confirmed', '$assetShort is back in service', false),
      WorkOrderStatus.reopened when _reopenedByMe => (
        BmsIcons.cycle,
        'Sent back to $serviceManager',
        'You said it’s not fixed · bay stays locked',
        false,
      ),
      WorkOrderStatus.reopened => (
        BmsIcons.cycle,
        'Reopened by $serviceManager',
        w.reopenReason ?? 'Needs another visit',
        false,
      ),
      WorkOrderStatus.escalated => (
        BmsIcons.alert,
        'Escalated to the Super Admin',
        w.escalationReason ?? 'Overdue',
        false,
      ),
      WorkOrderStatus.cancelled => (BmsIcons.close, 'Work order cancelled', 'Nothing more to do', false),
    };
  }

  /// 9-segment progress index (Reported … Confirmed).
  int get progressIndex {
    final w = wo;
    if (w == null) {
      return switch (issue!.status) {
        IssueStatus.open || IssueStatus.returned => 0,
        IssueStatus.asked || IssueStatus.ready => 1,
        IssueStatus.converted => 2,
      };
    }
    return switch (w.status) {
      WorkOrderStatus.unassigned || WorkOrderStatus.cancelled => 2,
      WorkOrderStatus.assigned || WorkOrderStatus.accepted => 3,
      WorkOrderStatus.enRoute => 4,
      WorkOrderStatus.onSite || WorkOrderStatus.repairing || WorkOrderStatus.onHold || WorkOrderStatus.escalated => 5,
      WorkOrderStatus.resolved => 6,
      WorkOrderStatus.closed || WorkOrderStatus.reopened => 7,
      WorkOrderStatus.confirmed => 8,
    };
  }

  bool get reopened => wo?.status == WorkOrderStatus.reopened;

  List<CaseBanner> get banners => [
    if (wo == null && issue!.status == IssueStatus.asked && _lastQuestion != null)
      QuestionBanner(from: serviceManager, text: _lastQuestion!.text, at: _lastQuestion!.sentAt),
    if (_doorPending) DoorBanner(engineer: eng, asset: asset.shortLabel, at: _eventAt('Asked the station')),
    if (reopened && wo!.reopenReason != null) ReopenedBanner(reason: wo!.reopenReason!, to: serviceManager),
  ];

  ChatMessage? get _lastQuestion {
    for (final m in messages.reversed) {
      if (m.kind == MessageKind.user && m.senderId != myUserId) return m;
    }
    return null;
  }

  /// Engineer card (hidden until someone is assigned).
  EngineerCard? get engineer {
    final w = wo;
    if (w == null || w.assigneeName == null || w.status == WorkOrderStatus.unassigned) return null;
    final fixed = w.resolution == null ? null : 'Fixed in ${w.resolution!.minutes} min';
    final (sub, tag, tone) = _doorPending
        ? ('Working on $assetShort', 'Repairing', BmsTone.warn)
        : switch (w.status) {
            WorkOrderStatus.assigned => (
              'Assigned ${_eventTime('Assigned') ?? ''} · not accepted yet',
              'Assigned',
              BmsTone.info,
            ),
            WorkOrderStatus.accepted => ('Accepted ${_eventTime('Accepted') ?? ''}'.trim(), 'Accepted', BmsTone.info),
            WorkOrderStatus.enRoute => (
              [
                if (w.distanceKm != null) '${BmsFormat.km(w.distanceKm!)} away',
                if (w.etaMinutes != null) 'ETA ${w.etaMinutes} min',
              ].join(' · '),
              'En route',
              BmsTone.info,
            ),
            WorkOrderStatus.onSite => (
              'At ${asset.stationName} since ${_eventTime('Arrived on site') ?? ''}'.trim(),
              'On site',
              BmsTone.info,
            ),
            WorkOrderStatus.repairing => ('Working on $assetShort', 'Repairing', BmsTone.warn),
            WorkOrderStatus.onHold => ('On hold · ${w.holdReason ?? ''}', 'On hold', BmsTone.warn),
            WorkOrderStatus.resolved => (fixed ?? 'Resolved', 'Resolved', BmsTone.ok),
            WorkOrderStatus.closed || WorkOrderStatus.confirmed => (fixed ?? 'Done', 'Done', BmsTone.ok),
            WorkOrderStatus.reopened => (fixed ?? 'Reopened', 'Reopened', BmsTone.warn),
            WorkOrderStatus.escalated => ('Escalated', 'Escalated', BmsTone.bad),
            WorkOrderStatus.unassigned || WorkOrderStatus.cancelled => ('', w.status.label, BmsTone.mute),
          };
    return EngineerCard(name: w.assigneeName!, id: w.assigneeId, sub: sub, tag: tag, tone: tone);
  }

  /// Bay row subline and whether the tile uses the ok tone.
  (String, bool) get assetRow {
    final pack = asset.packId ?? issue?.asset.packId;
    final s = wo?.status;
    final state = switch (s) {
      WorkOrderStatus.closed => ('closed · still locked until you confirm', false),
      WorkOrderStatus.confirmed => ('fixed · back in service', true),
      WorkOrderStatus.cancelled => ('work order cancelled', true),
      _ when wo == null && issue!.status == IssueStatus.returned => ('unlocked', true),
      _ => ('locked for riders', false),
    };
    return (pack == null ? state.$1 : '$pack · ${state.$1}', state.$2);
  }

  CaseAction get action {
    final w = wo;
    if (w == null) {
      return issue!.status == IssueStatus.ready ? CaseAction.openMessages : CaseAction.backToAlerts;
    }
    if (_doorPending) return CaseAction.openDoor;
    return switch (w.status) {
      WorkOrderStatus.unassigned ||
      WorkOrderStatus.resolved ||
      WorkOrderStatus.onHold ||
      WorkOrderStatus.escalated => CaseAction.openMessages,
      WorkOrderStatus.assigned || WorkOrderStatus.accepted => CaseAction.messageEngineer,
      WorkOrderStatus.enRoute || WorkOrderStatus.onSite || WorkOrderStatus.repairing => CaseAction.viewBay,
      WorkOrderStatus.closed => CaseAction.confirmOrNotFixed,
      WorkOrderStatus.confirmed => CaseAction.viewBayAfterConfirm,
      WorkOrderStatus.reopened || WorkOrderStatus.cancelled => CaseAction.backToAlerts,
    };
  }

  /// Whether this user may confirm / report not fixed right now.
  bool get canConfirm =>
      wo != null && WorkOrderWorkflow.can(wo!, WorkOrderAction.confirmResolution, UserRole.stationManager);
  bool get canReportNotFixed =>
      wo != null && WorkOrderWorkflow.can(wo!, WorkOrderAction.reportNotFixed, UserRole.stationManager);

  DateTime? _eventAt(String prefix) {
    for (final e in (wo?.events ?? const <WorkOrderEvent>[]).reversed) {
      if (e.title.startsWith(prefix)) return e.at;
    }
    return null;
  }

  String? _eventTime(String prefix) {
    final at = _eventAt(prefix);
    return at == null ? null : BmsFormat.hm(at);
  }

  /// Timeline, newest first.
  List<SmTimelineItem> get timeline {
    final rows = <(DateTime, SmTimelineItem)>[];
    void add(DateTime at, String title, String sub, String icon, BmsTone tone) =>
        rows.add((at, SmTimelineItem(title: title, subtitle: sub, icon: icon, tone: tone)));
    String hm(DateTime t) => BmsFormat.hm(t);
    String first(String? name) => (name ?? '').split(' ').first;

    final a = alert;
    if (a != null) {
      add(
        a.raisedAt,
        'Controller alert${a.detail == null ? ' · ${a.title}' : ' · ${a.detail}'}',
        [hm(a.raisedAt), ?a.code].join(' · '),
        BmsIcons.temp,
        BmsTone.bad,
      );
    }
    final i = issue;
    if (i != null) {
      add(
        i.createdAt,
        'You reported it · ${asset.kind == AssetKind.charger ? 'charger' : 'bay'} locked',
        [hm(i.createdAt), if (i.photos.isNotEmpty) 'photo attached'].join(' · '),
        BmsIcons.lock,
        BmsTone.warn,
      );
      for (final m in messages) {
        if (m.kind != MessageKind.user || m.text.isEmpty) continue;
        final converted = wo?.createdAt;
        if (converted != null && m.sentAt.isAfter(converted)) continue;
        if (m.senderId == myUserId) {
          if (!m.sentAt.isAfter(i.createdAt)) continue;
          add(
            m.sentAt,
            'You replied: “${_short(m.text)}”',
            [hm(m.sentAt), if (m.photo != null) 'photo'].join(' · '),
            BmsIcons.msg,
            BmsTone.info,
          );
        } else {
          add(
            m.sentAt,
            '${m.senderName ?? serviceManager} asked: “${_short(m.text)}”',
            hm(m.sentAt),
            BmsIcons.msg,
            BmsTone.info,
          );
        }
      }
      if (i.status == IssueStatus.returned) {
        add(now, 'Returned by $serviceManager', i.returnReason ?? '', BmsIcons.cycle, BmsTone.mute);
      }
    }
    final w = wo;
    if (w != null) {
      for (final e in w.events) {
        final t = e.title;
        final by = first(e.actorName);
        if (t.startsWith('Reported by') || t.startsWith('Door opened by')) {
          if (i == null && t.startsWith('Reported by')) add(e.at, t, hm(e.at), BmsIcons.lock, BmsTone.warn);
        } else if (t.startsWith('Work order created') || t.startsWith('Created')) {
          add(
            e.at,
            '${w.id} created · ${w.priority.label}',
            '${hm(e.at)} · due ${hm(w.dueAt)} · $by',
            BmsIcons.wo,
            BmsTone.info,
          );
        } else if (t.startsWith('Assigned to') || t.startsWith('Reassigned to')) {
          add(e.at, t, '${hm(e.at)} · $by', BmsIcons.user, BmsTone.info);
        } else if (t == 'Accepted') {
          add(e.at, '$by accepted', hm(e.at), BmsIcons.check, BmsTone.info);
        } else if (t == 'On the way') {
          final eta = e.detail?.split(' · ').first;
          add(e.at, '$by on the way${eta == null ? '' : ' · $eta'}', hm(e.at), BmsIcons.nav, BmsTone.info);
        } else if (t == 'Arrived on site') {
          add(e.at, '$by arrived at ${asset.stationName}', hm(e.at), BmsIcons.pin, BmsTone.info);
        } else if (t.startsWith('Asked the station')) {
          final opened = w.doorOpened;
          add(
            e.at,
            '$by asked you to open the door${opened ? ' · opened' : ''}',
            opened ? '${hm(e.at)} · command acknowledged' : hm(e.at),
            BmsIcons.latch,
            opened ? BmsTone.ok : BmsTone.warn,
          );
        } else if (t == 'Repair started' || t == 'Repair resumed') {
          add(e.at, t, '${hm(e.at)} · $by', BmsIcons.wrench, BmsTone.info);
        } else if (t == 'Marked resolved') {
          final r = w.resolution;
          add(
            e.at,
            'Resolved · ${(e.detail ?? r?.summary ?? 'fixed').toLowerCase()}',
            [hm(e.at), ...?r?.parts, if ((r?.photoCount ?? 0) > 0) '${r!.photoCount} photos'].join(' · '),
            BmsIcons.wrench,
            BmsTone.ok,
          );
        } else if (t == 'Verified and closed') {
          final n = w.resolution?.safetyChecksPassed.length ?? 0;
          add(
            e.at,
            n > 0 ? 'Closed after $n safety checks' : 'Closed',
            '${hm(e.at)} · $by',
            BmsIcons.shield,
            BmsTone.ok,
          );
        } else if (t.startsWith('Confirmed by')) {
          add(e.at, 'You confirmed the fix', hm(e.at), BmsIcons.check, BmsTone.ok);
        } else if (t.startsWith('Not fixed')) {
          add(
            e.at,
            'You reported it’s not fixed · reopened',
            [hm(e.at), ?e.detail].join(' · '),
            BmsIcons.cycle,
            BmsTone.bad,
          );
        } else if (t == 'Reopened') {
          add(e.at, 'Reopened by $by', [hm(e.at), ?e.detail].join(' · '), BmsIcons.cycle, BmsTone.warn);
        } else if (t.startsWith('On hold')) {
          add(e.at, t, [hm(e.at), ?e.detail].join(' · '), BmsIcons.clock, BmsTone.warn);
        } else if (t.startsWith('Escalated')) {
          add(e.at, t, [hm(e.at), ?e.detail].join(' · '), BmsIcons.alert, BmsTone.bad);
        } else {
          add(e.at, t, [hm(e.at), ?e.detail].join(' · '), BmsIcons.dots, BmsTone.info);
        }
      }
    }
    rows.sort((x, y) => y.$1.compareTo(x.$1));
    return [for (final r in rows) r.$2];
  }

  static String _short(String s) => s.length <= 40 ? s.replaceAll(RegExp(r'[.]$'), '') : '${s.substring(0, 38)}…';
}
