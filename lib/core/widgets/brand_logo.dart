import 'package:flutter/material.dart';
import 'package:volunteer_events_organizer/core/theme/app_colors.dart';
import 'package:volunteer_events_organizer/core/theme/app_spacing.dart';

class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, this.showTagline = true, this.size = 40});

  final bool showTagline;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(size / 4),
          ),
          child: Icon(
            Icons.volunteer_activism,
            color: AppColors.onPrimary,
            size: size * 0.55,
          ),
        ),
        const SizedBox(width: AppSpacing.small),
        Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'VolunteerEvent',
              style: TextStyle(
                fontSize: showTagline ? 18 : 14,
                fontWeight: FontWeight.w700,
                color: showTagline ? AppColors.primary : AppColors.textPrimary,
              ),
            ),
            if (showTagline)
              const Text(
                'СПІЛЬНОТА ЗМІН',
                style: TextStyle(
                  fontSize: 10,
                  letterSpacing: 1,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
          ],
        ),
      ],
    );
  }
}
