import 'package:flutter/material.dart';
import 'package:volunteer_events_organizer/core/theme/app_colors.dart';
import 'package:volunteer_events_organizer/core/theme/app_spacing.dart';

const TextStyle _buttonTextStyle = TextStyle(
  fontSize: 14,
  fontWeight: FontWeight.w600,
);

class AppFilledButton extends StatelessWidget {
  const AppFilledButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.trailingIcon,
    this.expanded = false,
    this.isLoading = false,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final IconData? trailingIcon;

  final bool expanded;

  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: isLoading ? null : onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: AppColors.primary,
        foregroundColor: AppColors.onPrimary,
        disabledBackgroundColor: AppColors.primary.withValues(alpha: 0.6),
        disabledForegroundColor: AppColors.onPrimary,
        minimumSize: Size(
          expanded ? double.infinity : 0.0,
          AppSpacing.controlHeight,
        ),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.large),
        shape: const StadiumBorder(),
        textStyle: _buttonTextStyle,
      ),
      child: _ButtonContent(
        label: label,
        icon: icon,
        trailingIcon: trailingIcon,
        isLoading: isLoading,
      ),
    );
  }
}

class AppTonalButton extends StatelessWidget {
  const AppTonalButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.backgroundColor = AppColors.tile,
    this.foregroundColor = AppColors.primary,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final Color backgroundColor;
  final Color foregroundColor;

  @override
  Widget build(BuildContext context) {
    return FilledButton(
      onPressed: onPressed,
      style: FilledButton.styleFrom(
        backgroundColor: backgroundColor,
        foregroundColor: foregroundColor,
        minimumSize: const Size(0, AppSpacing.controlHeight),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.large),
        shape: const StadiumBorder(),
        textStyle: _buttonTextStyle,
        elevation: 0,
      ),
      child: _ButtonContent(label: label, icon: icon),
    );
  }
}

class AppTextButton extends StatelessWidget {
  const AppTextButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return TextButton(
      onPressed: onPressed,
      style: TextButton.styleFrom(
        foregroundColor: AppColors.primary,
        minimumSize: const Size(0, AppSpacing.controlHeight),
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.small),
        shape: const StadiumBorder(),
        textStyle: _buttonTextStyle,
      ),
      child: _ButtonContent(label: label, icon: icon),
    );
  }
}

class _ButtonContent extends StatelessWidget {
  const _ButtonContent({
    required this.label,
    this.icon,
    this.trailingIcon,
    this.isLoading = false,
  });

  final String label;
  final IconData? icon;
  final IconData? trailingIcon;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        if (isLoading) ...[
          const SizedBox(
            width: 16,
            height: 16,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: AppColors.onPrimary,
            ),
          ),
          const SizedBox(width: AppSpacing.small),
        ] else if (icon != null) ...[
          Icon(icon, size: 20),
          const SizedBox(width: AppSpacing.small),
        ],
        Flexible(child: Text(label, overflow: TextOverflow.ellipsis)),
        if (trailingIcon != null && !isLoading) ...[
          const SizedBox(width: AppSpacing.small),
          Icon(trailingIcon, size: 20),
        ],
      ],
    );
  }
}
