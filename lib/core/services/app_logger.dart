import 'package:flutter/foundation.dart';
import 'package:volunteer_events_organizer/core/config/app_env.dart';

abstract final class AppLogger {
  static void Function(String message) sink = _print;

  static void _print(String message) => debugPrint(message);

  static void log(String message) {
    if (!AppEnv.enableLogging) return;
    sink('[${AppEnv.label}] $message');
  }
}
