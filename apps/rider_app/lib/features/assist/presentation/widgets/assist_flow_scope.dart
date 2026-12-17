import 'package:bms_theme/bms_theme.dart';
import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/routes.dart';
import '../../../../core/ui_state.dart';
import '../../../account/domain/rider_profile_repository.dart';
import '../cubit/assist_cubit.dart';

/// Hosts road assistance (help home → request → track): owns the
/// [AssistCubit] so an open request keeps updating between screens.
class AssistFlowScope extends StatefulWidget {
  const AssistFlowScope({super.key, required this.getIt, required this.child, this.from});

  final GetIt getIt;
  final Widget child;

  /// Where leaving the flow returns to.
  final String? from;

  /// Back for a flow screen: to [previous], or out of the flow when null.
  static void back(BuildContext context, String? previous) {
    if (previous != null) {
      context.go(previous);
    } else {
      context.go(context.findAncestorStateOfType<_AssistFlowScopeState>()!._from);
    }
  }

  @override
  State<AssistFlowScope> createState() => _AssistFlowScopeState();
}

class _AssistFlowScopeState extends State<AssistFlowScope> {
  late final String _from = widget.from ?? Routes.support;
  late final AssistCubit _cubit = AssistCubit(widget.getIt<RiderProfileRepository>())..load();

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => BlocProvider.value(
    value: _cubit,
    child: BlocBuilder<AssistCubit, AssistState>(
      buildWhen: (a, b) => a.status != b.status,
      builder: (context, s) => switch (s.status) {
        LoadStatus.ready => widget.child,
        LoadStatus.loading => Scaffold(
          body: Center(
            child: Semantics(
              label: 'Loading road assistance',
              child: CircularProgressIndicator(color: context.bms.accText),
            ),
          ),
        ),
        LoadStatus.failure => Scaffold(
          body: SafeArea(
            child: Center(
              child: BmsErrorState(
                title: 'Couldn’t open road assistance',
                message: s.error ?? '',
                onRetry: _cubit.load,
              ),
            ),
          ),
        ),
      },
    ),
  );
}

/// Routes Back to [onBack] (the hardware / gesture back too).
class AssistBackScope extends StatelessWidget {
  const AssistBackScope({super.key, required this.onBack, required this.child});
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
