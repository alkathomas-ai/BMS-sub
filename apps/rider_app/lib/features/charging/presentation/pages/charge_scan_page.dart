import 'package:bms_core/bms_core.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../app/routes.dart';
import '../../../../core/rider_icons.dart';
import '../../../../core/rider_tokens.dart';
import '../../../../core/widgets/qr_scanner.dart';
import '../../../../core/widgets/rider_widgets.dart';
import '../../../wallet/domain/wallet_repository.dart';
import '../../../wallet/presentation/cubit/wallet_cubit.dart';
import '../../../wallet/presentation/widgets/top_up_sheet.dart';
import '../../domain/charging_models.dart';
import '../cubit/charge_flow_cubit.dart';
import '../widgets/charge_chrome.dart';
import '../widgets/charge_flow_scope.dart';

enum _Method { qr, code }

/// 13d Charge · Scan charger: unlock it from its QR or the code under it.
class ChargeScanPage extends StatefulWidget {
  const ChargeScanPage({super.key});

  @override
  State<ChargeScanPage> createState() => _ChargeScanPageState();
}

class _ChargeScanPageState extends State<ChargeScanPage> {
  _Method _method = _Method.qr;
  String _code = '';

  @override
  Widget build(BuildContext context) {
    final cubit = context.read<ChargeFlowCubit>();
    final s = context.watch<ChargeFlowCubit>().state;
    final station = s.station;
    final c = s.charger;
    if (station == null || c == null) return const SizedBox.shrink();
    final unlocked = s.session != null && s.session!.status == ChargingStatus.unlocked;
    // With a live camera the scan happens on its own; the button is the
    // simulated scan when there's no camera (tests, emulators without one).
    final camera = _method == _Method.qr && QrScanner.useCamera;
    final (label, icon) = switch (_method) {
      _Method.qr => (camera ? 'Point at the charger QR' : 'Scan QR', RiderIcons.qr),
      _Method.code => ('Unlock with code', RiderIcons.keypad),
    };
    // A scan refused for unpaid dues: show them and offer to clear them.
    final dues = !unlocked && s.duesBlocked && s.duesInr > 0;
    final canSubmit = !dues && !camera && (_method == _Method.qr || _code.length == 6);
    return ChargeStepPage(
      header: 'Charge at ${station.name}',
      step: 2,
      gap: 16,
      title: 'Unlock the charger',
      subtitle: 'Scan the QR code on the front of ${c.name}, or type the code printed under it.',
      fill: 1,
      body: [
        if (dues) _DuesBanner(dues: s.duesInr, balance: s.balanceInr),
        RiderSegmented<_Method>(
          semanticLabel: 'Unlock method',
          track: context.bms.surf2,
          height: 40,
          iconSize: 15,
          value: _method,
          onChanged: unlocked ? (_) {} : (m) => setState(() => _method = m),
          segments: const [
            RiderSegment(_Method.qr, 'QR', icon: RiderIcons.qr),
            RiderSegment(_Method.code, 'Code', icon: RiderIcons.keypad),
          ],
        ),
        Stack(
          children: [
            const SizedBox(height: 260, width: double.infinity),
            Positioned.fill(
              child: switch (_method) {
                _Method.qr when unlocked => const _Unlocked(),
                _Method.qr => QrScanner(
                  noun: 'charger',
                  fallbackLabel: 'charger code',
                  paused: s.busy || dues,
                  onUseFallback: () => setState(() => _method = _Method.code),
                  onRaw: (raw) {
                    final qr = ChargerQr.parse(raw);
                    if (qr == null) return false;
                    cubit.unlock(qr: qr);
                    return true;
                  },
                ),
                _Method.code => _CodePanel(
                  hint: 'Printed under the QR · ${c.name}',
                  done: unlocked,
                  onChanged: (v) => setState(() => _code = v),
                ),
              },
            ),
          ],
        ),
      ],
      bottom: unlocked
          ? _UnlockedCard(
              title: '${c.name} unlocked',
              sub: '${station.name} · ${c.kindLabel} · ${c.connector} · ${c.powerLabel}',
              onNext: () => ChargeFlowScope.go(context, Routes.chargePlug, commit: true),
            )
          : dues
          ? ChargeButton(
              label: s.balanceInr >= s.duesInr
                  ? 'Pay ${BmsFormat.inr(s.duesInr)} dues from wallet'
                  : 'Top up wallet to clear dues',
              icon: RiderIcons.wallet,
              loading: s.busy,
              onPressed: () => s.balanceInr >= s.duesInr ? _confirmPayDues(context, cubit, s.duesInr) : _topUp(context),
            )
          : ChargeButton(
              label: label,
              icon: icon,
              loading: s.busy,
              onPressed: canSubmit ? () => cubit.unlock(code: _method == _Method.code ? _code : null) : null,
            ),
    );
  }
}

