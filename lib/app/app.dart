import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volunteer_events_organizer/app/app_router.dart';
import 'package:volunteer_events_organizer/core/config/app_env.dart';
import 'package:volunteer_events_organizer/core/navigation/app_routes.dart';
import 'package:volunteer_events_organizer/core/services/analytics_service.dart';
import 'package:volunteer_events_organizer/core/services/local_storage.dart';
import 'package:volunteer_events_organizer/core/theme/app_theme.dart';
import 'package:volunteer_events_organizer/core/widgets/environment_banner.dart';
import 'package:volunteer_events_organizer/features/auth/data/auth_repository.dart';
import 'package:volunteer_events_organizer/features/events/bloc/events_bloc.dart';
import 'package:volunteer_events_organizer/features/events/data/events_preferences.dart';
import 'package:volunteer_events_organizer/features/events/data/events_repository.dart';
import 'package:volunteer_events_organizer/features/events/data/firestore_events_repository.dart';
import 'package:volunteer_events_organizer/features/media/data/media_repository.dart';
import 'package:volunteer_events_organizer/features/media/data/supabase_media_repository.dart';

class VolunteerApp extends StatelessWidget {
  const VolunteerApp({super.key, required this.storage});

  final LocalStorage storage;

  @override
  Widget build(BuildContext context) {
    return MultiRepositoryProvider(
      providers: [
        RepositoryProvider<AuthRepository>.value(
          value: AuthRepository.instance,
        ),

        RepositoryProvider<EventsRepository>(
          create: (_) => FirestoreEventsRepository(),
        ),

        RepositoryProvider<MediaRepository>(
          create: (_) => SupabaseMediaRepository(),
        ),
        RepositoryProvider<EventsPreferences>(
          create: (_) => EventsPreferences(storage),
        ),
      ],

      child: BlocProvider(
        create: (context) => EventsBloc(
          context.read<EventsRepository>(),
          context.read<EventsPreferences>(),
        ),
        child: MaterialApp(
          title: AppEnv.appName,
          debugShowCheckedModeBanner: false,
          theme: AppTheme.light,
          builder: (context, child) =>
              EnvironmentBanner(child: child ?? const SizedBox.shrink()),
          initialRoute: AppRoutes.root,
          onGenerateRoute: AppRouter.onGenerateRoute,

          navigatorObservers: [AnalyticsService.observer],
        ),
      ),
    );
  }
}
