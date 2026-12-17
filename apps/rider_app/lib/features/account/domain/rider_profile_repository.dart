import 'package:bms_core/bms_core.dart';

import 'profile_models.dart';

abstract interface class RiderProfileRepository {
  Future<Result<RiderProfile>> profile();

  /// Emits whenever the profile changes (e.g. a new pack after a swap).
  Stream<RiderProfile> watch();

  Future<Result<RiderProfile>> setAlertLevels(List<int> levels);

  /// Updates the rider's display name (the phone number is the login and is
  /// not editable here).
  Future<Result<RiderProfile>> updateName(String fullName);
}

/// Validation shared by the mock and the edit-profile sheet.
abstract final class ProfileRules {
  static const maxNameLength = 40;

  /// Null when [name] is acceptable, otherwise the message to show.
  static String? nameError(String name) {
    final n = name.trim();
    if (n.length < 2) return 'Enter your name';
    if (n.length > maxNameLength) return 'Use at most $maxNameLength characters';
    if (!RegExp(r"^[\p{L} .'-]+$", unicode: true).hasMatch(n)) return 'Use letters, spaces, . ’ or -';
    return null;
  }
}
