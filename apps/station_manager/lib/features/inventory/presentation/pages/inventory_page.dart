import 'dart:async';

import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';

import '../../../../core/format.dart';
import '../../../../core/ui/motion.dart';
import '../../../../core/ui/sm_controls.dart';
import '../../../../core/ui/sm_scaffold.dart';
import '../../../../core/ui/sm_states.dart';
import '../../../../core/view_status.dart';
import '../cubit/inventory_cubit.dart';
import '../widgets/inventory_sheets.dart';
import '../widgets/request_card.dart';
import '../widgets/stock_card.dart';

/// 09 Inventory — stock per station, pack requests and transfers.
class InventoryPage extends StatelessWidget {
  const InventoryPage({super.key});

  Future<void> _request(BuildContext context, {StationStock? preset}) async {
    final cubit = context.read<InventoryCubit>();
    final stock = cubit.state.sortedStock;
    if (stock.isEmpty) return;
    final station = preset ?? stock.first;
    final picked = await showRequestPacksSheet(
      context,
      stock: stock,
      initialStationId: station.stationId,
      initialQuantity: defaultQuantity(station),
    );
    if (picked == null) return;
    await cubit.requestPacks(picked.$1, picked.$2);
  }

  Future<void> _receive(BuildContext context, PackRequest r) async {
    final cubit = context.read<InventoryCubit>();
    final result = await showReceiveSheet(context, request: r);
    if (result == null) return;
    await cubit.receive(r, received: result.received, missing: result.missing);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final now = GetIt.I<Clock>().now();
    return BlocConsumer<InventoryCubit, InventoryState>(
      listenWhen: (a, b) => (b.error != null && b.error != a.error) || (b.notice != null && b.notice != a.notice),
      listener: (context, s) => showBmsToast(context, s.error ?? s.notice!),
      builder: (context, s) {
        final cubit = context.read<InventoryCubit>();
        final ready = s.status == ViewStatus.ready;
        return SmScrollPage(
          bottomPadding: SmScrollPage.navPadding,
<<<<<<< Updated upstream
          children: [
            FadeUp(
              child: SmRootTitle(
                overline: 'Packs across your stations',
                title: 'Inventory',
                trailing: SmPrimaryButton.compact(
                  label: 'Request packs',
                  icon: BmsIcons.plus,
                  height: 44,
                  expand: false,
                  loading: s.busy,
                  onPressed: ready && s.stock.isNotEmpty ? () => unawaited(_request(context)) : null,
                ),
=======
          header: FadeUp(
            child: SmRootTitle(
              title: 'Inventory',
              subtitle: 'Packs across your stations',
              trailing: SmPrimaryButton.compact(
                label: 'Request packs',
                icon: BmsIcons.plus,
                height: 44,
                expand: false,
                loading: s.busy,
                onPressed: ready && s.stock.isNotEmpty ? () => unawaited(_request(context)) : null,
>>>>>>> Stashed changes
              ),
            ),
          ),
          children: [
            if (s.lastSent case final sent?) FadeUp(child: _SentBanner(request: sent)),
            ...switch (s.status) {
              ViewStatus.loading => [const SmLoading(count: 3, height: 130)],
              ViewStatus.error => [SmError(message: s.error ?? 'Couldn’t load inventory.', onRetry: cubit.retry)],
              ViewStatus.ready => [
                FadeUp(
                  index: 1,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 10,
                    children: [
                      const SmSectionLabel('Stock at your stations'),
                      if (s.stock.isEmpty) const SmEmpty(message: 'No stations to stock yet.', icon: BmsIcons.battery),
                      for (final st in s.sortedStock)
                        StockCard(
                          stock: st,
                          onRequest: () => unawaited(_request(context, preset: st)),
                        ),
                    ],
                  ),
                ),
                FadeUp(
                  index: 2,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 10,
                    children: [
                      SmSectionLabel(
                        'My requests',
                        trailing: Text(
                          'Tracked live',
                          style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
                        ),
                      ),
                      if (s.requests.isEmpty) const SmEmpty(message: 'No pack requests yet.', icon: BmsIcons.box),
                      for (final r in s.sortedRequests)
                        RequestCard(request: r, now: now, onReceive: () => unawaited(_receive(context, r))),
                    ],
                  ),
                ),
              ],
            },
          ],
        );
      },
    );
  }
}

class _SentBanner extends StatelessWidget {
  const _SentBanner({required this.request});
  final PackRequest request;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final r = request;
    return Semantics(
      liveRegion: true,
      container: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        decoration: BoxDecoration(color: t.chip, borderRadius: BorderRadius.circular(18)),
        child: Row(
          spacing: 12,
          children: [
            Container(
              width: 36,
              height: 36,
              alignment: Alignment.center,
              decoration: BoxDecoration(color: t.acc, shape: BoxShape.circle),
              child: BmsIcon(BmsIcons.check, size: 18, color: t.onAcc, strokeWidth: 2.6),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 2,
                children: [
                  Text(
                    'Request sent to the Inventory Manager',
                    style: BmsType.bodySm.copyWith(color: t.text, fontWeight: FontWeight.w700),
                  ),
                  Text(
                    '${r.id} · ${SmFormat.plural(r.quantity, 'pack')} for ${shortStationName(r.stationName)} · '
                    'you’ll get an update at each step',
                    style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
