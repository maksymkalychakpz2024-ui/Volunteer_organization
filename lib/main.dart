import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:sentry_flutter/sentry_flutter.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:volunteer_events_organizer/app/app.dart';
import 'package:volunteer_events_organizer/core/config/app_config.dart';
import 'package:volunteer_events_organizer/core/config/app_env.dart';
import 'package:volunteer_events_organizer/core/services/analytics_service.dart';
import 'package:volunteer_events_organizer/core/services/app_bloc_observer.dart';
import 'package:volunteer_events_organizer/core/services/app_logger.dart';
import 'package:volunteer_events_organizer/core/services/local_storage.dart';
import 'package:volunteer_events_organizer/firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  AppLogger.log('Запуск «${AppEnv.appName}», середовище: ${AppEnv.name}');
  if (AppEnv.enableLogging) {
    Bloc.observer = AppBlocObserver();
  }

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  await AnalyticsService.setCollectionEnabled(AppEnv.analyticsEnabled);

  final storage = LocalStorage(await SharedPreferences.getInstance());

  if (AppConfig.isSentryConfigured) {
    await SentryFlutter.init((options) {
      options.dsn = AppConfig.sentryDsn;
      options.tracesSampleRate = 1.0;
      options.environment = AppEnv.name;
    }, appRunner: () => runApp(VolunteerApp(storage: storage)));
  } else {
    runApp(VolunteerApp(storage: storage));
  }
}
