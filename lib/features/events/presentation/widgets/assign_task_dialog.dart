import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volunteer_events_organizer/core/theme/app_colors.dart';
import 'package:volunteer_events_organizer/core/theme/app_spacing.dart';
import 'package:volunteer_events_organizer/core/widgets/widgets.dart';
import 'package:volunteer_events_organizer/features/events/bloc/event_details_bloc.dart';
import 'package:volunteer_events_organizer/features/events/domain/task_item.dart';
import 'package:volunteer_events_organizer/features/events/presentation/widgets/person_avatar.dart';
import 'package:volunteer_events_organizer/features/events/presentation/widgets/status_tones.dart';

Future<void> showAssignTaskDialog(BuildContext context, TaskItem task) {
  final bloc = context.read<EventDetailsBloc>();
  return showDialog<void>(
    context: context,
    builder: (dialogContext) => BlocProvider.value(
      value: bloc,
      child: AssignTaskDialog(task: task),
    ),
  );
}

class AssignTaskDialog extends StatefulWidget {
  const AssignTaskDialog({super.key, required this.task});

  final TaskItem task;

  @override
  State<AssignTaskDialog> createState() => _AssignTaskDialogState();
}

class _AssignTaskDialogState extends State<AssignTaskDialog> {
  late String? _selectedUserId = widget.task.assigneeId;
  String? _errorMessage;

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
        final candidates = state.confirmedParticipants;
        int tasksOf(String userId) => state.tasks
            .where((t) => t.assigneeId == userId && !t.isDone)
            .length;

        return AlertDialog(
          backgroundColor: AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
          ),
          title: const Text('Призначити виконавця'),
          content: SizedBox(
            width: 440,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(AppSpacing.medium),
                  decoration: BoxDecoration(
                    color: AppColors.tile,
                    borderRadius: BorderRadius.circular(
                      AppSpacing.radiusMedium,
                    ),
                  ),
                  child: Row(
                    children: [
                      const Icon(
                        Icons.assignment_outlined,
                        color: AppColors.primary,
                      ),
                      const SizedBox(width: AppSpacing.small),
                      Expanded(
                        child: Text(
                          widget.task.title,
                          style: const TextStyle(fontWeight: FontWeight.w700),
                        ),
                      ),
                      StatusChip(
                        label: widget.task.priority.label,
                        tone: widget.task.priority.tone,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.small),
                const Text(
                  'Виконавцем може бути лише підтверджений учасник заходу.',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                if (_errorMessage != null) ...[
                  const SizedBox(height: AppSpacing.small),
                  ErrorBanner(message: _errorMessage!),
                ],
                const SizedBox(height: AppSpacing.small),
                Flexible(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxHeight: 288),
                    child: RadioGroup<String>(
                      groupValue: _selectedUserId,
                      onChanged: (value) =>
                          setState(() => _selectedUserId = value),
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: candidates.length,
                        itemBuilder: (context, index) {
                          final person = candidates[index];
                          final count = tasksOf(person.userId);
                          return RadioListTile<String>(
                            value: person.userId,
                            contentPadding: EdgeInsets.zero,
                            secondary: PersonAvatar(
                              initials: person.initials,
                              seed: person.userId,
                              size: 36,
                            ),
                            title: Text(
                              person.name,
                              style: const TextStyle(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            subtitle: Text(
                              '$count активних завдань',
                              style: const TextStyle(fontSize: 12),
                            ),
                          );
                        },
                      ),
                    ),
                  ),
                ),
                if (widget.task.assigneeId != null)
                  AppTextButton(
                    label: 'Зняти призначення',
                    icon: Icons.person_remove_outlined,
                    onPressed: state.isBusy
                        ? null
                        : () => context.read<EventDetailsBloc>().add(
                            TaskAssignRequested(widget.task.id, null),
                          ),
                  ),
              ],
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
              label: 'Призначити',
              isLoading: state.isBusy,
              onPressed: _selectedUserId == null
                  ? null
                  : () => context.read<EventDetailsBloc>().add(
                      TaskAssignRequested(widget.task.id, _selectedUserId),
                    ),
            ),
          ],
        );
      },
    );
  }
}
