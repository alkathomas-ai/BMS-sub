import 'package:bms_auth/bms_auth.dart';
import 'package:bms_core/bms_core.dart';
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
import '../../data/onboarding_repository.dart';
import '../cubit/onboarding_cubit.dart';

/// Site checks (spec §7.2, SM-UI-v2 tile labels + glyphs).
const siteChecks = [
  'Level floor',
  '3-phase power',
  'Covered space',
  'Rider parking',
  '4G signal',
];

const _siteCheckIcons = [
  'M3 20h18M6 16h12M9 12h6',
  'M13 2L4 14h7l-1 8 9-12h-7z',
  'M3 11l9-7 9 7M5 10v10h14V10',
  'M5 21V4h7a5 5 0 0 1 0 10H5',
  'M5 20v-3M10 20v-7M15 20V9M20 20V5',
];

const _uploadGlyph = 'M12 16V4M7 9l5-5 5 5M4 15v3a2 2 0 0 0 2 2h12a2 2 0 0 0 2-2v-3';
const _maxSitePhotos = 6;

/// Grows a fixed tile height with the user's text scale.
double _ts(BuildContext c, double v) => MediaQuery.textScalerOf(c).scale(v);

/// SE 08 Site visit · Station 7 (job SV-0412).
class SiteVisitPage extends StatelessWidget {
  const SiteVisitPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => OnboardingCubit(di<OnboardingRepository>()),
    child: const FeedbackListener<OnboardingCubit, OnboardingState>(child: _SiteVisitView()),
  );
}

class _SiteVisitView extends StatefulWidget {
  const _SiteVisitView();

  @override
  State<_SiteVisitView> createState() => _SiteVisitViewState();
}

class _SiteVisitViewState extends State<_SiteVisitView> {
  final Set<int> _checks = {};
  int _cab = 2;
  int _bat = 24;
  int _chg = 2;
  int _photos = 0;

  void _back() => context.canPop() ? context.pop() : context.go(Routes.seJobs);

  void _addPhoto() => setState(() => _photos = (_photos + 1).clamp(0, _maxSitePhotos));

