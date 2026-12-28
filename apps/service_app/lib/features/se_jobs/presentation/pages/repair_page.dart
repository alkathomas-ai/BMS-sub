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
import '../../../../core/format.dart';
import '../../../../core/svc_icons.dart';
import '../../../../core/ui_feedback.dart';
import '../../../../core/widgets/widgets.dart';
import '../../../se_home/presentation/se_icons.dart';
import '../../../se_van_stock/data/van_stock_repository.dart';
import '../cubit/repair_cubit.dart';
import '../widgets/cant_fix_sheet.dart';

/// SE 03 Repairing.
class RepairPage extends StatelessWidget {
  const RepairPage({super.key, required this.workOrderId});
  final String workOrderId;

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) =>
        RepairCubit(workOrderId, di<WorkOrderRepository>(), di<VanStockRepository>(), di<StationRepository>()),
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
        final started = wo.events.where((e) => e.title == 'Repair started').lastOrNull?.at;
        final mins = started == null ? null : di<Clock>().now().difference(started).inMinutes.clamp(0, 9999);
        return SvcScreen(
          gap: 12,
          bottomBar: s.onHold ? _HoldBar(state: s) : _WorkingBar(state: s, notes: _notes),
          children: [
            SvcHeaderRow(
              onBack: () => context.canPop() ? context.pop() : context.go(Routes.seJob(wo.id)),
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'YOU’RE REPAIRING · ${wo.id}',
                    style: SvcText.s(12, color: t.accText, weight: FontWeight.w700),
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    wo.asset.label,
                    style: SvcText.s(20, color: t.text, weight: FontWeight.w800),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
              trailing: [
                if (s.onHold)
                  const SvcStatusChip(label: 'On hold', tone: BmsTone.warn, header: true)
                else if (mins != null)
                  Text(
                    mins >= 60 ? SvcFormat.hm(Duration(minutes: mins)) : '$mins m',
                    style: SvcText.s(13, color: t.mute, weight: FontWeight.w800),
                  ),
              ],
            ),
            if (s.bay?.pack != null) _BayGauge(pack: s.bay!.pack!, bayNumber: wo.asset.bayNumber),
            if (bay && (s.canOpenDoor || s.doorOpened)) _DoorStrip(state: s, onOpen: () => _openDoor(context, c, wo)),
            _StepsCard(checks: s.checks, onToggle: c.toggleCheck),
            _PhotosCard(count: s.photos, onAdd: c.addPhoto, onRemove: c.removePhoto, notes: _notes),
            _CardBlock(
              title: 'Parts used · from van stock',
              flush: true,
              child: Column(
                children: [
                  for (final (i, p) in repairParts.indexed)
                    Container(
                      padding: const EdgeInsets.fromLTRB(14, 10, 10, 10),
                      decoration: BoxDecoration(
                        border: i == 0 ? null : Border(top: BorderSide(color: t.line)),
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
            _CardBlock(
              title: 'Root cause',
              trailing: s.rootCause == null ? 'Pick one' : null,
              child: Wrap(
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
            ),
          ],
        );
      },
    );
  }
}

/// White v2 card with a 14/700 title row and optional right-hand note.
class _CardBlock extends StatelessWidget {
  const _CardBlock({
    required this.title,
    required this.child,
    this.trailing,
    this.flush = false,
  });
  final String title;
  final String? trailing;
  final Widget child;

  /// Content runs edge to edge (rows with their own padding).
  final bool flush;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Container(
      decoration: BoxDecoration(
        color: t.surf,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: t.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(14, 12, 14, 8),
            child: Row(
              children: [
                Expanded(child: Text(title, style: SvcText.strong(14, t.text))),
                if (trailing != null) Text(trailing!, style: SvcText.strong(12, t.accText)),
              ],
            ),
          ),
          Padding(
            padding: flush ? EdgeInsets.zero : const EdgeInsets.fromLTRB(14, 0, 14, 14),
            child: child,
          ),
        ],
      ),
    );
  }
}

