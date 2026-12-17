import 'package:bms_core/bms_core.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/ui_state.dart';
import '../../../account/domain/rider_profile_repository.dart';
import '../../../stations/domain/rider_station_repository.dart';
import '../../../wallet/domain/wallet_repository.dart';
import '../../domain/charging_models.dart';
import '../../domain/charging_repository.dart';
import '../cubit/charge_flow_cubit.dart';

/// Hosts the charge flow 13a → 13i: owns the [ChargeFlowCubit], remembers
/// the screens the rider came through so Back retraces them, and resumes an
/// unfinished session on the right screen.
class ChargeFlowScope extends StatefulWidget {
  const ChargeFlowScope({super.key, required this.getIt, required this.child, this.stationId, this.from});

  final GetIt getIt;
  final Widget child;

  /// The station the rider is at (enters on 13a2 "Charge here now").
  final String? stationId;

  /// Where leaving the flow returns to (Home, Station detail…).
  final String? from;

  /// The screen for an unfinished session.
  static String pathFor(ChargingStatus s) => switch (s) {
    ChargingStatus.unlocked || ChargingStatus.connected => Routes.chargePlug,
    ChargingStatus.charging || ChargingStatus.full => Routes.chargeSession,
    ChargingStatus.stopped => Routes.chargeUnplug,
    ChargingStatus.paid => Routes.chargeReceipt,
  };

  static _ChargeFlowScopeState _of(BuildContext context) => context.findAncestorStateOfType<_ChargeFlowScopeState>()!;

  /// Moves forward to [path]; Back returns here. With [commit] the screens
  /// before it can't be gone back to (the charger is unlocked, charging…).
  static void go(BuildContext context, String path, {bool commit = false}) => _of(context)._go(path, commit: commit);

  /// Back: the previous screen of the flow, or out of the flow.
  static void back(BuildContext context) => _of(context)._back();

  /// Leaves the flow to where it was entered from.
  static void leave(BuildContext context) => _of(context)._leave();

  /// The service locator the flow was built from (for sheets that need
  /// their own cubit, e.g. the wallet top-up).
  static GetIt getItOf(BuildContext context) => _of(context).widget.getIt;

  @override
  State<ChargeFlowScope> createState() => _ChargeFlowScopeState();
}

class _ChargeFlowScopeState extends State<ChargeFlowScope> {
  late final String _from = widget.from ?? Routes.home;
  late final ChargeFlowCubit _cubit = ChargeFlowCubit(
    charging: widget.getIt<ChargingRepository>(),
    stations: widget.getIt<RiderStationRepository>(),
    wallet: widget.getIt<WalletRepository>(),
    profile: widget.getIt<RiderProfileRepository>(),
    clock: widget.getIt<Clock>(),
    stationId: widget.stationId,
  );
  final _history = <String>[];

  @override
  void initState() {
    super.initState();
    _cubit.start();
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  String get _here => GoRouter.of(context).routerDelegate.currentConfiguration.uri.path;

  void _go(String path, {bool commit = false}) {
    if (commit) {
      _history.clear();
    } else {
      _history.add(_here);
    }
    context.go(path);
  }

  void _leave() => context.go(_from);

  void _back() {
    final here = _here;
    final s = _cubit.state.session;
    switch (here) {
      case Routes.chargePlug:
        _cubit.release().then((_) {
          if (!mounted) return;
          showBmsToast(context, '${s?.chargerName ?? 'The charger'} is free again');
          _backOr(_cubit.state.station == null ? Routes.charge : Routes.chargeHere);
        });
      case Routes.chargeSession:
        showBmsToast(context, 'Still charging · find it under Charge');
        _leave();
      case Routes.chargeUnplug || Routes.chargePay:
        showBmsToast(context, 'Pay for this charge to finish');
      case Routes.chargeReceipt:
        context.go(Routes.home);
      default:
        _backOr(null);
    }
  }

  /// Pops the history, or leaves the flow when there is none ([fallback]
  /// is used instead of leaving when given).
  void _backOr(String? fallback) {
    if (_history.isNotEmpty) {
      context.go(_history.removeLast());
    } else if (fallback != null) {
      context.go(fallback);
    } else {
      _leave();
    }
  }

  /// After loading: resume an unfinished session, or preselect the charger
  /// at the station the flow was opened for.
  void _onReady(BuildContext context, ChargeFlowState s) {
    final session = s.session;
    if (session != null) {
      final target = ChargeFlowScope.pathFor(session.status);
      if (_here != target) _go(target, commit: true);
    } else if (widget.stationId != null) {
      _cubit.arriveAt(widget.stationId!);
    }
  }

  @override
  Widget build(BuildContext context) => BlocProvider.value(
    value: _cubit,
    child: MultiBlocListener(
      listeners: [
        BlocListener<ChargeFlowCubit, ChargeFlowState>(
          listenWhen: (a, b) => a.status != LoadStatus.ready && b.status == LoadStatus.ready,
          listener: _onReady,
        ),
        BlocListener<ChargeFlowCubit, ChargeFlowState>(
          listenWhen: (a, b) => b.message != null && a.message != b.message,
          listener: (context, s) => showBmsToast(context, s.message!.text),
        ),
      ],
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _back();
        },
        child: BlocBuilder<ChargeFlowCubit, ChargeFlowState>(
          buildWhen: (a, b) => a.status != b.status,
          builder: (context, s) => switch (s.status) {
            LoadStatus.ready => widget.child,
            LoadStatus.loading => const _Loading(),
            LoadStatus.failure => _Error(message: s.error ?? '', onRetry: _cubit.start, onBack: _leave),
          },
        ),
      ),
    ),
  );
}

class _Loading extends StatelessWidget {
  const _Loading();
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Semantics(
        label: 'Finding chargers',
        child: CircularProgressIndicator(color: context.bms.accText),
      ),
    ),
  );
}

class _Error extends StatelessWidget {
  const _Error({required this.message, required this.onRetry, required this.onBack});
  final String message;
  final VoidCallback onRetry;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: BmsIconButton(icon: BmsIcons.back, semanticLabel: 'Back', onPressed: onBack),
            ),
            Expanded(
              child: Center(
                child: BmsErrorState(title: 'Couldn’t load chargers', message: message, onRetry: onRetry),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
