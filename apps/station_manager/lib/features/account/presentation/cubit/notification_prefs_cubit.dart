import 'package:bms_core/bms_core.dart';
import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

enum NotifyTopic { faults, offline, stock, transfers }

class NotificationPrefs extends Equatable {
  const NotificationPrefs(this.enabled);
  final Map<NotifyTopic, bool> enabled;

  bool isOn(NotifyTopic t) => enabled[t] ?? false;

  @override
  List<Object?> get props => [enabled];
}

/// "Notify me about" toggles, persisted locally (server-side preferences are
/// not part of the API contract yet).
class NotificationPrefsCubit extends Cubit<NotificationPrefs> {
  NotificationPrefsCubit(this._store) : super(_read(_store));

  final KeyValueStore _store;

  static const _defaults = {
    NotifyTopic.faults: true,
    NotifyTopic.offline: true,
    NotifyTopic.stock: true,
    NotifyTopic.transfers: false,
  };

  static String _key(NotifyTopic t) => 'station_manager.notify.${t.name}';

  static NotificationPrefs _read(KeyValueStore s) =>
      NotificationPrefs({for (final t in NotifyTopic.values) t: s.getBool(_key(t)) ?? _defaults[t]!});

  Future<void> toggle(NotifyTopic t) async {
    final next = !state.isOn(t);
    emit(NotificationPrefs({...state.enabled, t: next}));
    await _store.setBool(_key(t), next);
  }
}
