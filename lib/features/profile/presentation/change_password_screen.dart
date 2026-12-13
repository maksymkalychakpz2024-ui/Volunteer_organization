import 'dart:async';

import 'package:flutter/material.dart';
import 'package:volunteer_events_organizer/core/navigation/app_routes.dart';
import 'package:volunteer_events_organizer/core/services/analytics_service.dart';
import 'package:volunteer_events_organizer/core/theme/app_colors.dart';
import 'package:volunteer_events_organizer/core/theme/app_spacing.dart';
import 'package:volunteer_events_organizer/core/utils/snackbars.dart';
import 'package:volunteer_events_organizer/core/utils/validators.dart';
import 'package:volunteer_events_organizer/core/widgets/widgets.dart';
import 'package:volunteer_events_organizer/features/auth/data/auth_exception.dart';
import 'package:volunteer_events_organizer/features/auth/data/auth_repository.dart';

class ChangePasswordScreen extends StatefulWidget {
  const ChangePasswordScreen({super.key});

  @override
  State<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends State<ChangePasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _currentController = TextEditingController();
  final _newController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _isLoading = false;
  AuthException? _error;

  @override
  void dispose() {
    _currentController.dispose();
    _newController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _backToProfile() {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      navigator.pushReplacementNamed(AppRoutes.profile);
    }
  }

  Future<void> _submit() async {
    if (_isLoading) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      await AuthRepository.instance.changePassword(
        currentPassword: _currentController.text,
        newPassword: _newController.text,
      );
      unawaited(AnalyticsService.logEvent('password_changed'));
      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      _backToProfile();
      showMessengerSnackBar(messenger, 'Пароль успішно змінено');
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() => _error = e);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  Future<void> _signInAgain() async {
    final navigator = Navigator.of(context);
    try {
      await AuthRepository.instance.signOut();
    } on AuthException {}
    navigator.pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final error = _error;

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
                      onPressed: _isLoading ? null : _backToProfile,
                      icon: const Icon(Icons.arrow_back),
                    ),
                    const SizedBox(width: AppSpacing.small),
                    Text('Зміна пароля', style: textTheme.titleLarge),
                  ],
                ),
                const SizedBox(height: AppSpacing.medium),
                AppCard(
                  child: Form(
                    key: _formKey,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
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
                        if (error != null) ...[
                          ErrorBanner(
                            message: error.message,
                            actionLabel: error.requiresRecentLogin
                                ? 'Увійти знову'
                                : null,
                            onAction: error.requiresRecentLogin
                                ? _signInAgain
                                : null,
                          ),
                          const SizedBox(height: AppSpacing.medium),
                        ],
                        AppTextField(
                          controller: _currentController,
                          label: 'Поточний пароль',
                          prefixIcon: Icons.lock_outline,
                          obscureText: true,
                          enabled: !_isLoading,
                          textInputAction: TextInputAction.next,
                          validator: Validators.requiredPassword,
                        ),
                        const SizedBox(height: AppSpacing.medium),
                        AppTextField(
                          controller: _newController,
                          label: 'Новий пароль',
                          prefixIcon: Icons.lock_outline,
                          obscureText: true,
                          helperText: 'Щонайменше 8 символів',
                          enabled: !_isLoading,
                          textInputAction: TextInputAction.next,
                          validator: (value) => Validators.newPassword(
                            value,
                            _currentController.text,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.medium),
                        AppTextField(
                          controller: _confirmController,
                          label: 'Підтвердіть новий пароль',
                          prefixIcon: Icons.lock_outline,
                          obscureText: true,
                          enabled: !_isLoading,
                          textInputAction: TextInputAction.done,
                          validator: Validators.confirmPassword(_newController),
                          onSubmitted: (_) => _submit(),
                        ),
                        const SizedBox(height: AppSpacing.large),
                        Wrap(
                          spacing: AppSpacing.medium,
                          runSpacing: AppSpacing.small,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            AppFilledButton(
                              label: _isLoading
                                  ? 'Збереження…'
                                  : 'Змінити пароль',
                              isLoading: _isLoading,
                              onPressed: _submit,
                            ),
                            AppTextButton(
                              label: 'Скасувати',
                              onPressed: _isLoading ? null : _backToProfile,
                            ),
                          ],
                        ),
                      ],
                    ),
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
