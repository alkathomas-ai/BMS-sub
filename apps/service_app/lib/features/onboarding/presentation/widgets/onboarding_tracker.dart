import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';

import '../../../../core/format.dart';
import '../../../../core/widgets/widgets.dart';
import '../../data/onboarding_repository.dart';

/// Who owns an onboarding step (v2 SM Onboard).
enum OnbOwner {
  client('Client'),
  admin('Admin'),
  you('You'),
  engineer('Engineer'),
  inventory('Inventory')
  ;

  const OnbOwner(this.label);
  final String label;

  /// (foreground, background) for the owner chip.
  (Color, Color) colors(BmsTokens t) => switch (this) {
    OnbOwner.client => (
      t.isDark ? const Color(0xFFC4CBD3) : t.mute,
      t.isDark ? const Color(0x1FC4CBD3) : const Color(0x1F56606B),
    ),
    OnbOwner.admin => (t.warn, t.warnBg),
    OnbOwner.you => (t.accText, t.chip),
    OnbOwner.engineer => (t.info, t.infoBg),
    OnbOwner.inventory =>
      t.isDark
          ? (const Color(0xFFC9A2FF), const Color(0x24C9A2FF))
          : (const Color(0xFF7A3FB8), const Color(0x1A7A3FB8)),
  };
}

/// The ten v2 onboarding steps. The backend tracks eight stages; see
/// [onboardingNowStep] for the mapping.
const kOnboardingSteps = <(String, OnbOwner)>[
  ('Requested on BMS website', OnbOwner.client),
  ('Approved · handed to you', OnbOwner.admin),
  ('Send engineer for site inspection', OnbOwner.you),
  ('Site inspected · OK to set up', OnbOwner.engineer),
  ('Request packs from Inventory manager', OnbOwner.you),
  ('Packs dispatched', OnbOwner.inventory),
  ('Packs delivered at site', OnbOwner.inventory),
  ('Assign engineer for installation', OnbOwner.you),
  ('Installation complete', OnbOwner.engineer),
  ('Create Station Manager login', OnbOwner.you),
];

/// Index (0-based, 10 = all done) of the step the request is on now.
int onboardingNowStep(OnboardingRequest r) => switch (r.stage) {
  OnboardingStage.requested => 1,
  OnboardingStage.approved => 2,
  OnboardingStage.siteInspection => r.siteEngineerId == null ? 2 : 3,
  OnboardingStage.siteReview => 4,
  OnboardingStage.adminStockCheck => 5,
  OnboardingStage.hardwareDelivered => r.installEngineerId == null ? 7 : 8,
  OnboardingStage.installation => 8,
  OnboardingStage.live => 10,
};

/// `Station7` -> `Station 7` (the demo data has no space).
String onboardingStationLabel(String name) =>
    name.replaceAllMapped(RegExp(r'^([A-Za-z]+)(\d+)$'), (m) => '${m[1]} ${m[2]}');

/// "Step 3 of 10" style label.
String onboardingStepNo(OnboardingRequest r) {
  final now = onboardingNowStep(r);
  return now >= 10 ? 'All done' : 'Step ${now + 1} of 10';
}

/// 10-step tracker card: done = filled check, current = ring + blinking dot +
/// owner chip, future = outlined. Tapping a row opens its detail sheet.
class OnboardingTracker extends StatelessWidget {
  const OnboardingTracker({super.key, required this.request});
  final OnboardingRequest request;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final now = onboardingNowStep(request);
    return BmsCard(
      radius: 24,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (i, step) in kOnboardingSteps.indexed)
            _StepRow(
              label: step.$1,
              owner: step.$2,
              done: i < now,
              current: i == now,
              rejected: request.rejected && i == now,
              t: t,
              onTap: () => showOnboardingStepSheet(context, request, i),
            ),
        ],
      ),
    );
  }
}

class _StepRow extends StatelessWidget {
  const _StepRow({
    required this.label,
    required this.owner,
    required this.done,
    required this.current,
    required this.rejected,
    required this.t,
    required this.onTap,
  });

