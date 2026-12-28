import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:flutter/material.dart';

import 'motion.dart';
import 'sm_tokens.dart';

/// Role names as the redesign writes them (brief §1: people always appear
/// with their role).
abstract final class SmRoles {
  static const stationManager = 'Station manager';
  static const serviceManager = 'Service manager';
  static const engineer = 'Engineer';
  static const rider = 'Rider';

  static String of(UserRole r) => switch (r) {
    UserRole.stationManager => stationManager,
    UserRole.serviceManager => serviceManager,
    UserRole.serviceEngineer => engineer,
    UserRole.rider => rider,
    UserRole.inventoryManager => 'Inventory manager',
    UserRole.superAdmin => 'Admin',
  };

  /// "Vikram (Service manager)" — first name plus role.
  static String withRole(String name, String role) => '${firstName(name)} ($role)';

  static String firstName(String name) => name.trim().split(RegExp(r'\s+')).first;

  /// "Riya Nair" → "RN"; "Vikram" → "VI".
  static String initials(String name) {
    final parts = name.trim().split(RegExp(r'\s+')).where((p) => p.isNotEmpty).toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) return parts.first.substring(0, parts.first.length.clamp(1, 2)).toUpperCase();
    return (parts.first[0] + parts.last[0]).toUpperCase();
  }
}

/// The five steps of a fault's life (brief §2.3).
enum WoStep {
  reported('Reported'),
  assigned('Assigned'),
  repairing('Repairing'),
  verify('Verify'),
  confirm('Confirm')
  ;

  const WoStep(this.label);
  final String label;
}

/// Where a fault is on the Reported → … → Confirm track.
class WoProgress {
  const WoProgress(this.current, {this.escalated = false, this.cancelled = false});

  /// Index of the step in progress (0–4); 5 when every step is done.
  final int current;
  final bool escalated;
  final bool cancelled;

  bool get done => current >= WoStep.values.length;
  WoStep? get step => done ? null : WoStep.values[current];

  /// From the work order (or the issue while no work order exists yet).
  factory WoProgress.of({WorkOrder? workOrder, Issue? issue}) {
    final wo = workOrder;
    if (wo == null) {
      return switch (issue?.status) {
        IssueStatus.returned => const WoProgress(1, cancelled: true),
        IssueStatus.converted => const WoProgress(2),
        _ => const WoProgress(1),
      };
    }
    return switch (wo.status) {
      WorkOrderStatus.unassigned => const WoProgress(1),
      WorkOrderStatus.assigned ||
      WorkOrderStatus.accepted ||
      WorkOrderStatus.enRoute ||
      WorkOrderStatus.onSite ||
      WorkOrderStatus.repairing ||
      WorkOrderStatus.onHold ||
      WorkOrderStatus.reopened => const WoProgress(2),
      WorkOrderStatus.escalated => const WoProgress(2, escalated: true),
      WorkOrderStatus.resolved => const WoProgress(3),
      WorkOrderStatus.closed => const WoProgress(4),
      WorkOrderStatus.confirmed => const WoProgress(5),
      WorkOrderStatus.cancelled => const WoProgress(5, cancelled: true),
    };
  }

  /// "Repairing · step 3 of 5".
  String get semantics => done ? 'All 5 steps done' : '${step!.label}, step ${current + 1} of 5';
}

/// 5-segment work-order progress bar (brief §2.3): done segments green, the
/// current one blue (red if escalated), the rest grey. [labels] adds the
/// step names underneath.
class SmWoProgressBar extends StatelessWidget {
  const SmWoProgressBar({super.key, required this.progress, this.labels = false, this.height = 6});
  final WoProgress progress;
  final bool labels;
  final double height;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final sm = context.sm;
    Color colorAt(int i) {
      if (i < progress.current) return sm.ready;
      if (i == progress.current && !progress.cancelled) return progress.escalated ? sm.fault : sm.charging;
      return sm.track;
    }

