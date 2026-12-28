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
import '../../../../core/ui/sm_people.dart';
import '../../../../core/ui/sm_scaffold.dart';
import '../../../../core/ui/sm_states.dart';
import '../../../../core/ui/sm_tokens.dart';
import '../../../../core/view_status.dart';
import '../../../account/domain/team_directory.dart';
import '../../domain/fault_types.dart';
import '../cubit/report_fault_cubit.dart';
import '../widgets/report_pickers.dart';
import '../widgets/report_success.dart';

/// 06 Report a fault — the bay (or charger) locks as soon as it is sent.
class ReportFaultPage extends StatelessWidget {
  const ReportFaultPage({super.key});

  @override
  Widget build(BuildContext context) {
    final serviceManager = GetIt.I<TeamDirectory>().serviceManager;
    return BlocConsumer<ReportFaultCubit, ReportFaultState>(
      listenWhen: (a, b) => b.error != null && a.error != b.error,
      listener: (context, s) => showBmsToast(context, s.error!),
      builder: (context, s) {
        final cubit = context.read<ReportFaultCubit>();
        final station = s.station;
        final isBay = s.kind == AssetKind.bay;
        final header = FadeUp(
          child: SmDetailHeader(
            title: 'Report a fault',
            subtitle: isBay ? 'The bay locks as soon as you send' : 'The charger locks as soon as you send',
            backLabel: 'Back',
            onBack: () => context.canPop() ? context.pop() : context.go(Routes.stations),
          ),
        );
        if (s.status != ViewStatus.ready || station == null) {
          return SmScrollPage(
            header: header,
            children: [
              if (s.status == ViewStatus.loading)
                const SmLoading(count: 3, height: 110)
              else
                SmError(message: s.error ?? 'None of your stations is online right now.'),
            ],
          );
        }
        final submitted = s.submitted;
        return SmScrollPage(
          header: header,
          bottomBar: s.valid
              ? SmPrimaryButton(
                  label: isBay ? 'Send and lock bay' : 'Send and lock charger',
                  icon: BmsIcons.lock,
                  loading: s.submitting,
                  onPressed: s.submitting ? null : () => unawaited(cubit.submit()),
                )
              : SmDisabledButton(label: s.hint),
          overlay: submitted == null
              ? null
              : ReportSuccess(
                  issue: submitted,
                  assetLabel: s.assetLabel,
                  serviceManager: serviceManager.name,
                  onTrack: () => context.pushReplacement(Routes.issue(submitted.id)),
                  onBack: () => context.go(Routes.station(submitted.asset.stationId)),
                ),
          children: [
            FadeUp(
              index: 1,
              child: ReportProgress(
                steps: [('Where', s.whereDone), ('What', s.whatDone), ('Photo or note', s.evidenceDone)],
              ),
            ),
            FadeUp(
              index: 1,
              child: ReportStepCard(
                number: 1,
                title: 'Where is it?',
                done: s.whereDone,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    StationPicker(stations: s.stations, selected: s.stationId, onSelect: cubit.selectStation),
                    SmSegmented<AssetKind>(
                      semanticLabel: 'Asset',
                      value: s.kind,
                      onChanged: cubit.selectKind,
                      segments: const [
                        SmSegment(AssetKind.bay, 'Bay', icon: BmsIcons.cabinet),
                        SmSegment(AssetKind.charger, 'Charger', icon: BmsIcons.plug),
                      ],
                    ),
                    if (isBay)
                      BayPicker(
                        station: station,
                        cabinetId: s.cabinetId,
                        bay: s.bayNumber,
                        onCabinet: cubit.selectCabinet,
                        onBay: cubit.selectBay,
                      )
                    else if (station.chargers.isEmpty)
                      const SmEmpty(message: 'This station has no chargers.', icon: BmsIcons.plug)
                    else
                      ChargerPicker(chargers: station.chargers, selected: s.chargerId, onSelect: cubit.selectCharger),
                  ],
                ),
              ),
            ),
            FadeUp(
              index: 2,
              child: ReportStepCard(
                number: 2,
                title: 'What’s wrong?',
                done: s.whatDone,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: 12,
                  children: [
                    FaultTypeGrid(types: FaultType.forKind(s.kind), selected: s.faultType, onSelect: cubit.selectFault),
                    if (s.isOther) _OtherTitle(value: s.customTitle, onChanged: cubit.customTitleChanged),
                    _Urgency(value: s.priority, onSelect: cubit.selectPriority),
                  ],
                ),
              ),
            ),
            FadeUp(
              index: 3,
              child: ReportStepCard(
                number: 3,
                title: 'Show what you see',
                done: s.evidenceDone,
                trailing: SmTag(
                  label: 'Photo or note',
                  tone: s.evidenceDone ? BmsTone.ok : BmsTone.mute,
                ),
                child: _Evidence(photo: s.photo, onPhoto: cubit.togglePhoto, onNotes: cubit.notesChanged),
              ),
            ),
            FadeUp(
              index: 4,
              child: _WhatNext(serviceManager: serviceManager.name, asset: isBay ? 'Bay' : 'Charger'),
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

/// "How urgent?" — sent as the issue priority (sets the fix-within SLA).
class _Urgency extends StatelessWidget {
  const _Urgency({required this.value, required this.onSelect});
  final Priority value;
  final ValueChanged<Priority> onSelect;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final sm = context.sm;
    Color dot(Priority p) => switch (p) {
      Priority.high => sm.fault,
      Priority.medium => sm.reserved,
      Priority.low => t.mute,
    };
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 8,
      children: [
        Text(
          'How urgent?',
          style: BmsType.caption.copyWith(color: t.text, fontSize: 13, fontWeight: FontWeight.w700),
        ),
        SmSegmented<Priority>(
          semanticLabel: 'Priority',
          value: value,
          onChanged: onSelect,
          segments: [for (final p in Priority.values) SmSegment(p, '${p.label} (${p.sla.inHours} h)')],
        ),
        // Coloured key for the three levels; the picked one is bold.
        Row(
          children: [
            for (final p in Priority.values)
              Expanded(
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  spacing: 5,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(color: dot(p), shape: BoxShape.circle),
                    ),
                    Flexible(
                      child: Text(
                        'Fix within ${p.sla.inHours} h',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: BmsType.caption.copyWith(
                          fontSize: 11,
                          color: p == value ? t.text : t.mute,
                          fontWeight: p == value ? FontWeight.w700 : FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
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
    final sm = context.sm;
    return Row(
      spacing: 10,
      children: [
        Semantics(
          button: true,
          label: photo ? 'Remove photo' : 'Add photo',
          excludeSemantics: true,
          child: BmsTap(
            onTap: onPhoto,
            radius: 16,
            child: photo
                ? const SmPhotoThumb(width: 92, height: 92, radius: 16)
                : Container(
                    width: 92,
                    height: 92,
                    decoration: BoxDecoration(
                      color: sm.soft,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: t.line2, width: 1.5),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      spacing: 6,
                      children: [
                        BmsIcon(BmsIcons.camera, size: 24, color: sm.linkText, strokeWidth: 1.9),
                        Text(
                          'Add photo',
                          style: BmsType.caption.copyWith(color: t.text, fontSize: 12, fontWeight: FontWeight.w700),
                        ),
                      ],
                    ),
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
                hintText: 'Notes · e.g. door won’t latch, burning smell',
                hintStyle: BmsType.bodySm.copyWith(color: t.mute),
                contentPadding: const EdgeInsets.all(12),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// You send → Bay locks → Vikram (Service manager) assigns → Engineer fixes.
class _WhatNext extends StatelessWidget {
  const _WhatNext({required this.serviceManager, required this.asset});
  final String serviceManager;
  final String asset;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final sm = context.sm;
    final smName = SmRoles.firstName(serviceManager);
    final smInitials = SmRoles.initials(serviceManager);
    Widget node(Widget avatar, String label) => Expanded(
      child: Column(
        spacing: 6,
        children: [
          avatar,
          Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 2,
            style: BmsType.caption.copyWith(color: t.text, fontSize: 11, fontWeight: FontWeight.w700),
          ),
        ],
      ),
    );
    Widget circle(Color bg, Widget child) => Container(
      width: 36,
      height: 36,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: bg, shape: BoxShape.circle),
      child: child,
    );
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(color: sm.soft, borderRadius: BorderRadius.circular(22)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          Text(
            'What happens next',
            style: BmsType.body.copyWith(color: t.text, fontSize: 16, fontWeight: FontWeight.w700),
          ),
          Semantics(
            label:
                'You send, the ${asset.toLowerCase()} locks, '
                '${SmRoles.withRole(serviceManager, SmRoles.serviceManager)} assigns an engineer, '
                'the engineer fixes it',
            excludeSemantics: true,
            child: Stack(
              children: [
                Positioned(
                  left: 30,
                  right: 30,
                  top: 17,
                  child: Container(height: 2, color: t.line2),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    node(
                      circle(
                        t.acc,
                        Text(
                          'You',
                          style: BmsType.caption.copyWith(color: t.onAcc, fontSize: 11, fontWeight: FontWeight.w800),
                        ),
                      ),
                      'Send',
                    ),
                    node(
                      circle(
                        sm.fault,
                        const BmsIcon(BmsIcons.lock, size: 16, color: Color(0xFFFFFFFF), strokeWidth: 2.2),
                      ),
                      '$asset locks',
                    ),
                    node(
                      circle(
                        sm.track,
                        Text(
                          smInitials,
                          style: BmsType.caption.copyWith(color: t.text, fontSize: 11, fontWeight: FontWeight.w800),
                        ),
                      ),
                      '$smName assigns',
                    ),
                    node(
                      circle(sm.track, BmsIcon(BmsIcons.wrench, size: 16, color: t.text, strokeWidth: 2)),
                      'Engineer fixes',
                    ),
                  ],
                ),
              ],
            ),
          ),
          SmPeopleKey(
            people: [SmPerson(initials: smInitials, name: serviceManager, role: SmRoles.serviceManager)],
          ),
        ],
      ),
    );
  }
}
