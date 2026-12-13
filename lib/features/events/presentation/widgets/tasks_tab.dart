import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volunteer_events_organizer/core/navigation/app_routes.dart';
import 'package:volunteer_events_organizer/core/theme/app_colors.dart';
import 'package:volunteer_events_organizer/core/theme/app_spacing.dart';
import 'package:volunteer_events_organizer/core/utils/date_format.dart';
import 'package:volunteer_events_organizer/core/widgets/widgets.dart';
import 'package:volunteer_events_organizer/features/events/bloc/event_details_bloc.dart';
import 'package:volunteer_events_organizer/features/events/domain/task_item.dart';
import 'package:volunteer_events_organizer/features/events/presentation/task_form_screen.dart';
import 'package:volunteer_events_organizer/features/events/presentation/widgets/assign_task_dialog.dart';
import 'package:volunteer_events_organizer/features/events/presentation/widgets/person_avatar.dart';
import 'package:volunteer_events_organizer/features/events/presentation/widgets/status_tones.dart';

class TasksTab extends StatelessWidget {
  const TasksTab({super.key, required this.state});

  final DetailsState state;

  void _openForm(BuildContext context, {TaskItem? task}) {
    Navigator.of(context).pushNamed(
      AppRoutes.taskForm,
      arguments: TaskFormArgs(
        bloc: context.read<EventDetailsBloc>(),
        eventId: state.event!.id,
        taskId: task?.id,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<EventDetailsBloc>();
    final total = state.tasks.length;
    final ratio = total == 0 ? 0.0 : state.doneTasksCount / total;
    final tasks = state.visibleTasks;
    final knownAssignees = <String?>{
      null,
      DetailsState.unassigned,
      ...state.confirmedParticipants.map((p) => p.userId),
    };
    final selectedAssignee = knownAssignees.contains(state.assigneeFilter)
        ? state.assigneeFilter
        : null;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppCard(
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '${state.doneTasksCount} з $total виконано',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.small),
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 320),
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(AppSpacing.small),
                        child: LinearProgressIndicator(
                          value: ratio,
                          minHeight: 8,
                          backgroundColor: AppColors.chip,
                          color: AppColors.primary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              if (state.isOrganizer)
                AppFilledButton(
                  label: 'Додати завдання',
                  icon: Icons.playlist_add,
                  onPressed: state.isBusy ? null : () => _openForm(context),
                ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.medium),
        Wrap(
          spacing: AppSpacing.small,
          runSpacing: AppSpacing.small,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            AppFilterChip(
              label: 'Усі',
              selected: state.taskStatusFilter == null,
              onSelected: () => bloc.add(const TaskStatusFilterChanged(null)),
            ),
            for (final status in TaskStatus.values)
              AppFilterChip(
                label: status.label,
                selected: state.taskStatusFilter == status,
                onSelected: () => bloc.add(TaskStatusFilterChanged(status)),
              ),
            const SizedBox(
              height: AppSpacing.large,
              child: VerticalDivider(width: AppSpacing.medium),
            ),
            const Icon(
              Icons.person_outline,
              size: 18,
              color: AppColors.textSecondary,
            ),
            DropdownButtonHideUnderline(
              child: DropdownButton<String?>(
                value: selectedAssignee,
                hint: const Text('Усі виконавці'),
                borderRadius: BorderRadius.circular(AppSpacing.medium),
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimary,
                ),
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('Усі виконавці'),
                  ),
                  const DropdownMenuItem<String?>(
                    value: DetailsState.unassigned,
                    child: Text('Не призначені'),
                  ),
                  for (final person in state.confirmedParticipants)
                    DropdownMenuItem<String?>(
                      value: person.userId,
                      child: Text(person.name),
                    ),
                ],
                onChanged: (value) =>
                    bloc.add(TaskAssigneeFilterChanged(value)),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.medium),
        if (tasks.isEmpty)
          AppCard(
            child: EmptyStateView(
              icon: Icons.checklist_outlined,
              title: total == 0 ? 'Завдань ще немає' : 'Нічого не знайдено',
              message: total == 0
                  ? (state.isOrganizer
                        ? 'Додайте перше завдання та призначте виконавця.'
                        : 'Організатор ще не додав завдань.')
                  : 'Спробуйте змінити фільтри.',
            ),
          )
        else
          AppCard(
            padding: EdgeInsets.zero,
            child: ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: tasks.length,
              separatorBuilder: (context, index) => const Divider(),
              itemBuilder: (context, index) => _TaskRow(
                task: tasks[index],
                state: state,
                onEdit: () => _openForm(context, task: tasks[index]),
              ),
            ),
          ),
      ],
    );
  }
}

