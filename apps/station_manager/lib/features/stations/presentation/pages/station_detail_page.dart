import 'dart:async';

import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/dialer.dart';
import '../../../../core/ui/motion.dart';
import '../../../../core/ui/sm_controls.dart';
import '../../../../core/ui/sm_scaffold.dart';
import '../../../../core/ui/sm_states.dart';
import '../../../../core/ui/sm_tokens.dart';
import '../../../../core/view_status.dart';
import '../../../account/domain/team_directory.dart';
import '../../../bay_control/domain/bay_command.dart';
import '../../../bay_control/presentation/widgets/bay_cards.dart';
import '../../../bay_control/presentation/widgets/command_sheet.dart';
import '../cubit/station_detail_cubit.dart';
import '../widgets/station_controls_sheet.dart';
import '../widgets/station_detail_widgets.dart';
import '../widgets/station_more_sheet.dart';
import '../widgets/station_view_widgets.dart';

/// Station detail (brief §3.3): bays needing attention by cabinet, packs and
/// swaps charts, open jobs, chargers, actions, and the ⋯ sheet.
class StationDetailPage extends StatelessWidget {
  const StationDetailPage({super.key});

  @override
  Widget build(BuildContext context) {
    final now = GetIt.I<Clock>().now();
    return BlocBuilder<StationDetailCubit, StationDetailState>(
      builder: (context, s) {
        final cubit = context.read<StationDetailCubit>();
        final st = s.station;
        final cab = s.cabinet;
        return SmScrollPage(
          gap: 14,
          header: FadeUp(
            child: SmDetailHeader(
              title: st == null ? '' : '${st.name} · ${st.area.split(' · ').first}',
              backLabel: 'Back to stations',
              onBack: () => context.canPop() ? context.pop() : context.go(Routes.stations),
              subtitleWidget: st == null ? null : _StatusLine(station: st, now: now),
              onMore: st == null ? null : () => unawaited(_more(context, cubit, st)),
            ),
          ),
          children: [
            if (st == null)
              s.status == ViewStatus.error
                  ? SmError(message: s.error ?? 'Couldn’t load this station.', onRetry: cubit.retry)
                  : const SmLoading(count: 3, height: 120)
            else ...[
              if (!st.isOnline) OfflineBanner(stationName: st.name),
              FadeUp(
                index: 1,
                child: StationViewTabs(
                  value: s.view,
                  onChanged: cubit.setView,
                  bookings: s.reservedBays.length,
                ),
              ),
              ...switch (s.view) {
                StationView.bays => [
                  FadeUp(
                    index: 2,
                    child: cab == null
                        ? const SmEmpty(message: 'No cabinets at this station.', icon: BmsIcons.cabinet)
                        : BaysAttentionCard(
                            station: st,
                            cabinet: cab,
                            needAttention: s.needAttention,
                            onCabinet: cubit.setCabinet,
                            onBay: (b) => unawaited(context.push(Routes.bay(st.id, b.cabinetId, b.number))),
                          ),
                  ),
                  FadeUp(
                    index: 3,
                    child: IntrinsicHeight(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        spacing: 10,
                        children: [
                          Expanded(child: PacksCard(station: st)),
                          Expanded(
                            child: SwapsMiniCard(
                              station: st,
                              onTap: () => unawaited(context.push(Routes.swaps(st.id))),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  FadeUp(
                    index: 3,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 10,
                      children: [
                        SmSectionLabel(
                          'Ongoing jobs here',
                          actionLabel: 'View all',
                          onAction: () => unawaited(context.push(Routes.workOrders)),
                        ),
                        if (s.workOrders.isEmpty)
                          const SmCard(
                            child: SmEmpty(message: 'No open jobs at this station.', icon: BmsIcons.wrench),
                          ),
                        for (final w in s.workOrders)
                          OpenJobCard(
                            workOrder: w,
                            serviceManager: _serviceManager(),
                            onTap: () => unawaited(context.push(Routes.workOrder(w.id))),
                          ),
                      ],
                    ),
                  ),
                  FadeUp(
                    index: 5,
                    child: Row(
                      spacing: 10,
                      children: [
                        Expanded(
                          child: SmPrimaryButton(
                            label: 'Report fault',
                            icon: BmsIcons.alert,
                            onPressed: st.isOnline
                                ? () => unawaited(context.push(Routes.reportFault(stationId: st.id)))
                                : null,
                          ),
                        ),
                        Expanded(
                          child: SmSecondaryButton(
                            label: 'Request packs',
                            icon: BmsIcons.box,
                            onPressed: () => context.go(Routes.inventory),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                StationView.chargers => [
                  ChargersView(
                    station: st,
                    onReportFault: st.isOnline
                        ? () => unawaited(context.push(Routes.reportFault(stationId: st.id)))
                        : null,
                  ),
                ],
                StationView.bookings => [
                  BookingsView(
                    bays: s.reservedBays,
                    now: now,
                    onRelease: (b) => unawaited(_release(context, cubit, b)),
                  ),
                ],
                StationView.activity => [
                  ActivityView(filter: s.activityFilter, events: s.activity, onFilter: cubit.setActivityFilter),
                ],
              },
            ],
          ],
        );
      },
    );
  }

  Future<void> _release(BuildContext context, StationDetailCubit cubit, Bay b) async {
    final r = await cubit.releaseHold(b);
    if (!context.mounted) return;
    showBmsToast(context, r.isOk ? '${b.label} released' : 'Couldn’t release ${b.label}. Try again.');
  }

  static String _serviceManager() =>
      GetIt.I.isRegistered<TeamDirectory>() ? GetIt.I<TeamDirectory>().serviceManager.name : 'Service manager';

  /// The model has no site phone yet; the ⋯ sheet disables "Call the site"
  /// until one is on file.
  static String? _sitePhone(Station st) => null;

  Future<void> _more(BuildContext context, StationDetailCubit cubit, Station st) async {
    final phone = _sitePhone(st);
    final a = await showStationMoreSheet(context, st, sitePhone: phone);
    if (a == null || !context.mounted) return;
    switch (a) {
      case StationMoreAction.call:
        if (phone == null) return;
        final msg = await GetIt.I<PhoneDialer>().call(phone, name: st.name);
        if (context.mounted) showBmsToast(context, msg);
      case StationMoreAction.maps:
        // No URL-launcher plugin in the workspace yet: copy the location
        // (same approach as ClipboardPhoneDialer).
        final where = st.lat != null && st.lng != null ? '${st.lat},${st.lng}' : st.area;
        await Clipboard.setData(ClipboardData(text: where));
        if (context.mounted) showBmsToast(context, 'Location copied · paste it into Maps');
      case StationMoreAction.history:
        unawaited(context.push(Routes.workOrders));
      case StationMoreAction.lockAll:
        final c = lockAllCommand(st.mode);
        if (c == null) return;
        await showCommandSheet(
          context,
          label: c == StationCommand.maintenanceOn ? 'Lock all bays' : 'Unlock all bays',
          target: '${st.name} · ${st.area}',
          icon: c.icon,
          tone: c.tone,
          run: () => cubit.runStationCommand(c),
        );
      case StationMoreAction.controls:
        final c = await showStationControls(context, st.mode);
        if (c == null || !context.mounted) return;
        await showCommandSheet(
          context,
          label: c.label,
          target: '${st.name} · ${st.area}',
          icon: c.icon,
          tone: c.tone,
          run: () => cubit.runStationCommand(c),
        );
    }
  }
}

class _StatusLine extends StatelessWidget {
  const _StatusLine({required this.station, required this.now});
  final Station station;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final sm = context.sm;
    final color = switch (station.mode) {
      StationMode.online => sm.ready,
      StationMode.maintenance => sm.reserved,
      StationMode.offline => t.mute,
    };
    final dot = Container(
      width: 8,
      height: 8,
      decoration: BoxDecoration(color: color, shape: BoxShape.circle),
    );
    return Row(
      spacing: 6,
      children: [
        Pulse(enabled: station.mode == StationMode.online, color: color, circle: true, child: dot),
        Flexible(
          child: Text(
            heartbeatLabel(station, now),
            overflow: TextOverflow.ellipsis,
            style: BmsType.caption.copyWith(color: t.mute, fontWeight: FontWeight.w500),
          ),
        ),
      ],
    );
  }
}
