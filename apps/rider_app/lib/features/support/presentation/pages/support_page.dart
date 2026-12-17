import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/rider_icons.dart';
import '../../../../core/rider_tokens.dart';
import '../../../../core/ui_state.dart';
import '../../../../core/widgets/motion.dart';
import '../../../../core/widgets/rider_widgets.dart';
import '../../domain/support_models.dart';
import '../cubit/support_cubit.dart';

/// 10 Support: call / call-back, report an issue, open ticket.
class SupportPage extends StatelessWidget {
  const SupportPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Scaffold(
      body: BlocListener<SupportCubit, SupportState>(
        listenWhen: (a, b) => b.message != null && a.message != b.message,
        listener: (context, s) => showBmsToast(context, s.message!.text),
        child: SafeArea(
          bottom: false,
          child: BlocBuilder<SupportCubit, SupportState>(
            builder: (context, s) {
              final cubit = context.read<SupportCubit>();
              return RefreshIndicator(
                color: t.accText,
                backgroundColor: t.surf,
                onRefresh: cubit.load,
                child: ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.fromLTRB(20, 10, 20, BmsNavBar.reservedHeight + 8),
                  children: [
                    FadeUp(
                      child: Semantics(
                        header: true,
                        child: Text(
                          'How can we help?',
                          style: TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w600,
                            letterSpacing: -0.84,
                            color: t.text,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 14),
                    ..._content(context, s, cubit),
                  ],
                ),
              );
            },
          ),
        ),
      ),
    );
  }

  List<Widget> _content(BuildContext context, SupportState s, SupportCubit cubit) {
    final t = context.bms;
    if (s.status == LoadStatus.loading && s.contact == null) {
      return [const BmsLoadingList(count: 3, itemHeight: 120)];
    }
    if (s.contact == null) {
      return [BmsErrorState(message: s.error ?? 'Something went wrong.', onRetry: cubit.load)];
    }
    final ticket = s.openTicket;
    return [
      FadeUp(step: 1, child: _ContactCard(state: s)),
      const SizedBox(height: 14),
      const FadeUp(step: 2, child: _RoadAssistCard()),
      const SizedBox(height: 18),
      FadeUp(
        step: 3,
        child: Text(
          'Report an issue',
          style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: t.text),
        ),
      ),
      const SizedBox(height: 10),
      FadeUp(step: 3, child: _IssueGrid(reporting: s.reporting)),
      if (ticket != null) ...[const SizedBox(height: 14), FadeUp(step: 4, child: _TicketCard(ticket: ticket))],
    ];
  }
}

class _ContactCard extends StatelessWidget {
  const _ContactCard({required this.state});
  final SupportState state;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final contact = state.contact!;
    final cubit = context.read<SupportCubit>();
    return RiderCard(
      radius: 24,
      shadow: true,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(color: t.surf2, borderRadius: BorderRadius.circular(14)),
                alignment: Alignment.center,
                child: BmsIcon(RiderIcons.headset, size: 20, color: t.text),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Talk to rider support',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: t.text),
                    ),
                    Text(contact.hours, style: TextStyle(fontSize: 12, color: t.mute)),
                  ],
                ),
              ),
              SizedBox.square(
                dimension: 46,
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    PulseHalo(
                      size: 46,
                      color: RiderColors.lime.withValues(alpha: 0.5),
                      duration: const Duration(milliseconds: 1800),
                      from: 1,
                      to: 1.6,
                    ),
                    BmsTap(
                      onTap: () => _callSheet(context, contact),
                      radius: 23,
                      color: t.acc,
                      semanticLabel: 'Call rider support',
                      child: const SizedBox.square(
                        dimension: 46,
                        child: Center(
                          child: BmsIcon(RiderIcons.phone, size: 19, color: RiderColors.ink, strokeWidth: 2.2),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          const RiderDivider(),
          const SizedBox(height: 14),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: [
              Expanded(
                child: Text(
                  'Or get a call back',
                  style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: t.text),
                ),
              ),
              Text('on ${contact.riderPhone}', style: TextStyle(fontSize: 12, color: t.mute)),
            ],
          ),
          const SizedBox(height: 12),
          RiderSegmented<CallbackSlot>(
            semanticLabel: 'Call-back time',
            track: t.surf2,
            height: 44,
            value: state.slot,
            onChanged: cubit.selectSlot,
            segments: [for (final s in CallbackSlot.values) RiderSegment(s, s.label, sub: s.sub)],
          ),
          const SizedBox(height: 12),
          BmsButton(
            label: 'Request call back',
            variant: BmsButtonVariant.inverse,
            height: 46,
            radius: 14,
            loading: state.requesting,
            onPressed: cubit.requestCallback,
          ),
        ],
      ),
    );
  }

  Future<void> _callSheet(BuildContext context, SupportContact contact) => showRiderSheet<void>(
    context,
    builder: (ctx) {
      final t = ctx.bms;
      return Padding(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              'Call rider support',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: t.text),
            ),
            const SizedBox(height: 4),
            Text(contact.hours, style: TextStyle(fontSize: 13, color: t.mute)),
            const SizedBox(height: 16),
            Text(
              contact.supportPhone,
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 30, fontWeight: FontWeight.w800, letterSpacing: 0.6, color: t.text),
            ),
            const SizedBox(height: 6),
            Text(
              'Toll-free from any Indian number. Have your pack ID handy.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, color: t.mute),
            ),
            const SizedBox(height: 18),
            BmsButton(
              label: 'Copy number',
              icon: RiderIcons.phone,
              height: 52,
              onPressed: () async {
                await Clipboard.setData(ClipboardData(text: contact.supportPhone.replaceAll(' ', '')));
                if (!ctx.mounted) return;
                Navigator.of(ctx).pop();
                showBmsToast(context, 'Number copied');
              },
            ),
          ],
        ),
      );
    },
  );
}

