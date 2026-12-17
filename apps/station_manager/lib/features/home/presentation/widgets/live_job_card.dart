import 'dart:async';

import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/icons.dart';
import '../../../../core/ui/sm_controls.dart';
import '../../../../core/ui/sm_people.dart';
import '../../../../core/ui/sm_states.dart';

/// The live job on Home: status tag, WO number, station and bay, who is
/// working on it (tracker + key) and the latest thing that happened.
class LiveJobCard extends StatelessWidget {
  const LiveJobCard({super.key, required this.workOrder, required this.serviceManagerName, this.myName});
  final WorkOrder workOrder;
  final String serviceManagerName;

  /// The signed-in Station Manager (to give their events a role).
  final String? myName;

  static (String, BmsTone) chip(WorkOrder w) => switch (w.status) {
    WorkOrderStatus.unassigned => ('New', BmsTone.info),
    WorkOrderStatus.repairing || WorkOrderStatus.onHold => (w.status.label, BmsTone.warn),
    WorkOrderStatus.resolved || WorkOrderStatus.closed || WorkOrderStatus.confirmed => (w.status.label, BmsTone.ok),
    WorkOrderStatus.reopened || WorkOrderStatus.escalated => (w.status.label, BmsTone.bad),
    WorkOrderStatus.cancelled => (w.status.label, BmsTone.mute),
    _ => (w.status.label, BmsTone.info),
  };

  /// "Station1 · Bay 4" (or the asset label when it isn't a bay).
  static String where(WorkOrder w) {
    final a = w.asset;
    return a.kind == AssetKind.bay && a.bayNumber != null
        ? '${a.stationName} · Bay ${a.bayNumber}'
        : a.kind == AssetKind.station
        ? a.stationName
        : '${a.stationName} · ${a.shortLabel}';
  }

  String? _roleOf(String? actor) {
    if (actor == null) return null;
    final f = SmRoles.firstName(actor).toLowerCase();
    if (f == SmRoles.firstName(serviceManagerName).toLowerCase()) return SmRoles.serviceManager;
    final eng = workOrder.assigneeName;
    if (eng != null && f == SmRoles.firstName(eng).toLowerCase()) return SmRoles.engineer;
    if (myName != null && f == SmRoles.firstName(myName!).toLowerCase()) return SmRoles.stationManager;
    return null;
  }

  /// (bold, rest) for the strip under the tracker. A door opening is always
  /// the engineer's, on site (brief §4): "Riya (Engineer) opened Bay 4".
  (String, String)? _latest() {
    final w = workOrder;
    final events = [...w.events]..sort((a, b) => b.at.compareTo(a.at));
    final eng = w.assigneeName;
    if (w.doorOpened && eng != null) {
      final door = events.where((e) => e.title.toLowerCase().contains('door opened')).firstOrNull;
      final what = w.asset.bayNumber != null ? 'Bay ${w.asset.bayNumber}' : w.asset.shortLabel;
      final at = door?.at ?? events.firstOrNull?.at;
      return (
        '${SmRoles.withRole(eng, SmRoles.engineer)} opened $what',
        ' on site${at == null ? '' : ' · ${BmsFormat.hm(at)}'}',
      );
    }
    final e = events.firstOrNull;
    if (e == null) return null;
    final role = _roleOf(e.actorName);
    final who = e.actorName == null ? '' : ' · ${role == null ? e.actorName! : SmRoles.withRole(e.actorName!, role)}';
    return (e.title, '$who · ${BmsFormat.hm(e.at)}');
  }

  List<String?> _times() {
    final w = workOrder;
    DateTime? at(WorkOrderStatus s) => w.events.where((e) => e.status == s).firstOrNull?.at;
    final assigned = at(WorkOrderStatus.assigned);
    return [BmsFormat.hm(w.createdAt), if (assigned != null) BmsFormat.hm(assigned)];
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final w = workOrder;
    final (label, tone) = chip(w);
    final progress = WoProgress.of(workOrder: w);
    final eng = w.assigneeName;
    final latest = _latest();
    return SmCard(
      padding: const EdgeInsets.all(14),
      onTap: () => unawaited(context.push(Routes.workOrder(w.id))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Row(
            spacing: 8,
            children: [
              SmTag(
                label: label,
                tone: tone,
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                radius: 8,
              ),
              Expanded(
                child: Text(
                  '${w.id} · ${where(w)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: BmsType.caption.copyWith(color: t.mute, fontSize: 12),
                ),
              ),
            ],
          ),
          Text(
            'Who is working on your fault',
            style: BmsType.body.copyWith(color: t.text, fontSize: 15, fontWeight: FontWeight.w700),
          ),
          SmPeopleTracker.forWorkOrder(
            progress: progress,
            serviceManagerInitials: SmRoles.initials(serviceManagerName),
            engineerInitials: eng == null ? null : SmRoles.initials(eng),
            times: _times(),
            avatar: 36,
          ),
          SmPeopleKey(
            people: [
              SmPerson(
                initials: SmRoles.initials(serviceManagerName),
                name: serviceManagerName,
                role: SmRoles.serviceManager,
              ),
              if (eng != null)
                SmPerson(initials: SmRoles.initials(eng), name: eng, role: SmRoles.engineer, highlight: true),
            ],
          ),
          if (latest != null)
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
              decoration: BoxDecoration(color: t.bg, borderRadius: BorderRadius.circular(12)),
              child: Row(
                spacing: 8,
                children: [
                  BmsIcon(w.doorOpened ? SmIcons.unlock : BmsIcons.clock, size: 16, color: t.mute, strokeWidth: 2),
                  Expanded(
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: latest.$1,
                            style: TextStyle(color: t.text, fontWeight: FontWeight.w700),
                          ),
                          TextSpan(text: latest.$2),
                        ],
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: BmsType.caption.copyWith(color: t.mute, fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
