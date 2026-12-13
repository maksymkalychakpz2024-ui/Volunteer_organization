import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volunteer_events_organizer/core/navigation/app_routes.dart';
import 'package:volunteer_events_organizer/core/services/error_reporting_service.dart';
import 'package:volunteer_events_organizer/core/theme/app_colors.dart';
import 'package:volunteer_events_organizer/core/theme/app_spacing.dart';
import 'package:volunteer_events_organizer/core/utils/snackbars.dart';
import 'package:volunteer_events_organizer/core/utils/validators.dart';
import 'package:volunteer_events_organizer/core/widgets/widgets.dart';
import 'package:volunteer_events_organizer/features/auth/data/auth_repository.dart';
import 'package:volunteer_events_organizer/features/profile/bloc/profile_bloc.dart';
import 'package:volunteer_events_organizer/features/profile/domain/user_profile.dart';
import 'package:volunteer_events_organizer/features/profile/presentation/photo_picker_dialog.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          ProfileBloc(context.read<AuthRepository>())
            ..add(const ProfileLoadRequested()),
      child: AppShell(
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
                  SizedBox(height: AppSpacing.medium),
                  _DiagnosticsCard(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ProfileCard extends StatefulWidget {
  const _ProfileCard();

  @override
  State<_ProfileCard> createState() => _ProfileCardState();
}

class _ProfileCardState extends State<_ProfileCard> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();

  bool _editing = false;

  String? _pendingPhotoUrl;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    super.dispose();
  }

  void _fillControllers(UserProfile profile) {
    _firstNameController.text = profile.firstName;
    _lastNameController.text = profile.lastName;
  }

  void _startEditing(UserProfile profile) {
    setState(() {
      _fillControllers(profile);
      _editing = true;
    });
  }

  void _cancelEditing() {
    setState(() {
      _editing = false;
      _pendingPhotoUrl = null;
    });
  }

  Future<void> _pickPhoto(UserProfile profile) async {
    final result = await showDialog<String>(
      context: context,
      builder: (context) =>
          PhotoPickerDialog(currentUrl: _effectivePhotoUrl(profile)),
    );
    if (result == null || !mounted) return;
    setState(() {
      if (!_editing) _fillControllers(profile);
      _editing = true;
      _pendingPhotoUrl = result;
    });
  }

  String? _effectivePhotoUrl(UserProfile profile) {
    final pending = _pendingPhotoUrl;
    if (pending == null) return profile.photoUrl;
    return pending.isEmpty ? null : pending;
  }

  void _save() {
    if (!_formKey.currentState!.validate()) return;
    context.read<ProfileBloc>().add(
      ProfileUpdateSubmitted(
        displayName:
            '${_firstNameController.text.trim()} ${_lastNameController.text.trim()}',
        photoUrl: _pendingPhotoUrl,
      ),
    );
  }

  void _onAction(BuildContext context, ProfileState state) {
    switch (state.action) {
      case ProfileSaved():
        setState(() {
          _editing = false;
          _pendingPhotoUrl = null;
        });
        showInfoSnackBar(context, 'Зміни збережено');
      case ProfileGoogleLinked():
        showInfoSnackBar(context, 'Google підключено до облікового запису');
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileBloc, ProfileState>(
      listenWhen: (previous, current) => previous.action != current.action,
      listener: _onAction,
      builder: (context, state) {
        final profile = state.profile;
        if (profile == null) return const AppCard(child: LoadingView());

        final textTheme = Theme.of(context).textTheme;
        final saving = state.status == ProfileStatus.saving;

        return AppCard(
          child: Form(
            key: _formKey,
            autovalidateMode: AutovalidateMode.onUserInteraction,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    UserAvatar(
                      initials: profile.initials,
                      imageUrl: _effectivePhotoUrl(profile),
                      onCameraTap: saving ? null : () => _pickPhoto(profile),
                    ),
                    const SizedBox(width: AppSpacing.large),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            profile.shownName,
                            style: textTheme.headlineSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.xs),
                          Text(
                            profile.email,
                            style: textTheme.bodySmall?.copyWith(
                              color: AppColors.textSecondary,
                            ),
                          ),
                          const SizedBox(height: AppSpacing.small),
                          const StatusChip(
                            label: 'Волонтер',
                            icon: Icons.eco_outlined,
                          ),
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
                  style: textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (state.errorMessage != null) ...[
                  const SizedBox(height: AppSpacing.medium),
                  ErrorBanner(message: state.errorMessage!),
                ],
                if (_editing)
                  ..._buildEditFields(saving)
                else
                  ..._buildViewRows(profile),
                if (!_editing) ..._buildProviderRows(context, profile, state),
                const SizedBox(height: AppSpacing.medium),
                _buildButtons(context, profile, saving),
              ],
            ),
          ),
        );
      },
    );
  }

  List<Widget> _buildViewRows(UserProfile profile) {
    return [
      _ContactRow(
        label: "Ім'я",
        value: profile.firstName.isEmpty ? '—' : profile.firstName,
      ),
      const Divider(),
      _ContactRow(
        label: 'Прізвище',
        value: profile.lastName.isEmpty ? '—' : profile.lastName,
      ),
      const Divider(),
      _ContactRow(label: 'Електронна пошта', value: profile.email),
      const Divider(),
      const _ContactRow(label: 'Телефон', value: 'Не вказано'),
      const Divider(),
    ];
  }

  List<Widget> _buildProviderRows(
    BuildContext context,
    UserProfile profile,
    ProfileState state,
  ) {
    final linking = state.status == ProfileStatus.linking;

    return [
      const SizedBox(height: AppSpacing.medium),
      Text(
        'Способи входу',
        style: Theme.of(context).textTheme.titleSmall
            ?.copyWith(fontWeight: FontWeight.w700),
      ),
      _ProviderRow(
        icon: Icons.mail_outline,
        name: 'Email і пароль',
        linked: profile.hasPassword,
      ),
      const Divider(),
      _ProviderRow(
        icon: Icons.g_mobiledata,
        name: 'Google',
        linked: profile.hasGoogle,
        onLink: linking
            ? null
            : () => context.read<ProfileBloc>().add(
                const ProfileGoogleLinkRequested(),
              ),
      ),
      const Divider(),
    ];
  }

  List<Widget> _buildEditFields(bool saving) {
    return [
      const SizedBox(height: AppSpacing.medium),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            child: AppTextField(
              controller: _firstNameController,
              label: "Ім'я",
              enabled: !saving,
              textInputAction: TextInputAction.next,
              validator: Validators.firstName,
            ),
          ),
          const SizedBox(width: AppSpacing.medium),
          Expanded(
            child: AppTextField(
              controller: _lastNameController,
              label: 'Прізвище',
              enabled: !saving,
              textInputAction: TextInputAction.done,
              validator: Validators.lastName,
            ),
          ),
        ],
      ),
      const SizedBox(height: AppSpacing.small),
      const Text(
        'Електронну пошту змінити не можна. Збереження телефону буде '
        'додано разом із Cloud Firestore.',
        style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
      ),
    ];
  }

  Widget _buildButtons(BuildContext context, UserProfile profile, bool saving) {
    if (_editing) {
      return Wrap(
        spacing: AppSpacing.medium,
        runSpacing: AppSpacing.medium,
        children: [
          AppFilledButton(
            label: saving ? 'Збереження…' : 'Зберегти',
            icon: Icons.check,
            isLoading: saving,
            onPressed: _save,
          ),
          AppTextButton(
            label: 'Скасувати',
            onPressed: saving ? null : _cancelEditing,
          ),
        ],
      );
    }
    return Wrap(
      spacing: AppSpacing.medium,
      runSpacing: AppSpacing.medium,
      children: [
        AppFilledButton(
          label: 'Редагувати',
          icon: Icons.edit_outlined,
          onPressed: () => _startEditing(profile),
        ),
        if (profile.hasPassword)
          AppTonalButton(
            label: 'Змінити пароль',
            icon: Icons.lock_outline,
            onPressed: () =>
                Navigator.of(context).pushNamed(AppRoutes.changePassword),
          ),
      ],
    );
  }
}

