import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/rider_icons.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/rider_widgets.dart';
import '../../domain/assist_models.dart';
import '../cubit/assist_cubit.dart';
import '../widgets/assist_flow_scope.dart';
import '../widgets/assist_map.dart';

/// Help on the way: the engineer, the van on the map and the request
/// timeline.
class AssistTrackPage extends StatelessWidget {
  const AssistTrackPage({super.key});

  static const _mapHeight = 310.0;

  @override
  Widget build(BuildContext context) {
    final s = context.watch<AssistCubit>().state;
    // No open request (cancelled, or opened by link): back to the start.
    if (!s.requested) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) context.go(Routes.assist);
      });
      return const Scaffold();
    }
    final t = context.bms;
    final cubit = context.read<AssistCubit>();
    final top = MediaQuery.paddingOf(context).top;
    final done = s.stage.index >= AssistStage.fixed.index;
    final steps = [
      ('Request received', 'Now', AssistStage.received),
      ('Engineer assigned', 'Now', AssistStage.assigned),
      ('On the way', s.stage == AssistStage.onTheWay ? 'ETA ${s.minutesLeft} min' : '', AssistStage.onTheWay),
      (s.option.doneLabel, '', AssistStage.fixed),
      ('Back on the road', '', AssistStage.rolling),
    ];
    final title = switch (s.stage) {
      AssistStage.received || AssistStage.assigned => 'Finding the nearest engineer',
      AssistStage.onTheWay => 'Help is ${s.minutesLeft} min away',
      AssistStage.fixed => 'Help has arrived',
      AssistStage.rolling => 'You’re back on the road',
    };
    void leave() => context.go(Routes.assist);
    return AssistBackScope(
      onBack: leave,
      child: Scaffold(
        body: Stack(
          children: [
            Positioned(
              left: 0,
              right: 0,
              top: 0,
              height: _mapHeight,
              child: AssistMap(
                here: s.location,
                van: s.stage == AssistStage.received ? null : s.vanPosition,
                padding: EdgeInsets.only(top: top + 60, bottom: 40),
                semanticLabel: 'Map showing your location and the service van',
              ),
            ),
            Positioned(
              left: 20,
              top: top + 10,
              child: RiderBackButton(onTap: leave),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: _mapHeight - 30,
              bottom: 0,
              child: FadeUp(
                child: Container(
                  decoration: BoxDecoration(
                    color: t.bg,
                    borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
                    boxShadow: const [BoxShadow(color: Color(0x2E000000), offset: Offset(0, -12), blurRadius: 30)],
                  ),
                  child: ListView(
                    padding: EdgeInsets.fromLTRB(20, 18, 20, 24 + MediaQuery.paddingOf(context).bottom),
                    children: [
                      Row(
                        spacing: 10,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Semantics(
                                  header: true,
                                  liveRegion: true,
                                  child: Text(
                                    title,
                                    style: TextStyle(fontSize: 21, fontWeight: FontWeight.w700, color: t.text),
                                  ),
                                ),
                                Text(
                                  'Request ${s.requestId} · ${s.option.label.toLowerCase()}',
                                  style: TextStyle(fontSize: 12, color: t.mute),
                                ),
                              ],
                            ),
                          ),
                          if (!done)
                            const RiderPill(
                              label: 'Live',
                              dot: true,
                              blink: true,
                              weight: FontWeight.w700,
                              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      _EngineerCard(engineer: AssistEngineer.joseph, enabled: s.stage != AssistStage.received),
                      const SizedBox(height: 12),
                      RiderCard(
                        radius: 20,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        child: Column(
                          children: [
                            for (final (label, time, stage) in steps)
                              _Step(label: label, time: time, stage: stage, current: s.stage),
                          ],
                        ),
                      ),
                      if (!done) ...[
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
                          decoration: BoxDecoration(color: t.warnBg, borderRadius: BorderRadius.circular(16)),
                          child: Row(
                            spacing: 10,
                            children: [
                              BmsIcon(RiderIcons.alertMark, size: 18, color: t.warn, strokeWidth: 2.2),
                              Expanded(
                                child: Text(
                                  'Stay off the carriageway and keep your hazard lights on until the engineer arrives.',
                                  style: TextStyle(fontSize: 12, color: t.text),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        BmsButton.secondary(
                          label: 'Cancel request',
                          height: 44,
                          radius: 14,
                          onPressed: () {
                            cubit.cancel();
                            showBmsToast(context, 'Request cancelled');
                            context.go(Routes.assist);
                          },
                        ),
                      ] else ...[
                        const SizedBox(height: 14),
                        BmsButton(
                          label: 'Done',
                          height: 52,
                          radius: 16,
                          onPressed: () {
                            cubit.reset();
                            AssistFlowScope.back(context, null);
                          },
                        ),
                      ],
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _EngineerCard extends StatelessWidget {
  const _EngineerCard({required this.engineer, required this.enabled});
  final AssistEngineer engineer;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return RiderCard(
      radius: 20,
      padding: const EdgeInsets.all(12),
      child: Row(
        spacing: 12,
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(color: t.surf2, shape: BoxShape.circle),
            alignment: Alignment.center,
            child: Text(
              engineer.initials,
              style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: t.text),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  enabled ? engineer.name : 'Assigning…',
                  style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: t.text),
                ),
                Text(
                  enabled ? 'Service engineer · ${engineer.van}' : 'Looking for the nearest engineer',
                  style: TextStyle(fontSize: 12, color: t.mute),
                ),
              ],
            ),
          ),
          RiderSquareButton(
            icon: RiderIcons.phone,
            label: 'Call ${engineer.name}',
            size: 42,
            radius: 13,
            iconSize: 18,
            bordered: false,
            background: t.acc,
            color: t.onAcc,
            onTap: enabled
                ? () async {
                    await Clipboard.setData(const ClipboardData(text: '1800 000 0000'));
                    if (context.mounted) showBmsToast(context, 'Support number copied');
                  }
                : null,
          ),
        ],
      ),
    );
  }
}

class _Step extends StatelessWidget {
  const _Step({required this.label, required this.time, required this.stage, required this.current});
  final String label;
  final String time;
  final AssistStage stage;
  final AssistStage current;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final done = stage.index < current.index || (stage == AssistStage.rolling && current == AssistStage.rolling);
    final active = stage == current && !done;
    final reached = done || active;
    return Semantics(
      label:
          '$label${done
              ? ', done'
              : active
              ? ', in progress'
              : ', pending'}',
      excludeSemantics: true,
      child: SizedBox(
        height: 32,
        child: Row(
          spacing: 12,
          children: [
            Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: done ? t.acc : t.surf,
                shape: BoxShape.circle,
                border: Border.all(color: reached ? t.accText : t.line2, width: 2),
              ),
              alignment: Alignment.center,
              child: done ? BmsIcon(RiderIcons.check, size: 10, color: t.onAcc, strokeWidth: 4) : null,
            ),
            Expanded(
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: active ? FontWeight.w700 : FontWeight.w500,
                  color: reached ? t.text : t.mute,
                ),
              ),
            ),
            Text(time, style: TextStyle(fontSize: 12, color: t.mute)),
          ],
        ),
      ),
    );
  }
}
