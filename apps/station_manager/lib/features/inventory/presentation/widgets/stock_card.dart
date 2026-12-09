import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/ui/sm_controls.dart';
import '../../../../core/ui/sm_states.dart';

/// Short station name (`Porter3 · Vyttila Hub` → `Porter3`).
String shortStation(StationStock s) => shortStationName(s.stationName);

/// `Porter3 · Vyttila Hub` → `Porter3`.
String shortStationName(String name) => name.split(' · ').first;

/// Stock tag: (label, tone).
(String, BmsTone) stockTag(StationStock s) {
  if (!s.online) return ('Offline · last known', BmsTone.mute);
  if (s.lowStock) return ('Low stock · ${s.ready} ready', BmsTone.warn);
  return ('Healthy', BmsTone.ok);
}

/// Station stock card with stacked bar + legend; low-stock cards offer a request.
class StockCard extends StatelessWidget {
  const StockCard({super.key, required this.stock, required this.onRequest});
  final StationStock stock;
  final VoidCallback onRequest;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final s = stock;
    final (tag, tone) = stockTag(s);
    final parts = [
      (s.ready, t.hRing, 'ready'),
      (s.charging, t.info, 'charging'),
      (s.empty, t.line2, 'empty'),
      (s.fault, t.bad, 'fault'),
    ].where((p) => p.$1 > 0).toList();
    return SmCard(
      borderColor: s.lowStock ? t.warn : t.line,
      borderWidth: 1.5,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 10,
        children: [
          Row(
            spacing: 10,
            children: [
              SmIconTile(icon: BmsIcons.pin, tone: tone, size: 36, radius: 12, iconSize: 18),
              Expanded(
                child: Text(
                  s.stationName,
                  style: BmsType.body.copyWith(color: t.text, fontWeight: FontWeight.w700),
                ),
              ),
              SmTag(label: tag, tone: tone, radius: 8),
            ],
          ),
          Semantics(
            label: parts.map((p) => '${p.$1} ${p.$3}').join(', '),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(4),
              child: SizedBox(
                height: 12,
                child: Row(
                  spacing: 3,
                  children: [
                    for (final p in parts)
                      Expanded(
                        flex: p.$1,
                        child: DecoratedBox(
                          decoration: BoxDecoration(color: p.$2, borderRadius: BorderRadius.circular(4)),
                          child: const SizedBox.expand(),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            children: [
              for (final p in parts)
                Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 6,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(color: p.$2, borderRadius: BorderRadius.circular(2)),
                    ),
                    Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(
                            text: '${p.$1}',
                            style: TextStyle(color: t.text, fontWeight: FontWeight.w700),
                          ),
                          TextSpan(text: ' ${p.$3}'),
                        ],
                      ),
                      style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
            ],
          ),
          if (s.lowStock)
            SmPrimaryButton.compact(
              label: 'Request packs for ${shortStation(s)}',
              icon: BmsIcons.box,
              onPressed: onRequest,
            ),
        ],
      ),
    );
  }
}
