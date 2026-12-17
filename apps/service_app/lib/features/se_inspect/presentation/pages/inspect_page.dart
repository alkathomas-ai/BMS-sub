import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/svc_icons.dart';
import '../../../../core/widgets/widgets.dart';
import '../cubit/inspect_cubit.dart';

/// SE 04 Battery inspection.
class InspectPage extends StatelessWidget {
  const InspectPage({super.key});

  @override
  Widget build(BuildContext context) => BlocProvider(create: (_) => InspectCubit(), child: const _InspectView());
}

class _InspectView extends StatefulWidget {
  const _InspectView();

  @override
  State<_InspectView> createState() => _InspectViewState();
}

class _InspectViewState extends State<_InspectView> {
  final _findings = TextEditingController();

  @override
  void dispose() {
    _findings.dispose();
    super.dispose();
  }

  /// Shown once the button's check has been seen: confirm, then leave.
  void _recorded(BuildContext context, InspectCubit c) {
    final s = c.state;
    showBmsToast(
      context,
      s.flagsPack ? 'Inspection recorded · ${s.packId} flagged for the Inventory Manager' : 'Inspection recorded',
    );
    context.canPop() ? context.pop() : context.go(Routes.seJobs);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return BlocBuilder<InspectCubit, InspectState>(
      builder: (context, s) {
        final c = context.read<InspectCubit>();
        return SvcScreen(
          bottomBar: BmsActionButton(
            label: 'Record inspection',
            successLabel: 'Recorded',
            height: 54,
            radius: 16,
            onPressed: () async {
              c.record();
              return true;
            },
            onSuccess: () => _recorded(context, c),
          ),
          children: [
            SvcHeaderRow(
              onBack: () => context.canPop() ? context.pop() : context.go(Routes.seJobs),
              title: Text('Battery inspection', style: SvcText.h1(22, t.text)),
            ),
            BmsHeroCard(
              padding: const EdgeInsets.all(16),
              child: Row(
                children: [
                  BmsRing(
                    value: s.soh / 100,
                    size: 104,
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text.rich(
                          TextSpan(
                            children: [
                              TextSpan(text: '${s.soh}', style: SvcText.h1(26, t.hText)),
                              TextSpan(
                                text: '%',
                                style: SvcText.s(13, color: t.hText),
                              ),
                            ],
                          ),
                        ),
                        Text('SOH', style: SvcText.s(11, color: t.hMute)),
                      ],
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('${s.packId} · ${s.make}', style: SvcText.strong(18, t.hText)),
                        Text(s.where, style: SvcText.s(13, color: t.hMute)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            SvcGrid(
              columns: 4,
              gap: 8,
              children: [for (final m in s.metrics) _MetricTile(metric: m)],
            ),
            if (s.fault != null)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                decoration: BoxDecoration(color: t.badBg, borderRadius: BorderRadius.circular(18)),
                child: Row(
                  children: [
                    BmsIcon(BmsIcons.alert, size: 18, color: t.bad),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(text: s.fault, style: SvcText.strong(14, t.text)),
                            TextSpan(text: ' ${s.faultTitle} · active'),
                          ],
                        ),
                        style: SvcText.s(14, color: t.text),
                      ),
                    ),
                  ],
                ),
              ),
            const SvcSection(label: 'Verdict'),
            SvcGrid(
              gap: 8,
              children: [
                for (final v in Verdict.values)
                  _VerdictOption(verdict: v, selected: s.verdict == v, onTap: () => c.setVerdict(v)),
              ],
            ),
            if (s.flagsPack)
              Text(
                'This flags ${s.packId} for the Inventory Manager. It’s pulled from rider swaps until they clear it.',
                style: SvcText.s(13, color: t.mute, height: 1.4),
              ),
            const SvcSection(label: 'Evidence'),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                SizedBox(
                  width: 80,
                  height: 92,
                  child: SvcPhotoTile(
                    label: s.photos == 0 ? 'Add photo' : '${s.photos} added',
                    icon: SvcIcons.cameraPlus,
                    onTap: s.photos < 3 ? c.addPhoto : null,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: SvcTextArea(
                    label: 'Findings',
                    controller: _findings,
                    hint: 'Swelling, smell, damage…',
                    rows: 2,
                  ),
                ),
              ],
            ),
          ],
        );
      },
    );
  }
}

class _MetricTile extends StatelessWidget {
  const _MetricTile({required this.metric});
  final PackMetric metric;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
      decoration: BoxDecoration(
        color: metric.bad ? t.badBg : t.surf,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: metric.bad ? t.bad : t.line),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(metric.value, style: SvcText.strong(15, metric.bad ? t.bad : t.text), maxLines: 1),
          Text(
            metric.label,
            style: SvcText.s(11, color: t.mute),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }
}

class _VerdictOption extends StatelessWidget {
  const _VerdictOption({required this.verdict, required this.selected, required this.onTap});
  final Verdict verdict;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final dot = switch (verdict) {
      Verdict.ok => t.accText,
      Verdict.maintenance => t.warn,
      _ => t.bad,
    };
    return Semantics(
      selected: selected,
      inMutuallyExclusiveGroup: true,
      button: true,
      label: verdict.label,
      excludeSemantics: true,
      child: BmsPressable(
        key: ValueKey(verdict),
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        decoration: BoxDecoration(
          color: selected ? t.surf2 : t.surf,
          border: Border.fromBorderSide(BorderSide(color: selected ? t.text : t.line, width: 1.5)),
        ),
        child: SizedBox(
          height: 52,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14),
            child: Row(
              children: [
                SvcDot(color: dot),
                const SizedBox(width: 8),
                Flexible(child: Text(verdict.label, style: SvcText.strong(14, t.text))),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
