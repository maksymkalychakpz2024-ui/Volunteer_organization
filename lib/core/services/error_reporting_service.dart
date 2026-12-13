import 'package:sentry_flutter/sentry_flutter.dart';

abstract final class ErrorReportingService {
  static Future<void> report(Object error, StackTrace stackTrace) async {
    await Sentry.captureException(error, stackTrace: stackTrace);
  }

  static Future<void> sendTestError() async {
    try {
      throw StateError('Тестова помилка для перевірки Sentry (лабораторна №4)');
    } catch (error, stackTrace) {
      await report(error, stackTrace);
    }
  }
}
