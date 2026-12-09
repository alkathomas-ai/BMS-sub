import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/ui_state.dart';
import '../../../wallet/domain/wallet_repository.dart';
import '../../domain/swap_machine.dart';
import '../../domain/swap_models.dart';
import '../../domain/swap_repository.dart';
import '../cubit/swap_cubit.dart';

/// Hosts the swap flow: owns the [SwapCubit] for the whole 07a → 07i
/// sequence, keeps the visible route in sync with the session status and
/// handles system back.
class SwapFlowScope extends StatefulWidget {
  const SwapFlowScope({super.key, required this.getIt, required this.child, this.stationId, this.from});

  final GetIt getIt;
  final Widget child;
  final String? stationId;

  /// Where "Back" on "How it works" returns to (Reservation, Home…).
  final String? from;

  static const defaultStation = 'kaloor-hub';

  static String pathFor(SwapStatus s) => switch (s) {
    SwapStatus.intro => Routes.swap,
    SwapStatus.scanning => Routes.swapScan,
    SwapStatus.checking => Routes.swapChecking,
    SwapStatus.locked => Routes.swapLocked,
    SwapStatus.verified => Routes.swapVerified,
    SwapStatus.returning => Routes.swapReturn,
    SwapStatus.verifyingPack || SwapStatus.packRejected => Routes.swapPackCheck,
    SwapStatus.pickingUp => Routes.swapPickup,
    SwapStatus.fitting => Routes.swapFit,
    SwapStatus.completed => Routes.swapReceipt,
    SwapStatus.cancelled => Routes.home,
  };

  /// Leaves the flow to where it was entered from.
  static void leave(BuildContext context) {
    final scope = context.findAncestorStateOfType<_SwapFlowScopeState>();
    context.go(scope?._from ?? Routes.home);
  }

  @override
  State<SwapFlowScope> createState() => _SwapFlowScopeState();
}

class _SwapFlowScopeState extends State<SwapFlowScope> {
  late final String _from = widget.from ?? Routes.home;
  late final SwapCubit _cubit = SwapCubit(
    swaps: widget.getIt<SwapRepository>(),
    wallet: widget.getIt<WalletRepository>(),
    stationId: widget.stationId ?? SwapFlowScope.defaultStation,
  );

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

  void _sync(BuildContext context, SwapState s) {
    final status = s.swapStatus;
    if (status == null) return;
    final target = SwapFlowScope.pathFor(status);
    final router = GoRouter.of(context);
    final here = router.routerDelegate.currentConfiguration.uri.path;
    if (status == SwapStatus.cancelled) {
      context.go(Routes.home);
    } else if (here != target) {
      router.go(target);
    }
  }

  Future<void> _onBack(BuildContext context) async {
    final status = _cubit.state.swapStatus;
    switch (status) {
      case null || SwapStatus.intro:
        SwapFlowScope.leave(context);
      case SwapStatus.scanning || SwapStatus.checking || SwapStatus.locked || SwapStatus.verified:
        _cubit.backToIntro();
      case SwapStatus.completed || SwapStatus.cancelled:
        context.go(Routes.home);
      case SwapStatus.returning || SwapStatus.packRejected:
        await confirmCancelSwap(context, _cubit);
      case _:
        showBmsToast(context, 'The cabinet is open. Finish the swap first.');
    }
  }

  @override
  Widget build(BuildContext context) => BlocProvider.value(
    value: _cubit,
    child: MultiBlocListener(
      listeners: [
        BlocListener<SwapCubit, SwapState>(
          listenWhen: (a, b) => a.swapStatus != b.swapStatus,
          listener: _sync,
        ),
        BlocListener<SwapCubit, SwapState>(
          listenWhen: (a, b) => b.message != null && a.message != b.message,
          listener: (context, s) => showBmsToast(context, s.message!.text),
        ),
      ],
      child: PopScope(
        canPop: false,
        onPopInvokedWithResult: (didPop, _) {
          if (!didPop) _onBack(context);
        },
        child: BlocBuilder<SwapCubit, SwapState>(
          buildWhen: (a, b) => a.status != b.status,
          builder: (context, s) => switch (s.status) {
            LoadStatus.ready => widget.child,
            LoadStatus.loading => const _SwapLoading(),
            LoadStatus.failure => _SwapError(message: s.error ?? '', onRetry: _cubit.start),
          },
        ),
      ),
    ),
  );
}

/// Confirmation before abandoning a swap. Returns true when cancelled.
Future<bool> confirmCancelSwap(BuildContext context, SwapCubit cubit) async {
  final status = cubit.state.swapStatus;
  if (status != null && !SwapMachine.canCancel(status) && status != SwapStatus.scanning) {
    showBmsToast(context, 'The cabinet is open. Finish the swap first.');
    return false;
  }
  final ok = await showBmsConfirm(
    context,
    title: 'Cancel this swap?',
    message: SwapMachine.cabinetOpen(status ?? SwapStatus.intro)
        ? 'Keep your old pack with you. The cabinet door will close and your reserved pack stays on hold.'
        : 'Your reserved pack stays on hold until the timer ends.',
    confirmLabel: 'Cancel swap',
    cancelLabel: 'Keep swapping',
    destructive: true,
  );
  if (!ok) return false;
  final done = await cubit.cancel();
  if (done && context.mounted) showBmsToast(context, 'Swap cancelled');
  return done;
}

class _SwapLoading extends StatelessWidget {
  const _SwapLoading();
  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Semantics(
        label: 'Connecting to the cabinet',
        child: CircularProgressIndicator(color: context.bms.accText),
      ),
    ),
  );
}

class _SwapError extends StatelessWidget {
  const _SwapError({required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          children: [
            Align(
              alignment: Alignment.centerLeft,
              child: BmsIconButton(
                icon: BmsIcons.back,
                semanticLabel: 'Back',
                onPressed: () => SwapFlowScope.leave(context),
              ),
            ),
            Expanded(
              child: Center(
                child: BmsErrorState(title: 'Couldn’t start the swap', message: message, onRetry: onRetry),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
