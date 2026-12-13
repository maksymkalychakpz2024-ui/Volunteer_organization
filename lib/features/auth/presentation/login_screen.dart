import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volunteer_events_organizer/core/navigation/app_routes.dart';
import 'package:volunteer_events_organizer/core/theme/app_colors.dart';
import 'package:volunteer_events_organizer/core/theme/app_spacing.dart';
import 'package:volunteer_events_organizer/core/utils/snackbars.dart';
import 'package:volunteer_events_organizer/core/utils/validators.dart';
import 'package:volunteer_events_organizer/core/widgets/widgets.dart';
import 'package:volunteer_events_organizer/features/auth/bloc/auth_bloc.dart';
import 'package:volunteer_events_organizer/features/auth/data/auth_repository.dart';

class LoginScreen extends StatelessWidget {
  const LoginScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AuthBloc(context.read<AuthRepository>()),
      child: const _LoginView(),
    );
  }
}

class _LoginView extends StatefulWidget {
  const _LoginView();

  @override
  State<_LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<_LoginView> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  void _onLoginPressed() {
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthBloc>().add(
      LoginSubmitted(
        email: _emailController.text.trim(),
        password: _passwordController.text,
      ),
    );
  }

  void _onGooglePressed() {
    context.read<AuthBloc>().add(const GoogleSignInRequested());
  }

  void _onAuthState(BuildContext context, AuthState state) {
    if (state is AuthSuccess) {
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context)
          .pushNamedAndRemoveUntil(AppRoutes.home, (route) => false);
      showMessengerSnackBar(messenger, state.message);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: _onAuthState,
      builder: _buildForm,
    );
  }

  Widget _buildForm(BuildContext context, AuthState state) {
    final textTheme = Theme.of(context).textTheme;
    final isLoading = state is AuthLoading || state is AuthSuccess;
    final errorMessage = state is AuthFailure ? state.message : null;

    return AuthLayout(
      child: Form(
        key: _formKey,
        autovalidateMode: AutovalidateMode.onUserInteraction,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Вхід',
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.small),
            Text(
              'Раді бачити вас знову',
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.large),
            if (errorMessage != null) ...[
              ErrorBanner(message: errorMessage),
              const SizedBox(height: AppSpacing.medium),
            ],
            AppTextField(
              controller: _emailController,
              label: 'Електронна пошта',
              prefixIcon: Icons.mail_outline,
              keyboardType: TextInputType.emailAddress,
              textInputAction: TextInputAction.next,
              enabled: !isLoading,
              validator: Validators.email,
            ),
            const SizedBox(height: AppSpacing.medium),
            AppTextField(
              controller: _passwordController,
              label: 'Пароль',
              prefixIcon: Icons.lock_outline,
              obscureText: true,
              textInputAction: TextInputAction.done,
              enabled: !isLoading,
              validator: Validators.requiredPassword,
              onSubmitted: (_) => _onLoginPressed(),
            ),
            Align(
              alignment: Alignment.centerRight,
              child: AppTextButton(
                label: 'Забули пароль?',
                onPressed: isLoading
                    ? null
                    : () =>
                          Navigator.of(context)
                              .pushReplacementNamed(AppRoutes.forgotPassword),
              ),
            ),
            const SizedBox(height: AppSpacing.small),
            AppFilledButton(
              label: isLoading ? 'Вхід…' : 'Увійти',
              trailingIcon: Icons.arrow_forward,
              expanded: true,
              isLoading: isLoading,
              onPressed: _onLoginPressed,
            ),
            const SizedBox(height: AppSpacing.medium),
            const OrDivider(),
            const SizedBox(height: AppSpacing.medium),
            GoogleSignInButton(
              label: 'Увійти через Google',
              isLoading: isLoading,
              onPressed: _onGooglePressed,
            ),
            const SizedBox(height: AppSpacing.large),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'Немає облікового запису?',
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                AppTextButton(
                  label: 'Зареєструватися',
                  onPressed: isLoading
                      ? null
                      : () =>
                            Navigator.of(context)
                                .pushReplacementNamed(AppRoutes.register),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
