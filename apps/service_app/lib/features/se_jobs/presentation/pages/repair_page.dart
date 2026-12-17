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
import '../../../../core/ui_feedback.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../se_van_stock/data/van_stock_repository.dart';
import '../cubit/repair_cubit.dart';
import '../widgets/cant_fix_sheet.dart';

/// SE 03 Repairing.
class RepairPage extends StatelessWidget {
  const RepairPage({super.key, required this.workOrderId});
  final String workOrderId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => RepairCubit(workOrderId, di<WorkOrderRepository>(), di<VanStockRepository>()),
    child: const FeedbackListener<RepairCubit, RepairState>(child: _RepairView()),
  );
}

class _RepairView extends StatefulWidget {
  const _RepairView();

  @override
  State<_RepairView> createState() => _RepairViewState();
}

class _RepairViewState extends State<_RepairView> {
  final _notes = TextEditingController();

  @override
  void dispose() {
    _notes.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<RepairCubit, RepairState>(
      builder: (context, s) {
        final c = context.read<RepairCubit>();
        final wo = s.workOrder;
        if (s.status != LoadStatus.ready || wo == null || !s.found) {
          return SvcStatusPage(status: s.status, error: s.error, onRetry: c.retry, notFound: !s.found);
        }
        if (s.resolved != null) return _ResolvedView(state: s);
        final t = context.bms;
        final bay = wo.asset.kind == AssetKind.bay;
        return SvcScreen(
          gap: 18,
          bottomBar: s.onHold ? _HoldBar(state: s) : _WorkingBar(state: s, notes: _notes),
          children: [
            SvcHeaderRow(
              onBack: () => context.canPop() ? context.pop() : context.go(Routes.seJob(wo.id)),
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(wo.title, style: SvcText.strong(16, t.text), overflow: TextOverflow.ellipsis),
                  Text(
                    '${wo.id} · ${wo.asset.label}',
                    style: SvcText.s(12, color: t.mute),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
              trailing: [SvcStatusChip(label: s.onHold ? 'On hold' : 'Repairing', tone: BmsTone.warn, header: true)],
            ),
            if (bay && (s.canOpenDoor || s.doorOpened)) _DoorStrip(state: s, onOpen: () => _openDoor(context, c, wo)),
            SvcSection(label: 'Checklist', trailing: '${s.checks.length} of 5'),
            Column(
              children: [
                for (final (i, label) in repairChecklist.indexed) ...[
                  if (i > 0) const SizedBox(height: 8),
                  SvcCheckRow(
                    label: label,
                    checked: s.checks.contains(i),
                    minHeight: 52,
                    onChanged: (_) => c.toggleCheck(i),
                  ),
                ],
              ],
            ),
            const SvcSection(label: 'Photos · at least 1'),
            _Photos(count: s.photos, onAdd: c.addPhoto, onRemove: c.removePhoto),
            const SvcSection(label: 'Parts used · from van stock'),
            BmsCard(
              radius: 20,
              padding: EdgeInsets.zero,
              child: Column(
                children: [
                  for (final (i, p) in repairParts.indexed)
                    Container(
                      padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
                      decoration: BoxDecoration(
                        border: i == repairParts.length - 1 ? null : Border(bottom: BorderSide(color: t.line)),
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(p, style: SvcText.strong(14, t.text)),
                                Text('${s.inVan(p)} in van', style: SvcText.s(11, color: t.mute)),
                              ],
                            ),
                          ),
                          SvcStepper(
                            value: s.qty(p),
                            label: p,
                            valueColor: s.qty(p) > 0 ? t.accText : t.mute,
                            onMinus: s.qty(p) > 0 ? () => c.setPart(p, s.qty(p) - 1) : null,
                            onPlus: s.qty(p) < s.inVan(p) ? () => c.setPart(p, s.qty(p) + 1) : null,
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SvcSection(label: 'Root cause'),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final r in rootCauses)
                  SvcChoicePill(
                    label: r,
                    selected: s.rootCause == r,
                    accentFill: false,
                    onTap: () => c.setRootCause(r),
                  ),
              ],
            ),
            SvcTextArea(label: 'Notes', controller: _notes, hint: 'What you found and what you changed'),
          ],
        );
      },
    );
  }
}

/// Confirm, then open the bay door (assigned engineer, on site).
Future<void> _openDoor(BuildContext context, RepairCubit c, WorkOrder wo) async {
  final ok = await showSvcSheet<bool>(
    context,
    builder: (ctx) => SvcSheetBody(
      title: 'Open ${wo.asset.shortLabel} door?',
      subtitle:
          'Only open it while you are at the cabinet. The opening is logged on ${wo.id} and '
          'Sneha (Station manager) and Vikram (Service manager) are told.',
      children: [
        BmsButton(
          key: const Key('confirm-open-door'),
          label: 'Open bay door',
          icon: BmsIcons.latch,
          height: 54,
          radius: 16,
          onPressed: () => Navigator.pop(ctx, true),
        ),
        BmsButton.secondary(label: 'Cancel', height: 54, radius: 16, onPressed: () => Navigator.pop(ctx, false)),
      ],
    ),
  );
  if (ok ?? false) await c.openDoor();
}

class _DoorStrip extends StatelessWidget {
  const _DoorStrip({required this.state, required this.onOpen});
  final RepairState state;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final wo = state.workOrder!;
    final opened = state.doorOpened;
    final last = state.lastDoorOpening;
    final remote = last?.title == 'Door opened remotely';
    final by = remote ? ' · by ${last?.actorName?.split(' ').first ?? 'Vikram'} (remote)' : '';
    return Container(
      key: const Key('door-strip'),
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: opened ? t.chip : t.surf,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: opened ? Colors.transparent : t.line),
      ),
      child: Row(
        children: [
          BmsIconTile(
            icon: opened ? BmsIcons.check : BmsIcons.latch,
            size: 36,
            radius: 12,
            iconSize: 18,
            background: opened ? t.surf : t.surf2,
            foreground: opened ? t.accText : t.text,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(opened ? 'Door opened · logged' : 'Bay door closed', style: SvcText.strong(14, t.text)),
                Text(
                  opened
                      ? '${wo.asset.shortLabel}${last == null ? '' : ' · ${BmsFormat.hm(last.at)}'}$by'
                      : 'Open it from here at the cabinet',
                  style: SvcText.s(12, color: t.mute),
                ),
              ],
            ),
          ),
          if (!opened && state.canOpenDoor)
            SvcSoftButton(
              label: 'Open bay door',
              icon: BmsIcons.latch,
              iconColor: t.onAcc,
              height: 40,
              radius: 12,
              fontSize: 13,
              background: t.acc,
              color: t.onAcc,
              onPressed: state.busy ? null : onOpen,
            )
          else if (opened && state.canOpenDoor)
            SvcSoftButton(
              label: 'Open again',
              height: 36,
              radius: 12,
              fontSize: 12,
              background: t.surf,
              bordered: true,
              onPressed: state.busy ? null : onOpen,
            ),
        ],
      ),
    );
  }
}

