/// Supplies and refreshes bearer tokens. Implemented by `bms_auth`
/// (kept as an interface here to avoid a network → auth dependency).
abstract interface class AuthTokenProvider {
  Future<String?> accessToken();

  /// Attempts a refresh; returns the new access token or null if the session
  /// can no longer be refreshed (user must sign in again).
  Future<String?> refresh();

  /// Called when refresh fails so the session can be cleared.
  Future<void> onSessionExpired();
}
