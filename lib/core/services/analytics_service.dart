import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:flutter/foundation.dart';

abstract final class AnalyticsService {
  static FirebaseAnalytics get _analytics => FirebaseAnalytics.instance;

  static final FirebaseAnalyticsObserver observer = FirebaseAnalyticsObserver(
    analytics: FirebaseAnalytics.instance,
  );

  static Future<void> setCollectionEnabled(bool enabled) =>
      _safe(() => _analytics.setAnalyticsCollectionEnabled(enabled));

  static Future<void> logSignUp({String method = 'email'}) =>
      _safe(() => _analytics.logSignUp(signUpMethod: method));

  static Future<void> logLogin({String method = 'email'}) =>
      _safe(() => _analytics.logLogin(loginMethod: method));

  static Future<void> logEvent(
    String name, {
    Map<String, Object>? parameters,
  }) => _safe(() => _analytics.logEvent(name: name, parameters: parameters));

  static Future<void> _safe(Future<void> Function() action) async {
    try {
      await action();
    } catch (error) {
      debugPrint('Analytics error: $error');
    }
  }
}
