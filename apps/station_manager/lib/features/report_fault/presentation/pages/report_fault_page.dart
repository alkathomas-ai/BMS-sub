import 'dart:async';

import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/ui/motion.dart';
import '../../../../core/ui/photo_thumb.dart';
import '../../../../core/ui/sm_controls.dart';
import '../../../../core/ui/sm_scaffold.dart';
import '../../../../core/ui/sm_states.dart';
import '../../../../core/view_status.dart';
import '../../../account/domain/team_directory.dart';
import '../../domain/fault_types.dart';
import '../cubit/report_fault_cubit.dart';
import '../widgets/report_pickers.dart';
import '../widgets/report_success.dart';

/// 06 New work order — report a fault; the asset locks straight away.
class ReportFaultPage extends StatelessWidget {
  const ReportFaultPage({super.key});

  @override
  Widget build(BuildContext context) {
    final sm = GetIt.I<TeamDirectory>().serviceManager.firstName;
    return BlocConsumer<ReportFaultCubit, ReportFaultState>(
      listenWhen: (a, b) => b.error != null && a.error != b.error,
      listener: (context, s) => showBmsToast(context, s.error!),
      builder: (context, s) {
        final cubit = context.read<ReportFaultCubit>();
        final station = s.station;
        final header = FadeUp(
          child: SmDetailHeader(
            title: 'New work order',
            subtitle: 'Report a fault · it locks straight away',
            backLabel: 'Back to stations',
            onBack: () => context.canPop() ? context.pop() : context.go(Routes.stations),
          ),
        );
        if (s.status != ViewStatus.ready || station == null) {
          return SmScrollPage(
            children: [
              header,
              if (s.status == ViewStatus.loading)
                const SmLoading(count: 3, height: 110)
              else
                SmError(message: s.error ?? 'None of your stations is online right now.'),
            ],
          );
        }
        return SmScrollPage(
          bottomBar: s.valid
              ? SmPrimaryButton(
                  label: s.kind == AssetKind.bay ? 'Submit and lock bay' : 'Submit and lock charger',
                  icon: BmsIcons.lock,
                  loading: s.submitting,
                  onPressed: s.submitting ? null : () => unawaited(cubit.submit()),
                )
              : SmDisabledButton(label: s.hint),
          overlay: s.submitted == null
              ? null
              : ReportSuccess(
                  issue: s.submitted!,
                  assetLabel: s.assetLabel,
                  serviceManager: sm,
                  onTrack: () => context.pushReplacement(Routes.issue(s.submitted!.id)),
                  onBack: () => context.go(Routes.stations),
                ),
          children: [
            header,
            FadeUp(
              index: 1,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 10,
                children: [
                  const SmSectionLabel('Station'),
                  StationPicker(stations: s.stations, selected: s.stationId, onSelect: cubit.selectStation),
                ],
              ),
            ),
            FadeUp(
              index: 1,
              child: SmSegmented<AssetKind>(
                height: 46,
                value: s.kind,
                onChanged: cubit.selectKind,
                segments: const [
                  SmSegment(AssetKind.bay, 'Bay', icon: BmsIcons.cabinet),
                  SmSegment(AssetKind.charger, 'Charger', icon: BmsIcons.plug),
                ],
              ),
            ),
            if (s.kind == AssetKind.bay)
              BayPicker(
                station: station,
                cabinetId: s.cabinetId,
                bay: s.bayNumber,
                onCabinet: cubit.selectCabinet,
                onBay: cubit.selectBay,
              )
            else
              _ChargerPicker(state: s, onSelect: cubit.selectCharger),
            FadeUp(
              index: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                spacing: 10,
                children: [
                  const SmSectionLabel('What’s wrong?'),
                  FaultTypeGrid(types: FaultType.forKind(s.kind), selected: s.faultType, onSelect: cubit.selectFault),
                  if (s.isOther) _OtherTitle(value: s.customTitle, onChanged: cubit.customTitleChanged),
                ],
              ),
            ),
            FadeUp(
              index: 3,
              child: _PriorityPicker(value: s.priority, onSelect: cubit.selectPriority),
            ),
            FadeUp(
              index: 4,
              child: _Evidence(photo: s.photo, onPhoto: cubit.togglePhoto, onNotes: cubit.notesChanged),
            ),
          ],
        );
      },
    );
  }
}

/// Title for an "Other" fault; it becomes the work-order title.
class _OtherTitle extends StatefulWidget {
  const _OtherTitle({required this.value, required this.onChanged});
  final String value;
  final ValueChanged<String> onChanged;

