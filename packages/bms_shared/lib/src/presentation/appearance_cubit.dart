import 'package:bms_core/bms_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

/// Light / dark / system appearance, persisted in shared preferences
/// (Account → Appearance in every app).
class AppearanceCubit extends Cubit<ThemeMode> {
  AppearanceCubit(this._store, {String key = 'appearance'})
      : _key = key,
        super(_parse(_store.getString(key)));

  final KeyValueStore _store;
  final String _key;

  static ThemeMode _parse(String? v) => ThemeMode.values.where((m) => m.name == v).firstOrNull ?? ThemeMode.dark;

  Future<void> set(ThemeMode mode) async {
    emit(mode);
    await _store.setString(_key, mode.name);
  }
}