class _TaskRow extends StatelessWidget {
  const _TaskRow({
    required this.task,
    required this.state,
    required this.onEdit,
  });

  final TaskItem task;
  final DetailsState state;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<EventDetailsBloc>();
    final assignee = state.participantById(task.assigneeId);
    final canChangeStatus =
        !state.isBusy &&
        (state.isOrganizer || task.assigneeId == state.currentUserId);

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.small,
        vertical: AppSpacing.small,
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: canChangeStatus
                ? 'Змінити статус: ${task.status.next.label}'
                : task.status.label,
            onPressed: canChangeStatus
                ? () => bloc.add(TaskStatusChanged(task.id, task.status.next))
                : null,
            icon: Icon(
              switch (task.status) {
                TaskStatus.newTask => Icons.radio_button_unchecked,
                TaskStatus.inProgress => Icons.timelapse,
                TaskStatus.done => Icons.check_circle,
              },
              color: task.isDone ? AppColors.primary : AppColors.textSecondary,
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  task.title,
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                    color: task.isDone
                        ? AppColors.textSecondary
                        : AppColors.textPrimary,
                    decoration: task.isDone ? TextDecoration.lineThrough : null,
                  ),
                ),
                const SizedBox(height: AppSpacing.xs),
                Row(
                  children: [
                    if (assignee != null) ...[
                      PersonAvatar(
                        initials: assignee.initials,
                        seed: assignee.userId,
                        size: 20,
                      ),
                      const SizedBox(width: AppSpacing.small),
                      Flexible(
                        child: Text(
                          assignee.userId == state.currentUserId
                              ? '${assignee.name} (Ви)'
                              : assignee.name,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 12,
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ),
                    ] else ...[
                      const Icon(
                        Icons.person_off_outlined,
                        size: 16,
                        color: AppColors.textSecondary,
                      ),
                      const SizedBox(width: AppSpacing.xs),
                      const Text(
                        'Не призначено',
                        style: TextStyle(
                          fontSize: 12,
                          fontStyle: FontStyle.italic,
                          color: AppColors.textSecondary,
                        ),
                      ),
                    ],
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.small),
          Text(
            formatDue(task.due),
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(width: AppSpacing.small),
          StatusChip(label: task.priority.label, tone: task.priority.tone),
          const SizedBox(width: AppSpacing.small),
          SizedBox(
            width: 88,
            child: Align(
              alignment: Alignment.centerLeft,
              child: StatusChip(
                label: task.status.label,
                tone: task.status.tone,
              ),
            ),
          ),
          SizedBox(width: 48, child: state.isOrganizer ? _menu(context) : null),
        ],
      ),
    );
  }

  Widget _menu(BuildContext context) {
    final bloc = context.read<EventDetailsBloc>();

    return PopupMenuButton<String>(
      tooltip: 'Дії',
      enabled: !state.isBusy,
      icon: const Icon(Icons.more_vert),
      onSelected: (value) async {
        switch (value) {
          case 'edit':
            onEdit();
          case 'assign':
            await showAssignTaskDialog(context, task);
          case 'delete':
            final confirmed = await showConfirmDialog(
              context,
              title: 'Видалити завдання?',
              message: 'Завдання «${task.title}» буде видалено безповоротно.',
              icon: Icons.delete_outline,
            );
            if (confirmed) bloc.add(TaskDeleteRequested(task.id));
        }
      },
      itemBuilder: (context) => const [
        PopupMenuItem(value: 'edit', child: Text('Редагувати')),
        PopupMenuItem(value: 'assign', child: Text('Призначити')),
        PopupMenuItem(value: 'delete', child: Text('Видалити')),
      ],
    );
  }
}
