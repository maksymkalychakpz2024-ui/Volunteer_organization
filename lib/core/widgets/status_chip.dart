import 'package:flutter/material.dart';
import 'package:volunteer_events_organizer/core/theme/app_colors.dart';
import 'package:volunteer_events_organizer/core/theme/app_spacing.dart';

enum StatusChipTone { neutral, danger, success, info, warning, primary }

class StatusChip extends StatelessWidget {
  const StatusChip({
    super.key,
    required this.label,
    this.tone = StatusChipTone.neutral,
    this.icon,
  });

  final String label;
  final StatusChipTone tone;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    final (Color background, Color foreground) = switch (tone) {
      StatusChipTone.neutral => (AppColors.chip, AppColors.textSecondary),
      StatusChipTone.danger => (AppColors.errorContainer, AppColors.error),
      StatusChipTone.success => (AppColors.successContainer, AppColors.primary),
      StatusChipTone.info => (AppColors.infoContainer, AppColors.info),
      StatusChipTone.warning => (AppColors.warningContainer, AppColors.warning),
      StatusChipTone.primary => (AppColors.primary, AppColors.onPrimary),
    };

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.small,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(AppSpacing.medium),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 12, color: foreground),
            const SizedBox(width: AppSpacing.xs),
          ],
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: foreground,
            ),
          ),
        ],
      ),
    );
  }
}
