import 'dart:convert';

import 'package:bms_core/bms_core.dart';

import 'session.dart';

/// Persists the session in [SecureStore] (Android Keystore-backed).
class SessionStore {
  SessionStore(this._secure, {this.key = 'bms.session'});
  final SecureStore _secure;
  final String key;

  Future<Session?> read() async {
    final raw = await _secure.read(key);
    if (raw == null) return null;
    try {
      return Session.fromJson(jsonDecode(raw) as Map<String, dynamic>);
    } on Object {
      await _secure.delete(key);
      return null;
    }
  }

  Future<void> write(Session s) => _secure.write(key, jsonEncode(s.toJson()));
  Future<void> clear() => _secure.delete(key);
}
