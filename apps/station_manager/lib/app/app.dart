import 'package:bms_auth/bms_auth.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../core/ui/sm_tokens.dart';
import 'di.dart';
import 'router.dart';
import 'routes.dart';

/// Root widget: theme from [AppearanceCubit], router guarded by [AuthCubit].
class StationManagerApp extends StatefulWidget {
  const StationManagerApp({super.key, this.initialLocation = Routes.stations});

  final String initialLocation;

  @override
  State<StationManagerApp> createState() => _StationManagerAppState();
}

class _StationManagerAppState extends State<StationManagerApp> {
  late final GoRouter _router = buildRouter(auth: di<AuthCubit>(), initialLocation: widget.initialLocation);

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => MultiBlocProvider(
    providers: [
      BlocProvider.value(value: di<AuthCubit>()),
      BlocProvider.value(value: di<AppearanceCubit>()),
    ],
    child: BlocBuilder<AppearanceCubit, ThemeMode>(
      builder: (_, mode) => MaterialApp.router(
        title: 'BMS Station',
        debugShowCheckedModeBanner: false,
        theme: smTheme(BmsTokens.light),
        darkTheme: smTheme(BmsTokens.dark),
        themeMode: mode,
        routerConfig: _router,
      ),
    ),
  );
}
