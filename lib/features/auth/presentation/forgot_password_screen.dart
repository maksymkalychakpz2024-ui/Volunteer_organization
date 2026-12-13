import 'dart:async';

import 'package:flutter/material.dart';
import 'package:volunteer_events_organizer/core/navigation/app_routes.dart';
import 'package:volunteer_events_organizer/core/services/analytics_service.dart';
import 'package:volunteer_events_organizer/core/theme/app_colors.dart';
import 'package:volunteer_events_organizer/core/theme/app_spacing.dart';
import 'package:volunteer_events_organizer/core/utils/validators.dart';
import 'package:volunteer_events_organizer/core/widgets/widgets.dart';
import 'package:volunteer_events_organizer/features/auth/data/auth_exception.dart';
import 'package:volunteer_events_organizer/features/auth/data/auth_repository.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();

  bool _isLoading = false;
  bool _linkSent = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _backToLogin() {
    Navigator.of(context).pushReplacementNamed(AppRoutes.login);
  }

  Future<void> _sendLink() async {
    if (_isLoading) return;
    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      await AuthRepository.instance.sendPasswordResetEmail(
        email: _emailController.text.trim(),
      );
      unawaited(AnalyticsService.logEvent('password_reset_requested'));
      if (!mounted) return;
      setState(() => _linkSent = true);
    } on AuthException catch (e) {
      if (!mounted) return;
      setState(() => _errorMessage = e.message);
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      child: _linkSent ? _buildSentState(context) : _buildFormState(context),
    );
  }

  Widget _buildFormState(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Form(
      key: _formKey,
      autovalidateMode: AutovalidateMode.onUserInteraction,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          IconButton(
            tooltip: 'Назад',
            onPressed: _isLoading ? null : _backToLogin,
            icon: const Icon(Icons.arrow_back),
          ),
          const SizedBox(height: AppSpacing.small),
          const IconBadge(icon: Icons.lock_reset),
          const SizedBox(height: AppSpacing.medium),
          Text(
            'Відновлення пароля',
            style: textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: AppSpacing.small),
          Text(
            'Введіть електронну пошту, вказану під час реєстрації. '
            'Ми надішлемо посилання для встановлення нового пароля.',
            style: textTheme.bodyMedium?.copyWith(
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: AppSpacing.large),
          if (_errorMessage != null) ...[
            ErrorBanner(message: _errorMessage!),
            const SizedBox(height: AppSpacing.medium),
          ],
          AppTextField(
            controller: _emailController,
            label: 'Електронна пошта',
            hintText: 'name@example.com',
            prefixIcon: Icons.mail_outline,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.done,
            enabled: !_isLoading,
            validator: Validators.email,
            onSubmitted: (_) => _sendLink(),
          ),
          const SizedBox(height: AppSpacing.medium),
          AppFilledButton(
            label: _isLoading ? 'Надсилання…' : 'Надіслати посилання',
            trailingIcon: Icons.send_outlined,
            expanded: true,
            isLoading: _isLoading,
            onPressed: _sendLink,
          ),
          const SizedBox(height: AppSpacing.small),
          Center(
            child: AppTextButton(
              label: 'Повернутися до входу',
              onPressed: _isLoading ? null : _backToLogin,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSentState(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const IconBadge(icon: Icons.mark_email_read_outlined),
        const SizedBox(height: AppSpacing.medium),
        Text(
          'Перевірте пошту',
          style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: AppSpacing.small),
        Text(
          'Якщо обліковий запис із цією адресою існує, ми надіслали лист '
          'із посиланням для скидання пароля.',
          style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.small),
        Text(
          _emailController.text.trim(),
          style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: AppSpacing.large),
        AppFilledButton(
          label: 'Повернутися до входу',
          expanded: true,
          onPressed: _backToLogin,
        ),
        const SizedBox(height: AppSpacing.small),
        Center(
          child: AppTextButton(
            label: 'Надіслати ще раз',
            onPressed: () => setState(() => _linkSent = false),
          ),
        ),
      ],
    );
  }
}
