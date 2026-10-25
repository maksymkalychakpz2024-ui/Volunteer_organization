import 'package:flutter/material.dart';
import 'package:volunteer_events_organizer/core/navigation/app_routes.dart';
import 'package:volunteer_events_organizer/core/theme/app_colors.dart';
import 'package:volunteer_events_organizer/core/theme/app_spacing.dart';
import 'package:volunteer_events_organizer/core/widgets/widgets.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _onRegisterPressed() {
    Navigator.of(context).pushReplacementNamed(AppRoutes.home);
  }

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return AuthLayout(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Реєстрація',
            style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpacing.small),
          Text(
            'Створіть обліковий запис, щоб почати',
            style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.large),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: AppTextField(
                  controller: _firstNameController,
                  label: "Ім'я",
                  textInputAction: TextInputAction.next,
                ),
              ),
              const SizedBox(width: AppSpacing.medium),
              Expanded(
                child: AppTextField(
                  controller: _lastNameController,
                  label: 'Прізвище',
                  textInputAction: TextInputAction.next,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.medium),
          AppTextField(
            controller: _emailController,
            label: 'Електронна пошта',
            prefixIcon: Icons.mail_outline,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: AppSpacing.medium),
          AppTextField(
            controller: _passwordController,
            label: 'Пароль',
            prefixIcon: Icons.lock_outline,
            obscureText: true,
            helperText: 'Щонайменше 8 символів',
            textInputAction: TextInputAction.next,
          ),
          const SizedBox(height: AppSpacing.medium),
          AppTextField(
            controller: _confirmController,
            label: 'Підтвердіть пароль',
            prefixIcon: Icons.lock_outline,
            obscureText: true,
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _onRegisterPressed(),
          ),
          const SizedBox(height: AppSpacing.large),
          AppFilledButton(
            label: 'Зареєструватися',
            trailingIcon: Icons.arrow_forward,
            expanded: true,
            onPressed: _onRegisterPressed,
          ),
          const SizedBox(height: AppSpacing.large),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Вже маєте обліковий запис?',
                style: textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
              ),
              AppTextButton(
                label: 'Увійти',
                onPressed: () =>
                    Navigator.of(context).pushReplacementNamed(AppRoutes.login),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
