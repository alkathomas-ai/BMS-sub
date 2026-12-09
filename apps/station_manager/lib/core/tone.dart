import 'package:bms_theme/bms_theme.dart';

/// Parses the backend's tone keys (`ok|warn|bad|info|mute`).
BmsTone toneOf(String? key) => switch (key) {
  'ok' => BmsTone.ok,
  'warn' => BmsTone.warn,
  'bad' => BmsTone.bad,
  'info' => BmsTone.info,
  _ => BmsTone.mute,
};