  final String label;
  final OnbOwner owner;
  final bool done;
  final bool current;
  final bool rejected;
  final BmsTokens t;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final ring = rejected ? t.bad : t.accText;
    final Widget circle = done
        ? Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              color: t.acc,
              shape: BoxShape.circle,
              border: Border.all(color: t.acc, width: 1.5),
            ),
            child: Center(child: BmsIcon(BmsIcons.check, size: 13, color: t.onAcc, strokeWidth: 3)),
          )
        : Container(
            width: 26,
            height: 26,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              border: Border.all(color: current ? ring : t.line2, width: 1.5),
            ),
            child: current ? Center(child: SvcDot(color: ring)) : null,
          );
    final (ownFg, ownBg) = owner.colors(t);
    return Semantics(
      label: '$label, ${done ? 'done' : (current ? (rejected ? 'rejected' : 'current') : 'upcoming')}',
      button: true,
      excludeSemantics: true,
      child: BmsPressable(
        onTap: onTap,
        pressedScale: 0.99,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 7),
          child: Row(
            children: [
              circle,
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  label,
                  style: SvcText.s(
                    14,
                    color: done || current ? t.text : t.mute,
                    weight: current ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
              ),
              if (current && !rejected)
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(color: ownBg, borderRadius: BorderRadius.circular(8)),
                  child: Text(
                    owner == OnbOwner.you ? 'YOU' : owner.label.toUpperCase(),
                    style: SvcText.strong(11, ownFg),
                  ),
                ),
              if (rejected) const SvcStatusChip(label: 'Rejected', tone: BmsTone.bad, compact: true),
            ],
          ),
        ),
      ),
    );
  }
}

/// Details for one step (copy matches the v2 "Step details" sheet).
({String desc, List<(String, String)> rows}) _detail(OnboardingRequest r, int i, DateTime now) {
  final eng = SvcFormat.first(r.installEngineerName ?? r.siteEngineerName);
  final who = r.siteEngineerName ?? 'The engineer';
  final report = r.siteReport;
  return switch (i) {
    0 => (
      desc:
          'A fleet client asked for a new swap station on the BMS website, with the location and how many bays they need.',
      rows: [('Location', r.location), ('Asked for', '${r.cabinets * 6} bays · ${r.cabinets} cabinets')],
    ),
    1 => (
      desc:
          'Super Admin approved the request on the BMS admin portal and handed it to you, the Service Manager, to carry out the rest of the onboarding.',
      rows: [('Ticket', r.id), ('Approved', SvcFormat.day(r.appliedAt, now)), ('Handed to', 'You · Service Manager')],
    ),
    2 => (
      desc: 'You send an engineer to check the site before anything is ordered.',
      rows: [('Engineer', r.siteEngineerName ?? 'Not assigned yet'), ('Checklist', '5 site checks')],
    ),
    3 => (
      desc:
          'The engineer checks power, space, network, access and safety, takes photos and says whether the site is OK to set up.',
      rows: [
        ('Engineer', who),
        ('Checks', report == null ? 'Not filed yet' : '${report.checks.length} passed'),
        ('Packs needed', '${report?.batteries ?? r.batteries}'),
      ],
    ),
    4 => (
      desc: 'You ask the Inventory manager for the packs and kit the engineer listed.',
      rows: [('Packs', '${r.batteries}'), ('Also', '${r.cabinets} cabinets · ${r.chargers} chargers')],
    ),
    5 => (
      desc: 'The Inventory manager picks the packs, logs each by ID and sends the truck.',
      rows: [('Request', 'IR-${r.id.split('-').last}'), ('Ships from', 'Kochi warehouse')],
    ),
    6 => (
      desc: 'The kit arrives at the station and is checked against the request.',
      rows: [('Packs', '${r.batteries} by pack ID'), ('Signed by', 'Station site')],
    ),
    7 => (
      desc: 'You pick the engineer who installs the cabinets and tests every bay.',
      rows: [
        ('Engineer', r.installEngineerName ?? 'Not assigned yet'),
        ('Installs', '${r.cabinets} cabinets · ${r.cabinets * 6} bays'),
      ],
    ),
    8 => (
      desc: 'The engineer installs the station and runs a test swap on every bay.',
      rows: [('Engineer', eng.isEmpty ? 'Not assigned yet' : eng), ('Bays', '${r.cabinets * 6} to test')],
    ),
    _ => (
      desc:
          'You create the login for the station manager. They sign in to the Station Manager app and change the password.',
      rows: [('Handover to', r.handoverTo), ('App', 'Station Manager app')],
    ),
  };
}

