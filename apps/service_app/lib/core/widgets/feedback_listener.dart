import 'package:bms_widgets/bms_widgets.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../action_runner.dart';

/// Shows a toast whenever the cubit's [ActionState.feedback] changes.
class FeedbackListener<C extends StateStreamable<S>, S extends ActionState<S>> extends StatelessWidget {
  const FeedbackListener({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) => BlocListener<C, S>(
    listenWhen: (a, b) => a.feedback != b.feedback && b.feedback != null,
    listener: (context, s) => showBmsToast(context, s.feedback!.message),
    child: child,
  );
}
