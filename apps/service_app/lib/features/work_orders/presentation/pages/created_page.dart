import 'package:bms_models/bms_models.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di.dart';
import '../../../../app/routes.dart';
import '../../../../core/format.dart';
import '../../../../core/svc_icons.dart';
import '../../../../core/ui_feedback.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../stations/presentation/cubit/stations_cubit.dart';
import '../cubit/work_order_detail_cubit.dart';

/// SM 06a Work order created.
class CreatedPage extends StatelessWidget {
  const CreatedPage({super.key, required this.workOrderId});
  final String workOrderId;

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider(
        create: (_) => WorkOrderDetailCubit(workOrderId, di<WorkOrderRepository>(), di<EngineerRepository>()),
      ),
      BlocProvider(create: (_) => StationsCubit(di<StationRepository>())),
    ],
    child: const _CreatedView(),
  );
}

class _CreatedView extends StatelessWidget {
  const _CreatedView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<WorkOrderDetailCubit, WorkOrderDetailState>(
      builder: (context, s) {
        final wo = s.workOrder;
        if (s.status != LoadStatus.ready || wo == null || !s.found) {
          return SvcStatusPage(
            status: s.status,
            error: s.error,
            onRetry: context.read<WorkOrderDetailCubit>().retry,
            notFound: !s.found,
          );
        }
        final t = context.bms;
        final bay = wo.asset.kind == AssetKind.bay ? 'Bay ${wo.asset.bayNumber}' : wo.asset.shortLabel;
        final glow = Container(
          width: 120,
          height: 120,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: RadialGradient(colors: [t.glow, t.glow.withValues(alpha: 0)]),
          ),
          alignment: Alignment.center,
          child: Container(
            width: 84,
            height: 84,
            decoration: BoxDecoration(color: t.acc, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: BmsIcon(BmsIcons.check, size: 40, color: t.onAcc, strokeWidth: 2.6),
          ),
        );
        return SvcScreen(
          gap: 18,
          children: [
            Align(
              alignment: Alignment.centerRight,
              child: BmsIconButton(
                icon: BmsIcons.close,
                semanticLabel: 'Close',
                onPressed: () => context.go(Routes.smWorkOrders),
              ),
            ),
            Column(
              children: [
                glow,
                const SizedBox(height: 12),
                Text(
                  '${wo.id} created',
                  style: SvcText.s(13, color: t.mute, weight: FontWeight.w600),
                ),
                const SizedBox(height: 4),
                Semantics(
                  header: true,
                  child: Text('$bay is locked out', textAlign: TextAlign.center, style: SvcText.h1(26, t.text)),
                ),
                const SizedBox(height: 6),
                Text(
                  'Riders can’t use it until you close this work order.',
                  textAlign: TextAlign.center,
                  style: SvcText.s(15, color: t.mute),
                ),
              ],
            ),
            _WoCard(workOrder: wo),
            if (wo.asset.kind == AssetKind.bay) _CabinetCard(workOrder: wo),
            BmsButton(
              label: wo.status == WorkOrderStatus.unassigned ? 'Assign an engineer' : 'Assigned to ${wo.assigneeName}',
              icon: BmsIcons.user,
              height: 54,
              radius: 16,
              onPressed: wo.status == WorkOrderStatus.unassigned
                  ? () => context.pushReplacement(Routes.smAssign(wo.id))
                  : null,
            ),
            Row(
              children: [
                Expanded(
                  child: BmsButton.secondary(
                    label: 'View details',
                    icon: BmsIcons.wo,
                    height: 48,
                    radius: 14,
                    onPressed: () => context.pushReplacement(Routes.smWorkOrder(wo.id)),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: BmsButton.secondary(
                    label: 'Create another',
                    icon: BmsIcons.plus,
                    height: 48,
                    radius: 14,
                    onPressed: () => context.pushReplacement(Routes.smNewWorkOrder),
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _WoCard extends StatelessWidget {
  const _WoCard({required this.workOrder});
  final WorkOrder workOrder;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final wo = workOrder;
    Widget fact(String icon, String value, String label, BmsTone tone) {
      final (bg, fg) = t.tone(tone);
      return Expanded(
        child: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(14)),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              BmsIcon(icon, size: 16, color: fg),
              const SizedBox(height: 6),
              Text(value, style: SvcText.strong(14, t.text), maxLines: 1, overflow: TextOverflow.ellipsis),
              Text(label, style: SvcText.s(11, color: t.mute)),
            ],
          ),
        ),
      );
    }

    return BmsCard(
      child: Column(
        children: [
          Row(
            children: [
              BmsIconTile(icon: SvcIcons.fault(wo.title), tone: BmsTone.bad, size: 52, radius: 16, iconSize: 26),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      wo.title,
                      style: SvcText.s(16, color: t.text, weight: FontWeight.w600),
                    ),
                    const SizedBox(height: 4),
                    Row(
                      children: [
                        BmsIcon(BmsIcons.pin, size: 13, color: t.mute),
                        const SizedBox(width: 4),
                        Flexible(
                          child: Text(
                            wo.asset.label,
                            style: SvcText.s(12, color: t.mute),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              fact(BmsIcons.flag, wo.priority.label, 'Priority', BmsTone.bad),
              const SizedBox(width: 8),
              fact(BmsIcons.clock, SvcFormat.hm(wo.dueAt.difference(wo.createdAt)), 'Due in', BmsTone.warn),
              const SizedBox(width: 8),
              fact(
                BmsIcons.user,
                SvcFormat.first(wo.assigneeName).isEmpty ? 'None yet' : SvcFormat.first(wo.assigneeName),
                'Engineer',
                BmsTone.mute,
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _CabinetCard extends StatelessWidget {
  const _CabinetCard({required this.workOrder});
  final WorkOrder workOrder;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final wo = workOrder;
    return BlocBuilder<StationsCubit, StationsState>(
      builder: (context, s) {
        final station = s.stations.where((x) => x.id == wo.asset.stationId).firstOrNull;
        final cab = station?.cabinets.where((c) => c.id == wo.asset.cabinetId).firstOrNull;
        if (cab == null) return const SizedBox.shrink();
        final bay = cab.bays.where((b) => b.number == wo.asset.bayNumber).firstOrNull;
        final pack = bay?.pack;
        return BmsCard(
          radius: 24,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 148,
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: t.surf2,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(16), bottom: Radius.circular(6)),
                  ),
                  child: Semantics(
                    label: '${cab.id} with ${cab.bays.length} bays, bay ${wo.asset.bayNumber} locked',
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                'CABINET ${cab.id}',
                                style: SvcText.s(10, color: t.mute, weight: FontWeight.w800),
                              ),
                            ),
                            Text(
                              '${cab.bays.length} BAYS',
                              style: SvcText.s(10, color: t.mute, weight: FontWeight.w800),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        SvcGrid(
                          gap: 5,
                          children: [for (final b in cab.bays) _MiniBay(bay: b, fault: b.number == wo.asset.bayNumber)],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Bay ${wo.asset.bayNumber}${pack == null ? '' : ' · ${pack.id}'}',
                      style: SvcText.strong(15, t.text),
                    ),
                    Text('${pack?.make ?? 'No pack'} · locked', style: SvcText.s(12, color: t.mute)),
                    const SizedBox(height: 10),
                    if (pack != null) ...[
                      Row(
                        children: [
                          const BmsIconTile(icon: BmsIcons.temp, tone: BmsTone.bad, size: 34, radius: 11, iconSize: 17),
                          const SizedBox(width: 8),
                          Flexible(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('${pack.tempC.round()} °C', style: SvcText.h1(18, t.bad)),
                                Text('max cell', style: SvcText.s(11, color: t.mute)),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 10),
                      Row(
                        children: [
                          BmsIcon(BmsIcons.battery, size: 14, color: t.mute),
                          const SizedBox(width: 4),
                          Expanded(
                            child: Text('SOC', style: SvcText.s(12, color: t.mute)),
                          ),
                          Text('${pack.soc}%', style: SvcText.strong(12, t.text)),
                        ],
                      ),
                      const SizedBox(height: 4),
                      BmsProgressBar(value: pack.soc / 100, color: t.hRing),
                      const SizedBox(height: 10),
                    ],
                    Row(
                      children: [
                        BmsIcon(BmsIcons.lock, size: 14, color: t.warn),
                        const SizedBox(width: 4),
                        Flexible(child: Text('Locked for riders', style: SvcText.strong(12, t.warn))),
                      ],
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _MiniBay extends StatelessWidget {
  const _MiniBay({required this.bay, required this.fault});
  final Bay bay;
  final bool fault;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final level = (bay.pack?.soc ?? 0) / 100;
    final color = fault ? t.bad : (level >= 0.5 ? t.hRing : t.warn);
    return Container(
      height: 26,
      padding: const EdgeInsets.symmetric(horizontal: 5),
      decoration: BoxDecoration(
        color: t.bg,
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: fault ? t.bad : t.line, width: 1.5),
      ),
      child: Row(
        children: [
          Expanded(
            child: BmsProgressBar(value: level, color: color, height: 5),
          ),
          const SizedBox(width: 4),
          Text(
            '${bay.number}',
            style: SvcText.s(9, color: fault ? t.bad : t.mute, weight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}
