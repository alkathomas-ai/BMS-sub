import 'package:bms_auth/bms_auth.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:service_app/app/di.dart';

/// Wires a fresh service locator to the mock backend with no latency and no
/// scenario delays (signed out).
Future<GetIt> bootstrap() async {
  final g = GetIt.asNewInstance();
  await configureDependencies(
    getIt: g,
    inMemoryStorage: true,
    mockLatency: Duration.zero,
    scenarioPace: 0,
    // Mock watchers are `async*`: cancelling one completes at the next backend
    // change, so a steady telemetry tick keeps `cubit.close()` from hanging.
    telemetryTick: const Duration(milliseconds: 50),
  );
  return g;
}

/// Switches the session to [account] (skips the OTP round-trip).
Future<void> signInAs(GetIt g, DemoAccount account) => g<AuthCubit>().signedIn(
  Session(
    user: account.user,
    accessToken: 'a',
    refreshToken: 'r',
    expiresAt: DateTime.now().add(const Duration(hours: 1)),
  ),
);

Future<GetIt> _bootAs(DemoAccount account) async {
  final g = await bootstrap();
  await signInAs(g, account);
  // The simulated realtime client connects after 300 ms and then emits a tick;
  // let that happen before a test can reset DI (closing its controller).
  await Future<void>.delayed(const Duration(milliseconds: 350));
  return g;
}

/// Mock backend with Riya (Service Engineer) signed in.
Future<GetIt> signInRiya() => _bootAs(DemoAccounts.riya);

/// Mock backend with Vikram (Service Manager) signed in.
Future<GetIt> signInVikram() => _bootAs(DemoAccounts.vikram);

/// Resolves once [cubit]'s state satisfies [test], then lets the event loop
/// turn so the mock backend's `async*` watchers re-subscribe to its change
/// feed before the next command (otherwise a same-turn change is missed).
Future<S> until<S>(BlocBase<S> cubit, bool Function(S s) test) async {
  final s = test(cubit.state) ? cubit.state : await cubit.stream.firstWhere(test).timeout(const Duration(seconds: 5));
  await Future<void>.delayed(const Duration(milliseconds: 10));
  return s;
}
