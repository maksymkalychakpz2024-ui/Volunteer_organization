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

class RegisterScreen extends StatelessWidget {
  const RegisterScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => AuthBloc(context.read<AuthRepository>()),
      child: const _RegisterView(),
    );
  }
}

class _RegisterView extends StatefulWidget {
  const _RegisterView();

  @override
  State<_RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<_RegisterView> {
  final _formKey = GlobalKey<FormState>();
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
    if (!_formKey.currentState!.validate()) return;
    context.read<AuthBloc>().add(
      RegisterSubmitted(
        email: _emailController.text.trim(),
        password: _passwordController.text,
        displayName:
            '${_firstNameController.text.trim()} ${_lastNameController.text.trim()}',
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
              'Реєстрація',
              style: textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: AppSpacing.small),
            Text(
              'Створіть обліковий запис, щоб почати',
              style: textTheme.bodyMedium?.copyWith(
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: AppSpacing.large),
            if (errorMessage != null) ...[
              ErrorBanner(message: errorMessage),
              const SizedBox(height: AppSpacing.medium),
            ],
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: AppTextField(
                    controller: _firstNameController,
                    label: "Ім'я",
                    textInputAction: TextInputAction.next,
                    enabled: !isLoading,
                    validator: Validators.firstName,
                  ),
                ),
                const SizedBox(width: AppSpacing.medium),
                Expanded(
                  child: AppTextField(
                    controller: _lastNameController,
                    label: 'Прізвище',
                    textInputAction: TextInputAction.next,
                    enabled: !isLoading,
                    validator: Validators.lastName,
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
              enabled: !isLoading,
              validator: Validators.email,
            ),
            const SizedBox(height: AppSpacing.medium),
            AppTextField(
              controller: _passwordController,
              label: 'Пароль',
              prefixIcon: Icons.lock_outline,
              obscureText: true,
              helperText: 'Щонайменше 8 символів',
              textInputAction: TextInputAction.next,
              enabled: !isLoading,
              validator: Validators.password,
            ),
            const SizedBox(height: AppSpacing.medium),
            AppTextField(
              controller: _confirmController,
              label: 'Підтвердіть пароль',
              prefixIcon: Icons.lock_outline,
              obscureText: true,
              textInputAction: TextInputAction.done,
              enabled: !isLoading,
              validator: Validators.confirmPassword(_passwordController),
              onSubmitted: (_) => _onRegisterPressed(),
            ),
            const SizedBox(height: AppSpacing.large),
            AppFilledButton(
              label: isLoading
                  ? 'Створення облікового запису…'
                  : 'Зареєструватися',
              trailingIcon: Icons.arrow_forward,
              expanded: true,
              isLoading: isLoading,
              onPressed: _onRegisterPressed,
            ),
            const SizedBox(height: AppSpacing.medium),
            const OrDivider(),
            const SizedBox(height: AppSpacing.medium),
            GoogleSignInButton(
              label: 'Зареєструватися через Google',
              isLoading: isLoading,
              onPressed: _onGooglePressed,
            ),
            const SizedBox(height: AppSpacing.large),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(
                  'Вже маєте обліковий запис?',
                  style: textTheme.bodySmall?.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                AppTextButton(
                  label: 'Увійти',
                  onPressed: isLoading
                      ? null
                      : () =>
                            Navigator.of(context)
                                .pushReplacementNamed(AppRoutes.login),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
