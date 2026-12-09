import 'dart:async';

import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:bms_network/bms_network.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'access_policy.dart';
import 'auth_repository.dart';
import 'session.dart';
import 'session_store.dart';

enum AuthStatus { unknown, signedOut, signedIn }

class AuthState extends Equatable {
  const AuthState._(this.status, [this.session]);
  const AuthState.unknown() : this._(AuthStatus.unknown);
  const AuthState.signedOut() : this._(AuthStatus.signedOut);
  const AuthState.signedIn(Session s) : this._(AuthStatus.signedIn, s);

  final AuthStatus status;
  final Session? session;

  AppUser? get user => session?.user;
  bool can(Permission p) => user != null && AccessPolicy.can(user!.role, p);

  @override
  List<Object?> get props => [status, session];
}

/// App-wide session holder. Also the [AuthTokenProvider] for [ApiClient].
class AuthCubit extends Cubit<AuthState> implements AuthTokenProvider {
  AuthCubit({
    required AuthRepository repository,
    required SessionStore store,
    required this.allowedRoles,
    Clock clock = const SystemClock(),
  }) : _repo = repository,
       _store = store,
       _clock = clock,
       super(const AuthState.unknown());

  final AuthRepository _repo;
  final SessionStore _store;
  final Clock _clock;

  /// Roles this app accepts (e.g. Service app: SM + SE).
  final Set<UserRole> allowedRoles;

  /// Restores a persisted session on start-up.
  Future<void> restore() async {
    final s = await _store.read();
    if (s == null || !allowedRoles.contains(s.user.role)) {
      await _store.clear();
      emit(const AuthState.signedOut());
      return;
    }
    if (s.isExpired(_clock.now())) {
      final refreshed = await _repo.refresh(s);
      await refreshed.fold((_) async {
        await _store.clear();
        emit(const AuthState.signedOut());
      }, _setSession);
      return;
    }
    emit(AuthState.signedIn(s));
  }

  Future<void> _setSession(Session s) async {
    await _store.write(s);
    emit(AuthState.signedIn(s));
  }

  /// Completes sign-in after a successful OTP verification.
  Future<void> signedIn(Session s) => _setSession(s);

  Future<void> signOut() async {
    final s = state.session;
    if (s != null) unawaited(_repo.signOut(s));
    await _store.clear();
    emit(const AuthState.signedOut());
  }

  // AuthTokenProvider -------------------------------------------------------
  @override
  Future<String?> accessToken() async => state.session?.accessToken;

  @override
  Future<String?> refresh() async {
    final s = state.session;
    if (s == null) return null;
    final r = await _repo.refresh(s);
    final next = r.valueOrNull;
    if (next == null) return null;
    await _setSession(next);
    return next.accessToken;
  }

  @override
  Future<void> onSessionExpired() => signOut();
}