    return Semantics(
      label: progress.semantics,
      excludeSemantics: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 6,
        children: [
          Row(
            spacing: 3,
            children: [
              for (var i = 0; i < WoStep.values.length; i++)
                Expanded(
                  child: Container(
                    height: height,
                    decoration: BoxDecoration(color: colorAt(i), borderRadius: BorderRadius.circular(3)),
                  ),
                ),
            ],
          ),
          if (labels)
            Row(
              children: [
                for (var i = 0; i < WoStep.values.length; i++)
                  Expanded(
                    child: Text(
                      WoStep.values[i].label,
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: BmsType.caption.copyWith(
                        fontSize: 10,
                        fontWeight: i == progress.current ? FontWeight.w800 : FontWeight.w600,
                        color: i == progress.current ? colorAt(i) : t.mute,
                      ),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }
}

enum SmStepState { done, current, future }

/// One avatar in a [SmPeopleTracker].
class SmTrackerStep {
  const SmTrackerStep({
    required this.initials,
    required this.label,
    required this.state,
    this.sub,
    this.you = false,
    this.alert = false,
  });

  /// "You", "VK", "RN"…
  final String initials;

  /// Step name under the avatar ("Reported").
  final String label;

  /// Time or "Now" / "Next" / "Last".
  final String? sub;
  final SmStepState state;

  /// The Station Manager's own steps are lime.
  final bool you;

  /// Current step in red (escalated / blocked).
  final bool alert;
}

/// People tracker (brief §2.4): avatars for who acts at each step, joined by
/// a line. Done steps are filled, the current one pulses, future ones are
/// dashed. "You" is lime.
class SmPeopleTracker extends StatelessWidget {
  const SmPeopleTracker({super.key, required this.steps, this.avatar = 44, this.showSub = true});
  final List<SmTrackerStep> steps;
  final double avatar;

  /// The time / "Now" / "Next" line under each step label.
  final bool showSub;

  /// The standard You → VK → engineer → VK → You track for a work order.
  factory SmPeopleTracker.forWorkOrder({
    Key? key,
    required WoProgress progress,
    String serviceManagerInitials = 'VK',
    String? engineerInitials,
    List<String?> times = const [],
    double avatar = 44,
    bool showSub = true,
    bool roleLabels = false,
  }) {
    final people = roleLabels
        ? [('You', true), ('SVM', false), ('SE', false), ('SVM', false), ('You', true)]
        : [
            ('You', true),
            (serviceManagerInitials, false),
            (engineerInitials ?? 'EN', false),
            (serviceManagerInitials, false),
            ('You', true),
          ];
    return SmPeopleTracker(
      key: key,
      avatar: avatar,
      showSub: showSub,
      steps: [
        for (var i = 0; i < 5; i++)
          SmTrackerStep(
            initials: people[i].$1,
            you: people[i].$2,
            label: WoStep.values[i].label,
            state: i < progress.current
                ? SmStepState.done
                : i == progress.current
                ? SmStepState.current
                : SmStepState.future,
            alert: i == progress.current && progress.escalated,
            sub: i < times.length && times[i] != null
                ? times[i]
                : i == progress.current
                ? 'Now'
                : i == progress.current + 1
                ? 'Next'
                : i == 4 && i > progress.current
                ? 'Last'
                : null,
          ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final sm = context.sm;
    final n = steps.length;
    final doneUpTo = steps.lastIndexWhere((s) => s.state != SmStepState.future);
    return Semantics(
      label: [
        for (final s in steps)
          '${s.label}: ${s.initials}${s.state == SmStepState.current
              ? ', now'
              : s.state == SmStepState.done
              ? ', done'
              : ''}',
      ].join('. '),
      excludeSemantics: true,
      child: LayoutBuilder(
        builder: (_, c) {
          final cell = c.maxWidth / n;
          final lineTop = avatar / 2 - 1.5;
          return Stack(
            children: [
              Positioned(
                left: cell / 2,
                right: cell / 2,
                top: lineTop,
                child: Container(
                  height: 3,
                  decoration: BoxDecoration(color: sm.track, borderRadius: BorderRadius.circular(2)),
                ),
              ),
              if (doneUpTo > 0)
                Positioned(
                  left: cell / 2,
                  width: cell * doneUpTo,
                  top: lineTop,
                  child: Container(
                    height: 3,
                    decoration: BoxDecoration(color: sm.ready, borderRadius: BorderRadius.circular(2)),
                  ),
                ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  for (final s in steps)
                    Expanded(
                      child: _Step(step: s, size: avatar, showSub: showSub),
                    ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.step, required this.size, this.showSub = true});
  final SmTrackerStep step;
  final double size;
  final bool showSub;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final sm = context.sm;
    final s = step;
    final current = s.state == SmStepState.current;
    final future = s.state == SmStepState.future;
    final accent = s.alert ? sm.fault : sm.charging;
    final Color bg;
    final Color fg;
    if (future) {
      bg = t.surf;
      fg = s.you ? sm.linkText : t.mute;
    } else if (current) {
      bg = s.you ? t.acc : accent;
      fg = s.you ? t.onAcc : const Color(0xFFFFFFFF);
    } else {
      bg = s.you ? t.acc : sm.track;
      fg = s.you ? t.onAcc : t.text;
    }
    Widget avatar = Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: bg,
        shape: BoxShape.circle,
        border: future ? null : Border.all(color: t.surf, width: 3),
      ),
      child: Text(
        s.initials,
        style: BmsType.caption.copyWith(color: fg, fontSize: 13, fontWeight: s.you ? FontWeight.w800 : FontWeight.w700),
      ),
    );
    if (future) {
      avatar = CustomPaint(
        foregroundPainter: _DashedCircle(s.you ? sm.linkText : t.line2),
        child: avatar,
      );
    }
    if (current) avatar = Pulse(color: accent.withValues(alpha: 0.5), child: avatar);
    final labelColor = current ? (s.you ? sm.linkText : accent) : (future ? (s.you ? sm.linkText : t.mute) : t.text);
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 5,
      children: [
        avatar,
        Text(
          s.label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: BmsType.caption.copyWith(color: labelColor, fontSize: 11, fontWeight: FontWeight.w700),
        ),
        if (showSub && s.sub != null)
          Text(
            s.sub!,
            maxLines: 1,
            style: BmsType.caption.copyWith(
              color: s.state == SmStepState.done ? sm.linkText : t.mute,
              fontSize: 11,
            ),
          ),
      ],
    );
  }
}

class _DashedCircle extends CustomPainter {
  _DashedCircle(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 2;
    final r = size.shortestSide / 2 - 1;
    const n = 16;
    for (var i = 0; i < n; i++) {
      final a = i * 2 * 3.141592653589793 / n;
      canvas.drawArc(Rect.fromCircle(center: size.center(Offset.zero), radius: r), a, 3.14159 / n, false, p);
    }
  }

  @override
  bool shouldRepaint(_DashedCircle old) => old.color != color;
}

/// One entry in a [SmPeopleKey].
class SmPerson {
  const SmPerson({required this.initials, required this.name, required this.role, this.highlight = false});
  final String initials;
  final String name;
  final String role;

  /// Drawn in the "current" blue (e.g. the engineer on the job).
  final bool highlight;
}

/// Key under a tracker: "VK Vikram · Service manager   RN Riya · Engineer".
class SmPeopleKey extends StatelessWidget {
  const SmPeopleKey({super.key, required this.people});
  final List<SmPerson> people;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final sm = context.sm;
    return Wrap(
      spacing: 14,
      runSpacing: 6,
      children: [
        for (final p in people)
          Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 6,
            children: [
              Container(
                width: 22,
                height: 22,
                alignment: Alignment.center,
                decoration: BoxDecoration(color: p.highlight ? sm.charging : sm.track, shape: BoxShape.circle),
                child: Text(
                  p.initials,
                  style: BmsType.caption.copyWith(
                    color: p.highlight ? const Color(0xFFFFFFFF) : t.text,
                    fontSize: 9,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              Text.rich(
                TextSpan(
                  children: [
                    TextSpan(
                      text: SmRoles.firstName(p.name),
                      style: TextStyle(color: t.text, fontWeight: FontWeight.w700),
                    ),
                    TextSpan(text: ' · ${p.role}'),
                  ],
                ),
                style: BmsType.caption.copyWith(color: t.mute, fontSize: 11),
              ),
            ],
          ),
      ],
    );
  }
}
