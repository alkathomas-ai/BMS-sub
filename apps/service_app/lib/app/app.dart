import 'package:bms_auth/bms_auth.dart';
import 'package:bms_shared/bms_shared.dart';
import 'package:bms_theme/bms_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../core/feature_flags.dart';
import 'di.dart';
import 'router.dart';

/// Root widget: theme from [AppearanceCubit], router guarded by [AuthCubit].
class ServiceApp extends StatefulWidget {
  const ServiceApp({super.key, this.showVanStock = FeatureFlags.showVanStock, this.initialLocation});

  final bool showVanStock;
  final String? initialLocation;

  @override
  State<ServiceApp> createState() => _ServiceAppState();
}

class _ServiceAppState extends State<ServiceApp> {
  late final GoRouter _router = buildRouter(
    auth: di<AuthCubit>(),
    showVanStock: widget.showVanStock,
    initialLocation: widget.initialLocation ?? '/sign-in',
  );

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
        title: 'BMS Service',
        debugShowCheckedModeBanner: false,
        theme: BmsTheme.build(BmsTokens.light),
        darkTheme: BmsTheme.build(BmsTokens.dark),
        themeMode: mode,
        routerConfig: _router,
      ),
    ),
  );
}
