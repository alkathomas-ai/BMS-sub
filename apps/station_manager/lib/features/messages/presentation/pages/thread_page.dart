import 'dart:async';

import 'package:bms_auth/bms_auth.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/format.dart';
import '../../../../core/icons.dart';
import '../../../../core/ui/sm_controls.dart';
import '../../../../core/ui/sm_scaffold.dart';
import '../../../../core/ui/sm_states.dart';
import '../../../../core/view_status.dart';
import '../../../account/domain/team_directory.dart';
import '../cubit/thread_cubit.dart';
import '../widgets/message_bubbles.dart';

/// 14 Messages — chat for an issue / work order.
class ThreadPage extends StatefulWidget {
  const ThreadPage({super.key});

  @override
  State<ThreadPage> createState() => _ThreadPageState();
}

class _ThreadPageState extends State<ThreadPage> {
  final _draft = TextEditingController();

  @override
  void dispose() {
    _draft.dispose();
    super.dispose();
  }

  Future<void> _send(ThreadCubit cubit) async {
    if (await cubit.send(_draft.text)) _draft.clear();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final me = context.select((AuthCubit c) => c.state.user?.id);
    final directory = GetIt.I<TeamDirectory>();
    return BlocConsumer<ThreadCubit, ThreadState>(
      listenWhen: (a, b) => b.error != null && b.status == ViewStatus.ready && a.error != b.error,
      listener: (context, s) => showBmsToast(context, s.error!),
      builder: (context, s) {
        final cubit = context.read<ThreadCubit>();
        final engineer = s.workOrder?.assigneeName;
        final sm = directory.serviceManager;
        return Scaffold(
          backgroundColor: t.bg,
          body: Column(
            children: [
              _Header(state: s, serviceManager: sm, engineer: engineer),
              Expanded(
                child: switch (s.status) {
                  ViewStatus.loading => const Padding(
                    padding: EdgeInsets.all(20),
                    child: SmLoading(count: 3, height: 60),
                  ),
                  ViewStatus.error => SmError(message: s.error ?? 'Couldn’t load messages.'),
                  ViewStatus.ready when s.messages.isEmpty => const SmEmpty(
                    message: 'No messages yet',
                    icon: BmsIcons.msg,
                  ),
                  ViewStatus.ready => ListView.separated(
                    reverse: true,
                    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                    itemCount: s.messages.length,
                    separatorBuilder: (_, _) => const SizedBox(height: 12),
                    itemBuilder: (_, i) {
                      final m = s.messages[s.messages.length - 1 - i];
                      if (m.kind == MessageKind.system) return SystemPill(message: m);
                      if (m.senderId == me) return MyBubble(message: m);
                      final person = m.senderId == null ? null : directory.byId(m.senderId!);
                      return TheirBubble(
                        message: m,
                        initials: SmFormat.initials(person?.name ?? m.senderName ?? '?'),
                        accent: person != null && person.role == 'Engineer',
                      );
                    },
                  ),
                },
              ),
              _Composer(
                controller: _draft,
                state: s,
                onAttach: cubit.togglePhoto,
                onSend: () => unawaited(_send(cubit)),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.state, required this.serviceManager, required this.engineer});
  final ThreadState state;
  final TeamContact serviceManager;
  final String? engineer;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final a = state.asset;
    final id = state.workOrder?.id ?? state.issue?.id ?? '';
    final where = a == null
        ? ''
        : a.kind == AssetKind.bay
        ? '${a.stationName} ${a.cabinetId} B${a.bayNumber}'
        : a.label;
    final people = [serviceManager.firstName, ?engineer?.split(' ').first, 'you'].join(' · ');
    return Container(
      decoration: BoxDecoration(
        color: t.bg,
        border: Border(bottom: BorderSide(color: t.line)),
      ),
      child: SafeArea(
        bottom: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
          child: Row(
            spacing: 12,
            children: [
              SmBackButton(
                label: 'Back to the work order',
                onPressed: () => context.canPop() ? context.pop() : context.go(Routes.alerts),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 2,
                  children: [
                    Text(
                      where.isEmpty ? id : '$id · $where',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: BmsType.subtitle.copyWith(color: t.text),
                    ),
                    Text(
                      people,
                      style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: engineer == null ? 30 : 52,
                height: 30,
                child: Stack(
                  children: [
                    SmAvatar(SmFormat.initials(serviceManager.name), size: 30, fontSize: 10, border: t.bg),
                    if (engineer != null)
                      Positioned(
                        left: 22,
                        child: SmAvatar(
                          SmFormat.initials(engineer!),
                          size: 30,
                          fontSize: 10,
                          accent: true,
                          border: t.bg,
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Composer extends StatelessWidget {
  const _Composer({required this.controller, required this.state, required this.onAttach, required this.onSend});
  final TextEditingController controller;
  final ThreadState state;
  final VoidCallback onAttach;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final enabled = state.status == ViewStatus.ready;
    return Container(
      decoration: BoxDecoration(
        color: t.bar,
        border: Border(top: BorderSide(color: t.line)),
      ),
      child: SafeArea(
        top: false,
        minimum: const EdgeInsets.only(bottom: 28),
        child: Padding(
          padding: const EdgeInsets.fromLTRB(14, 10, 14, 0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 8,
            children: [
              if (state.photoAttached)
                Row(
                  spacing: 6,
                  children: [
                    BmsIcon(BmsIcons.camera, size: 14, color: t.accText, strokeWidth: 1.9),
                    Text(
                      'Photo attached · ${ThreadCubit.photoName}',
                      style: BmsType.caption.copyWith(color: t.accText),
                    ),
                  ],
                ),
              Row(
                spacing: 8,
                children: [
                  BmsIconButton(
                    icon: BmsIcons.camera,
                    semanticLabel: state.photoAttached ? 'Remove photo' : 'Attach a photo',
                    size: 46,
                    color: state.photoAttached ? t.accText : t.mute,
                    onPressed: enabled ? onAttach : null,
                  ),
                  Expanded(
                    child: SizedBox(
                      height: 46,
                      child: TextField(
                        key: const Key('thread-input'),
                        controller: controller,
                        enabled: enabled,
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => onSend(),
                        cursorColor: t.accText,
                        style: BmsType.body.copyWith(color: t.text),
                        decoration: InputDecoration(
                          hintText: 'Write a message',
                          hintStyle: BmsType.body.copyWith(color: t.mute),
                          contentPadding: const EdgeInsets.symmetric(horizontal: 14),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(color: t.line),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(14),
                            borderSide: BorderSide(color: t.line),
                          ),
                        ),
                      ),
                    ),
                  ),
                  BmsIconButton(
                    icon: SmIcons.arrowRight,
                    semanticLabel: 'Send',
                    size: 46,
                    background: t.acc,
                    color: t.onAcc,
                    onPressed: enabled && !state.sending ? onSend : null,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
