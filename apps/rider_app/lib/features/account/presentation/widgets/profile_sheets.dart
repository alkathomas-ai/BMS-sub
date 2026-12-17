import 'package:bms_core/bms_core.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/rider_icons.dart';
import '../../../../core/widgets/rider_widgets.dart';
import '../../../../core/widgets/scooter_art.dart';
import '../../domain/profile_models.dart';
import '../../domain/rider_profile_repository.dart';
import '../cubit/account_cubit.dart';

/// Edit profile: display name (the phone number is the login and read-only).
Future<void> showEditProfileSheet(BuildContext context) {
  final cubit = context.read<AccountCubit>();
  final rider = cubit.state.profile?.rider;
  if (rider == null) return Future.value();
  return showRiderSheet<void>(
    context,
    builder: (_) => BlocProvider.value(
      value: cubit,
      child: _EditProfileSheet(rider: rider),
    ),
  );
}

class _EditProfileSheet extends StatefulWidget {
  const _EditProfileSheet({required this.rider});
  final Rider rider;

  @override
  State<_EditProfileSheet> createState() => _EditProfileSheetState();
}

class _EditProfileSheetState extends State<_EditProfileSheet> {
  late final _name = TextEditingController(text: widget.rider.fullName);
  bool _saving = false;
  bool _saved = false;
  bool _failed = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  bool get _changed => _name.text.trim() != widget.rider.fullName;

  Future<void> _save() async {
    final error = ProfileRules.nameError(_name.text);
    if (error != null) {
      setState(() => _error = error);
      return _flashFailure();
    }
    setState(() {
      _error = null;
      _saving = true;
    });
    final ok = await context.read<AccountCubit>().rename(_name.text);
    if (!mounted) return;
    setState(() {
      _saving = false;
      _saved = ok;
    });
    if (!ok) return _flashFailure();
    // Let the rider see the confirmation before the sheet closes.
    await Future<void>.delayed(const Duration(milliseconds: 700));
    if (mounted) Navigator.of(context).pop();
  }

  /// Brief failure state on the Save button, then back to normal for a retry.
  Future<void> _flashFailure() async {
    setState(() => _failed = true);
    await Future<void>.delayed(const Duration(milliseconds: 1400));
    if (mounted) setState(() => _failed = false);
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            'Edit profile',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: t.text),
          ),
          const SizedBox(height: 4),
          Text('This is the name station staff see on your swaps.', style: TextStyle(fontSize: 13, color: t.mute)),
          const SizedBox(height: 16),
          BmsTextField(
            label: 'Full name',
            showLabel: true,
            controller: _name,
            icon: RiderIcons.user,
            maxLength: ProfileRules.maxNameLength,
            enabled: !_saving && !_saved,
            textInputAction: TextInputAction.done,
            onChanged: (_) => setState(() => _error = null),
            onSubmitted: (_) => _changed ? _save() : null,
          ),
          if (_error != null) ...[
            const SizedBox(height: 6),
            Semantics(
              liveRegion: true,
              child: Text(
                _error!,
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: t.bad),
              ),
            ),
          ],
          const SizedBox(height: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(color: t.surf2, borderRadius: BorderRadius.circular(14)),
            child: Row(
              children: [
                BmsIcon(RiderIcons.phone, size: 16, color: t.mute),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(widget.rider.phone, style: TextStyle(fontSize: 14, color: t.text)),
                ),
                Text(
                  'Sign-in number',
                  style: TextStyle(fontSize: 11, fontWeight: FontWeight.w700, color: t.mute),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          Row(
            children: [
              Expanded(
                child: BmsButton.secondary(
                  label: 'Cancel',
                  height: 50,
                  onPressed: _saving || _saved ? null : () => Navigator.of(context).pop(),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: BmsButton(
                  label: _saved
                      ? 'Saved'
                      : _failed
                      ? 'Not saved'
                      : 'Save',
                  height: 50,
                  loading: _saving,
                  success: _saved,
                  error: _failed,
                  onPressed: _changed ? _save : null,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Vehicle details: every vehicle on the account with its current pack.
Future<void> showVehicleDetailsSheet(BuildContext context, RiderProfile profile) => showRiderSheet<void>(
  context,
  maxHeightFactor: 0.85,
  builder: (ctx) {
    final t = ctx.bms;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            profile.vehicles.length == 1 ? 'Your vehicle' : 'Your vehicles',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: t.text),
          ),
          const SizedBox(height: 14),
          for (final (i, v) in profile.vehicles.indexed) ...[
            if (i > 0) const SizedBox(height: 10),
            _VehicleDetails(vehicle: v, pack: profile.packFor(v)),
          ],
        ],
      ),
    );
  },
);

class _VehicleDetails extends StatelessWidget {
  const _VehicleDetails({required this.vehicle, required this.pack});
  final Vehicle vehicle;
  final BatteryPack pack;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final v = vehicle;
    final last = pack.lastSwapAt;
    final rows = [
      ('Registration', v.registration),
      ('Status', v.state.label),
      ('Battery pack', pack.id),
      ('Charge', '${pack.soc}% · ${pack.rangeKm} km range'),
      ('Pack health', '${pack.healthPct}% · ${pack.cycles}/${pack.maxCycles} cycles'),
      ('Temperature', pack.tempLabel),
      if (last != null) ('Last swap', [BmsFormat.ago(last, DateTime.now()), ?pack.lastSwapStation].join(' · ')),
    ];
    return RiderCard(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 6),
      semanticLabel: '${v.model}, ${v.registration}',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              const SizedBox(
                width: 72,
                height: 48,
                child: ScooterArt(width: 72, view: ScooterView.rear),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  v.model,
                  style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800, color: t.text),
                ),
              ),
              if (v.active) RiderPill(label: 'Primary', background: t.chip, foreground: t.accText),
            ],
          ),
          const SizedBox(height: 6),
          for (final (label, value) in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 6),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 108,
                    child: Text(label, style: TextStyle(fontSize: 13, color: t.mute)),
                  ),
                  Expanded(
                    child: Text(
                      value,
                      textAlign: TextAlign.right,
                      style: TextStyle(fontSize: 13, fontWeight: FontWeight.w700, color: t.text),
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