class _ProviderRow extends StatelessWidget {
  const _ProviderRow({
    required this.icon,
    required this.name,
    required this.linked,
    this.onLink,
  });

  final IconData icon;
  final String name;
  final bool linked;
  final VoidCallback? onLink;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.small,
        vertical: AppSpacing.small,
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.textSecondary),
          const SizedBox(width: AppSpacing.medium),
          Expanded(child: Text(name, style: const TextStyle(fontSize: 14))),
          if (linked)
            const StatusChip(label: 'Підключено', icon: Icons.check)
          else if (onLink != null)
            AppTextButton(label: 'Підключити', onPressed: onLink)
          else
            const Text(
              'Не підключено',
              style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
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
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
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

  void _onAction(BuildContext context, ProfileState state) {
    if (state.action is ProfileLoggedOut) {
      final messenger = ScaffoldMessenger.of(context);
      Navigator.of(context)
          .pushNamedAndRemoveUntil(AppRoutes.login, (route) => false);
      showMessengerSnackBar(messenger, 'Ви вийшли з облікового запису');
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<ProfileBloc, ProfileState>(
      listenWhen: (previous, current) => previous.action != current.action,
      listener: _onAction,
      builder: (context, state) {
        final signingOut = state.status == ProfileStatus.loggingOut;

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
                onPressed: signingOut
                    ? null
                    : () => context.read<ProfileBloc>().add(
                        const ProfileLogoutRequested(),
                      ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _DiagnosticsCard extends StatelessWidget {
  const _DiagnosticsCard();

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Діагностика',
            style: TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpacing.small),
          const Text(
            'Надсилає тестову помилку в Sentry для перевірки інтеграції.',
            style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
          ),
          const SizedBox(height: AppSpacing.medium),
          AppTonalButton(
            label: 'Згенерувати тестову помилку',
            icon: Icons.bug_report_outlined,
            onPressed: () async {
              final messenger = ScaffoldMessenger.of(context);
              await ErrorReportingService.sendTestError();
              showMessengerSnackBar(
                messenger,
                'Тестову помилку надіслано в Sentry',
              );
            },
          ),
        ],
      ),
    );
  }
}
