import 'package:bms_auth/bms_auth.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:go_router/go_router.dart';

import '../core/rider_tokens.dart';
import 'router.dart';

/// Root widget: rider light/dark themes, appearance from [AppearanceCubit],
/// GoRouter driven by [AuthCubit].
class RiderApp extends StatefulWidget {
  const RiderApp({super.key, required this.getIt, this.initialLocation});

  final GetIt getIt;

  /// Tests can start deep inside the app.
  final String? initialLocation;

  @override
  State<RiderApp> createState() => _RiderAppState();
}

class _RiderAppState extends State<RiderApp> {
  late final GoRouter _router = buildRouter(widget.getIt, initialLocation: widget.initialLocation);

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final g = widget.getIt;
    return MultiBlocProvider(
      providers: [
        BlocProvider<AuthCubit>.value(value: g<AuthCubit>()),
        BlocProvider<AppearanceCubit>.value(value: g<AppearanceCubit>()),
      ],
      child: BlocBuilder<AppearanceCubit, ThemeMode>(
        builder: (context, mode) => MaterialApp.router(
          title: 'BMS Rider',
          debugShowCheckedModeBanner: false,
          theme: RiderTheme.light(),
          darkTheme: RiderTheme.dark(),
          themeMode: mode,
          routerConfig: _router,
        ),
      ),
    );
  }
}
