import 'package:flutter/material.dart';
import 'package:volunteer_events_organizer/core/theme/app_colors.dart';

class PersonAvatar extends StatelessWidget {
  const PersonAvatar({
    super.key,
    required this.initials,
    required this.seed,
    this.size = 40,
  });

  final String initials;
  final String seed;
  final double size;

  static const List<(Color, Color)> _palettes = [
    (AppColors.primary, AppColors.onPrimary),
    (AppColors.primaryContainer, AppColors.primary),
    (AppColors.infoContainer, AppColors.info),
    (AppColors.warningContainer, AppColors.warning),
    (AppColors.errorContainer, AppColors.error),
    (AppColors.successContainer, AppColors.primary),
  ];

  @override
  Widget build(BuildContext context) {
    final sum = seed.codeUnits.fold<int>(0, (total, unit) => total + unit);
    final (background, foreground) = _palettes[sum % _palettes.length];

    return Container(
      width: size,
      height: size,
      alignment: Alignment.center,
      decoration: BoxDecoration(color: background, shape: BoxShape.circle),
      child: Text(
        initials,
        style: TextStyle(
          fontSize: size * 0.34,
          fontWeight: FontWeight.w700,
          color: foreground,
        ),
      ),
    );
  }
}
