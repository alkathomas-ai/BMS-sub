import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/rider_icons.dart';
import '../../../../core/widgets/rider_widgets.dart';
import '../../../stations/domain/station_models.dart';
import '../../domain/support_models.dart';
import '../cubit/support_cubit.dart';

/// Report an issue: what went wrong, **where** (station → cabinet → bay) and
/// **which battery**, so the station manager can act on it without calling
/// the rider back. Sent from inside the sheet with progress and a check.
Future<void> showReportIssueSheet(BuildContext context, IssueCategory category) {
  final cubit = context.read<SupportCubit>();
  return showRiderSheet<void>(
    context,
    maxHeightFactor: 0.92,
    builder: (_) => BlocProvider.value(
      value: cubit,
      child: ReportIssueSheet(category: category),
    ),
  );
}

class ReportIssueSheet extends StatefulWidget {
  const ReportIssueSheet({super.key, required this.category});
  final IssueCategory category;

  @override
  State<ReportIssueSheet> createState() => _ReportIssueSheetState();
}

class _ReportIssueSheetState extends State<ReportIssueSheet> {
  // Owned by this State, so it lives until the sheet has fully closed (the old
  // sheet disposed it while the closing animation still used it → crash).
  final _note = TextEditingController();
  ReportOptions? _options;
  String? _loadError;
  String? _stationId;
  String? _cabinetId;
  int? _bay;
  String? _packId;