  Future<void> _submit(OnboardingCubit c) async {
    final me = di<AuthCubit>().state.user;
    await c.submitSiteReport(
      SiteReport(
        checks: [for (final i in _checks.toList()..sort()) siteChecks[i]],
        cabinets: _cab,
        batteries: _bat,
        chargers: _chg,
        photos: _photos,
        sentAt: di<Clock>().now(),
        engineerName: me?.name ?? 'Engineer',
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return BlocBuilder<OnboardingCubit, OnboardingState>(
      builder: (context, s) {
        final c = context.read<OnboardingCubit>();
        final r = s.request;
        if (s.status != LoadStatus.ready || r == null) {
          return SvcStatusPage(status: s.status, error: s.error, onRetry: c.retry);
        }
        final report = r.siteReport;
        if (r.stage != OnboardingStage.siteInspection && report != null) return _Done(request: r, report: report);
        if (r.stage != OnboardingStage.siteInspection || r.rejected) {
          return const SvcStatusPage(status: LoadStatus.ready, notFound: true);
        }
        final ready = _checks.length == siteChecks.length && _photos >= 1;
        return SvcScreen(
          gap: 12,
          bottomBar: _SendButton(
            ready: ready,
            busy: s.busy,
            hint: _checks.length < siteChecks.length ? 'Finish the site checks' : 'Add at least one photo',
            onTap: () => _submit(c),
          ),
          children: [
            SvcHeaderRow(
              onBack: _back,
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'SITE VISIT · ${r.siteJobId} · FOR SERVICE MANAGER',
                    style: SvcText.s(12, color: t.accText, weight: FontWeight.w700),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text('${r.stationName} · ${r.area}', style: SvcText.h1(20, t.text), maxLines: 1),
                ],
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Site checks', style: SvcText.strong(14, t.text)),
                Text(
                  '${_checks.length} of 5',
                  style: SvcText.s(12, color: t.accText, weight: FontWeight.w800),
                ),
              ],
            ),
            GridView(
              gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 3,
                mainAxisSpacing: 8,
                crossAxisSpacing: 8,
                mainAxisExtent: _ts(context, 82),
              ),
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                for (final (i, label) in siteChecks.indexed)
                  _CheckTile(
                    label: label,
                    icon: _siteCheckIcons[i],
                    on: _checks.contains(i),
                    onTap: () => setState(() => _checks.contains(i) ? _checks.remove(i) : _checks.add(i)),
                  ),
                _DashedTile(
                  label: '$_photos photos',
                  icon: 'M4 8h3l2-3h6l2 3h3v11H4zM12 17a3.5 3.5 0 1 0 0-7 3.5 3.5 0 0 0 0 7z',
                  color: t.mute,
                  border: t.line2,
                  radius: 18,
                  height: 82,
                  onTap: null,
                ),
              ],
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: t.surf,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: t.line),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('What this site can take', style: SvcText.strong(14, t.text)),
                  const SizedBox(height: 10),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: _CapTile(
                          kind: _CapKind.cabinet,
                          label: 'Cabinets',
                          value: _cab,
                          onMinus: _cab > 0 ? () => setState(() => _cab--) : null,
                          onPlus: _cab < 4 ? () => setState(() => _cab++) : null,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _CapTile(
                          kind: _CapKind.battery,
                          label: 'Batteries',
                          value: _bat,
                          onMinus: _bat > 0 ? () => setState(() => _bat -= 4) : null,
                          onPlus: _bat < 48 ? () => setState(() => _bat += 4) : null,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Expanded(
                        child: _CapTile(
                          kind: _CapKind.charger,
                          label: 'Chargers',
                          value: _chg,
                          onMinus: _chg > 0 ? () => setState(() => _chg--) : null,
                          onPlus: _chg < 4 ? () => setState(() => _chg++) : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    '$_cab cabinets × 12 bays · $_bat packs to start · $_chg AC chargers',
                    style: SvcText.s(12, color: t.mute),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
              decoration: BoxDecoration(
                color: t.surf,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: t.line),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Flexible(child: Text('Photos and notes', style: SvcText.strong(14, t.text))),
                      Text(
                        '$_photos added',
                        style: SvcText.s(12, color: t.accText, weight: FontWeight.w700),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  GridView(
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 4,
                      mainAxisSpacing: 8,
                      crossAxisSpacing: 8,
                      mainAxisExtent: _ts(context, 64),
                    ),
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    children: [
                      for (var i = 0; i < _photos; i++)
                        Container(
                          decoration: BoxDecoration(color: t.surf2, borderRadius: BorderRadius.circular(14)),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              BmsIcon(SvcIcons.cameraAlt, size: 18, color: t.mute),
                              const SizedBox(height: 4),
                              Text(
                                i == 0
                                    ? 'Front'
                                    : i == 1
                                    ? 'Power'
                                    : 'Photo ${i + 1}',
                                style: SvcText.s(11, color: t.text, weight: FontWeight.w700),
                              ),
                            ],
                          ),
                        ),
                      if (_photos < _maxSitePhotos) ...[
                        _DashedTile(
                          label: 'Camera',
                          icon: SvcIcons.cameraAlt,
                          color: t.text,
                          border: t.line,
                          semantic: 'Camera',
                          onTap: _addPhoto,
                        ),
                        _DashedTile(
                          label: 'Upload',
                          icon: _uploadGlyph,
                          color: t.text,
                          border: t.line,
                          semantic: 'Upload',
                          onTap: _addPhoto,
                        ),
                      ],
                    ],
                  ),
                  const SizedBox(height: 10),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(color: t.bg, borderRadius: BorderRadius.circular(14)),
                    child: Text(
                      '“Power room is behind the shop. Key is with the security guard.”',
                      style: SvcText.s(13, color: t.text, height: 1.4),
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

class _SendButton extends StatelessWidget {
  const _SendButton({required this.ready, required this.busy, required this.hint, required this.onTap});
  final bool ready;
  final bool busy;
  final String hint;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final fg = ready ? t.onAcc : t.mute;
    return Semantics(
      button: true,
      enabled: ready && !busy,
      label: ready ? 'Send site report' : hint,
      excludeSemantics: true,
      child: BmsPressable(
        onTap: ready && !busy ? onTap : null,
        borderRadius: BorderRadius.circular(18),
        decoration: BoxDecoration(color: ready ? t.acc : t.surf2),
        child: SizedBox(
          height: _ts(context, 56),
          width: double.infinity,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                busy ? 'Sending…' : 'Send site report',
                style: SvcText.s(16, color: fg, weight: FontWeight.w800, height: 1.15),
              ),
              Text(
                ready ? 'Service Manager reviews it next' : hint,
                style: SvcText.s(11, color: fg.withValues(alpha: .8), weight: FontWeight.w700, height: 1.15),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _CheckTile extends StatelessWidget {
  const _CheckTile({required this.label, required this.icon, required this.on, required this.onTap});
  final String label;
  final String icon;
  final bool on;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Semantics(
      checked: on,
      button: true,
      label: label,
      excludeSemantics: true,
      child: BmsPressable(
        onTap: onTap,
        borderRadius: BorderRadius.circular(18),
        decoration: BoxDecoration(
          color: t.surf,
          border: Border.fromBorderSide(BorderSide(color: on ? t.accText : t.line, width: 1.5)),
        ),
        child: Stack(
          children: [
            Center(
              child: Padding(
                padding: const EdgeInsets.all(6),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    BmsIcon(icon, size: 22, color: on ? t.accText : t.mute),
                    const SizedBox(height: 6),
                    Text(
                      label,
                      textAlign: TextAlign.center,
                      style: SvcText.s(11, color: t.text, weight: FontWeight.w700, height: 1.15),
                    ),
                  ],
                ),
              ),
            ),
            if (on)
              Positioned(
                top: 6,
                right: 6,
                child: Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(color: t.acc, shape: BoxShape.circle),
                  child: Center(child: BmsIcon(BmsIcons.check, size: 10, color: t.onAcc)),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

class _DashedTile extends StatelessWidget {
  const _DashedTile({
    required this.label,
    required this.icon,
    required this.color,
    required this.border,
    required this.onTap,
    this.semantic,
    this.radius = 14,
    this.height = 64,
  });
  final String label;
  final String icon;
  final Color color;
  final Color border;
  final VoidCallback? onTap;
  final String? semantic;
  final double radius;
  final double height;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Semantics(
      button: onTap != null,
      label: semantic ?? label,
      excludeSemantics: true,
      child: BmsPressable(
        onTap: onTap,
        borderRadius: BorderRadius.circular(radius),
        decoration: BoxDecoration(
          color: onTap == null ? Colors.transparent : t.surf,
          border: Border.fromBorderSide(BorderSide(color: border, width: 1.5)),
        ),
        child: SizedBox(
          height: _ts(context, height),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              BmsIcon(icon, size: height > 70 ? 22 : 20, color: color),
              const SizedBox(height: 4),
              Text(
                label,
                style: SvcText.s(11, color: color, weight: FontWeight.w800),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

enum _CapKind { cabinet, battery, charger }

class _CapTile extends StatelessWidget {
  const _CapTile({required this.kind, required this.label, required this.value, this.onMinus, this.onPlus});
  final _CapKind kind;
  final String label;
  final int value;
  final VoidCallback? onMinus;
  final VoidCallback? onPlus;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final glyph = switch (kind) {
      _CapKind.cabinet => BmsIcon('M5 3h14v18H5zM5 9h14M5 15h14M9 6h1M9 12h1M9 18h1', size: 26, color: t.text),
      _CapKind.charger => BmsIcon(BmsIcons.plug, size: 26, color: t.text),
      _CapKind.battery => SizedBox(
        width: 22,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            FractionallySizedBox(
              widthFactor: .42,
              child: Container(
                height: 3,
                decoration: BoxDecoration(
                  color: t.casing,
                  borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
                ),
              ),
            ),
            Container(
              height: 34,
              padding: const EdgeInsets.all(3),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(5),
                border: Border.all(color: t.casing, width: 2),
              ),
              child: Column(
                verticalDirection: VerticalDirection.up,
                children: [
                  for (var i = 0; i < 5; i++) ...[
                    if (i > 0) const SizedBox(height: 2),
                    Expanded(
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: i < 4 ? t.seg : Colors.transparent,
                          borderRadius: BorderRadius.circular(2),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    };
    Widget btn(String g, VoidCallback? tap, String aria) => Semantics(
      button: true,
      label: aria,
      excludeSemantics: true,
      child: BmsPressable(
        onTap: tap,
        borderRadius: BorderRadius.circular(10),
        decoration: BoxDecoration(
          color: t.surf,
          border: Border.fromBorderSide(BorderSide(color: t.line)),
        ),
        child: SizedBox.square(
          dimension: 32,
          child: Center(
            child: Text(
              g,
              style: SvcText.s(16, color: tap == null ? t.mute : t.text, weight: FontWeight.w800),
            ),
          ),
        ),
      ),
    );
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(color: t.bg, borderRadius: BorderRadius.circular(16)),
      child: Column(
        children: [
          SizedBox(height: 40, child: Center(child: glyph)),
          const SizedBox(height: 6),
          Text(
            '$value',
            style: SvcText.s(22, color: t.text, weight: FontWeight.w700, height: 1),
          ),
          const SizedBox(height: 6),
          Text(label, style: SvcText.s(12, color: t.mute)),
          const SizedBox(height: 6),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              btn('−', onMinus, 'Fewer $label'),
              const SizedBox(width: 6),
              btn('+', onPlus, 'More $label'),
            ],
          ),
        ],
      ),
    );
  }
}

class _Done extends StatelessWidget {
  const _Done({required this.request, required this.report});
  final OnboardingRequest request;
  final SiteReport report;

  @override
  Widget build(BuildContext context) => SvcResultView(
    title: 'Site report sent to Vikram',
    body: 'He reviews it and sends it to Admin for the stock check.',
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
            SvcKvRow(divider: false, label: 'Site checks', value: '${report.checks.length} of 5 passed'),
            SvcKvRow(
              label: 'Feasible',
              value: '${report.cabinets} cabinets · ${report.batteries} batteries · ${report.chargers} chargers',
            ),
            SvcKvRow(label: 'Photos', value: '${report.photos}'),
            SvcKvRow(
              label: 'Sent',
              value: '${SvcFormat.day(report.sentAt, di<Clock>().now())} · ${BmsFormat.hm(report.sentAt)}',
            ),
          ],
        ),
      ),
    ],
  );
}
