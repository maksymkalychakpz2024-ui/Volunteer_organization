import 'package:flutter/material.dart';
import 'package:volunteer_events_organizer/app/app_router.dart';
import 'package:volunteer_events_organizer/core/navigation/app_routes.dart';
import 'package:volunteer_events_organizer/core/theme/app_theme.dart';

class VolunteerApp extends StatelessWidget {
  const VolunteerApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'VolunteerEvent',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      initialRoute: AppRoutes.login,
      onGenerateRoute: AppRouter.onGenerateRoute,
    );
  }
}
