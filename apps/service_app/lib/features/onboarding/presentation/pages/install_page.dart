import 'package:bms_core/bms_core.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/di.dart';
import '../../../../app/routes.dart';
import '../../../../core/format.dart';
import '../../../../core/ui_feedback.dart';
import '../../../../core/widgets/widgets.dart';
import '../../data/onboarding_repository.dart';
import '../cubit/onboarding_cubit.dart';

/// SE 09 Installation and handover · Station7 (job IN-0412).
class InstallPage extends StatelessWidget {
  const InstallPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(
    create: (_) => OnboardingCubit(di<OnboardingRepository>()),
    child: const FeedbackListener<OnboardingCubit, OnboardingState>(child: _InstallView()),
  );
}

class _InstallView extends StatefulWidget {
  const _InstallView();

  @override
  State<_InstallView> createState() => _InstallViewState();
}

class _InstallViewState extends State<_InstallView> {
  /// Bays that have had a test swap run (4 at a time, SM-UI-v2).
  int _tested = 0;

  static const _baysPerCabinet = 12;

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
        if (r.stage == OnboardingStage.live) return _Done(request: r);
        if (r.stage != OnboardingStage.installation) {
          return const SvcStatusPage(status: LoadStatus.ready, notFound: true);
        }
        final total = r.cabinets * _baysPerCabinet;
        final ready = _tested >= total;
        final doneCount = 2 + (ready ? 1 : 0);
        return SvcScreen(
          gap: 12,
          bottomBar: _SendButton(
            ready: ready,
            busy: s.busy,
            label: 'Send login and app to ${r.handoverTo}',
            sub: ready ? 'All bays pass · Service Manager is told' : 'Test all $total bays first',
            onTap: c.handOver,
          ),
          children: [
            SvcHeaderRow(
              onBack: () => context.canPop() ? context.pop() : context.go(Routes.seJobs),
              title: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'YOU INSTALL · ${r.installJobId}',
                    style: SvcText.s(12, color: t.accText, weight: FontWeight.w700),
                  ),
                  Text('${r.stationName} goes live', style: SvcText.h1(20, t.text), maxLines: 1),
                ],
              ),
            ),
            Row(
              children: [
                Expanded(
                  child: _Kit(
                    value: '${r.cabinets}/${r.cabinets}',
                    label: 'cabinets',
                    icon: 'M5 3h14v18H5zM5 9h14M5 15h14',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _Kit(
                    value: '${r.batteries}/${r.batteries}',
                    label: 'packs scanned',
                    icon: 'M3 8h16v8H3zM21 11v2M7 11v2M11 11v2',
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _Kit(value: '${r.chargers}/${r.chargers}', label: 'chargers', icon: BmsIcons.plug),
                ),
              ],
            ),
            _Card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text('Test every bay', style: SvcText.strong(14, t.text)),
                      Text(
                        '$_tested of $total',
                        style: SvcText.s(12, color: t.accText, weight: FontWeight.w800),
                      ),
                    ],
                  ),
                  for (var cab = 0; cab < r.cabinets; cab++) ...[
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        SizedBox(
                          width: 22,
                          child: Text(
                            'C${cab + 1}',
                            style: SvcText.s(11, color: t.mute, weight: FontWeight.w800),
                          ),
                        ),
                        const SizedBox(width: 8),
                        for (var i = 0; i < _baysPerCabinet; i++) ...[
                          if (i > 0) const SizedBox(width: 3),
                          Expanded(
                            child: Center(child: _Bay(filled: cab * _baysPerCabinet + i < _tested)),
                          ),
                        ],
                      ],
                    ),
                  ],
                  const SizedBox(height: 10),
                  Semantics(
                    button: true,
                    enabled: !ready,
                    label: 'Run test swap on next 4 bays',
                    excludeSemantics: true,
                    child: BmsPressable(
                      onTap: ready ? null : () => setState(() => _tested = (_tested + 4).clamp(0, total)),
                      borderRadius: BorderRadius.circular(12),
                      decoration: BoxDecoration(color: t.surf2),
                      child: SizedBox(
                        height: 40,
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            BmsIcon('M4 9h13l-3-3M20 15H7l3 3', size: 16, color: ready ? t.mute : t.text),
                            const SizedBox(width: 6),
                            Text(
                              'Run test swap on next 4 bays',
                              style: SvcText.s(13, color: ready ? t.mute : t.text, weight: FontWeight.w800),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            _Card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Container(
                        width: 38,
                        height: 38,
                        decoration: BoxDecoration(color: t.acc, shape: BoxShape.circle),
                        alignment: Alignment.center,
                        child: Text(
                          SvcFormat.initials(r.handoverTo),
                          style: SvcText.s(13, color: t.onAcc, weight: FontWeight.w800),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text('Hand over to ${r.handoverTo}', style: SvcText.strong(14, t.text)),
                            Text(
                              'Station Manager · runs ${r.stationName} from today',
                              style: SvcText.s(12, color: t.mute),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const Row(
                    children: [
                      Expanded(
                        child: _Pill(icon: 'M5 4h14v16H5zM9 8h6', label: 'Login by SMS'),
                      ),
                      SizedBox(width: 8),
                      Expanded(
                        child: _Pill(icon: 'M7 2h10v20H7zM11 18h2', label: 'Station app link'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            _Card(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text('Before you hand over', style: SvcText.strong(14, t.text)),
                      Text(
                        '$doneCount of 3',
                        style: SvcText.s(12, color: t.accText, weight: FontWeight.w700),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  const _CheckLine(title: 'Signage and canopy fitted', sub: 'Photo added', done: true),
                  const _CheckLine(title: 'Network online', sub: '4G · strong signal', done: true),
                  _CheckLine(title: 'All bays tested', sub: '$_tested of $total swaps run', done: ready),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: t.surf,
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: t.line),
      ),
      child: child,
    );
  }
}

class _Bay extends StatelessWidget {
  const _Bay({required this.filled});
  final bool filled;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final casing = filled ? t.casing : t.line2;
    return SizedBox(
      width: 20,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          FractionallySizedBox(
            widthFactor: .42,
            child: Container(
              height: 3,
              decoration: BoxDecoration(
                color: casing,
                borderRadius: const BorderRadius.vertical(top: Radius.circular(3)),
              ),
            ),
          ),
          Container(
            height: 30,
            padding: const EdgeInsets.all(3),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(5),
              border: Border.all(color: casing, width: 2),
            ),
            child: Column(
              verticalDirection: VerticalDirection.up,
              children: [
                for (var i = 0; i < 5; i++) ...[
                  if (i > 0) const SizedBox(height: 2),
                  Expanded(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: filled ? t.seg : Colors.transparent,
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
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.icon, required this.label});
  final String icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(color: t.bg, borderRadius: BorderRadius.circular(10)),
      child: Row(
        children: [
          BmsIcon(icon, size: 14, color: t.text),
          const SizedBox(width: 6),
          Flexible(
            child: Text(
              label,
              style: SvcText.s(12, color: t.text, weight: FontWeight.w700),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }
}

class _CheckLine extends StatelessWidget {
  const _CheckLine({required this.title, required this.sub, required this.done});
  final String title;
  final String sub;
  final bool done;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final c = done ? t.accText : t.warn;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: Border(top: BorderSide(color: t.line)),
      ),
      child: Row(
        children: [
          Container(
            width: 32,
            height: 32,
            decoration: BoxDecoration(color: t.surf2, borderRadius: BorderRadius.circular(10)),
            child: Center(
              child: BmsIcon(
                done ? BmsIcons.check : 'M12 7v5l3 2M12 21a9 9 0 1 0 0-18 9 9 0 0 0 0 18z',
                size: 16,
                color: c,
              ),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: SvcText.strong(13, t.text)),
                Text(sub, style: SvcText.s(11, color: t.mute)),
              ],
            ),
          ),
          Text(
            done ? 'Done' : 'Pending',
            style: SvcText.s(11, color: c, weight: FontWeight.w800),
          ),
        ],
      ),
    );
  }
}

class _SendButton extends StatelessWidget {
  const _SendButton({
    required this.ready,
    required this.busy,
    required this.label,
    required this.sub,
    required this.onTap,
  });
  final bool ready;
  final bool busy;
  final String label;
  final String sub;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final fg = ready ? t.onAcc : t.mute;
    return Semantics(
      button: true,
      enabled: ready && !busy,
      label: ready ? label : 'Finish install and test first',
      excludeSemantics: true,
      child: BmsPressable(
        onTap: ready && !busy ? onTap : null,
        borderRadius: BorderRadius.circular(18),
        decoration: BoxDecoration(color: ready ? t.acc : t.surf2),
        child: SizedBox(
          height: MediaQuery.textScalerOf(context).scale(56),
          width: double.infinity,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                busy ? 'Sending…' : label,
                style: SvcText.s(16, color: fg, weight: FontWeight.w800, height: 1.15),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              Text(
                sub,
                style: SvcText.s(11, color: fg.withValues(alpha: .8), weight: FontWeight.w700, height: 1.15),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Kit extends StatelessWidget {
  const _Kit({required this.value, required this.label, required this.icon});
  final String value;
  final String label;
  final String icon;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: t.surf,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: t.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              BmsIcon(icon, size: 22, color: t.text),
              Container(
                width: 18,
                height: 18,
                decoration: BoxDecoration(color: t.acc, shape: BoxShape.circle),
                child: Center(child: BmsIcon(BmsIcons.check, size: 10, color: t.onAcc, strokeWidth: 4)),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: SvcText.s(18, color: t.text, weight: FontWeight.w800),
          ),
          const SizedBox(height: 6),
          Text(
            label,
            style: SvcText.s(11, color: t.mute, weight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

class _Done extends StatelessWidget {
  const _Done({required this.request});
  final OnboardingRequest request;

  @override
  Widget build(BuildContext context) {
    final live = request.liveAt ?? di<Clock>().now();
    final first = request.handoverTo.split(' ').first;
    return SvcResultView(
      title: '${request.stationName} handed over',
      body: '$first has her login and the Station Manager app. Vikram and Admin are told the station is live.',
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
              SvcKvRow(divider: false, label: 'Station', value: request.title),
              SvcKvRow(label: 'Bays tested', value: '${request.cabinets * 12} of ${request.cabinets * 12}'),
              SvcKvRow(label: 'Station Manager', value: request.handoverTo),
              SvcKvRow(label: 'Live from', value: '${SvcFormat.day(live, di<Clock>().now())} · ${BmsFormat.hm(live)}'),
            ],
          ),
        ),
      ],
    );
  }
}
