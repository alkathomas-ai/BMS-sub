import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/rider_icons.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/rider_widgets.dart';
import '../../domain/assist_models.dart';
import '../cubit/assist_cubit.dart';
import '../widgets/assist_flow_scope.dart';
import 'assist_location_page.dart';

/// Request help: choose how help reaches you, add a note, send.
class AssistRequestPage extends StatefulWidget {
  const AssistRequestPage({super.key});

  @override
  State<AssistRequestPage> createState() => _AssistRequestPageState();
}

class _AssistRequestPageState extends State<AssistRequestPage> {
  late final _note = TextEditingController(text: context.read<AssistCubit>().state.note);

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final cubit = context.read<AssistCubit>();
    final s = context.watch<AssistCubit>().state;
    void back() => AssistFlowScope.back(context, Routes.assist);
    return AssistBackScope(
      onBack: back,
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              Expanded(
                child: ListView(
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, 16),
                  children: [
                    FadeUp(
                      child: Row(
                        children: [
                          RiderBackButton(onTap: back),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Semantics(
                                  header: true,
                                  child: Text(
                                    s.issue.label,
                                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700, color: t.text),
                                  ),
                                ),
                                Text('Choose how we help you', style: TextStyle(fontSize: 12, color: t.mute)),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    FadeUp(
                      step: 1,
                      child: Column(
                        spacing: 8,
                        children: [
                          for (var i = 0; i < s.issue.options.length; i++)
                            _OptionCard(
                              option: s.issue.options[i],
                              selected: i == s.optionIndex,
                              onTap: () => cubit.pickOption(i),
                            ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 14),
                    FadeUp(
                      step: 2,
                      child: RiderCard(
                        radius: 20,
                        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
                        child: Row(
                          spacing: 12,
                          children: [
                            Container(
                              width: 40,
                              height: 40,
                              decoration: BoxDecoration(color: t.surf2, borderRadius: BorderRadius.circular(13)),
                              alignment: Alignment.center,
                              child: BmsIcon(RiderIcons.pinSimple, size: 18, color: t.text, strokeWidth: 2),
                            ),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    s.locationLabel,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: t.text),
                                  ),
                                  Text(
                                    s.location == assistHere ? 'Your current location' : assistCoords(s.location),
                                    style: TextStyle(fontSize: 12, color: t.mute),
                                  ),
                                ],
                              ),
                            ),
                            BmsTap(
                              onTap: () async {
                                final pick = await AssistLocationPage.open(
                                  context,
                                  initial: s.location,
                                  landmark: s.landmark,
                                );
                                if (pick != null) cubit.setLocation(pick.at, landmark: pick.landmark);
                              },
                              radius: 11,
                              color: t.surf2,
                              semanticLabel: 'Edit location',
                              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                              child: Text(
                                'Edit',
                                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: t.text),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    FadeUp(
                      step: 3,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 8,
                        children: [
                          const Kicker('Anything we should know?'),
                          BmsTextField(
                            label: 'Anything we should know?',
                            controller: _note,
                            maxLines: 3,
                            minLines: 2,
                            maxLength: 280,
                            onChanged: cubit.setNote,
                          ),
                          RiderCard(
                            radius: 14,
                            padding: const EdgeInsets.fromLTRB(14, 0, 8, 0),
                            child: SizedBox(
                              height: 44,
                              child: Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      'Share live location',
                                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600, color: t.text),
                                    ),
                                  ),
                                  Switch(
                                    value: s.shareLocation,
                                    onChanged: (v) => cubit.setShare(on: v),
                                    activeThumbColor: t.onAcc,
                                    activeTrackColor: t.acc,
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: BmsButton(
                  label: 'Request help · ${s.option.eta}',
                  height: 56,
                  radius: 18,
                  onPressed: () {
                    cubit.request();
                    context.go(Routes.assistTrack);
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OptionCard extends StatelessWidget {
  const _OptionCard({required this.option, required this.selected, required this.onTap});
  final AssistOption option;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Semantics(
      button: true,
      selected: selected,
      label: '${option.label}. ${option.sub}. ${option.eta}. ${option.cost}',
      excludeSemantics: true,
      child: BmsTap(
        onTap: onTap,
        radius: 20,
        color: t.surf,
        border: Border.all(color: selected ? t.accText : t.line, width: selected ? 1.5 : 1),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        child: Row(
          spacing: 12,
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(color: selected ? t.acc : t.surf2, borderRadius: BorderRadius.circular(13)),
              alignment: Alignment.center,
              child: BmsIcon(option.icon, size: 19, color: selected ? t.onAcc : t.text, strokeWidth: 2),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    option.label,
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w600, color: t.text),
                  ),
                  Text(option.sub, style: TextStyle(fontSize: 12, color: t.mute)),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  option.eta,
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: t.text),
                ),
                Text(
                  option.cost,
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w600, color: t.accText),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
