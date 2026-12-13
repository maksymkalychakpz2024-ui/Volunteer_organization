import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volunteer_events_organizer/core/theme/app_colors.dart';
import 'package:volunteer_events_organizer/core/theme/app_spacing.dart';
import 'package:volunteer_events_organizer/core/utils/date_format.dart';
import 'package:volunteer_events_organizer/core/utils/date_pickers.dart';
import 'package:volunteer_events_organizer/core/widgets/widgets.dart';
import 'package:volunteer_events_organizer/features/events/bloc/event_details_bloc.dart';
import 'package:volunteer_events_organizer/features/events/domain/task_item.dart';

class TaskFormArgs {
  const TaskFormArgs({required this.bloc, required this.eventId, this.taskId});

  final EventDetailsBloc bloc;
  final String eventId;

  final String? taskId;
}

class TaskFormScreen extends StatefulWidget {
  const TaskFormScreen({super.key, required this.eventId, this.taskId});

  final String eventId;
  final String? taskId;

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _dueController = TextEditingController();

  DateTime? _due;
  TaskPriority _priority = TaskPriority.medium;
  String? _errorMessage;

  bool get _isEditing => widget.taskId != null;

  @override
  void initState() {
    super.initState();
    final task = context.read<EventDetailsBloc>().state.taskById(widget.taskId);
    if (task != null) {
      _titleController.text = task.title;
      _descriptionController.text = task.description;
      _priority = task.priority;
      _setDue(task.due);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _dueController.dispose();
    super.dispose();
  }

  void _setDue(DateTime value) {
    _due = value;
    _dueController.text = formatDateTime(value);
  }

  Future<void> _pickDue() async {
    final picked = await pickDateTime(context, initial: _due);
    if (picked == null || !mounted) return;
    setState(() => _setDue(picked));
    _formKey.currentState?.validate();
  }

  void _submit() {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _errorMessage = null);
    context.read<EventDetailsBloc>().add(
      TaskSaveRequested(
        TaskDraft(
          id: widget.taskId,
          eventId: widget.eventId,
          title: _titleController.text.trim(),
          description: _descriptionController.text.trim(),
          due: _due!,
          priority: _priority,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      section: AppSection.events,
      child: BlocConsumer<EventDetailsBloc, DetailsState>(
        listenWhen: (previous, current) => previous.action != current.action,
        listener: (context, state) {
          final action = state.action;
          if (action is DetailsSuccessAction) {
            Navigator.of(context).pop();
          } else if (action is DetailsFailureAction) {
            setState(() => _errorMessage = action.message);
          }
        },
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.all(AppSpacing.large),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: AppCard(
                  child: Form(
                    key: _formKey,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isEditing ? 'РЕДАГУВАННЯ ЗАВДАННЯ' : 'НОВЕ ЗАВДАННЯ',
                          style: const TextStyle(
                            fontSize: 11,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 1,
                            color: AppColors.textSecondary,
                          ),
                        ),
                        const SizedBox(height: AppSpacing.xs),
                        Text(
                          _isEditing ? 'Редагувати завдання' : 'Нове завдання',
                          style: Theme.of(context).textTheme.headlineSmall
                              ?.copyWith(fontWeight: FontWeight.w800),
                        ),
                        const SizedBox(height: AppSpacing.large),
                        if (_errorMessage != null) ...[
                          ErrorBanner(message: _errorMessage!),
                          const SizedBox(height: AppSpacing.medium),
                        ],
                        AppTextField(
                          controller: _titleController,
                          label: 'Назва завдання *',
                          helperText:
                              'Наприклад: Зібрати контейнери для сміття',
                          enabled: !state.isBusy,
                          textInputAction: TextInputAction.next,
                          textCapitalization: TextCapitalization.sentences,
                          validator: (value) {
                            final text = value?.trim() ?? '';
                            if (text.isEmpty) return 'Введіть назву завдання';
                            if (text.length < 3) return 'Мінімум 3 символи';
                            if (text.length > 120)
                              return 'Максимум 120 символів';
                            return null;
                          },
                        ),
                        const SizedBox(height: AppSpacing.medium),
                        AppTextField(
                          controller: _descriptionController,
                          label: 'Опис',
                          minLines: 3,
                          maxLines: 5,
                          enabled: !state.isBusy,
                          textCapitalization: TextCapitalization.sentences,
                          validator: (value) => (value?.length ?? 0) > 500
                              ? 'Максимум 500 символів'
                              : null,
                        ),
                        const SizedBox(height: AppSpacing.medium),
                        AppTextField(
                          controller: _dueController,
                          label: 'Термін виконання *',
                          helperText: 'Формат: ДД.ММ.РРРР, ГГ:ХХ',
                          prefixIcon: Icons.calendar_today_outlined,
                          suffixIcon: Icons.edit_calendar_outlined,
                          readOnly: true,
                          enabled: !state.isBusy,
                          onTap: _pickDue,
                          validator: (_) =>
                              _due == null ? 'Оберіть термін виконання' : null,
                        ),
                        const SizedBox(height: AppSpacing.medium),
                        DropdownButtonFormField<TaskPriority>(
                          initialValue: _priority,
                          decoration: InputDecoration(
                            labelText: 'Пріоритет',
                            filled: true,
                            fillColor: AppColors.surface,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(
                                AppSpacing.radiusMedium,
                              ),
                            ),
                          ),
                          items: [
                            for (final priority in TaskPriority.values)
                              DropdownMenuItem(
                                value: priority,
                                child: Text(priority.label),
                              ),
                          ],
                          onChanged: state.isBusy
                              ? null
                              : (value) {
                                  if (value != null)
                                    setState(() => _priority = value);
                                },
                        ),
                        const SizedBox(height: AppSpacing.large),
                        const Divider(),
                        const SizedBox(height: AppSpacing.medium),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.end,
                          children: [
                            AppTextButton(
                              label: 'Скасувати',
                              onPressed: state.isBusy
                                  ? null
                                  : () => Navigator.of(context).pop(),
                            ),
                            const SizedBox(width: AppSpacing.small),
                            AppFilledButton(
                              label: _isEditing
                                  ? 'Зберегти'
                                  : 'Створити завдання',
                              icon: _isEditing ? Icons.check : Icons.add,
                              isLoading: state.isBusy,
                              onPressed: _submit,
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
