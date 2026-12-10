import 'dart:async';

import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/dialer.dart';
import '../../../../core/ui/motion.dart';
import '../../../../core/ui/sm_controls.dart';
import '../../../../core/ui/sm_scaffold.dart';
import '../../../../core/ui/sm_states.dart';
import '../../../../core/ui/sm_timeline.dart';
import '../../../../core/view_status.dart';
import '../../../account/domain/team_directory.dart';
import '../../domain/case_view.dart';
import '../cubit/case_cubit.dart';
import '../widgets/case_widgets.dart';
import '../widgets/not_fixed_sheet.dart';

/// 13 Work order detail — the issue / work-order lifecycle tracker.
class WorkOrderDetailPage extends StatelessWidget {
  const WorkOrderDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<CaseCubit, CaseState>(
      listenWhen: (a, b) =>
          (b.error != null && b.status == ViewStatus.ready && a.error != b.error) ||
          (b.notice != null && a.notice != b.notice),
      listener: (context, s) => showBmsToast(context, s.notice ?? s.error!),
      builder: (context, s) {
        final cubit = context.read<CaseCubit>();
        final v = cubit.view;
        void back() => context.canPop() ? context.pop() : context.go(Routes.alerts);
        if (v == null) {
          return SmScrollPage(
            gap: 14,
            children: [
              SmDetailHeader(title: 'Work order', backLabel: 'Back to alerts', onBack: back),
              if (s.status == ViewStatus.error)
                SmError(message: s.error ?? 'Couldn’t load this work order.', onRetry: cubit.retry)
              else
                const SmLoading(count: 3, height: 120),
            ],
          );
        }
        final (chipLabel, chipTone) = v.chip;
        return SmScrollPage(
          gap: 14,
          bottomBar: _BottomBar(view: v, busy: s.busy),
          children: [
            FadeUp(
              child: SmDetailHeader(
                overline: v.idLabel,
                title: v.title,
                titleSize: 21,
                backLabel: 'Back to alerts',
                onBack: back,
                trailing: SmTag(
                  label: chipLabel,
                  tone: chipTone,
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                  radius: 10,
                  fontSize: 12,
                ),
              ),
            ),
            FadeUp(index: 1, child: CaseHero(view: v)),
            FadeUp(
              index: 1,
              child: AssetRow(
                view: v,
                onTap: _assetLocation(v) == null ? null : () => _push(context, _assetLocation(v)!),
              ),
            ),
            for (final b in v.banners)
              CaseBannerView(
                banner: b,
                onReply: () => _push(context, _messagesLocation(v)),
                onOpenDoor: () => _push(context, _assetLocation(v)!),
              ),
            if (v.engineer != null)
              FadeUp(
                index: 2,
                child: EngineerCardView(
                  card: v.engineer!,
                  onCall: () => unawaited(_call(context, v.engineer!)),
                  onMessage: () => _push(context, _messagesLocation(v)),
                ),
              ),
            FadeUp(
              index: 3,
              child: _Timeline(view: v, onMessages: () => _push(context, _messagesLocation(v))),
            ),
          ],
        );
      },
    );
  }

  static void _push(BuildContext context, String location) => unawaited(context.push(location));

  static String? _assetLocation(CaseView v) {
    final a = v.asset;
    if (a.kind == AssetKind.bay && a.cabinetId != null && a.bayNumber != null) {
      return Routes.bay(a.stationId, a.cabinetId!, a.bayNumber!);
    }
    return Routes.station(a.stationId);
  }

  static String _messagesLocation(CaseView v) =>
      v.wo != null ? Routes.workOrderMessages(v.wo!.id) : Routes.issueMessages(v.issue!.id);

  Future<void> _call(BuildContext context, EngineerCard card) async {
    final phone = card.id == null ? null : GetIt.I<TeamDirectory>().byId(card.id!)?.phone;
    if (phone == null) {
      showBmsToast(context, 'No phone number for ${card.name}');
      return;
    }
    final msg = await GetIt.I<PhoneDialer>().call(phone, name: card.name.split(' ').first);
    if (context.mounted) showBmsToast(context, msg);
  }
}

class _Timeline extends StatelessWidget {
  const _Timeline({required this.view, required this.onMessages});
  final CaseView view;
  final VoidCallback onMessages;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        SmSectionLabel(
          'Timeline',
          trailing: Semantics(
            button: true,
            label: 'Messages, ${view.messageCount}',
            excludeSemantics: true,
            child: BmsPressable(
              onTap: view.threadId == null ? null : onMessages,
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                height: 32,
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  spacing: 6,
                  children: [
                    BmsIcon(BmsIcons.msg, size: 14, color: t.accText, strokeWidth: 2.2),
                    Text(
                      'Messages · ${view.messageCount}',
                      style: BmsType.caption.copyWith(color: t.accText, fontWeight: FontWeight.w700),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
        SmCard(radius: 20, child: SmTimeline(items: view.timeline, circle: 30, titleSize: 13)),
      ],
    );
  }
}

class _BottomBar extends StatelessWidget {
  const _BottomBar({required this.view, required this.busy});
  final CaseView view;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final cubit = context.read<CaseCubit>();
    final asset = WorkOrderDetailPage._assetLocation(view);
    final messages = WorkOrderDetailPage._messagesLocation(view);
    void push(String l) => WorkOrderDetailPage._push(context, l);
    Widget secondary(String label, String icon, VoidCallback onTap) =>
        SmSecondaryButton(label: label, icon: icon, onPressed: onTap);
    return switch (view.action) {
      CaseAction.backToAlerts => secondary('Back to alerts', BmsIcons.bell, () => context.go(Routes.alerts)),
      CaseAction.openMessages => secondary('Open messages', BmsIcons.msg, () => push(messages)),
      CaseAction.messageEngineer => secondary(
        'Message ${view.engineerFirst ?? 'the engineer'}',
        BmsIcons.msg,
        () => push(messages),
      ),
      CaseAction.viewBay => secondary('View the bay', BmsIcons.cabinet, () => push(asset!)),
      CaseAction.openDoor => secondary('Open the door', BmsIcons.latch, () => push(asset!)),
      CaseAction.viewBayAfterConfirm => SmPrimaryButton(
        label: 'View ${view.assetShort}',
        icon: BmsIcons.cabinet,
        onPressed: () => push(asset!),
      ),
      CaseAction.confirmOrNotFixed => Row(
        spacing: 10,
        children: [
          Expanded(
            flex: 10,
            child: SmSecondaryButton(
              label: 'Not fixed',
              icon: BmsIcons.close,
              color: t.bad,
              onPressed: busy || !view.canReportNotFixed
                  ? null
                  : () async {
                      final reason = await showNotFixedSheet(
                        context,
                        asset: view.assetShort,
                        woId: view.wo!.id,
                        to: view.serviceManager,
                      );
                      if (reason != null) await cubit.reportNotFixed(reason);
                    },
            ),
          ),
          Expanded(
            flex: 14,
            child: SmPrimaryButton(
              label: 'Confirm resolution',
              icon: BmsIcons.check,
              loading: busy,
              onPressed: busy || !view.canConfirm ? null : () => unawaited(cubit.confirmResolution()),
            ),
          ),
        ],
      ),
    };
  }
}