  @override
  State<_OtherTitle> createState() => _OtherTitleState();
}

class _OtherTitleState extends State<_OtherTitle> {
  late final _controller = TextEditingController(text: widget.value);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return TextField(
      key: const Key('report-other-title'),
      controller: _controller,
      onChanged: widget.onChanged,
      autofocus: true,
      maxLength: 60,
      textCapitalization: TextCapitalization.sentences,
      textInputAction: TextInputAction.done,
      style: BmsType.bodySm.copyWith(color: t.text, fontWeight: FontWeight.w600),
      cursorColor: t.accText,
      decoration: InputDecoration(
        labelText: 'Fault title',
        hintText: 'e.g. Cabinet fan noisy',
        hintStyle: BmsType.bodySm.copyWith(color: t.mute),
        counterText: '',
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      ),
    );
  }
}

class _ChargerPicker extends StatelessWidget {
  const _ChargerPicker({required this.state, required this.onSelect});
  final ReportFaultState state;
  final ValueChanged<String> onSelect;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final chargers = state.station?.chargers ?? const <Charger>[];
    if (chargers.isEmpty) return const SmEmpty(message: 'This station has no chargers.', icon: BmsIcons.plug);
    return Row(
      spacing: 8,
      children: [
        for (final c in chargers)
          Expanded(
            child: SoftChoice(
              selected: c.id == state.chargerId,
              label: c.name,
              onTap: () => onSelect(c.id),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                spacing: 8,
                children: [
                  BmsIcon(BmsIcons.plug, size: 18, color: t.text, strokeWidth: 1.9),
                  Text(
                    c.name,
                    style: BmsType.bodySm.copyWith(color: t.text, fontWeight: FontWeight.w700),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _PriorityPicker extends StatelessWidget {
  const _PriorityPicker({required this.value, required this.onSelect});
  final Priority value;
  final ValueChanged<Priority> onSelect;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        const SmSectionLabel('Priority'),
        Row(
          spacing: 8,
          children: [
            for (final p in Priority.values)
              Expanded(
                child: SoftChoice(
                  selected: p == value,
                  height: 70,
                  label: '${p.label} priority, ${dueLabel(p)}',
                  onTap: () => onSelect(p),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    spacing: 4,
                    children: [
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 6,
                        children: [
                          BmsIcon(
                            BmsIcons.flag,
                            size: 15,
                            strokeWidth: 2.2,
                            color: switch (p) {
                              Priority.high => t.bad,
                              Priority.medium => t.warn,
                              Priority.low => t.mute,
                            },
                          ),
                          Text(
                            p.label,
                            style: BmsType.bodySm.copyWith(color: t.text, fontWeight: FontWeight.w700),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisSize: MainAxisSize.min,
                        spacing: 4,
                        children: [
                          BmsIcon(BmsIcons.clock, size: 12, color: t.mute),
                          Text(
                            dueLabel(p),
                            style: BmsType.caption.copyWith(fontSize: 11, color: t.mute, fontWeight: FontWeight.w500),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _Evidence extends StatelessWidget {
  const _Evidence({required this.photo, required this.onPhoto, required this.onNotes});
  final bool photo;
  final VoidCallback onPhoto;
  final ValueChanged<String> onNotes;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        const SmSectionLabel('Notes or photo', note: 'At least one'),
        Row(
          spacing: 10,
          children: [
            Semantics(
              button: true,
              label: photo ? 'Remove photo' : 'Add photo',
              excludeSemantics: true,
              child: GestureDetector(
                onTap: onPhoto,
                child: photo
                    ? const SmPhotoThumb(width: 92, height: 92, radius: 16)
                    : Container(
                        width: 92,
                        height: 92,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: t.surf,
                          borderRadius: BorderRadius.circular(16),
                          border: Border.all(color: t.line2, width: 1.5),
                        ),
                        child: BmsIcon(BmsIcons.camera, size: 26, color: t.accText, strokeWidth: 1.9),
                      ),
              ),
            ),
            Expanded(
              child: SizedBox(
                height: 92,
                child: TextField(
                  key: const Key('report-notes'),
                  onChanged: onNotes,
                  maxLines: null,
                  expands: true,
                  textAlignVertical: TextAlignVertical.top,
                  style: BmsType.bodySm.copyWith(color: t.text),
                  cursorColor: t.accText,
                  decoration: InputDecoration(
                    hintText: 'What did you see? e.g. door won’t latch, burning smell',
                    hintStyle: BmsType.bodySm.copyWith(color: t.mute),
                    contentPadding: const EdgeInsets.all(12),
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }
}
