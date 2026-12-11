import 'dart:async';

import 'package:bms_core/bms_core.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/format.dart';
import '../../../../core/rider_icons.dart';
import '../../../../core/rider_tokens.dart';
import '../../../../core/ui_state.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/rider_widgets.dart';
import '../../../../core/widgets/scooter_art.dart';
import '../../../account/domain/profile_models.dart';
import '../../../charging/presentation/widgets/charge_station_sheet.dart';
import '../../../stations/domain/station_models.dart';
import '../../../stations/presentation/widgets/navigate_to_station.dart';
import '../../../trip/domain/trip_plan.dart';
import '../cubit/home_cubit.dart';
import '../widgets/battery_sheet.dart';
import '../widgets/soc_ring.dart';

/// 03 Home — vehicle hero, battery ring, quick stats, best nearby station,
/// quick actions.
class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      bottom: false,
      child: BlocBuilder<HomeCubit, HomeState>(
        builder: (context, s) => switch (s.status) {
          LoadStatus.loading when s.profile == null => const _HomeLoading(),
          LoadStatus.failure when s.profile == null => Center(
            child: BmsErrorState(message: s.error ?? '', onRetry: context.read<HomeCubit>().load),
          ),
          _ => _HomeContent(state: s),
        },
      ),
    ),
  );
}

class _HomeLoading extends StatelessWidget {
  const _HomeLoading();
  @override
  Widget build(BuildContext context) => const Padding(
    padding: EdgeInsets.fromLTRB(20, 12, 20, 0),
    child: Column(
      children: [
        BmsSkeleton(height: 44),
        SizedBox(height: 14),
        BmsSkeleton(height: 200, radius: 28),
        SizedBox(height: 14),
        BmsSkeleton(height: 150, radius: 22),
        SizedBox(height: 14),
        BmsSkeleton(height: 140, radius: 20),
      ],
    ),
  );
}

class _HomeContent extends StatelessWidget {
  const _HomeContent({required this.state});
  final HomeState state;