/// Temperature gauge + pack swap (SERepair v2). Readings come from the bay.
class _BayGauge extends StatelessWidget {
  const _BayGauge({required this.pack, this.bayNumber});
  final Pack pack;
  final int? bayNumber;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final hot = pack.tempC >= 45;
    final gauge = t.isDark ? const Color(0xFF9ACD3C) : const Color(0xFF5E8A12);
    Widget battery(Color outline, Color seg, String id, String note, Color noteColor) => Expanded(
      child: Row(
        children: [
          SizedBox(
            width: 30,
            child: Column(
              children: [
                FractionallySizedBox(
                  widthFactor: 0.42,
                  child: Container(
                    height: 4,
                    decoration: BoxDecoration(
                      color: outline,
                      borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
                    ),
                  ),
                ),
                Container(
                  height: 48,
                  padding: const EdgeInsets.all(3),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: outline, width: 2),
                  ),
                  child: Column(
                    verticalDirection: VerticalDirection.up,
                    children: [
                      for (var i = 0; i < 5; i++) ...[
                        if (i > 0) const SizedBox(height: 2),
                        Expanded(
                          child: Container(
                            decoration: BoxDecoration(color: seg, borderRadius: BorderRadius.circular(2)),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 6),
          Flexible(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(id, style: SvcText.strong(12, t.text), maxLines: 1, overflow: TextOverflow.ellipsis),
                Text(
                  note,
                  style: SvcText.strong(11, noteColor),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ],
            ),
          ),
        ],
      ),
    );
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: t.surf,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: t.line),
      ),
      child: Row(
        children: [
          SizedBox(
            width: 108,
            child: Column(
              children: [
                Semantics(
                  label: 'Bay ${bayNumber ?? ''} now ${pack.tempC.round()} degrees',
                  child: SizedBox(
                    width: 120,
                    height: 74,
                    child: CustomPaint(
                      painter: _GaugePainter(
                        fraction: (pack.tempC / 70).clamp(0.04, 1.0),
                        track: t.surf2,
                        color: hot ? t.bad : gauge,
                        text: t.text,
                        label: '${pack.tempC.round()}°',
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  hot ? '↑ over limit · hot' : '↓ within limit',
                  style: SvcText.strong(12, hot ? t.bad : t.accText),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'PACK SWAP',
                  style: SvcText.s(11, color: t.mute, weight: FontWeight.w800),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    battery(
                      t.bad,
                      t.isDark ? const Color(0x59FF6B6B) : const Color(0x4DD04545),
                      pack.id,
                      hot ? 'out · hot' : 'out',
                      t.bad,
                    ),
                    BmsIcon(SvcIcons.arrowRight, size: 16, color: t.mute, strokeWidth: 2.4),
                    const SizedBox(width: 6),
                    battery(t.casing, const Color(0xFFC8F560), 'Spare', 'from van', t.accText),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _GaugePainter extends CustomPainter {
  _GaugePainter({
    required this.fraction,
    required this.track,
    required this.color,
    required this.text,
    required this.label,
  });
  final double fraction;
  final Color track;
  final Color color;
  final Color text;
  final String label;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromCircle(center: const Offset(60, 66), radius: 48);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = bmsThin(11)
      ..strokeCap = StrokeCap.round;
    canvas.drawArc(rect, 3.14159265, 3.14159265, false, p..color = track);
    paintBmsArc(
      canvas,
      rect,
      start: 3.14159265,
      sweep: 3.14159265 * fraction,
      color: color,
      stroke: bmsThin(11),
      knob: true,
    );
    final tp = TextPainter(
      text: TextSpan(
        text: label,
        style: TextStyle(fontFamily: 'Urbanist', fontSize: 24, fontWeight: FontWeight.w800, color: text),
      ),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, Offset(60 - tp.width / 2, 60 - tp.height * 0.75));
  }

  @override
  bool shouldRepaint(_GaugePainter old) => old.fraction != fraction || old.color != color || old.label != label;
}

/// "Repair steps" card: five tappable checkbox rows (SERepair v2).
class _StepsCard extends StatelessWidget {
  const _StepsCard({required this.checks, required this.onToggle});
  final Set<int> checks;
  final ValueChanged<int> onToggle;

  static const _icons = [BmsIcons.lock, BmsIcons.fan, BmsIcons.wave, BmsIcons.plug, BmsIcons.bolt];

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final firstOpen = [
      for (var i = 0; i < repairChecklist.length; i++) i,
    ].where((i) => !checks.contains(i)).firstOrNull;
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
      decoration: BoxDecoration(
        color: t.surf,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: t.line),
      ),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(4, 2, 4, 6),
            child: Row(
              children: [
                Expanded(child: Text('Repair steps', style: SvcText.strong(14, t.text))),
                Text('${checks.length} of ${repairChecklist.length}', style: SvcText.strong(12, t.accText)),
              ],
            ),
          ),
          for (final (i, label) in repairChecklist.indexed) ...[
            if (i > 0) const SizedBox(height: 4),
            Semantics(
              checked: checks.contains(i),
              label: label,
              excludeSemantics: true,
              child: BmsPressable(
                key: ValueKey('repair-step-$i'),
                onTap: () => onToggle(i),
                borderRadius: BorderRadius.circular(14),
                decoration: BoxDecoration(color: i == firstOpen ? seSoft(t) : Colors.transparent),
                child: SizedBox(
                  height: 50,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: Row(
                      children: [
                        Container(
                          width: 28,
                          height: 28,
                          decoration: BoxDecoration(
                            color: checks.contains(i) ? t.acc : Colors.transparent,
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(
                              color: checks.contains(i) ? t.acc : (i == firstOpen ? t.accText : t.surf2),
                              width: 2,
                            ),
                          ),
                          alignment: Alignment.center,
                          child: checks.contains(i)
                              ? BmsIcon(BmsIcons.check, size: 14, color: t.onAcc, strokeWidth: 3.4)
                              : null,
                        ),
                        const SizedBox(width: 12),
                        BmsIconTile(
                          icon: _icons[i],
                          size: 30,
                          radius: 10,
                          iconSize: 16,
                          background: seSoft(t),
                          foreground: t.mute,
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            label,
                            style: SvcText.strong(14, checks.contains(i) ? t.mute : t.text),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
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

/// "Photos for Service Manager" card with Camera / Upload tiles and a note.
class _PhotosCard extends StatelessWidget {
  const _PhotosCard({required this.count, required this.onAdd, required this.onRemove, required this.notes});
  final int count;
  final VoidCallback onAdd;
  final VoidCallback onRemove;
  final TextEditingController notes;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    const names = ['Before', 'After', 'Photo 3'];
    Widget addTile(String label, String icon) => Expanded(
      child: Semantics(
        button: true,
        label: label,
        excludeSemantics: true,
        child: BmsPressable(
          onTap: count < maxPhotos ? onAdd : null,
          borderRadius: BorderRadius.circular(14),
          decoration: BoxDecoration(
            color: t.surf,
            border: Border.all(color: t.line, width: 1.5),
          ),
          child: SizedBox(
            height: 64,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                BmsIcon(icon, size: 20, color: count < maxPhotos ? t.text : t.mute),
                const SizedBox(height: 4),
                Text(label, style: SvcText.strong(11, count < maxPhotos ? t.text : t.mute)),
              ],
            ),
          ),
        ),
      ),
    );
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 14),
      decoration: BoxDecoration(
        color: t.surf,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: t.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(child: Text('Photos for Service Manager', style: SvcText.strong(14, t.text))),
              Text(count == 0 ? 'At least 1' : '$count added', style: SvcText.strong(12, t.accText)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (var i = 0; i < count; i++) ...[
                Expanded(
                  child: Semantics(
                    label: 'Photo ${i + 1}, tap and hold to remove',
                    child: BmsPressable(
                      key: ValueKey(i),
                      onLongPress: onRemove,
                      borderRadius: BorderRadius.circular(14),
                      decoration: BoxDecoration(color: t.surf2),
                      child: SizedBox(
                        height: 64,
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            BmsIcon(SvcIcons.image, size: 18, color: t.mute),
                            const SizedBox(height: 4),
                            Text(names[i.clamp(0, 2)], style: SvcText.strong(11, t.text)),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 8),
              ],
              addTile('Camera', SvcIcons.cameraAlt),
              const SizedBox(width: 8),
              addTile('Upload', SeIcons.upload),
              for (var i = count + 2; i < 4; i++) ...[const SizedBox(width: 8), const Spacer()],
            ],
          ),
          const SizedBox(height: 10),
          Container(
            height: 44,
            padding: const EdgeInsets.only(left: 14, right: 6),
            decoration: BoxDecoration(color: seSoft(t), borderRadius: BorderRadius.circular(14)),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    key: const Key('repair-notes'),
                    controller: notes,
                    style: SvcText.s(13, color: t.text),
                    cursorColor: t.accText,
                    decoration: InputDecoration(
                      isCollapsed: true,
                      border: InputBorder.none,
                      hintText: 'Add a note for Service Manager…',
                      hintStyle: SvcText.s(13, color: t.mute),
                    ),
                  ),
                ),
                BmsIconTile(
                  icon: SeIcons.mic,
                  size: 34,
                  radius: 10,
                  iconSize: 16,
                  background: t.surf,
                  foreground: t.text,
                ),
              ],
            ),
          ),
        ],
      ),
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
          'the Station Manager and Service Manager are told.',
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
    final ready = state.canResolve;
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (missing.isNotEmpty) ...[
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
        ],
        Row(
          children: [
            SizedBox(
              width: 110,
              child: SvcSoftButton(
                label: 'Can’t fix',
                height: 56,
                radius: 18,
                background: t.surf,
                bordered: true,
                onPressed: state.busy || state.workOrder!.status != WorkOrderStatus.repairing
                    ? null
                    : () => _cantFix(context),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Semantics(
                button: true,
                enabled: ready,
                label: 'Mark fixed',
                excludeSemantics: true,
                child: BmsPressable(
                  onTap: state.busy ? null : () => c.resolve(notes: notes.text),
                  borderRadius: BorderRadius.circular(18),
                  glow: ready,
                  decoration: BoxDecoration(color: ready ? t.acc : t.surf2),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 56),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Mark fixed',
                          style: SvcText.s(15, color: ready ? t.onAcc : t.mute, weight: FontWeight.w800),
                        ),
                        Text(
                          'Service Manager will verify',
                          style: SvcText.s(
                            11,
                            color: ready ? t.onAcc.withValues(alpha: 0.8) : t.mute,
                            weight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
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
          title: 'On hold · sent to Service Manager',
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
                label: 'Back to home',
                height: 54,
                radius: 16,
                onPressed: () => context.go(Routes.seHome),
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
      body: 'Sent to the Service Manager to verify · ${BmsFormat.hm(resolvedAt)} · read-only now',
      square: true,
      topAligned: true,
      actions: [
        BmsButton(label: 'Back to home', height: 54, radius: 16, onPressed: () => context.go(Routes.seHome)),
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
                  '$bay stays locked until the Service Manager closes it and the Station Manager confirms.',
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
