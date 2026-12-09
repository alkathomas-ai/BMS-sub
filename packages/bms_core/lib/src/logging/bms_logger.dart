import 'dart:developer' as developer;

enum LogLevel { debug, info, warning, error }

/// Thin logger over `dart:developer` so we avoid a logging dependency.
/// Swap the sink for Crashlytics/Sentry later without touching call sites.
class BmsLogger {
  BmsLogger(this.name, {this.minLevel = LogLevel.debug});

  factory BmsLogger.forLevel(String name, String level) => BmsLogger(
        name,
        minLevel: LogLevel.values.firstWhere((l) => l.name == level, orElse: () => LogLevel.debug),
      );

  final String name;
  final LogLevel minLevel;

  void debug(String msg) => _log(LogLevel.debug, msg);
  void info(String msg) => _log(LogLevel.info, msg);
  void warning(String msg, [Object? error]) => _log(LogLevel.warning, msg, error);
  void error(String msg, [Object? error, StackTrace? st]) => _log(LogLevel.error, msg, error, st);

  void _log(LogLevel level, String msg, [Object? error, StackTrace? st]) {
    if (level.index < minLevel.index) return;
    developer.log(msg, name: name, level: 500 + level.index * 300, error: error, stackTrace: st);
  }
}
