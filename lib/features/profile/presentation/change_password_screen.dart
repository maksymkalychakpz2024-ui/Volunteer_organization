import 'package:flutter/material.dart';
import 'package:volunteer_events_organizer/core/navigation/app_routes.dart';
import 'package:volunteer_events_organizer/core/theme/app_colors.dart';
import 'package:volunteer_events_organizer/core/theme/app_spacing.dart';
import 'package:volunteer_events_organizer/core/utils/snackbars.dart';
import 'package:volunteer_events_organizer/core/widgets/widgets.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _backToProfile() {
    Navigator.of(context).pushReplacementNamed(AppRoutes.profile);
  }

  void _onSubmit() {
    _backToProfile();
    showInfoSnackBar(context, 'Пароль успішно змінено (демо)');
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AppShell(
      section: AppSection.profile,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.large),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 400),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    IconButton(
                      tooltip: 'Назад',
                      onPressed: _backToProfile,
                      icon: const Icon(Icons.arrow_back),
                    ),
                    const SizedBox(width: AppSpacing.small),
                    Text('Зміна пароля', style: textTheme.titleLarge),
                  ],
                ),
                const SizedBox(height: AppSpacing.medium),
                AppCard(
                  padding: const EdgeInsets.all(AppSpacing.large),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Center(child: IconBadge(icon: Icons.lock_reset)),
                      const SizedBox(height: AppSpacing.medium),
                      Text(
                        'Для безпеки введіть поточний пароль, а потім придумайте новий.',
                        textAlign: TextAlign.center,
                        style: textTheme.bodySmall?.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.large),
                      AppTextField(
                        controller: _currentController,
                        label: 'Поточний пароль',
                        prefixIcon: Icons.lock_outline,
                        obscureText: true,
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: AppSpacing.medium),
                      AppTextField(
                        controller: _newController,
                        label: 'Новий пароль',
                        prefixIcon: Icons.lock_outline,
                        obscureText: true,
                        helperText: 'Щонайменше 8 символів',
                        textInputAction: TextInputAction.next,
                      ),
                      const SizedBox(height: AppSpacing.medium),
                      AppTextField(
                        controller: _confirmController,
                        label: 'Підтвердіть новий пароль',
                        prefixIcon: Icons.lock_outline,
                        obscureText: true,
                        textInputAction: TextInputAction.done,
                        onSubmitted: (_) => _onSubmit(),
                      ),
                      const SizedBox(height: AppSpacing.large),
                      Wrap(
                        spacing: AppSpacing.medium,
                        runSpacing: AppSpacing.small,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          AppFilledButton(
                            label: 'Змінити пароль',
                            onPressed: _onSubmit,
                          ),
                          AppTextButton(
                            label: 'Скасувати',
                            onPressed: _backToProfile,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