class _Photos extends StatelessWidget {
  const _Photos({required this.count, required this.onAdd, required this.onRemove});
  final int count;
  final VoidCallback onAdd;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final tiles = <Widget>[
      for (var i = 0; i < count; i++)
        Semantics(
          label: 'Photo ${i + 1}, tap to remove',
          child: SvcPhotoTile(label: 'Photo ${i + 1}', icon: SvcIcons.image, filled: true),
        ),
      if (count < maxPhotos) SvcPhotoTile(label: 'Add photo', icon: SvcIcons.cameraPlus, onTap: onAdd),
    ];
    return Row(
      children: [
        for (var i = 0; i < 4; i++) ...[
          if (i > 0) const SizedBox(width: 8),
          Expanded(
            child: i < tiles.length
                ? (i < count
                      ? BmsPressable(
                          key: ValueKey(i),
                          onLongPress: onRemove,
                          child: tiles[i],
                        )
                      : tiles[i])
                : const SizedBox.shrink(),
          ),
        ],
      ],
    );
  }
}

class _WorkingBar extends StatelessWidget {
  const _WorkingBar({required this.state, required this.notes});
  final RepairState state;
  final TextEditingController notes;

  Future<void> _cantFix(BuildContext context) async {
    final c = context.read<RepairCubit>();
    final wo = state.workOrder!;
    final r = await showCantFixSheet(
      context,
      bayLabel: wo.asset.bayNumber == null ? wo.asset.shortLabel : 'Bay ${wo.asset.bayNumber}',
    );
    if (r != null) await c.putOnHold(r.$1, r.$2);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final c = context.read<RepairCubit>();
    final missing = state.missing;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (missing.isEmpty)
          Text(
            'Goes to Vikram to verify. You can’t edit it after this.',
            style: SvcText.s(12, color: t.mute, weight: FontWeight.w600),
          )
        else
          Wrap(
            spacing: 6,
            runSpacing: 6,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Still needed:',
                style: SvcText.s(12, color: t.mute, weight: FontWeight.w600),
              ),
              for (final m in missing) SvcStatusChip(label: m, tone: BmsTone.warn),
            ],
          ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              flex: 100,
              child: SvcSoftButton(
                label: 'Can’t fix it',
                icon: BmsIcons.alert,
                iconColor: t.warn,
                height: 54,
                radius: 16,
                background: t.surf,
                bordered: true,
                onPressed: state.busy || state.workOrder!.status != WorkOrderStatus.repairing
                    ? null
                    : () => _cantFix(context),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              flex: 135,
              child: state.canResolve
                  ? BmsButton(
                      label: 'Mark resolved',
                      icon: BmsIcons.check,
                      height: 54,
                      radius: 16,
                      loading: state.busy,
                      onPressed: () => c.resolve(notes: notes.text),
                    )
                  : const SvcDisabledButton(label: 'Mark resolved'),
            ),
          ],
        ),
      ],
    );
  }
}

