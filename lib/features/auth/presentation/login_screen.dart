import 'package:flutter/material.dart';
import 'package:volunteer_events_organizer/core/navigation/app_routes.dart';
import 'package:volunteer_events_organizer/core/theme/app_colors.dart';
import 'package:volunteer_events_organizer/core/theme/app_spacing.dart';
import 'package:volunteer_events_organizer/core/widgets/widgets.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onLoginPressed() {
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
            'Вхід',
            style: textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpacing.small),
          Text(
            'Раді бачити вас знову',
            style: textTheme.bodyMedium?.copyWith(color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.large),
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
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _onLoginPressed(),
          ),
          Align(
            alignment: Alignment.centerRight,
            child: AppTextButton(
              label: 'Забули пароль?',
              onPressed: () => Navigator.of(context)
                  .pushReplacementNamed(AppRoutes.forgotPassword),
            ),
          ),
          const SizedBox(height: AppSpacing.small),
          AppFilledButton(
            label: 'Увійти',
            trailingIcon: Icons.arrow_forward,
            expanded: true,
            onPressed: _onLoginPressed,
          ),
          const SizedBox(height: AppSpacing.large),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                'Немає облікового запису?',
                style: textTheme.bodySmall?.copyWith(color: AppColors.textSecondary),
              ),
              AppTextButton(
                label: 'Зареєструватися',
                onPressed: () =>
                    Navigator.of(context).pushReplacementNamed(AppRoutes.register),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
