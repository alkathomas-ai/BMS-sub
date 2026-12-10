import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/ui_state.dart';
import '../../domain/profile_models.dart';
import '../../domain/rider_profile_repository.dart';

class AccountState extends Equatable {
  const AccountState({this.status = LoadStatus.loading, this.profile, this.error, this.message});

  final LoadStatus status;
  final RiderProfile? profile;
  final String? error;
  final UiMessage? message;

  AccountState copyWith({LoadStatus? status, RiderProfile? profile, String? error, UiMessage? message}) => AccountState(
    status: status ?? this.status,
    profile: profile ?? this.profile,
    error: error ?? this.error,
    message: message ?? this.message,
  );

  @override
  List<Object?> get props => [status, profile, error, message];
}

class AccountCubit extends Cubit<AccountState> {
  AccountCubit(this._repo) : super(const AccountState());
  final RiderProfileRepository _repo;

  Future<void> load() async {
    emit(state.copyWith(status: LoadStatus.loading));
    final r = await _repo.profile();
    if (isClosed) return;
    r.fold(
      (f) => emit(state.copyWith(status: LoadStatus.failure, error: f.message)),
      (p) => emit(state.copyWith(status: LoadStatus.ready, profile: p)),
    );
  }

  Future<void> toggleAlert(int level) => _save(AlertLevelRules.toggle(_levels, level));

  /// "+" chip: adds the next suggested level (max 4).
  Future<void> addAlert() async {
    if (!AlertLevelRules.canAdd(_levels)) {
      emit(state.copyWith(message: uiMessage('You can pick up to ${Rider.maxAlertLevels} levels', error: true)));
      return;
    }
    final next = AlertLevelRules.nextSuggestion(_levels);
    if (next != null) await _save(AlertLevelRules.toggle(_levels, next));
  }

  /// Saves a new display name. Returns true on success so the edit sheet can
  /// show its confirmation and close; failures surface as a toast.
  Future<bool> rename(String fullName) async {
    final r = await _repo.updateName(fullName);
    if (isClosed) return false;
    return r.fold(
      (f) {
        emit(state.copyWith(message: uiMessage(f.message, error: true)));
        return false;
      },
      (saved) {
        emit(state.copyWith(profile: saved, message: uiMessage('Profile updated')));
        return true;
      },
    );
  }

  List<int> get _levels => state.profile?.rider.alertLevels ?? const [];

  Future<void> _save(List<int> levels) async {
    final p = state.profile;
    if (p == null) return;
    final optimistic = RiderProfile(
      rider: p.rider.copyWith(alertLevels: levels),
      vehicles: p.vehicles,
      pack: p.pack,
    );
    emit(state.copyWith(profile: optimistic));
    final r = await _repo.setAlertLevels(levels);
    if (isClosed) return;
    r.fold(
      (f) => emit(state.copyWith(profile: p, message: uiMessage(f.message, error: true))),
      (saved) => emit(state.copyWith(profile: saved)),
    );
  }
}
