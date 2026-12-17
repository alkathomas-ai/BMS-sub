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
import '../../../../core/tone.dart';
import '../../../../core/ui_feedback.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../work_orders/presentation/pages/work_order_detail_page.dart' show callOrMessage, copyDirections;
import '../cubit/job_detail_cubit.dart';
import '../widgets/se_progress.dart';
import 'my_jobs_page.dart' show askDeclineReason;

/// SE 02 Job detail.
class JobDetailPage extends StatelessWidget {
  const JobDetailPage({super.key, required this.workOrderId});
  final String workOrderId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => JobDetailCubit(workOrderId, di<WorkOrderRepository>(), di<StationRepository>()),
    child: const FeedbackListener<JobDetailCubit, JobDetailState>(child: _JobView()),
  );
}

/// Station host contacts (not modelled by the backend yet).
const _siteContacts = {'station1': ('Rahul (station host)', '98470 55120')};

class _JobView extends StatelessWidget {
  const _JobView();

  void _back(BuildContext context) => context.canPop() ? context.pop() : context.go(Routes.seJobs);

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<JobDetailCubit, JobDetailState>(
      builder: (context, s) {
        final c = context.read<JobDetailCubit>();
        final wo = s.workOrder;
        if (s.status != LoadStatus.ready || wo == null || !s.found) {
          return SvcStatusPage(status: s.status, error: s.error, onRetry: c.retry, notFound: !s.found);
        }
        final t = context.bms;
        final step = s.step;
        final isNew = wo.status == WorkOrderStatus.assigned;
        final bay = s.bay;
        final contact = _siteContacts[wo.asset.stationId];
        final km = wo.distanceKm != null && wo.distanceKm! > 0 ? wo.distanceKm! : 1.2;
        final eta = wo.etaMinutes ?? (km * 5).clamp(3, 45).round();
        return SvcScreen(
          bottomBar: _BottomBar(state: s),
          children: [
            SvcHeaderRow(
              onBack: () => _back(context),
              title: Text(
                wo.id,
                style: SvcText.s(14, color: t.mute, weight: FontWeight.w600),
              ),
              trailing: [
                SvcStatusChip(
                  label: seLabel(wo.status),
                  tone: isNew ? BmsTone.bad : statusTone(wo.status),
                  header: true,
                ),
                PriorityChip(priority: wo.priority),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Semantics(header: true, child: Text(wo.title, style: SvcText.h1(26, t.text))),
                const SizedBox(height: 12),
                SeProgress(step: step),
              ],
            ),
            if (wo.status == WorkOrderStatus.reopened && wo.reopenReason != null)
              SvcStatusStrip(
                title: 'Reopened by Vikram',
                subtitle: '“${wo.reopenReason}”',
                icon: BmsIcons.cycle,
                tone: BmsTone.warn,
              ),
            BmsCard(
              radius: 24,
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  const _JobMap(),
                  Padding(
                    padding: const EdgeInsets.all(14),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                s.station == null ? wo.asset.stationName : '${s.station!.name} · ${s.station!.area}',
                                style: SvcText.strong(15, t.text),
                              ),
                              Text(
                                step >= 3 ? 'On site' : '${BmsFormat.km(km)} · ETA $eta min',
                                style: SvcText.s(12, color: t.mute),
                              ),
                            ],
                          ),
                        ),
                        SvcSoftButton(
                          label: 'Navigate',
                          icon: BmsIcons.nav,
                          onPressed: () => copyDirections(
                            context,
                            s.station == null ? wo.asset.stationName : '${s.station!.name}, ${s.station!.area}',
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            if (bay?.pack != null)
              Row(
                children: [
                  Expanded(
                    child: _Reading(
                      value: BmsFormat.celsius(bay!.pack!.tempC),
                      label: 'Max cell temp',
                      bad: bay.pack!.tempC >= 45,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _Reading(value: BmsFormat.percent(bay.pack!.soc), label: 'SOC'),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: _Reading(value: bay.pack!.id, label: 'Pack'),
                  ),
                ],
              ),
            BmsCard(
              radius: 20,
              child: Column(
                children: [
                  SvcKvRow(
                    divider: false,
                    label: 'Asset',
                    value: [
                      wo.asset.shortLabel,
                      if (bay?.pack != null) '${bay!.pack!.id} ${bay.pack!.make}',
                    ].join(' · '),
                  ),
                  SvcKvRow(
                    label: 'Reported',
                    value: '${wo.events.firstOrNull?.actorName ?? 'Vikram'} · ${BmsFormat.hm(wo.createdAt)}',
                  ),
                  if (wo.description != null) SvcKvRow(label: 'Note', value: '“${wo.description}”'),
                  if (contact != null)
                    BmsPressable(
                      pressedScale: 0.98,
                      onTap: () => callOrMessage(context, contact.$2),
                      child: Container(
                        padding: const EdgeInsets.only(top: 12),
                        decoration: BoxDecoration(
                          border: Border(top: BorderSide(color: t.line)),
                        ),
                        child: Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Site contact', style: SvcText.s(12, color: t.mute)),
                                  Text('${contact.$1} · ${contact.$2}', style: SvcText.strong(14, t.text)),
                                ],
                              ),
                            ),
                            BmsIconTile(
                              icon: BmsIcons.phone,
                              size: 44,
                              radius: 14,
                              background: t.chip,
                              foreground: t.accText,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            if (wo.asset.kind == AssetKind.bay && wo.status.isOpen)
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(color: t.warnBg, borderRadius: BorderRadius.circular(18)),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    BmsIcon(BmsIcons.lock, size: 18, color: t.warn),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'Bay ${wo.asset.bayNumber} is locked out. Riders can’t use it until your manager closes this '
                        'work order.',
                        style: SvcText.s(13, color: t.text, height: 1.4),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        );
      },
    );
  }
}

class _JobMap extends StatelessWidget {
  const _JobMap();

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return SvcMap(
      radius: 0,
      roads: const [
        MapLine([Offset(-10, 110), Offset(120, 70), Offset(360, 90)], 10),
        MapLine([Offset(90, -10), Offset(130, 160)], 8),
        MapLine([Offset(220, -10), Offset(250, 160)], 6),
        MapLine([Offset(-10, 30), Offset(360, 40)], 5),
      ],
      route: const [Offset(60, 125), Offset(116, 78), Offset(240, 86), Offset(262, 60)],
      children: [
        MapPin(
          at: const Offset(60, 125),
          size: const Size(20, 20),
          child: Container(
            decoration: BoxDecoration(
              color: t.info,
              shape: BoxShape.circle,
              border: Border.all(color: t.surf, width: 3),
            ),
          ),
        ),
        MapPin(
          at: const Offset(262, 60),
          size: const Size(24, 24),
          child: Container(
            decoration: BoxDecoration(
              color: t.acc,
              shape: BoxShape.circle,
              border: Border.all(color: t.onAcc, width: 2),
            ),
            child: Center(child: BmsIcon(BmsIcons.bolt, size: 12, color: t.onAcc, strokeWidth: 2.4)),
          ),
        ),
      ],
    );
  }
}

class _Reading extends StatelessWidget {
  const _Reading({required this.value, required this.label, this.bad = false});
  final String value;
  final String label;
  final bool bad;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: bad ? t.badBg : t.surf,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: bad ? t.bad : t.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: SvcText.strong(18, bad ? t.bad : t.text)),
          Text(label, style: SvcText.s(11, color: t.mute)),
        ],
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.state});
  final JobDetailState state;

  Future<void> _decline(BuildContext context) async {
    final c = context.read<JobDetailCubit>();
    final reason = await askDeclineReason(context);
    if (reason == null) return;
    final ok = await c.decline(reason);
    if (ok != null && context.mounted) context.go(Routes.seJobs);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final wo = state.workOrder!;
    final c = context.read<JobDetailCubit>();
    if (state.readOnly) {
      final text = switch (wo.status) {
        WorkOrderStatus.resolved => 'Sent to Vikram to verify · read-only now',
        WorkOrderStatus.closed => 'Closed by Vikram · waiting for the station to confirm',
        WorkOrderStatus.unassigned => 'Declined · back with Vikram',
        _ => 'Closed · bay back in service',
      };
      return Text(
        text,
        textAlign: TextAlign.center,
        style: SvcText.s(13, color: t.mute, weight: FontWeight.w600),
      );
    }
    if (wo.status == WorkOrderStatus.escalated) {
      return Text(
        'Escalated to Kiran Das · wait for Vikram',
        textAlign: TextAlign.center,
        style: SvcText.s(13, color: t.mute, weight: FontWeight.w600),
      );
    }
    final step = state.step;
    final label = switch (wo.status) {
      WorkOrderStatus.assigned || WorkOrderStatus.reopened => 'Accept job',
      WorkOrderStatus.accepted => 'Start travel',
      WorkOrderStatus.enRoute => 'I’ve arrived',
      WorkOrderStatus.onSite => 'Start repair',
      _ => 'Continue repair',
    };
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        BmsButton(
          label: label,
          trailingIcon: SvcIcons.arrowRight,
          height: 54,
          radius: 16,
          loading: state.busy,
          onPressed: () async {
            final r = await c.advance();
            if (r != null && step >= 3 && context.mounted) await context.push(Routes.seRepair(wo.id));
          },
        ),
        if (state.can(WorkOrderAction.decline)) ...[
          const SizedBox(height: 8),
          BmsButton.secondary(label: 'Decline', height: 46, radius: 14, onPressed: () => _decline(context)),
        ],
      ],
    );
  }
}
