import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/di.dart';
import '../../../../core/widgets/widgets.dart';
import '../../data/van_stock_repository.dart';
import '../cubit/van_stock_cubit.dart';

/// SE 06 Van stock (tab, behind SHOW_VAN_STOCK).
class VanStockPage extends StatelessWidget {
  const VanStockPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => VanStockCubit(di<VanStockRepository>()),
    child: const FeedbackListener<VanStockCubit, VanStockState>(child: _VanStockView()),
  );
}

class _VanStockView extends StatelessWidget {
  const _VanStockView();

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return BlocBuilder<VanStockCubit, VanStockState>(
      builder: (context, s) {
        final c = context.read<VanStockCubit>();
        final v = s.stock;
        return SvcScreen(
          tab: true,
          floating: v == null || v.lowCount == 0
              ? null
              : v.restockRequested
              ? Container(
                  height: 54,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: t.surf,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: t.accText),
                  ),
                  child: Text('✓ Restock requested · ${v.depot}', style: SvcText.strong(14, t.accText)),
                )
              : DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: const [BoxShadow(color: Color(0x40000000), offset: Offset(0, 12), blurRadius: 30)],
                  ),
                  child: BmsButton(
                    label: 'Restock ${v.lowCount} low parts from depot',
                    icon: BmsIcons.truck,
                    height: 54,
                    radius: 16,
                    loading: s.busy,
                    onPressed: c.requestRestock,
                  ),
                ),
          children: [
            SvcLargeTitle(overline: v == null ? 'Van' : 'Van ${v.van} · ${v.depot}', title: 'Van stock'),
            SvcAsync(
              status: s.status,
              error: s.error,
              onRetry: c.retry,
              builder: (_) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: _Tile(value: '${v!.okCount}', label: 'Parts OK'),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _Tile(value: '${v.lowCount}', label: 'Low · 1 or fewer', bg: t.warnBg, color: t.warn),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const SvcSection(label: 'Parts'),
                  const SizedBox(height: 10),
                  BmsCard(
                    radius: 20,
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        for (final (i, p) in v.parts.indexed) _PartRow(part: p, last: i == v.parts.length - 1),
                      ],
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

class _Tile extends StatelessWidget {
  const _Tile({required this.value, required this.label, this.bg, this.color});
  final String value;
  final String label;
  final Color? bg;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: bg ?? t.surf,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: bg == null ? t.line : Colors.transparent),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(value, style: SvcText.h1(24, color ?? t.text)),
          Text(label, style: SvcText.s(12, color: t.mute)),
        ],
      ),
    );
  }
}

class _PartRow extends StatelessWidget {
  const _PartRow({required this.part, required this.last});
  final VanPart part;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        border: last ? null : Border(bottom: BorderSide(color: t.line)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(part.name, style: SvcText.strong(14, t.text)),
                Text(part.sku, style: SvcText.s(11, color: t.mute)),
              ],
            ),
          ),
          SizedBox(
            width: 28,
            child: Text('${part.qty}', textAlign: TextAlign.right, style: SvcText.strong(18, t.text)),
          ),
          const SizedBox(width: 12),
          SizedBox(
            width: 70,
            child: Center(
              child: SvcStatusChip(label: part.low ? 'Low' : 'OK', tone: part.low ? BmsTone.warn : BmsTone.ok),
            ),
          ),
        ],
      ),
    );
  }
}