/// Entry to road assistance (stuck on the road, out of charge, a flat tyre…).
class _RoadAssistCard extends StatelessWidget {
  const _RoadAssistCard();

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return RiderCard(
      radius: 22,
      onTap: () => context.go(Routes.assistStart(from: Routes.support)),
      semanticLabel: 'Road assistance. Stuck on the road? Help reaches you 24 by 7',
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(color: t.acc, borderRadius: BorderRadius.circular(14)),
            alignment: Alignment.center,
            child: BmsIcon(RiderIcons.road, size: 21, color: t.onAcc, strokeWidth: 2),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Road assistance',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: t.text),
                ),
                Text('Stuck on the road? Help reaches you 24×7', style: TextStyle(fontSize: 12, color: t.mute)),
              ],
            ),
          ),
          BmsIcon(RiderIcons.chevronRight, size: 16, color: t.mute, strokeWidth: 2.2),
        ],
      ),
    );
  }
}

class _IssueGrid extends StatelessWidget {
  const _IssueGrid({required this.reporting});
  final IssueCategory? reporting;

  static String iconFor(IssueCategory c) => switch (c) {
    IssueCategory.doorDidNotOpen => RiderIcons.door,
    IssueCategory.wrongChargeLevel => RiderIcons.batteryH,
    IssueCategory.stationOffline => RiderIcons.wifiOff,
    IssueCategory.paymentProblem => RiderIcons.card,
    IssueCategory.batteryOverheating => RiderIcons.thermometer,
    IssueCategory.other => RiderIcons.dots,
  };

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    const cats = IssueCategory.values;
    return Column(
      children: [
        for (var row = 0; row < 2; row++) ...[
          if (row > 0) const SizedBox(height: 8),
          Row(
            children: [
              for (var col = 0; col < 3; col++) ...[
                if (col > 0) const SizedBox(width: 8),
                Expanded(child: _tile(context, cats[row * 3 + col], t)),
              ],
            ],
          ),
        ],
      ],
    );
  }

  Widget _tile(BuildContext context, IssueCategory c, BmsTokens t) {
    final hot = c == IssueCategory.batteryOverheating;
    return SizedBox(
      height: 84,
      child: BmsTap(
        onTap: reporting == null ? () => _report(context, c) : null,
        radius: 18,
        color: t.surf,
        border: Border.all(color: t.line),
        padding: const EdgeInsets.all(10),
        semanticLabel: 'Report: ${c.label}',
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            if (reporting == c)
              SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2, color: t.accText))
            else
              BmsIcon(iconFor(c), size: 20, color: hot ? t.bad : t.accText, strokeWidth: 1.9),
            Text(
              c.label,
              maxLines: 2,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, height: 1.3, color: t.text),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _report(BuildContext context, IssueCategory c) async {
    final cubit = context.read<SupportCubit>();
    final note = TextEditingController();
    final send = await showRiderSheet<bool>(
      context,
      builder: (ctx) {
        final t = ctx.bms;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                c.label,
                style: TextStyle(fontSize: 22, fontWeight: FontWeight.w600, color: t.text),
              ),
              const SizedBox(height: 4),
              Text(
                c == IssueCategory.batteryOverheating
                    ? 'Move away from the pack and keep others clear. We’ll prioritise this ticket.'
                    : 'We’ll open a ticket and keep you posted here.',
                style: TextStyle(fontSize: 13, color: t.mute),
              ),
              const SizedBox(height: 14),
              BmsTextField(
                label: 'Add a note (optional)',
                showLabel: true,
                controller: note,
                maxLines: 3,
                minLines: 2,
                maxLength: 280,
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: BmsButton.secondary(
                      label: 'Cancel',
                      height: 50,
                      onPressed: () => Navigator.of(ctx).pop(false),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: BmsButton(label: 'Send report', height: 50, onPressed: () => Navigator.of(ctx).pop(true)),
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
    final text = note.text.trim();
    note.dispose();
    if (send ?? false) await cubit.report(c, note: text.isEmpty ? null : text);
  }
}

class _TicketCard extends StatelessWidget {
  const _TicketCard({required this.ticket});
  final SupportTicket ticket;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return RiderCard(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      ticket.category.label,
                      style: TextStyle(fontSize: 14, fontWeight: FontWeight.w700, color: t.text),
                    ),
                    Text(
                      'Ticket ${ticket.id} · ${ticket.stationName}',
                      style: TextStyle(fontSize: 12, color: t.mute),
                    ),
                  ],
                ),
              ),
              BlinkDot(color: t.warn, size: 7),
              const SizedBox(width: 6),
              Text(
                ticket.status.label,
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600, color: t.warn),
              ),
            ],
          ),
          const SizedBox(height: 12),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: reduceMotion(context) ? ticket.progress : 0, end: ticket.progress),
            duration: const Duration(milliseconds: 1200),
            curve: BmsMotion.emphasized,
            builder: (_, v, _) => BmsProgressBar(
              value: v,
              height: 6,
              color: context.rider.warnFill,
              track: t.surf2,
              semanticLabel: 'Ticket ${ticket.status.label}',
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              for (final s in TicketStatus.values)
                Text(
                  s.label,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: s == ticket.status ? FontWeight.w600 : FontWeight.w400,
                    color: s == ticket.status ? t.text : t.mute,
                  ),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
