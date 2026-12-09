import 'dart:convert';

import 'key_value_store.dart';

/// JSON cache with timestamps, used for offline-aware reads
/// ("showing data from 09:12"). Backed by [KeyValueStore] for now; swap for
/// Drift/Isar when structured offline sync is required (see docs/architecture.md).
class JsonCacheStore {
  JsonCacheStore(this._kv, {DateTime Function()? now}) : _now = now ?? DateTime.now;

  final KeyValueStore _kv;
  final DateTime Function() _now;

  Future<void> put(String key, Object? json) => _kv.setString(
        'cache:$key',
        jsonEncode({'at': _now().toIso8601String(), 'data': json}),
      );

  CachedValue? get(String key) {
    final raw = _kv.getString('cache:$key');
    if (raw == null) return null;
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return CachedValue(DateTime.parse(map['at'] as String), map['data']);
  }
}

class CachedValue {
  const CachedValue(this.storedAt, this.data);
  final DateTime storedAt;
  final Object? data;
}