Future<void> _confirmPayDues(BuildContext context, ChargeFlowCubit cubit, double dues) async {
  final ok = await showBmsConfirm(
    context,
    title: 'Pay ${BmsFormat.inr(dues)} from your wallet?',
    message: 'Your dues are cleared right away and you can unlock the charger.',
    confirmLabel: 'Pay ${BmsFormat.inr(dues)}',
  );
  if (ok) await cubit.payDues();
}

/// Opens the wallet top-up sheet without leaving the flow, then re-reads
/// the balance so the dues can be paid.
Future<void> _topUp(BuildContext context) async {
  final cubit = context.read<ChargeFlowCubit>();
  final wallet = WalletCubit(ChargeFlowScope.getItOf(context)<WalletRepository>());
  try {
    await showTopUpSheet(context, wallet);
  } finally {
    await wallet.close();
  }
  await cubit.refreshWallet();
}

/// "Clear your dues to charge": shown above the scanner while dues are unpaid.
class _DuesBanner extends StatelessWidget {
  const _DuesBanner({required this.dues, required this.balance});
  final double dues;
  final double balance;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final short = balance < dues;
    return Semantics(
      liveRegion: true,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(color: t.badBg, borderRadius: BorderRadius.circular(18)),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 32,
              height: 32,
              decoration: BoxDecoration(color: t.bad, borderRadius: BorderRadius.circular(10)),
              alignment: Alignment.center,
              child: const BmsIcon(RiderIcons.lock, size: 16, color: RiderColors.white, strokeWidth: 2.6),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Clear your dues to charge',
                    style: TextStyle(fontSize: 15, fontWeight: FontWeight.w700, color: t.bad),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    short
                        ? 'You owe ${BmsFormat.inr(dues)} and your wallet has ${BmsFormat.inr(balance)}. '
                              'Top up ${BmsFormat.inr(dues - balance)} to clear them.'
                        : 'Pay ${BmsFormat.inr(dues)} from your wallet and the charger unlocks right away.',
                    style: TextStyle(fontSize: 13, height: 1.4, color: t.mute),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The viewfinder once the charger is unlocked: a lime QR and tick.
class _Unlocked extends StatelessWidget {
  const _Unlocked();

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Container(
      decoration: BoxDecoration(
        color: context.rider.frame,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: t.line),
      ),
      child: Center(child: BmsIcon(RiderIcons.qr, size: 120, color: t.accText, strokeWidth: 1.8)),
    );
  }
}

class _CodePanel extends StatelessWidget {
  const _CodePanel({required this.hint, required this.done, required this.onChanged});
  final String hint;
  final bool done;
  final ValueChanged<String> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: context.rider.frame,
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: t.line),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        spacing: 14,
        children: [
          Text('Charger code', style: TextStyle(fontSize: 13, color: t.mute)),
          IgnorePointer(
            ignoring: done,
            child: BmsOtpField(onChanged: onChanged, autofocus: false),
          ),
          Text(hint, style: TextStyle(fontSize: 12, color: t.mute)),
        ],
      ),
    );
  }
}

class _UnlockedCard extends StatelessWidget {
  const _UnlockedCard({required this.title, required this.sub, required this.onNext});
  final String title;
  final String sub;
  final VoidCallback onNext;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return RiderCard(
      radius: 24,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          MergeSemantics(
            child: Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(color: t.chip, borderRadius: BorderRadius.circular(14)),
                  child: Center(child: BmsIcon(RiderIcons.check, size: 22, color: t.accText, strokeWidth: 2.6)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 2,
                    children: [
                      Text(
                        title,
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700, color: t.text),
                      ),
                      Text(sub, style: TextStyle(fontSize: 12, color: t.mute)),
                    ],
                  ),
                ),
              ],
            ),
          ),
          ChargeButton(label: 'Plug in my scooter', icon: RiderIcons.plug, onPressed: onNext),
        ],
      ),
    );
  }
}
