import 'package:flutter/material.dart';
import 'package:volunteer_events_organizer/core/data/mock_data.dart';
import 'package:volunteer_events_organizer/core/navigation/app_routes.dart';
import 'package:volunteer_events_organizer/core/theme/app_colors.dart';
import 'package:volunteer_events_organizer/core/theme/app_spacing.dart';
import 'package:volunteer_events_organizer/core/utils/snackbars.dart';
import 'package:volunteer_events_organizer/core/widgets/widgets.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShell(
      section: AppSection.profile,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.large),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 512),
            child: const Column(
              children: [
                _ProfileCard(),
                SizedBox(height: AppSpacing.medium),
                _SessionCard(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileCard extends StatelessWidget {
  const _ProfileCard();

  @override
  Widget build(BuildContext context) {
    const user = MockData.user;
    final textTheme = Theme.of(context).textTheme;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              UserAvatar(
                initials: user.initials,
                onCameraTap: () => showComingSoon(context),
              ),
              const SizedBox(width: AppSpacing.large),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      user.fullName,
                      style: textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      user.email,
                      style: textTheme.bodySmall?.copyWith(
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.small),
                    StatusChip(label: user.roleLabel, icon: Icons.eco_outlined),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.large),
          const Divider(),
          const SizedBox(height: AppSpacing.medium),
          Text(
            'Контактні дані',
            style: textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          _ContactRow(label: "Ім'я", value: user.firstName),
          const Divider(),
          _ContactRow(label: 'Прізвище', value: user.lastName),
          const Divider(),
          _ContactRow(label: 'Електронна пошта', value: user.email),
          const Divider(),
          _ContactRow(label: 'Телефон', value: user.phone),
          const Divider(),
          const SizedBox(height: AppSpacing.medium),
          Wrap(
            spacing: AppSpacing.medium,
            runSpacing: AppSpacing.medium,
            children: [
              AppFilledButton(
                label: 'Редагувати',
                icon: Icons.edit_outlined,
                onPressed: () => showComingSoon(context),
              ),
              AppTonalButton(
                label: 'Змінити пароль',
                icon: Icons.lock_outline,
                onPressed: () =>
                    Navigator.of(context).pushNamed(AppRoutes.changePassword),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ContactRow extends StatelessWidget {
  const _ContactRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.small,
        vertical: AppSpacing.medium,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(value, style: const TextStyle(fontSize: 16)),
        ],
      ),
    );
  }
}

class _SessionCard extends StatelessWidget {
  const _SessionCard();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Сеанс',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpacing.small),
          const Text(
            'Керування активним обліковим записом та вихід із системи на цьому пристрої.',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.medium),
          AppTonalButton(
            label: 'Вийти',
            icon: Icons.logout,
            backgroundColor: AppColors.errorContainer,
            foregroundColor: AppColors.error,
            onPressed: () => Navigator.of(context).pushNamedAndRemoveUntil(
              AppRoutes.login,
              (route) => false,
            ),
          ),
        ],
      ),
    );
  }
}
