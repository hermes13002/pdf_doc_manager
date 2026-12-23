import 'dart:developer' as developer;

/// Structured logger backed by `dart:developer` for inspecting app flow and
/// errors in Flutter DevTools and debug consoles.
abstract final class AppLogger {
  static const String _defaultName = 'GED';

  static void info(String message, {String name = _defaultName}) {
    developer.log(message, name: name, level: 800);
  }

  static void warning(String message, {String name = _defaultName}) {
    developer.log(message, name: name, level: 900);
  }

  static void error(
    String message, {
    Object? error,
    StackTrace? stackTrace,
    String name = _defaultName,
  }) {
    developer.log(
      message,
      name: name,
      level: 1000,
      error: error,
      stackTrace: stackTrace,
    );
  }
}

