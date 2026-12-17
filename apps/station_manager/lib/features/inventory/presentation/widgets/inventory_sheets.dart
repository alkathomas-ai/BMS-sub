import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/format.dart';
import '../../../../core/icons.dart';
import '../../../../core/ui/sm_controls.dart';
import '../../../../core/ui/sm_sheet.dart';
import '../../../../core/ui/sm_tokens.dart';
import '../../../../core/ui/sm_type.dart';
import 'stock_card.dart';

const kMinPacks = 1;
const kMaxPacks = 16;

/// Default quantity for a station: fills its empty bays (clamped to 1…16).
int defaultQuantity(StationStock s) => s.empty.clamp(kMinPacks, kMaxPacks);

/// Request packs sheet → (stationId, quantity) or null when dismissed.
Future<(String, int)?> showRequestPacksSheet(
  BuildContext context, {
  required List<StationStock> stock,
  required String initialStationId,
  required int initialQuantity,
}) => showSmSheet<(String, int)>(
  context,
  builder: (_) => _RequestBody(stock: stock, stationId: initialStationId, quantity: initialQuantity),
);

class _RequestBody extends StatefulWidget {
  const _RequestBody({required this.stock, required this.stationId, required this.quantity});
  final List<StationStock> stock;
  final String stationId;
  final int quantity;

  @override
  State<_RequestBody> createState() => _RequestBodyState();
}

class _RequestBodyState extends State<_RequestBody> {
  late String _station = widget.stationId;
  late int _qty = widget.quantity.clamp(kMinPacks, kMaxPacks);

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final rows = <List<StationStock>>[
      for (var i = 0; i < widget.stock.length; i += 2) widget.stock.skip(i).take(2).toList(),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        const SmSheetTitle(
          title: 'Request packs',
          subtitle: 'Goes to the Inventory Manager',
          leading: SmIconTile(icon: BmsIcons.box, tone: BmsTone.ok, size: 44, radius: 14, iconSize: 22),
        ),
        Column(
          spacing: 8,
          children: [
            for (final row in rows)
              Row(
                spacing: 8,
                children: [
                  for (final s in row) Expanded(child: _stationOption(t, s)),
                  if (row.length == 1) const Expanded(child: SizedBox()),
                ],
              ),
          ],
        ),
        Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(color: t.bg, borderRadius: BorderRadius.circular(18)),
          child: Row(
            children: [
              _stepButton(t, '−', 'Fewer packs', _qty > kMinPacks ? () => setState(() => _qty--) : null),
              Expanded(
                child: Semantics(
                  liveRegion: true,
                  label: '$_qty packs',
                  excludeSemantics: true,
                  child: Column(
                    spacing: 4,
                    children: [
                      Text(
                        '$_qty',
                        style: SmType.metric(32).copyWith(color: t.text),
                      ),
                      Text(
                        'packs · fills the empty bays',
                        style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ),
              ),
              _stepButton(t, '+', 'More packs', _qty < kMaxPacks ? () => setState(() => _qty++) : null),
            ],
          ),
        ),
        SmPrimaryButton(
          label: 'Send to Inventory Manager',
          icon: SmIcons.arrowRight,
          onPressed: () => Navigator.of(context).pop((_station, _qty)),
        ),
      ],
    );
  }

