import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/ui_state.dart';
import '../../../account/domain/rider_profile_repository.dart';
import '../cubit/trip_cubit.dart';

/// Hosts the plan-trip flow (plan → route → ready): owns the [TripCubit] so
/// the choices survive moving between the three screens.
class TripFlowScope extends StatefulWidget {
  const TripFlowScope({super.key, required this.getIt, required this.child, this.from});

  final GetIt getIt;
  final Widget child;

  /// Where leaving the flow returns to.
  final String? from;

  /// Back for a flow screen: to [previous], or out of the flow when null.
  static void back(BuildContext context, String? previous) {
    if (previous != null) {
      context.go(previous);
    } else {
      context.go(context.findAncestorStateOfType<_TripFlowScopeState>()!._from);
    }
  }

  @override
  State<TripFlowScope> createState() => _TripFlowScopeState();
}

class _TripFlowScopeState extends State<TripFlowScope> {
  late final String _from = widget.from ?? Routes.home;
  late final TripCubit _cubit = TripCubit(widget.getIt<RiderProfileRepository>())..load();

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocProvider.value(
    value: _cubit,
    child: BlocBuilder<TripCubit, TripState>(
      buildWhen: (a, b) => a.status != b.status,
      builder: (context, s) => switch (s.status) {
        LoadStatus.ready => widget.child,
        LoadStatus.loading => Scaffold(
          body: Center(
            child: Semantics(
              label: 'Loading your battery',
              child: CircularProgressIndicator(color: context.bms.accText),
            ),
          ),
        ),
        LoadStatus.failure => Scaffold(
          body: SafeArea(
            child: Center(
              child: BmsErrorState(title: 'Couldn’t plan a trip', message: s.error ?? '', onRetry: _cubit.load),
            ),
          ),
        ),
      },
    ),
  );
}

/// Routes Back to [onBack] (the hardware / gesture back too).
class TripBackScope extends StatelessWidget {
  const TripBackScope({super.key, required this.onBack, required this.child});
  final VoidCallback onBack;
  final Widget child;

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: false,
    onPopInvokedWithResult: (didPop, _) {
      if (!didPop) onBack();
    },
    child: child,
  );
}
