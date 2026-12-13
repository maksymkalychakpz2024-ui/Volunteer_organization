import 'package:flutter/material.dart';
import 'package:volunteer_events_organizer/core/theme/app_colors.dart';
import 'package:volunteer_events_organizer/core/theme/app_spacing.dart';

class IconBadge extends StatelessWidget {
  const IconBadge({
    super.key,
    required this.icon,
    this.size = 48,
    this.background = AppColors.primaryContainer,
    this.foreground = AppColors.primary,
    this.circular = true,
  });

  final IconData icon;
  final double size;
  final Color background;
  final Color foreground;
  final bool circular;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: background,
        shape: circular ? BoxShape.circle : BoxShape.rectangle,
        borderRadius: circular
            ? null
            : BorderRadius.circular(AppSpacing.radiusMedium),
      ),
      child: Icon(icon, color: foreground, size: size / 2),
    );
  }
}
