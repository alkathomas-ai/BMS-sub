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
          gap: 14,
          floating: v == null
              ? null
              : v.restockRequested
              ? Container(
                  height: 56,
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: t.surf,
                    borderRadius: BorderRadius.circular(18),
                    border: Border.all(color: t.accText),
                  ),
                  child: Text('✓ Restock requested · ${v.depot}', style: SvcText.strong(14, t.accText)),
                )
              : DecoratedBox(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    boxShadow: const [
                      BoxShadow(color: Color(0x404A6A00), offset: Offset(0, 10), blurRadius: 24, spreadRadius: -10),
                    ],
                  ),
                  child: BmsButton(
                    label: 'Ask for a refill',
                    icon: BmsIcons.plus,
                    height: 56,
                    radius: 18,
                    loading: s.busy,
                    onPressed: c.requestRestock,
                  ),
                ),
          children: [
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'WHAT YOU CARRY',
                  style: SvcText.s(12, color: t.accText, weight: FontWeight.w700),
                ),
                Semantics(header: true, child: Text('Van stock', style: SvcText.h1(22, t.text))),
              ],
            ),
            SvcAsync(
              status: s.status,
              error: s.error,
              onRetry: c.retry,
              builder: (_) => Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _VanCard(stock: v!),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: t.surf,
                      borderRadius: BorderRadius.circular(22),
                      border: Border.all(color: t.line),
                    ),
                    child: Column(
                      children: [
                        for (final (i, p) in v.parts.indexed) _PartRow(part: p, last: i == v.parts.length - 1),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  _TodaysParts(stock: v),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _VanCard extends StatelessWidget {
  const _VanCard({required this.stock});
  final VanStock stock;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final low = stock.lowCount;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: t.surf,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: t.line),
      ),
      child: Row(
        children: [
          CustomPaint(
            size: const Size(110, 64),
            painter: _VanPainter(body: t.surf2, cab: t.mute, window: t.surf, wheel: t.text, bolt: t.accText),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  low == 0 ? 'Fully stocked' : '$low ${low == 1 ? 'item' : 'items'} running low',
                  style: SvcText.strong(16, t.text),
                ),
                Text(
                  'Last refilled Mon from the ${stock.depot.replaceAll(' depot', '')} warehouse',
                  style: SvcText.s(12, color: t.mute),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VanPainter extends CustomPainter {
  _VanPainter({required this.body, required this.cab, required this.window, required this.wheel, required this.bolt});
  final Color body;
  final Color cab;
  final Color window;
  final Color wheel;
  final Color bolt;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint();
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(4, 10, 64, 38), const Radius.circular(6)),
      p..color = body,
    );
    canvas.drawPath(
      Path()
        ..moveTo(68, 22)
        ..lineTo(88, 22)
        ..lineTo(102, 34)
        ..lineTo(102, 48)
        ..lineTo(68, 48)
        ..close(),
      p..color = cab,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(const Rect.fromLTWH(74, 26, 14, 9), const Radius.circular(2)),
      p..color = window,
    );
    for (final x in [24.0, 86.0]) {
      canvas.drawCircle(Offset(x, 52), 9, p..color = wheel);
      canvas.drawCircle(Offset(x, 52), 4, p..color = window);
    }
    canvas.drawPath(
      Path()
        ..moveTo(30, 22)
        ..lineTo(24, 32)
        ..lineTo(30, 32)
        ..lineTo(28, 40)
        ..lineTo(36, 28)
        ..lineTo(30, 28)
        ..lineTo(32, 22)
        ..close(),
      p..color = bolt,
    );
  }

  @override
  bool shouldRepaint(_VanPainter o) =>
      o.body != body || o.cab != cab || o.window != window || o.wheel != wheel || o.bolt != bolt;
}

String _partIcon(String name) {
  final n = name.toLowerCase();
  if (n.contains('fan')) return BmsIcons.fan;
  if (n.contains('latch') || n.contains('lock') || n.contains('door')) return 'M6 11h12v10H6zM8 11V7a4 4 0 0 1 8 0v4';
  if (n.contains('fuse')) return 'M4 12h4M16 12h4M8 9h8v6H8z';
  if (n.contains('sensor') || n.contains('temp')) return BmsIcons.temp;
  if (n.contains('cable') || n.contains('connector')) return BmsIcons.plug;
  if (n.contains('relay') || n.contains('board')) return 'M4 4h16v16H4zM8 8h3v3H8zM13 13h3v3h-3z';
  if (n.contains('filter')) return 'M4 6h16v4H4zM4 14h16v4H4z';
  return BmsIcons.box;
}

class _PartRow extends StatelessWidget {
  const _PartRow({required this.part, required this.last});
  final VanPart part;
  final bool last;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final out = part.qty == 0;
    final low = part.low;
    final color = out ? t.bad : (low ? t.warn : t.text);
    final ratio = (part.qty / part.max).clamp(0.0, 1.0);
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        border: last ? null : Border(bottom: BorderSide(color: t.line)),
      ),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(color: t.bg, borderRadius: BorderRadius.circular(13)),
            child: Center(child: BmsIcon(_partIcon(part.name), size: 20, color: t.text)),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Flexible(
                      child: Text(
                        part.name,
                        style: SvcText.strong(14, t.text),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      '${part.qty} / ${part.max}',
                      style: SvcText.s(13, color: color, weight: FontWeight.w800),
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: Container(
                    height: 8,
                    color: t.surf2,
                    alignment: Alignment.centerLeft,
                    child: FractionallySizedBox(
                      widthFactor: out ? 0 : ratio.clamp(0.06, 1.0),
                      child: DecoratedBox(
                        decoration: BoxDecoration(color: color, borderRadius: BorderRadius.circular(4)),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          if (low) ...[
            const SizedBox(width: 12),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(color: out ? t.badBg : t.warnBg, borderRadius: BorderRadius.circular(7)),
              child: Text(
                out ? 'Out' : 'Low',
                style: SvcText.s(10, color: color, weight: FontWeight.w800),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// "Parts for today's jobs": the parts the day's work orders need, with
/// their availability read from the van stock.
class _TodaysParts extends StatelessWidget {
  const _TodaysParts({required this.stock});
  final VanStock stock;

  static const _jobs = [
    ('Thermal pad', 'Temp sensor NTC', 'WO-1042'),
    ('Door lock', 'Door latch assembly', 'WO-1039'),
    ('92 mm fan', 'Cabinet fan 92 mm', 'WO-1045'),
  ];

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: t.surf,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: t.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Flexible(child: Text('Parts for today’s jobs', style: SvcText.strong(13, t.text))),
              Text(
                '${_jobs.length} jobs',
                style: SvcText.s(12, color: t.mute, weight: FontWeight.w700),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              for (final (i, j) in _jobs.indexed) ...[
                if (i > 0) const SizedBox(width: 6),
                Expanded(
                  child: _JobPart(label: j.$1, wo: j.$3, qty: stock.qtyOf(j.$2)),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _JobPart extends StatelessWidget {
  const _JobPart({required this.label, required this.wo, required this.qty});
  final String label;
  final String wo;
  final int qty;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final (dot, status) = qty == 0 ? (t.bad, 'missing') : (qty == 1 ? (t.warn, '1 left') : (t.accText, 'in van'));
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(color: t.bg, borderRadius: BorderRadius.circular(12)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 7,
                height: 7,
                decoration: BoxDecoration(color: dot, shape: BoxShape.circle),
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(label, style: SvcText.strong(12, t.text), maxLines: 1, overflow: TextOverflow.ellipsis),
              ),
            ],
          ),
          const SizedBox(height: 2),
          Text(
            '$wo · $status',
            style: SvcText.s(10, color: t.mute),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}
