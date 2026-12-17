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
  final Set<int> _checks = {};

  List<String> _items(OnboardingRequest r) => [
    'Mount and anchor ${r.cabinets} cabinets',
    'Connect 3-phase power and earthing',
    'Commission cabinet controllers',
    'Load and scan ${r.batteries} batteries',
    'Test swap on every bay',
  ];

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
        final items = _items(r);
        final ready = _checks.length == items.length;
        final first = r.handoverTo.split(' ').first;
        return SvcScreen(
          bottomBar: ready
              ? BmsButton(
                  label: 'Send login and app to $first',
                  trailingIcon: SvcIcons.arrowRight,
                  height: 54,
                  radius: 16,
                  loading: s.busy,
                  onPressed: c.handOver,
                )
              : const SvcDisabledButton(label: 'Finish install and test first'),
          children: [
            SvcHeaderRow(
              onBack: () => context.canPop() ? context.pop() : context.go(Routes.seJobs),
              title: Text(
                '${r.installJobId} · Installation',
                style: SvcText.s(14, color: t.mute, weight: FontWeight.w600),
              ),
              trailing: [
                SvcStatusChip(label: ready ? 'Ready to hand over' : 'Installing', tone: BmsTone.info, header: true),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Install ${r.stationName}', style: SvcText.h1(26, t.text)),
                const SizedBox(height: 4),
                Text('Hardware delivered · TR-224', style: SvcText.s(14, color: t.mute)),
              ],
            ),
            Row(
              children: [
                Expanded(
                  child: _Kit(value: r.cabinets, label: 'Cabinets'),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _Kit(value: r.batteries, label: 'Batteries'),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: _Kit(value: r.chargers, label: 'AC chargers'),
                ),
              ],
            ),
            SvcSection(label: 'Install and test', trailing: '${_checks.length} of 5'),
            Column(
              children: [
                for (final (i, label) in items.indexed) ...[
                  if (i > 0) const SizedBox(height: 8),
                  SvcCheckRow(
                    label: label,
                    checked: _checks.contains(i),
                    minHeight: 50,
                    onChanged: (_) => setState(() => _checks.contains(i) ? _checks.remove(i) : _checks.add(i)),
                  ),
                ],
              ],
            ),
            const SvcSection(label: 'Hand over to the Station Manager'),
            BmsCard(
              radius: 20,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      SvcAvatar(initials: SvcFormat.initials(r.handoverTo), size: 44, highlighted: true),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(r.handoverTo, style: SvcText.strong(15, t.text)),
                            Text('${r.applicant} · ${r.handoverPhone}', style: SvcText.s(12, color: t.mute)),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Divider(color: t.line, height: 1),
                  for (final h in const [
                    'Station Manager login created',
                    'App link sent by SMS',
                    'Station shown in her app',
                  ])
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Row(
                        children: [
                          Container(
                            width: 22,
                            height: 22,
                            decoration: BoxDecoration(color: ready ? t.acc : t.surf2, shape: BoxShape.circle),
                            child: ready
                                ? Center(child: BmsIcon(BmsIcons.check, size: 12, color: t.onAcc, strokeWidth: 3))
                                : null,
                          ),
                          const SizedBox(width: 10),
                          Text(
                            h,
                            style: SvcText.s(13, color: ready ? t.text : t.mute, weight: FontWeight.w600),
                          ),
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

class _Kit extends StatelessWidget {
  const _Kit({required this.value, required this.label});
  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: t.surf,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: t.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('$value', style: SvcText.h1(22, t.text)),
          Text(label, style: SvcText.s(11, color: t.mute)),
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
              SvcKvRow(label: 'Bays tested', value: '${request.cabinets * 8} of ${request.cabinets * 8}'),
              SvcKvRow(label: 'Station Manager', value: request.handoverTo),
              SvcKvRow(label: 'Live from', value: '${SvcFormat.day(live, di<Clock>().now())} · ${BmsFormat.hm(live)}'),
            ],
          ),
        ),
      ],
    );
  }
}
