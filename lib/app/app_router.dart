import 'package:flutter/material.dart';
import 'package:volunteer_events_organizer/core/navigation/app_routes.dart';
import 'package:volunteer_events_organizer/features/auth/presentation/forgot_password_screen.dart';
import 'package:volunteer_events_organizer/features/auth/presentation/login_screen.dart';
import 'package:volunteer_events_organizer/features/auth/presentation/register_screen.dart';
import 'package:volunteer_events_organizer/features/home/presentation/home_screen.dart';
import 'package:volunteer_events_organizer/features/profile/presentation/change_password_screen.dart';
import 'package:volunteer_events_organizer/features/profile/presentation/profile_screen.dart';

abstract final class AppRouter {
  static Route<dynamic> onGenerateRoute(RouteSettings settings) {
    switch (settings.name) {
      case AppRoutes.register:
        return _material(const RegisterScreen(), settings);
      case AppRoutes.forgotPassword:
        return _material(const ForgotPasswordScreen(), settings);
      // Екрани з бічною навігацією відкриваються без анімації,
      // щоб перемикання розділів виглядало як зміна вкладки.
      case AppRoutes.home:
        return _instant(const HomeScreen(), settings);
      case AppRoutes.profile:
        return _instant(const ProfileScreen(), settings);
      case AppRoutes.changePassword:
        return _instant(const ChangePasswordScreen(), settings);
      case AppRoutes.login:
      default:
        return _material(const LoginScreen(), settings);
    }
  }

  static Route<dynamic> _material(Widget page, RouteSettings settings) {
    return MaterialPageRoute<void>(settings: settings, builder: (context) => page);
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
