import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volunteer_events_organizer/core/navigation/app_routes.dart';
import 'package:volunteer_events_organizer/features/auth/presentation/auth_gate.dart';
import 'package:volunteer_events_organizer/features/auth/presentation/auth_guard.dart';
import 'package:volunteer_events_organizer/features/auth/presentation/forgot_password_screen.dart';
import 'package:volunteer_events_organizer/features/auth/presentation/login_screen.dart';
import 'package:volunteer_events_organizer/features/auth/presentation/register_screen.dart';
import 'package:volunteer_events_organizer/features/events/presentation/event_details_screen.dart';
import 'package:volunteer_events_organizer/features/events/presentation/event_form_screen.dart';
import 'package:volunteer_events_organizer/features/events/presentation/events_list_screen.dart';
import 'package:volunteer_events_organizer/features/events/presentation/task_form_screen.dart';
import 'package:volunteer_events_organizer/features/home/presentation/home_screen.dart';
import 'package:volunteer_events_organizer/features/profile/presentation/change_password_screen.dart';
import 'package:volunteer_events_organizer/features/profile/presentation/profile_screen.dart';

abstract final class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.login:
        return _material(const LoginScreen(), settings);
      case AppRoutes.register:
        return _material(const RegisterScreen(), settings);
      case AppRoutes.forgotPassword:
        return _material(const ForgotPasswordScreen(), settings);

      case AppRoutes.home:
        return _instant(const AuthGuard(child: HomeScreen()), settings);
      case AppRoutes.profile:
        return _instant(const AuthGuard(child: ProfileScreen()), settings);
      case AppRoutes.changePassword:
        return _instant(
          const AuthGuard(child: ChangePasswordScreen()),
          settings,
        );
      case AppRoutes.events:
        return _instant(const AuthGuard(child: EventsListScreen()), settings);
      case AppRoutes.eventCreate:
        return _material(const AuthGuard(child: EventFormScreen()), settings);
      case AppRoutes.eventDetails:
        final eventId = settings.arguments as String;
        return _material(
          AuthGuard(child: EventDetailsScreen(eventId: eventId)),
          settings,
        );
      case AppRoutes.eventEdit:
        final eventId = settings.arguments as String;
        return _material(
          AuthGuard(child: EventFormScreen(eventId: eventId)),
          settings,
        );
      case AppRoutes.taskForm:
        final args = settings.arguments as TaskFormArgs;
        return _material(
          AuthGuard(
            child: BlocProvider.value(
              value: args.bloc,
              child: TaskFormScreen(eventId: args.eventId, taskId: args.taskId),
            ),
          ),
          settings,
        );
      case AppRoutes.root:
      default:
        return _material(const AuthGate(), settings);
    }
  }

  static Route<dynamic> _material(Widget page, RouteSettings settings) {
    return MaterialPageRoute<void>(
      settings: settings,
      builder: (context) => page,
    );
  }

  static Route<dynamic> _instant(Widget page, RouteSettings settings) {
    return PageRouteBuilder<void>(
      settings: settings,
      transitionDuration: Duration.zero,
      reverseTransitionDuration: Duration.zero,
      pageBuilder: (context, animation, secondaryAnimation) => page,
    );
  }
}
