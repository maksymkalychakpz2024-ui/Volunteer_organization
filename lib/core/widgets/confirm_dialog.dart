import 'package:flutter/material.dart';
import 'package:volunteer_events_organizer/core/theme/app_colors.dart';
import 'package:volunteer_events_organizer/core/theme/app_spacing.dart';
import 'package:volunteer_events_organizer/core/widgets/status_chip.dart';

Future<bool> showConfirmDialog(
  BuildContext context, {
  required String title,
  required String message,
  String confirmLabel = 'Видалити',
  String cancelLabel = 'Скасувати',
  IconData icon = Icons.warning_amber_rounded,
  List<String> chips = const [],
}) async {
  final result = await showDialog<bool>(
    context: context,
    builder: (context) => Dialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
      ),
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 400),
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.large),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: const BoxDecoration(
                  color: AppColors.errorContainer,
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: AppColors.error),
              ),
              const SizedBox(height: AppSpacing.medium),
              Text(
                title,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: AppSpacing.small),
              Text(
                message,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.textSecondary),
              ),
              if (chips.isNotEmpty) ...[
                const SizedBox(height: AppSpacing.medium),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: AppSpacing.small,
                  runSpacing: AppSpacing.small,
                  children: [for (final chip in chips) StatusChip(label: chip)],
                ),
              ],
              const SizedBox(height: AppSpacing.large),
              Wrap(
                alignment: WrapAlignment.center,
                spacing: AppSpacing.medium,
                runSpacing: AppSpacing.small,
                children: [
                  OutlinedButton(
                    onPressed: () => Navigator.of(context).pop(false),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      minimumSize: const Size(0, AppSpacing.controlHeight),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.large,
                      ),
                      shape: const StadiumBorder(),
                      side: const BorderSide(color: AppColors.primary),
                    ),
                    child: Text(cancelLabel),
                  ),
                  FilledButton(
                    onPressed: () => Navigator.of(context).pop(true),
                    style: FilledButton.styleFrom(
                      backgroundColor: AppColors.error,
                      foregroundColor: AppColors.onPrimary,
                      minimumSize: const Size(0, AppSpacing.controlHeight),
                      padding: const EdgeInsets.symmetric(
                        horizontal: AppSpacing.large,
                      ),
                      shape: const StadiumBorder(),
                    ),
                    child: Text(confirmLabel),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    ),
  );
  return result ?? false;
}
