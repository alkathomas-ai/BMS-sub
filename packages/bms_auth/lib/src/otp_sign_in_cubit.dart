import 'package:bms_core/bms_core.dart';
import 'package:bms_models/bms_models.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'auth_repository.dart';
import 'session.dart';

enum OtpStep { enterPhone, sendingOtp, enterCode, verifying, refused, done }

class OtpSignInState extends Equatable {
  const OtpSignInState({
    this.step = OtpStep.enterPhone,
    this.phone = '',
    this.challenge,
    this.error,
    this.refusedRole,
    this.session,
  });

  final OtpStep step;
  final String phone;
  final OtpChallenge? challenge;
  final String? error;

  /// Set when the number belongs to a role this app does not serve.
  final UserRole? refusedRole;
  final Session? session;

  bool get busy => step == OtpStep.sendingOtp || step == OtpStep.verifying;

  OtpSignInState copyWith({
    OtpStep? step,
    String? phone,
    OtpChallenge? challenge,
    String? error,
    bool clearError = false,
    UserRole? refusedRole,
    Session? session,
  }) => OtpSignInState(
    step: step ?? this.step,
    phone: phone ?? this.phone,
    challenge: challenge ?? this.challenge,
    error: clearError ? null : (error ?? this.error),
    refusedRole: refusedRole ?? this.refusedRole,
    session: session ?? this.session,
  );

  @override
  List<Object?> get props => [step, phone, challenge, error, refusedRole, session];
}

/// Drives the two-step "phone → OTP" sign-in shared by all three apps.
class OtpSignInCubit extends Cubit<OtpSignInState> {
  OtpSignInCubit(this._repo, {required this.allowedRoles, String initialPhone = ''})
    : super(OtpSignInState(phone: initialPhone));

  final AuthRepository _repo;
  final Set<UserRole> allowedRoles;

  void phoneChanged(String v) => emit(state.copyWith(phone: v, clearError: true));

  static String? validatePhone(String v) {
    final d = v.replaceAll(RegExp(r'\D'), '');
    if (d.length == 12 && d.startsWith('91')) return null;
    if (d.length == 10) return null;
    return 'Enter a valid 10-digit phone number';
  }

  Future<void> sendOtp() async {
    final invalid = validatePhone(state.phone);
    if (invalid != null) {
      emit(state.copyWith(error: invalid));
      return;
    }
    emit(state.copyWith(step: OtpStep.sendingOtp, clearError: true));
    final r = await _repo.requestOtp(phone: state.phone, allowedRoles: allowedRoles);
    r.fold(
      (f) => emit(state.copyWith(step: OtpStep.enterPhone, error: f.message)),
      (c) => emit(state.copyWith(step: OtpStep.enterCode, challenge: c)),
    );
  }

  Future<void> verify(String code) async {
    emit(state.copyWith(step: OtpStep.verifying, clearError: true));
    final r = await _repo.verifyOtp(phone: state.phone, code: code, allowedRoles: allowedRoles);
    switch (r) {
      case Ok(:final value):
        emit(state.copyWith(step: OtpStep.done, session: value));
      case Err(:final failure) when failure is RoleNotAllowedFailure:
        emit(state.copyWith(step: OtpStep.refused, refusedRole: failure.actualRole, error: failure.message));
      case Err(:final failure):
        emit(state.copyWith(step: OtpStep.enterCode, error: failure.message));
    }
  }

  void useAnotherNumber() => emit(OtpSignInState(phone: state.phone));
}