  Widget _stationOption(BmsTokens t, StationStock s) {
    final selected = s.stationId == _station;
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      button: true,
      label: '${shortStation(s)}, ${SmFormat.plural(s.empty, 'empty bay')}',
      excludeSemantics: true,
      child: BmsTap(
        onTap: () => setState(() {
          _station = s.stationId;
          _qty = defaultQuantity(s);
        }),
        radius: 14,
        color: selected ? context.smTint(t.acc) : context.sm.soft,
        border: Border.all(color: selected ? context.sm.linkText : Colors.transparent, width: 1.5),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: SizedBox(
          height: 52,
          child: Row(
            spacing: 8,
            children: [
              BmsIcon(BmsIcons.pin, size: 16, color: t.accText, strokeWidth: 1.9),
              Expanded(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      shortStation(s),
                      style: BmsType.meta.copyWith(color: t.text, fontWeight: FontWeight.w700),
                      overflow: TextOverflow.ellipsis,
                    ),
                    Text(
                      SmFormat.plural(s.empty, 'empty bay'),
                      style: BmsType.caption.copyWith(fontSize: 11, color: t.mute, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _stepButton(BmsTokens t, String glyph, String label, VoidCallback? onTap) => Semantics(
    button: true,
    enabled: onTap != null,
    label: label,
    excludeSemantics: true,
    child: BmsTap(
      onTap: onTap,
      radius: 14,
      color: t.surf,
      child: SizedBox(
        width: 50,
        height: 50,
        child: Center(
          child: Text(
            glyph,
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.w600, color: onTap == null ? t.mute : t.text),
          ),
        ),
      ),
    ),
  );
}

/// Outcome of the receive sheet.
typedef ReceiveResult = ({List<String> received, List<String> missing});

/// Confirm received sheet: tick each delivered pack, then confirm or report the rest missing.
Future<ReceiveResult?> showReceiveSheet(BuildContext context, {required PackRequest request}) =>
    showSmSheet<ReceiveResult>(context, builder: (_) => _ReceiveBody(request: request));

class _ReceiveBody extends StatefulWidget {
  const _ReceiveBody({required this.request});
  final PackRequest request;

  @override
  State<_ReceiveBody> createState() => _ReceiveBodyState();
}

class _ReceiveBodyState extends State<_ReceiveBody> {
  late final Set<String> _ticked = {
    for (final p in widget.request.packs)
      if (p.received) p.packId,
  };

  List<String> get _alreadyIn => [
    for (final p in widget.request.packs)
      if (p.received) p.packId,
  ];

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final r = widget.request;
    final packs = r.packs;
    final fresh = _ticked.where((id) => !_alreadyIn.contains(id)).toList();
    final unticked = [
      for (final p in packs)
        if (!_ticked.contains(p.packId)) p.packId,
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 14,
      children: [
        SmSheetTitle(
          title: '${r.displayId} · tick each pack',
          trailing: Text(
            '${_ticked.length} of ${packs.length}',
            style: BmsType.meta.copyWith(color: t.accText, fontWeight: FontWeight.w700),
          ),
        ),
        if (packs.isEmpty)
          Text(
            'No pack list on this transfer yet.',
            style: BmsType.bodySm.copyWith(color: t.mute),
          ),
        Column(
          spacing: 8,
          children: [
            for (final p in packs) _packRow(t, p),
          ],
        ),
        Row(
          spacing: 10,
          children: [
            Expanded(
              child: SmSecondaryButton(
                label: 'Report missing',
                icon: BmsIcons.alert,
                onPressed: unticked.isEmpty
                    ? null
                    : () => Navigator.of(context).pop((received: fresh, missing: unticked)),
              ),
            ),
            Expanded(
              child: SmPrimaryButton(
                label: 'Confirm received',
                icon: BmsIcons.scan,
                onPressed: fresh.isEmpty
                    ? null
                    : () => Navigator.of(context).pop((received: fresh, missing: const <String>[])),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _packRow(BmsTokens t, TransferPack p) {
    final on = _ticked.contains(p.packId);
    final locked = p.received;
    return Semantics(
      checked: on,
      enabled: !locked,
      label: p.packId,
      excludeSemantics: true,
      child: BmsTap(
        onTap: locked ? null : () => setState(() => on ? _ticked.remove(p.packId) : _ticked.add(p.packId)),
        radius: 14,
        color: t.bg,
        border: Border.all(color: on ? t.accText : t.line, width: 1.5),
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: SizedBox(
          height: 54,
          child: Row(
            spacing: 12,
            children: [
              Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: on ? t.acc : Colors.transparent,
                  borderRadius: BorderRadius.circular(8),
                  border: on ? null : Border.all(color: t.line2, width: 1.5),
                ),
                child: on ? BmsIcon(BmsIcons.check, size: 14, color: t.onAcc, strokeWidth: 3) : null,
              ),
              Expanded(
                child: Text(
                  p.packId,
                  style: BmsType.body.copyWith(color: t.text, fontWeight: FontWeight.w700),
                ),
              ),
              if (locked)
                Text(
                  'Received',
                  style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w600),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