  IssueCategory get _c => widget.category;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() => _loadError = null);
    final r = await context.read<SupportCubit>().reportOptions();
    if (!mounted) return;
    r.fold((f) => setState(() => _loadError = f.message), (o) {
      setState(() {
        _options = o;
        _stationId = o.initialStationId;
        // Most riders have one pack: pre-pick it when the issue is about a pack.
        if (_c.needsPack && o.packs.isNotEmpty) _packId = o.packs.keys.first;
      });
    });
  }

  RiderStation? get _station => _options?.stations.where((s) => s.id == _stationId).firstOrNull;
  Cabinet? get _cabinet => _station?.cabinets.where((c) => c.id == _cabinetId).firstOrNull;

  IssueReport? get _report {
    final s = _station;
    if (s == null) return null;
    final note = _note.text.trim();
    return IssueReport(
      category: _c,
      stationId: s.id,
      stationName: s.name,
      cabinetId: _cabinetId,
      bayNumber: _bay,
      packId: _packId,
      note: note.isEmpty ? null : note,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    final o = _options;
    final report = _report;
    final missing = report == null ? 'Pick the station' : report.missing;
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            _c.label,
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.w800, color: t.text),
          ),
          const SizedBox(height: 4),
          Text(
            _c == IssueCategory.batteryOverheating
                ? 'Move away from the pack and keep others clear. We’ll prioritise this ticket.'
                : 'Tell us where it happened. The station manager gets this straight away.',
            style: TextStyle(fontSize: 13, color: t.mute),
          ),
          const SizedBox(height: 16),
          if (_loadError != null)
            BmsErrorState(message: _loadError!, onRetry: _load)
          else if (o == null)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 24),
              child: Center(child: CircularProgressIndicator()),
            )
          else ...[
            _Section(
              label: 'Station',
              child: _Choices<String?>(
                options: [for (final s in o.stations) (s.id, s.name, null)],
                value: _stationId,
                onChanged: (id) => setState(() {
                  _stationId = id;
                  _cabinetId = null;
                  _bay = null;
                }),
              ),
            ),
            if (_c.asksCabinet && (_station?.cabinets.isNotEmpty ?? false)) ...[
              _Section(
                label: _c.needsCabinet ? 'Cabinet' : 'Cabinet (if you know)',
                child: _Choices<String?>(
                  options: [
                    for (final c in _station!.cabinets) (c.id, c.id, c.locationHint),
                    if (!_c.needsCabinet) (null, 'Not sure', null),
                  ],
                  value: _cabinetId,
                  onChanged: (id) => setState(() {
                    _cabinetId = id;
                    _bay = null;
                  }),
                ),
              ),
              if (_cabinet != null)
                _Section(
                  label: 'Bay (if you know)',
                  child: _Choices<int?>(
                    options: [
                      for (final b in _cabinet!.bays) (b.number, 'Bay ${b.number}', null),
                      (null, 'Not sure', null),
                    ],
                    value: _bay,
                    onChanged: (n) => setState(() => _bay = n),
                  ),
                ),
            ],
            if (_c.asksPack && o.packs.isNotEmpty)
              _Section(
                label: 'Battery',
                child: _Choices<String?>(
                  options: [
                    for (final e in o.packs.entries) (e.key, e.key, e.value),
                    if (!_c.needsPack) (null, 'Not about a battery', null),
                  ],
                  value: _packId,
                  onChanged: (id) => setState(() => _packId = id),
                ),
              ),
            BmsTextField(
              label: 'What happened? (optional)',
              showLabel: true,
              controller: _note,
              maxLines: 3,
              minLines: 2,
              maxLength: 280,
              onChanged: (_) => setState(() {}),
            ),
            if (report != null) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  BmsIcon(RiderIcons.pin, size: 14, color: t.accText),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      [
                        report.stationName,
                        ?report.cabinetId,
                        if (report.bayNumber != null) 'Bay ${report.bayNumber}',
                        ?report.packId,
                      ].join(' · '),
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: t.text),
                    ),
                  ),
                ],
              ),
            ],
          ],
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: BmsButton.secondary(label: 'Cancel', height: 50, onPressed: () => Navigator.of(context).pop()),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: BmsActionButton(
                  label: 'Send report',
                  successLabel: 'Sent',
                  height: 50,
                  onPressed: report == null || missing != null
                      ? null
                      : () async => await context.read<SupportCubit>().report(report) != null,
                  onSuccess: () => Navigator.of(context).pop(),
                ),
              ),
            ],
          ),
          if (o != null && missing != null) ...[
            const SizedBox(height: 8),
            Text(
              '$missing to send this report',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 12, fontWeight: FontWeight.w700, color: t.mute),
            ),
          ],
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.label, required this.child});
  final String label;
  final Widget child;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 14),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(fontSize: 13, fontWeight: FontWeight.w800, color: context.bms.text),
        ),
        const SizedBox(height: 8),
        child,
      ],
    ),
  );
}

/// Single-choice chips. Each chip is keyed by its value so press / focus state
/// can never jump to a neighbour; the chosen one is shown by colour + check,
/// never by the press styling.
class _Choices<T> extends StatelessWidget {
  const _Choices({required this.options, required this.value, required this.onChanged});

  /// (value, label, optional sub-label)
  final List<(T, String, String?)> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final t = context.bms;
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final (v, label, sub) in options)
          Semantics(
            key: ValueKey<Object?>(v ?? '_none'),
            selected: v == value,
            inMutuallyExclusiveGroup: true,
            button: true,
            label: sub == null ? label : '$label, $sub',
            excludeSemantics: true,
            child: BmsPressable(
              onTap: () => onChanged(v),
              borderRadius: BorderRadius.circular(12),
              decoration: BoxDecoration(
                color: v == value ? t.chip : t.surf,
                border: Border.all(color: v == value ? t.accText : t.line, width: v == value ? 1.5 : 1),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (v == value) ...[
                      BmsIcon(BmsIcons.check, size: 14, color: t.accText, strokeWidth: 2.6),
                      const SizedBox(width: 6),
                    ],
                    Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          label,
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w800,
                            color: v == value ? t.accText : t.text,
                          ),
                        ),
                        if (sub != null) Text(sub, style: TextStyle(fontSize: 11, color: t.mute)),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
      ],
    );
  }
}
