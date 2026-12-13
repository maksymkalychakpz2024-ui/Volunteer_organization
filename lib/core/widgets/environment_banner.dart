import 'package:flutter/material.dart';
import 'package:volunteer_events_organizer/core/config/app_env.dart';

class EnvironmentBanner extends StatelessWidget {
  const EnvironmentBanner({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (!AppEnv.showEnvBanner) return child;
    return Banner(
      message: AppEnv.label,
      location: BannerLocation.bottomStart,
      color: AppEnv.isProduction ? Colors.green : Colors.deepOrange,
      child: child,
    );
  }
}
