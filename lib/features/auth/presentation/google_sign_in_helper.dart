import 'dart:async';

import 'package:flutter/material.dart';
import 'package:volunteer_events_organizer/core/navigation/app_routes.dart';
import 'package:volunteer_events_organizer/core/services/analytics_service.dart';
import 'package:volunteer_events_organizer/core/utils/snackbars.dart';
import 'package:volunteer_events_organizer/features/auth/data/auth_exception.dart';
import 'package:volunteer_events_organizer/features/auth/data/auth_repository.dart';

Future<String?> runGoogleSignIn(BuildContext context) async {
  final navigator = Navigator.of(context);
  final messenger = ScaffoldMessenger.of(context);

  try {
    final isNewUser = await AuthRepository.instance.signInWithGoogle();
    unawaited(
      isNewUser
          ? AnalyticsService.logSignUp(method: 'google')
          : AnalyticsService.logLogin(method: 'google'),
    );
    navigator.pushNamedAndRemoveUntil(AppRoutes.home, (route) => false);
    showMessengerSnackBar(
      messenger,
      isNewUser ? 'Обліковий запис створено' : 'Вхід виконано',
    );
    return null;
  } on AuthException catch (e) {
    return e.message;
  }
}