  @override
  Widget build(BuildContext context) {
    final profile = state.profile!;
    final best = state.best;
    final stationId = state.defaultStationId;
    return RefreshIndicator(
      color: context.bms.accText,
      onRefresh: context.read<HomeCubit>().load,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, BmsNavBar.reservedHeight + 8),
        children: [
          FadeUp(child: _Greeting(profile: profile)),
          const SizedBox(height: 14),
          FadeUp(
            step: 1,
            child: _VehicleHero(state: state),
          ),
          const SizedBox(height: 14),
          FadeUp(
            step: 2,
            child: _BatteryAndStats(state: state),
          ),
          const SizedBox(height: 14),
          FadeUp(
            step: 3,
            child: _NearbySwaps(best: best, total: state.stations.where((s) => s.hasSwap).length),
          ),
          const SizedBox(height: 14),
          FadeUp(
            step: 4,
            child: _QuickActions(stationId: stationId, stations: state.stations, pack: state.selectedPack),
          ),
        ],
      ),
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting({required this.profile});
  final RiderProfile profile;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final rider = profile.rider;
    final unread = rider.unreadNotifications;
    return Row(
      children: [
        Semantics(
          button: true,
          label: 'Account, ${rider.fullName}',
          excludeSemantics: true,
          child: BmsPressable(
            circle: true,
            onTap: () => context.push(Routes.account),
            child: BmsAvatar(initials: rider.initials, background: t.surf2, foreground: t.text),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(RiderFormat.greeting(DateTime.now()), style: TextStyle(fontSize: 13, color: t.mute)),
              const SizedBox(height: 2),
              Text(
                rider.firstName,
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: t.text),
              ),
            ],
          ),
        ),
        Semantics(
          button: true,
          label: unread > 0 ? 'Notifications, $unread unread' : 'Notifications',
          excludeSemantics: true,
          child: SizedBox.square(
            dimension: 44,
            child: Stack(
              children: [
                RiderSquareButton(
                  icon: RiderIcons.bell,
                  label: 'Notifications',
                  iconSize: 20,
                  strokeWidth: 1.9,
                  onTap: () => context.go(Routes.support),
                ),
                if (unread > 0)
                  Positioned(
                    top: 7,
                    right: 8,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: t.acc,
                        shape: BoxShape.circle,
                        border: Border.all(color: t.surf, width: 2),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _VehicleHero extends StatefulWidget {
  const _VehicleHero({required this.state});
  final HomeState state;

  @override
  State<_VehicleHero> createState() => _VehicleHeroState();
}

/// Vehicle card. A rider with several vehicles swipes between them; the
/// dots and the battery stats below follow the vehicle in view.
class _VehicleHeroState extends State<_VehicleHero> {
  late final PageController _pages = PageController(initialPage: widget.state.vehicleIndex);

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  void _goTo(int index) {
    context.read<HomeCubit>().selectVehicle(index);
    if (_pages.hasClients && _pages.page?.round() != index) {
      _pages.animateToPage(index, duration: BmsMotion.medium, curve: Curves.easeOutCubic);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final profile = widget.state.profile!;
    final vehicles = profile.vehicles;
    final current = widget.state.vehicleIndex.clamp(0, vehicles.length - 1);
    final shown = vehicles[current];
    // The whole card is the tap target (battery details) and presses in as
    // one surface; the switch-vehicle chip inside keeps its own press.
    return SizedBox(
      height: 200,
      child: Semantics(
        button: true,
        label: '${shown.model}, ${shown.registration}. Battery details',
        child: BmsPressable(
          pressedScale: 0.98,
          borderRadius: BorderRadius.circular(28),
          decoration: BoxDecoration(
            color: t.surf,
            border: Border.all(color: t.line),
          ),
          onTap: () => showBatterySheet(context, profile, pack: profile.packFor(shown)),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28),
            child: Stack(
              children: [
                PageView.builder(
                  controller: _pages,
                  itemCount: vehicles.length,
                  onPageChanged: (i) => context.read<HomeCubit>().selectVehicle(i),
                  itemBuilder: (context, i) => _VehiclePage(
                    profile: profile,
                    vehicle: vehicles[i],
                    onSwitch: () => _switchVehicle(context, profile, current),
                  ),
                ),
                if (vehicles.length > 1)
                  Positioned(
                    left: 0,
                    right: 0,
                    bottom: 10,
                    child: Semantics(
                      label: 'Vehicle ${current + 1} of ${vehicles.length}. Swipe to change',
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (var i = 0; i < vehicles.length; i++) ...[
                            if (i > 0) const SizedBox(width: 5),
                            BmsPressable(
                              key: ValueKey(vehicles[i].id),
                              borderRadius: BorderRadius.circular(3),
                              onTap: () => _goTo(i),
                              child: AnimatedContainer(
                                duration: BmsMotion.fast,
                                width: i == current ? 16 : 5,
                                height: 5,
                                decoration: BoxDecoration(
                                  color: i == current ? t.text : t.surf2,
                                  borderRadius: BorderRadius.circular(3),
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _switchVehicle(BuildContext context, RiderProfile profile, int current) => showRiderSheet<void>(
    context,
    builder: (ctx) {
      final t = ctx.bms;
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Your vehicles',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700, color: t.text),
            ),
            const SizedBox(height: 12),
            for (final (i, v) in profile.vehicles.indexed) ...[
              if (i > 0) const SizedBox(height: 8),
              RiderCard(
                borderColor: i == current ? t.accText : null,
                padding: const EdgeInsets.all(14),
                onTap: () {
                  Navigator.of(ctx).pop();
                  _goTo(i);
                },
                child: Row(
                  children: [
                    BmsIcon(RiderIcons.scooter, size: 26, color: t.text, strokeWidth: 1.8),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Text(
                        '${v.model} · ${v.registration}',
                        style: TextStyle(fontSize: 15, fontWeight: FontWeight.w800, color: t.text),
                      ),
                    ),
                    if (i == current) BmsIcon(RiderIcons.check, size: 18, color: t.accText, strokeWidth: 2.4),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            Text(
              'Adding another vehicle is done at a SnapGo station during KYC.',
              style: TextStyle(fontSize: 12, color: t.mute),
            ),
          ],
        ),
      );
    },
  );
}

/// One vehicle in the hero carousel.
class _VehiclePage extends StatelessWidget {
  const _VehiclePage({required this.profile, required this.vehicle, required this.onSwitch});
  final RiderProfile profile;
  final Vehicle vehicle;
  final VoidCallback onSwitch;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final r = context.rider;
    final v = vehicle;
    return Stack(
      children: [
        if (t.isDark)
          Positioned.fill(
            child: Align(
              alignment: Alignment.topCenter,
              child: Container(
                width: 240,
                height: 190,
                decoration: BoxDecoration(
                  gradient: RadialGradient(colors: [r.spot, r.spot.withValues(alpha: 0)]),
                ),
              ),
            ),
          ),
        Positioned(
          left: 0,
          right: 0,
          top: 126,
          child: Center(child: Pedestal(width: 320, height: 64, shadowColor: t.acc)),
        ),
        Positioned(
          left: 0,
          right: 0,
          top: t.isDark ? 2 : 18,
          child: Center(
            // Rides in from the right (artifact `ride`), then keeps bobbing.
            child: RideIn(
              child: Bob(
                distance: t.isDark ? -5 : -8,
                duration: Duration(milliseconds: t.isDark ? 2000 : 1100),
                child: ScooterArt(width: t.isDark ? 156 : 142, view: ScooterView.hero),
              ),
            ),
          ),
        ),
        Positioned(
          left: 18,
          top: 16,
          right: 16,
          child: Row(
            children: [
              Semantics(
                button: true,
                label: 'Switch vehicle, ${v.model}',
                excludeSemantics: true,
                child: BmsPressable(
                  onTap: onSwitch,
                  child: Row(
                    children: [
                      Text(
                        v.model,
                        style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700, color: t.text),
                      ),
                      const SizedBox(width: 4),
                      BmsIcon(RiderIcons.chevronDown, size: 16, color: t.text),
                    ],
                  ),
                ),
              ),
              const Spacer(),
              RiderPill(
                label: v.state.label,
                background: t.acc,
                foreground: RiderColors.ink,
                dot: true,
                blink: true,
              ),
            ],
          ),
        ),
        Positioned(
          left: 18,
          top: 42,
          child: Text(v.registration, style: TextStyle(fontSize: 12, letterSpacing: 0.48, color: t.mute)),
        ),
      ],
    );
  }
}

class _BatteryAndStats extends StatelessWidget {
  const _BatteryAndStats({required this.state});
  final HomeState state;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final pack = state.selectedPack!;
    final lastSwap = pack.lastSwapAt;
    final dark = t.isDark;
    final fg = dark ? RiderColors.nearWhite : t.text;
    final tiles = [
      ('${pack.rangeKm} km', 'range', RiderIcons.road),
      ('${pack.healthPct}%', 'health', RiderIcons.heart),
      // How long since this pack was swapped in: tells the rider at a glance
      // whether a swap is due (was "14/mo", which said little).
      (lastSwap == null ? 'None' : BmsFormat.ago(lastSwap, DateTime.now()), 'last swap', RiderIcons.swap),
      (BmsFormat.inr(state.wallet?.balanceInr ?? 0), 'wallet', RiderIcons.wallet),
    ];
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Semantics(
          label: 'Battery ${pack.soc} percent, ${pack.socLabel}. Pack ${pack.id}',
          excludeSemantics: true,
          child: Container(
            width: 132,
            constraints: const BoxConstraints(minHeight: 150),
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: dark ? t.hero : t.surf,
              borderRadius: BorderRadius.circular(22),
              border: dark ? null : Border.all(color: t.line),
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                SocRing(
                  value: pack.soc / 100,
                  size: 96,
                  stroke: 8 * 96 / 108,
                  track: dark ? const Color(0x14FFFFFF) : t.surf2,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text.rich(
                        TextSpan(
                          text: '${pack.soc}',
                          children: const [TextSpan(text: '%', style: TextStyle(fontSize: 14))],
                        ),
                        style: TextStyle(
                          fontSize: 28,
                          height: 1,
                          fontWeight: FontWeight.w700,
                          letterSpacing: -1.1,
                          color: fg,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        pack.socLabel,
                        style: TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
                          color: dark ? RiderColors.lime : t.accText,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  'Pack ${pack.id}',
                  style: TextStyle(
                    fontSize: 11,
                    letterSpacing: 0.44,
                    color: dark ? RiderColors.muteOnDark : t.mute,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            children: [
              for (var row = 0; row < 2; row++) ...[
                if (row > 0) const SizedBox(height: 10),
                Row(
                  children: [
                    for (var col = 0; col < 2; col++) ...[
                      if (col > 0) const SizedBox(width: 10),
                      Expanded(child: _StatTile(data: tiles[row * 2 + col])),
                    ],
                  ],
                ),
              ],
            ],
          ),
        ),
      ],
    );
  }
}

/// Read-only status tile (range / health / swaps / wallet). Deliberately not
/// tappable: navigation lives in the quick actions and the bottom tabs.
class _StatTile extends StatelessWidget {
  const _StatTile({required this.data});
  final (String, String, String) data;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final (value, label, icon) = data;
    return Semantics(
      label: '$label $value',
      excludeSemantics: true,
      child: Container(
        constraints: const BoxConstraints(minHeight: 70),
        decoration: BoxDecoration(
          color: t.surf,
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: t.line),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              value,
              maxLines: 1,
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.w700, color: t.text),
            ),
            const SizedBox(height: 4),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                BmsIcon(icon, size: 13, color: t.accText, strokeWidth: 2.2),
                const SizedBox(width: 5),
                Text(label, style: TextStyle(fontSize: 11, color: t.mute)),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _NearbySwaps extends StatelessWidget {
  const _NearbySwaps({required this.best, required this.total});
  final RiderStation? best;
  final int total;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final r = context.rider;
    final s = best;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            const Kicker('Nearby swaps'),
            const Spacer(),
            Semantics(
              button: true,
              child: BmsPressable(
                onTap: () => context.go(Routes.stations),
                child: Row(
                  children: [
                    Text(
                      'See all $total',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: t.mute),
                    ),
                    BmsIcon(RiderIcons.chevronRight, size: 14, color: t.mute),
                  ],
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (s == null)
          const BmsEmptyState(
            title: 'No stations nearby',
            message: 'Move closer to the city or check back soon.',
            icon: RiderIcons.pin,
            tone: BmsTone.mute,
          )
        else
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned(
                  left: 24,
                  right: 24,
                  bottom: -10,
                  height: 40,
                  child: _Peek(color: r.stack2, radius: 18),
                ),
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: -5,
                  height: 40,
                  child: _Peek(color: r.stack1, radius: 19),
                ),
                _BestCard(station: s),
              ],
            ),
          ),
      ],
    );
  }
}

class _Peek extends StatelessWidget {
  const _Peek({required this.color, required this.radius});
  final Color color;
  final double radius;
  @override
  Widget build(BuildContext context) => Container(
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.vertical(bottom: Radius.circular(radius)),
      border: Border.all(color: context.bms.line),
    ),
  );
}

class _BestCard extends StatelessWidget {
  const _BestCard({required this.station});
  final RiderStation station;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final s = station;
    final reachColor = switch (s.reach) {
      Reachability.reachable => t.accText,
      Reachability.tight => t.warn,
      Reachability.outOfRange => context.rider.critText,
    };
    final card = Container(
      decoration: BoxDecoration(
        color: t.surf,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: s.isBest ? t.accText : t.line),
      ),
      clipBehavior: Clip.antiAlias,
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    Container(
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(color: t.acc, borderRadius: BorderRadius.circular(12)),
                      alignment: Alignment.center,
                      child: const RiderFilledIcon.bolt(color: RiderColors.ink),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            s.name,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: t.text),
                          ),
                          Text(s.distanceLabel, style: TextStyle(fontSize: 12, color: t.mute)),
                        ],
                      ),
                    ),
                    if (s.isBest)
                      Container(
                        padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
                        decoration: BoxDecoration(color: t.chip, borderRadius: BorderRadius.circular(6)),
                        child: Text(
                          'BEST',
                          style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.4,
                            color: t.accText,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    _Chip(
                      icon: RiderFilledIcon.bolt(size: 12, color: t.text),
                      label: '${s.packsReady}',
                      semantics: '${s.packsReady} packs ready',
                    ),
                    const SizedBox(width: 6),
                    _Chip(
                      icon: BmsIcon(RiderIcons.plug, size: 12, color: t.text, strokeWidth: 2.2),
                      label: '${s.chargersFree}',
                      semantics: '${s.chargersFree} chargers free',
                    ),
                    const SizedBox(width: 6),
                    Container(
                      width: 6,
                      height: 6,
                      decoration: BoxDecoration(color: reachColor, shape: BoxShape.circle),
                    ),
                    const SizedBox(width: 5),
                    Text(
                      s.reach.label,
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: reachColor),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                Row(
                  children: [
                    Expanded(
                      child: _CardButton(
                        label: 'Navigate',
                        icon: RiderIcons.navigate,
                        background: t.surf2,
                        foreground: t.text,
                        onTap: () => navigateToStation(context, s),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _CardButton(
                        label: 'Reserve',
                        icon: RiderIcons.bookmark,
                        background: t.acc,
                        foreground: RiderColors.ink,
                        onTap: () => context.push(Routes.reserve(s.id)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
    if (!s.isBest) return card;
    // Artifact `sweep`: a 60×2 lime segment. It now travels the card's whole
    // rounded border (one continuous lap) instead of running off the top edge.
    return LoopAnimation(
      duration: const Duration(milliseconds: 5200),
      builder: (_, v, child) => CustomPaint(
        foregroundPainter: BorderSweepPainter(progress: v, color: t.acc, radius: 20),
        child: child,
      ),
      child: card,
    );
  }
}

/// Paints a [length]-long segment travelling round a rounded-rect border.
/// The segment sits exactly on the card's 1px border (inset by half its own
/// stroke), so it never crosses the edge or touches neighbouring widgets.
class BorderSweepPainter extends CustomPainter {
  BorderSweepPainter({
    required this.progress,
    required this.color,
    required this.radius,
    this.length = 60,
    this.strokeWidth = 2,
  });

  final double progress;
  final Color color;
  final double radius;
  final double length;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final inset = strokeWidth / 2;
    final rect = (Offset.zero & size).deflate(inset);
    final path = Path()..addRRect(RRect.fromRectAndRadius(rect, Radius.circular(radius - inset)));
    final metric = path.computeMetrics().first;
    final total = metric.length;
    final start = progress * total;
    final end = start + length;
    final segment = metric.extractPath(start, end.clamp(0, total));
    if (end > total) segment.addPath(metric.extractPath(0, end - total), Offset.zero);
    canvas.drawPath(
      segment,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(BorderSweepPainter old) => old.progress != progress || old.color != color || old.radius != radius;
}

class _Chip extends StatelessWidget {
  const _Chip({required this.icon, required this.label, required this.semantics});
  final Widget icon;
  final String label;
  final String semantics;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Semantics(
      label: semantics,
      excludeSemantics: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(color: t.surf2, borderRadius: BorderRadius.circular(10)),
        child: Row(
          children: [
            icon,
            const SizedBox(width: 4),
            Text(
              label,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: t.text),
            ),
          ],
        ),
      ),
    );
  }
}

class _CardButton extends StatelessWidget {
  const _CardButton({
    required this.label,
    required this.icon,
    required this.background,
    required this.foreground,
    required this.onTap,
  });

  final String label;
  final String icon;
  final Color background;
  final Color foreground;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => SizedBox(
    height: 38,
    child: BmsTap(
      onTap: onTap,
      radius: 12,
      color: background,
      // Lime "Reserve" is the card's primary action; "Navigate" stays flat.
      glow: background == context.bms.acc,
      semanticLabel: label,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          BmsIcon(icon, size: 14, color: foreground),
          const SizedBox(width: 6),
          Text(
            label,
            style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: foreground),
          ),
        ],
      ),
    ),
  );
}

/// Route icon: two stops joined by an S-shaped path.
const _tripIcon =
    'M5 19a2 2 0 1 0 0-4 2 2 0 0 0 0 4zM19 9a2 2 0 1 0 0-4 2 2 0 0 0 0 4zM7 17h8a3 3 0 0 0 0-6H9a3 3 0 0 1 0-6h8';

class _QuickActions extends StatelessWidget {
  const _QuickActions({required this.stationId, required this.stations, required this.pack});
  final String stationId;
  final List<RiderStation> stations;
  final BatteryPack? pack;

  /// Charge asks where (location + station picker) instead of assuming the
  /// best station.
  Future<void> _charge(BuildContext context) async {
    final id = await showChargeStationSheet(context, stations: stations, initialId: stationId);
    if (id != null && context.mounted) unawaited(context.push(Routes.charging(id)));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final actions = [
      ('Reserve', RiderIcons.bookmark, () => context.push(Routes.reserve(stationId))),
      ('Charge', RiderIcons.plug, () => _charge(context)),
      ('Scan', RiderIcons.scan, () => context.go(Routes.swapStart(stationId, from: Routes.home))),
      ('Plan trip', _tripIcon, () => context.push(Routes.trip, extra: TripDraft.forPack(pack))),
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          for (final (label, icon, onTap) in actions)
            Semantics(
              button: true,
              label: label,
              excludeSemantics: true,
              child: BmsPressable(
                key: ValueKey(label),
                onTap: onTap,
                child: SizedBox(
                  width: 64,
                  child: Column(
                    children: [
                      Container(
                        width: 52,
                        height: 52,
                        decoration: BoxDecoration(
                          color: t.surf,
                          shape: BoxShape.circle,
                          border: Border.all(color: t.line),
                        ),
                        alignment: Alignment.center,
                        child: BmsIcon(icon, size: 21, color: t.accText, strokeWidth: 1.9),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        label,
                        style: TextStyle(fontSize: 11, fontWeight: FontWeight.w500, color: t.mute),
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
