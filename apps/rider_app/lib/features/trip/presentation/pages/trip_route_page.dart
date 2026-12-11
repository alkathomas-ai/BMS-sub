import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/rider_icons.dart';
import '../../../../core/rider_tokens.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/rider_widgets.dart';
import '../../../stations/presentation/widgets/station_widgets.dart' show popOr;
import '../../domain/trip_plan.dart';
import '../widgets/trip_widgets.dart';

/// Trip 02 · Route and charge check: route sketch, where the charge runs out,
/// charge bar and the swap stations on the way. UI only (demo route).
class TripRoutePage extends StatefulWidget {
  const TripRoutePage({super.key, this.initial = const TripDraft()});
  final TripDraft initial;

  @override
  State<TripRoutePage> createState() => _TripRoutePageState();
}

class _TripRoutePageState extends State<TripRoutePage> {
  late TripDraft _trip = widget.initial;

  void _back() => popOr(context, () => context.go(Routes.trip));

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final trip = _trip;
    final stops = trip.routeStops;
    final sel = trip.selectedStop;
    final top = MediaQuery.paddingOf(context).top;
    final mapHeight = 300 + top;
    return Scaffold(
      backgroundColor: t.bg,
      body: Stack(
        children: [
          Positioned(
            left: 0,
            right: 0,
            top: 0,
            height: mapHeight + 30,
            child: _RouteSketch(trip: trip, topInset: top),
          ),
          Positioned(
            left: 20,
            top: top + 10,
            child: FadeUp(
              dy: -12,
              child: RiderSquareButton(
                icon: RiderIcons.chevronLeft,
                label: 'Back',
                bordered: false,
                onTap: _back,
              ),
            ),
          ),
          Positioned.fill(
            top: mapHeight,
            child: FadeUp(
              dy: 40,
              child: Container(
                decoration: BoxDecoration(
                  color: context.rider.sheet,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                  boxShadow: const [BoxShadow(color: Color(0x140A0C0F), offset: Offset(0, -12), blurRadius: 30)],
                ),
                child: Column(
                  children: [
                    Expanded(
                      child: ListView(
                        padding: const EdgeInsets.fromLTRB(20, 18, 20, 16),
                        children: [
                          _Summary(trip: trip),
                          const SizedBox(height: 12),
                          FadeUp(step: 1, child: _ChargeBar(trip: trip)),
                          const SizedBox(height: 12),
                          const Kicker('Swap stations on the way'),
                          const SizedBox(height: 8),
                          for (final (i, s) in stops.indexed) ...[
                            if (i > 0) const SizedBox(height: 8),
                            FadeUp(
                              step: 2 + i,
                              child: _StopRow(
                                trip: trip,
                                stop: s,
                                selected: s == sel,
                                onTap: () => setState(() => _trip = trip.copyWith(stop: TripDraft.stops.indexOf(s))),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.fromLTRB(20, 0, 20, 16 + MediaQuery.paddingOf(context).bottom),
                      child: TripPrimaryButton(
                        label: 'Hold a pack at ${sel.short}',
                        leadingIcon: RiderIcons.bookmark,
                        onTap: () => context.push(Routes.tripReady, extra: trip),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Summary extends StatelessWidget {
  const _Summary({required this.trip});
  final TripDraft trip;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final swaps = trip.swapsNeeded;
    final badge = swaps == 0 ? 'No swap needed' : '$swaps swap needed';
    final badgeColor = swaps == 0 ? t.accText : t.warn;
    return Row(
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Semantics(
                header: true,
                child: Text(
                  '${trip.dest.km} km · ${trip.dest.duration}',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: t.text),
                ),
              ),
              Text(
                '${trip.from.split(',').first} → ${trip.dest.name} · ${trip.mode.label} mode',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12, color: t.mute),
              ),
            ],
          ),
        ),
        const SizedBox(width: 10),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: badgeColor.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Text(
            badge,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: badgeColor),
          ),
        ),
      ],
    );
  }
}

/// Charge used before the swap (lime) and after it (green), with a marker
/// at the swap stop.
class _ChargeBar extends StatelessWidget {
  const _ChargeBar({required this.trip});
  final TripDraft trip;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final s = trip.selectedStop;
    final f = (s.km / trip.dest.km).clamp(0.0, 1.0);
    final arrive = trip.arriveAfterSwapAt(s);
    final arriveColor = arrive < 15 ? t.warn : t.accText;
    final caption = TextStyle(fontSize: 12, color: t.text.withValues(alpha: 0.8));
    return RiderCard(
      radius: 18,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      semanticLabel:
          'Leave with ${trip.soc} percent. ${s.short}, ${trip.leftAt(s)} percent left. Arrive with $arrive percent.',
      child: ExcludeSemantics(
        child: Column(
          children: [
            SizedBox(
              height: 20,
              child: LayoutBuilder(
                builder: (_, c) {
                  final x = c.maxWidth * f;
                  return Stack(
                    clipBehavior: Clip.none,
                    children: [
                      Positioned(
                        left: 0,
                        right: 0,
                        top: 5,
                        height: 10,
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(5),
                          child: Row(
                            children: [
                              AnimatedContainer(duration: BmsMotion.medium, width: x, color: t.acc),
                              Expanded(child: Container(color: t.accText)),
                            ],
                          ),
                        ),
                      ),
                      AnimatedPositioned(
                        duration: BmsMotion.medium,
                        left: x - 2,
                        top: 0,
                        width: 4,
                        height: 20,
                        child: DecoratedBox(
                          decoration: BoxDecoration(color: t.text, borderRadius: BorderRadius.circular(2)),
                        ),
                      ),
                    ],
                  );
                },
              ),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Leave ${trip.soc}%', style: caption),
                Text('${s.short} · ${trip.leftAt(s)}% left', style: caption),
                Text(
                  'Arrive $arrive%',
                  style: caption.copyWith(fontWeight: FontWeight.w700, color: arriveColor),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _StopRow extends StatelessWidget {
  const _StopRow({required this.trip, required this.stop, required this.selected, required this.onTap});
  final TripDraft trip;
  final TripStop stop;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final arrive = trip.arriveAfterSwapAt(stop);
    final best = stop == trip.bestStop;
    final low = arrive < 15;
    final (tag, tagColor) = best
        ? ('Best stop', t.accText)
        : low
        ? ('Low on arrival', t.warn)
        : ('Possible', t.text.withValues(alpha: 0.8));
    final sub = 'km ${stop.km} · ${stop.packs} charged packs · ${stop.detour}';
    return Semantics(
      button: true,
      selected: selected,
      label: '${stop.name}, $sub, $tag, arrive $arrive percent',
      excludeSemantics: true,
      child: BmsTap(
        key: ValueKey(stop.name),
        onTap: onTap,
        radius: 18,
        color: t.surf,
        border: Border.all(color: selected ? t.accText : t.line, width: 1.5),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
        child: Row(
          children: [
            Container(
              width: 36,
              height: 36,
              decoration: BoxDecoration(
                color: selected ? t.acc : t.surf2,
                borderRadius: BorderRadius.circular(12),
              ),
              alignment: Alignment.center,
              child: RiderFilledIcon.bolt(size: 15, color: selected ? t.onAcc : t.text),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    stop.name,
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: t.text),
                  ),
                  Text(
                    sub,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(fontSize: 12, color: t.mute),
                  ),
                ],
              ),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  tag,
                  style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: tagColor),
                ),
                Text('arrive $arrive%', style: TextStyle(fontSize: 12, color: t.mute)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Stylised route map (390×330 design space, scaled to cover): the route
/// draws in, the dotted red tail shows where the charge would run out, and
/// stop pins follow the selection.
class _RouteSketch extends StatelessWidget {
  const _RouteSketch({required this.trip, required this.topInset});
  final TripDraft trip;
  final double topInset;

  static const _pins = <String, Offset>{
    'Kaloor': Offset(138, 250),
    'Edappally': Offset(160, 214),
    'Aluva': Offset(196, 160),
  };

  @override
  Widget build(BuildContext context) {
    final r = context.rider;
    final t = context.bms;
    final sel = trip.selectedStop;
    final reduce = reduceMotion(context);
    return Semantics(
      image: true,
      label:
          'Route map from ${trip.from} to ${trip.dest.name} with swap stations at '
          '${trip.routeStops.map((s) => s.short).join(', ')}',
      excludeSemantics: true,
      child: ColoredBox(
        color: r.map,
        child: Padding(
          padding: EdgeInsets.only(top: topInset),
          child: ClipRect(
            child: FittedBox(
              fit: BoxFit.cover,
              alignment: Alignment.topCenter,
              child: SizedBox(
                width: 390,
                height: 330,
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Positioned.fill(
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: reduce ? 1 : 0, end: 1),
                        duration: const Duration(milliseconds: 1400),
                        curve: const Cubic(0.16, 1, 0.3, 1),
                        builder: (_, v, _) => CustomPaint(
                          painter: _RoutePainter(
                            progress: v,
                            water: r.water,
                            road: r.roadMajor,
                            route: t.accText,
                            bad: t.bad,
                            start: t.text,
                            showRunOut: !trip.coversTrip,
                          ),
                        ),
                      ),
                    ),
                    if (!trip.coversTrip) ...[
                      Positioned(
                        left: 250 - 22,
                        top: 92 - 22,
                        child: PulseHalo(size: 44, color: t.bad.withValues(alpha: 0.5)),
                      ),
                      Positioned(
                        left: 232,
                        top: 106,
                        child: _Tag(
                          text: 'Runs out here · km ${trip.runsOutAtKm}',
                          background: t.surf,
                          foreground: t.bad,
                        ),
                      ),
                    ],
                    Positioned(
                      left: 196,
                      top: 14,
                      child: _Tag(text: trip.dest.name, background: t.text, foreground: t.bg),
                    ),
                    for (final s in trip.routeStops)
                      if (_pins[s.short] case final p?)
                        Positioned(
                          left: p.dx,
                          top: p.dy,
                          child: _StopPin(label: s.short, selected: s == sel),
                        ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Tag extends StatelessWidget {
  const _Tag({required this.text, required this.background, required this.foreground});
  final String text;
  final Color background;
  final Color foreground;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(8),
      boxShadow: const [BoxShadow(color: Color(0x1F0A0C0F), offset: Offset(0, 4), blurRadius: 12)],
    ),
    child: Text(
      text,
      style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: foreground),
    ),
  );
}

class _StopPin extends StatelessWidget {
  const _StopPin({required this.label, required this.selected});
  final String label;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final bg = selected ? RiderColors.cabinetBar : RiderColors.white;
    final fg = selected ? RiderColors.lime : RiderColors.ink;
    return AnimatedContainer(
      duration: BmsMotion.medium,
      height: 28,
      padding: const EdgeInsets.fromLTRB(5, 0, 9, 0),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(14),
        boxShadow: const [BoxShadow(color: Color(0x290A0C0F), offset: Offset(0, 4), blurRadius: 12)],
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 18,
            height: 18,
            decoration: BoxDecoration(
              color: selected ? const Color(0x33C8F560) : RiderColors.lime,
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: RiderFilledIcon.bolt(size: 10, color: fg),
          ),
          const SizedBox(width: 5),
          Text(
            label,
            style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: fg),
          ),
        ],
      ),
    );
  }
}

class _RoutePainter extends CustomPainter {
  _RoutePainter({
    required this.progress,
    required this.water,
    required this.road,
    required this.route,
    required this.bad,
    required this.start,
    required this.showRunOut,
  });

  final double progress;
  final Color water;
  final Color road;
  final Color route;
  final Color bad;
  final Color start;
  final bool showRunOut;

  static const _route = [
    Offset(120, 300),
    Offset(130, 268),
    Offset(150, 232),
    Offset(185, 178),
    Offset(215, 140),
    Offset(250, 92),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    Paint stroke(Color c, double w) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = w
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    canvas
      ..drawPath(
        Path()
          ..moveTo(-10, 120)
          ..cubicTo(80, 150, 120, 90, 200, 110)
          ..cubicTo(280, 130, 330, 80, 400, 100),
        stroke(water, 14),
      )
      ..drawPath(
        Path()
          ..moveTo(20, 330)
          ..lineTo(90, 200)
          ..lineTo(60, 40)
          ..moveTo(200, 330)
          ..lineTo(240, 220)
          ..lineTo(360, 160)
          ..moveTo(0, 260)
          ..lineTo(390, 230)
          ..moveTo(300, 330)
          ..lineTo(330, 0),
        stroke(road, 5),
      );

    final path = Path()..moveTo(_route.first.dx, _route.first.dy);
    for (final p in _route.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    // The leg past the run-out point continues dotted in red (or solid when
    // the charge covers the whole trip).
    final tail = Path()
      ..moveTo(250, 92)
      ..lineTo(290, 46);
    for (final m in path.computeMetrics()) {
      canvas.drawPath(m.extractPath(0, m.length * progress), stroke(route, 6));
    }
    if (progress >= 1) {
      if (showRunOut) {
        for (final m in tail.computeMetrics()) {
          for (var d = 0.0; d < m.length; d += 11) {
            canvas.drawPath(m.extractPath(d, d + 2), stroke(bad, 5));
          }
        }
      } else {
        canvas.drawPath(tail, stroke(route, 6));
      }
    }

    canvas
      ..drawCircle(const Offset(120, 300), 8, Paint()..color = RiderColors.white)
      ..drawCircle(const Offset(120, 300), 8, stroke(start, 3))
      ..drawRRect(
        RRect.fromRectAndRadius(const Rect.fromLTWH(282, 38, 16, 16), const Radius.circular(4)),
        Paint()..color = start,
      );
    if (showRunOut) canvas.drawCircle(const Offset(250, 92), 7, Paint()..color = bad);
  }

  @override
  bool shouldRepaint(_RoutePainter old) =>
      old.progress != progress ||
      old.showRunOut != showRunOut ||
      old.route != route ||
      old.water != water ||
      old.start != start;
}