const _whoLabels = <OnbOwner, String>{
  OnbOwner.client: 'Fleet manager · client',
  OnbOwner.admin: 'Super Admin',
  OnbOwner.you: 'You · Service Manager',
  OnbOwner.engineer: 'Engineer',
  OnbOwner.inventory: 'Inventory manager',
};

/// Bottom sheet with step details and Previous / Next step.
Future<void> showOnboardingStepSheet(BuildContext context, OnboardingRequest request, int start) {
  final nowStep = onboardingNowStep(request);
  final clock = DateTime.now();
  return showSvcSheet<void>(
    context,
    builder: (ctx) {
      var i = start;
      return StatefulBuilder(
        builder: (ctx, setState) {
          final t = ctx.bms;
          final (label, owner) = kOnboardingSteps[i];
          final (ownFg, ownBg) = owner.colors(t);
          final d = _detail(request, i, clock);
          final done = i < nowStep;
          final cur = i == nowStep;
          final status = done ? 'Done' : (cur ? (owner == OnbOwner.you ? 'Your turn now' : 'In progress') : 'Upcoming');
          final active = i <= nowStep;
          return Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(color: ownBg, borderRadius: BorderRadius.circular(14)),
                    child: Center(
                      child: Text(
                        '${i + 1}',
                        style: SvcText.s(15, color: ownFg, weight: FontWeight.w800),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Step ${i + 1} of 10 · ${onboardingStationLabel(request.stationName)}',
                          style: SvcText.s(12, color: t.mute, weight: FontWeight.w700),
                        ),
                        Text(label, style: SvcText.strong(19, t.text)),
                      ],
                    ),
                  ),
                  BmsIconButton(icon: BmsIcons.close, semanticLabel: 'Close', onPressed: () => Navigator.of(ctx).pop()),
                ],
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                    decoration: BoxDecoration(
                      color: active ? t.chip : t.bg,
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        SvcDot(color: active ? t.accText : t.mute, size: 7),
                        const SizedBox(width: 6),
                        Text(
                          status,
                          style: SvcText.s(12, color: active ? t.accText : t.mute, weight: FontWeight.w800),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
                      decoration: BoxDecoration(color: ownBg, borderRadius: BorderRadius.circular(999)),
                      child: Text(
                        _whoLabels[owner]!,
                        overflow: TextOverflow.ellipsis,
                        style: SvcText.s(12, color: ownFg, weight: FontWeight.w800),
                      ),
                    ),
                  ),
                  const Spacer(),
                  Text(
                    done ? 'Done' : (cur ? 'Now' : 'Not started'),
                    style: SvcText.s(12, color: t.mute, weight: FontWeight.w600),
                  ),
                ],
              ),
              const SizedBox(height: 14),
              Text(d.desc, style: SvcText.s(14, color: t.text, height: 1.45)),
              const SizedBox(height: 14),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                decoration: BoxDecoration(color: t.bg, borderRadius: BorderRadius.circular(18)),
                child: Column(
                  children: [
                    for (final (k, row) in d.rows.indexed) SvcKvRow(divider: k > 0, label: row.$1, value: row.$2),
                  ],
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: SvcSoftButton(
                      label: 'Previous',
                      icon: BmsIcons.back,
                      height: 48,
                      radius: 16,
                      bordered: true,
                      background: t.surf,
                      onPressed: i == 0 ? null : () => setState(() => i--),
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: BmsButton(
                      label: 'Next step',
                      height: 48,
                      radius: 16,
                      onPressed: i == 9 ? null : () => setState(() => i++),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      );
    },
  );
}
