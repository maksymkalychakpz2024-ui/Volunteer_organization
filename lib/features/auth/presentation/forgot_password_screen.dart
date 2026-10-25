import 'package:flutter/material.dart';
import 'package:volunteer_events_organizer/core/navigation/app_routes.dart';
import 'package:volunteer_events_organizer/core/theme/app_colors.dart';
import 'package:volunteer_events_organizer/core/theme/app_spacing.dart';
import 'package:volunteer_events_organizer/core/widgets/widgets.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> {
  final _emailController = TextEditingController();
  bool _linkSent = false;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _backToLogin() {
    Navigator.of(context).pushReplacementNamed(AppRoutes.login);
  }

  @override
  Widget build(BuildContext context) {
    return AuthLayout(
      child: _linkSent ? _buildSentState(context) : _buildFormState(context),
    );
  }

  Widget _buildFormState(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        IconButton(
          tooltip: 'Назад',
          onPressed: _backToLogin,
          icon: const Icon(Icons.arrow_back),
        ),
        const SizedBox(height: AppSpacing.small),
        const IconBadge(icon: Icons.lock_reset),
        const SizedBox(height: AppSpacing.medium),
        Text(
          'Відновлення пароля',
          style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
        ),
        const SizedBox(height: AppSpacing.small),
        Text(
          'Введіть електронну пошту, вказану під час реєстрації. '
          'Ми надішлемо посилання для встановлення нового пароля.',
          style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
        ),
        const SizedBox(height: AppSpacing.large),
        AppTextField(
          controller: _emailController,
          label: 'Електронна пошта',
          hintText: 'name@example.com',
          prefixIcon: Icons.mail_outline,
          keyboardType: TextInputType.emailAddress,
          textInputAction: TextInputAction.done,
          onSubmitted: (_) => setState(() => _linkSent = true),
        ),
        const SizedBox(height: AppSpacing.medium),
        AppFilledButton(
          label: 'Надіслати посилання',
          trailingIcon: Icons.send_outlined,
          expanded: true,
          onPressed: () => setState(() => _linkSent = true),
        ),
        const SizedBox(height: AppSpacing.small),
        Center(
          child: AppTextButton(
            label: 'Повернутися до входу',
            onPressed: _backToLogin,
          ),
        ),
      ],
    );
  }

  Widget _buildSentState(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final email = _emailController.text.trim();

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
        if (email.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.small),
          Text(
            email,
            style: textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w700),
          ),
        ],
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
