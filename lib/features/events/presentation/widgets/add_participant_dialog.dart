import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volunteer_events_organizer/core/theme/app_colors.dart';
import 'package:volunteer_events_organizer/core/theme/app_spacing.dart';
import 'package:volunteer_events_organizer/core/utils/validators.dart';
import 'package:volunteer_events_organizer/core/widgets/widgets.dart';
import 'package:volunteer_events_organizer/features/events/bloc/event_details_bloc.dart';

/// `BlocProvider.value`.
Future<void> showAddParticipantDialog(BuildContext context) {
  final bloc = context.read<EventDetailsBloc>();
  return showDialog<void>(
    context: context,
    builder: (dialogContext) =>
        BlocProvider.value(value: bloc, child: const AddParticipantDialog()),
  );
}

class AddParticipantDialog extends StatefulWidget {
  const AddParticipantDialog({super.key});

  @override
  State<AddParticipantDialog> createState() => _AddParticipantDialogState();
}

class _AddParticipantDialogState extends State<AddParticipantDialog> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _errorMessage = null);
    context.read<EventDetailsBloc>().add(
      ParticipantAddRequested(_emailController.text.trim()),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<EventDetailsBloc, DetailsState>(
      listenWhen: (previous, current) => previous.action != current.action,
      listener: (context, state) {
        final action = state.action;
        if (action is DetailsSuccessAction && action.closesDialog) {
          Navigator.of(context).pop();
        } else if (action is DetailsFailureAction) {
          setState(() => _errorMessage = action.message);
        }
      },
      builder: (context, state) {
        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
          ),
          title: const Text('Додати учасника'),
          content: SizedBox(
            width: 400,
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Введіть email зареєстрованого користувача. Він отримає статус «Запрошено».',
                    style: TextStyle(
                      fontSize: 13,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.medium),
                  if (_errorMessage != null) ...[
                    ErrorBanner(message: _errorMessage!),
                    const SizedBox(height: AppSpacing.medium),
                  ],
                  AppTextField(
                    controller: _emailController,
                    label: 'Електронна пошта',
                    prefixIcon: Icons.mail_outline,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.done,
                    enabled: !state.isBusy,
                    validator: Validators.email,
                    onSubmitted: (_) => _submit(),
                  ),
                ],
              ),
            ),
          ),
          actionsPadding: const EdgeInsets.fromLTRB(
            AppSpacing.large,
            0,
            AppSpacing.large,
            AppSpacing.medium,
          ),
          actions: [
            AppTextButton(
              label: 'Скасувати',
              onPressed: state.isBusy
                  ? null
                  : () => Navigator.of(context).pop(),
            ),
            AppFilledButton(
              label: 'Додати',
              icon: Icons.person_add_alt_outlined,
              isLoading: state.isBusy,
              onPressed: _submit,
            ),
          ],
        );
      },
    );
  }
}