class _HoldBar extends StatelessWidget {
  const _HoldBar({required this.state});
  final RepairState state;

  @override
  Widget build(BuildContext context) {
    final c = context.read<RepairCubit>();
    final wo = state.workOrder!;
    final bay = wo.asset.bayNumber == null ? wo.asset.shortLabel : 'Bay ${wo.asset.bayNumber}';
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SvcStatusStrip(
          title: 'On hold · sent to Vikram',
          subtitle: '${wo.holdReason ?? 'On hold'} · $bay stays locked',
          icon: SvcIcons.pause,
          tone: BmsTone.warn,
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: BmsButton.secondary(
                label: 'Resume repair',
                height: 54,
                radius: 16,
                onPressed: state.busy ? null : c.resume,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: BmsButton(
                label: 'Back to My jobs',
                height: 54,
                radius: 16,
                onPressed: () => context.go(Routes.seJobs),
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _ResolvedView extends StatelessWidget {
  const _ResolvedView({required this.state});
  final RepairState state;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final wo = state.resolved!;
    final res = wo.resolution;
    final resolvedAt = wo.events.where((e) => e.title == 'Marked resolved').lastOrNull?.at ?? DateTime.now();
    final bay = wo.asset.bayNumber == null ? wo.asset.shortLabel : 'Bay ${wo.asset.bayNumber}';
    return SvcResultView(
      title: '${wo.id} resolved',
      body: 'Sent to Vikram to verify · ${BmsFormat.hm(resolvedAt)} · read-only now',
      square: true,
      topAligned: true,
      actions: [
        BmsButton(label: 'Back to My jobs', height: 54, radius: 16, onPressed: () => context.go(Routes.seJobs)),
      ],
      children: [
        BmsCard(
          radius: 20,
          child: Column(
            children: [
              SvcKvRow(divider: false, label: 'Checklist', value: '${wo.checklistDone.length} of 5 done'),
              SvcKvRow(label: 'Photos', value: '${res?.photoCount ?? state.photos}'),
              SvcKvRow(
                label: 'Parts used',
                value: (res?.parts.isEmpty ?? true) ? 'None' : res!.parts.join(', '),
              ),
              SvcKvRow(label: 'Root cause', value: res?.rootCause ?? '—'),
              SvcKvRow(label: 'Time on job', value: '${res?.minutes ?? 0} min'),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.all(14),
          decoration: BoxDecoration(color: t.surf2, borderRadius: BorderRadius.circular(18)),
          child: Row(
            children: [
              BmsIcon(BmsIcons.lock, size: 18, color: t.mute),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  '$bay stays locked until Vikram closes it and Sneha confirms.',
                  style: SvcText.s(13, color: t.text, height: 1.4),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
