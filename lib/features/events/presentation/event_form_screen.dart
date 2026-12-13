import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volunteer_events_organizer/core/navigation/app_routes.dart';
import 'package:volunteer_events_organizer/core/theme/app_colors.dart';
import 'package:volunteer_events_organizer/core/theme/app_spacing.dart';
import 'package:volunteer_events_organizer/core/utils/date_format.dart';
import 'package:volunteer_events_organizer/core/utils/date_pickers.dart';
import 'package:volunteer_events_organizer/core/utils/snackbars.dart';
import 'package:volunteer_events_organizer/core/widgets/widgets.dart';
import 'package:volunteer_events_organizer/features/events/bloc/create_event_bloc.dart';
import 'package:volunteer_events_organizer/features/events/bloc/events_bloc.dart';
import 'package:volunteer_events_organizer/features/events/bloc/update_event_bloc.dart';
import 'package:volunteer_events_organizer/features/events/data/events_repository.dart';
import 'package:volunteer_events_organizer/features/events/domain/event.dart';
import 'package:volunteer_events_organizer/features/media/presentation/image_upload_field.dart';

class EventFormScreen extends StatefulWidget {
  const EventFormScreen({super.key, this.eventId});

  final String? eventId;

  @override
  State<EventFormScreen> createState() => _EventFormScreenState();
}

class _EventFormScreenState extends State<EventFormScreen> {
  Future<VolunteerEvent>? _eventFuture;

  @override
  void initState() {
    super.initState();
    final id = widget.eventId;
    if (id != null) {
      _eventFuture = context.read<EventsRepository>().getEvent(id);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      section: AppSection.events,
      child: _eventFuture == null
          ? const _EventForm()
          : FutureBuilder<VolunteerEvent>(
              future: _eventFuture,
              builder: (context, snapshot) {
                if (snapshot.connectionState != ConnectionState.done) {
                  return const LoadingView();
                }
                if (snapshot.hasError || !snapshot.hasData) {
                  return const EmptyStateView(
                    icon: Icons.error_outline,
                    title: 'Захід не знайдено',
                    message: 'Можливо, його вже видалено.',
                  );
                }
                return _EventForm(initial: snapshot.data);
              },
            ),
    );
  }
}

class _EventForm extends StatefulWidget {
  const _EventForm({this.initial});

  final VolunteerEvent? initial;

  @override
  State<_EventForm> createState() => _EventFormState();
}

class _EventFormState extends State<_EventForm> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  final _placeController = TextEditingController();
  final _startController = TextEditingController();
  final _endController = TextEditingController();
  final _maxController = TextEditingController();

  DateTime? _start;
  DateTime? _end;
  EventStatus _status = EventStatus.planned;
  String? _coverUrl;
  String? _errorMessage;

  bool get _isEditing => widget.initial != null;

  @override
  void initState() {
    super.initState();
    final event = widget.initial;
    if (event != null) {
      _titleController.text = event.title;
      _descriptionController.text = event.description;
      _placeController.text = event.place;
      _maxController.text = event.maxParticipants?.toString() ?? '';
      _status = event.status;
      _coverUrl = event.coverUrl;
      _setStart(event.start);
      _setEnd(event.end);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _placeController.dispose();
    _startController.dispose();
    _endController.dispose();
    _maxController.dispose();
    super.dispose();
  }

  void _setStart(DateTime value) {
    _start = value;
    _startController.text = formatDateTime(value);
  }

  void _setEnd(DateTime value) {
    _end = value;
    _endController.text = formatDateTime(value);
  }

  Future<void> _pickStart() async {
    final picked = await pickDateTime(context, initial: _start);
    if (picked == null || !mounted) return;
    setState(() {
      _setStart(picked);

      if (_end == null || _end!.isBefore(picked)) {
        _setEnd(picked.add(const Duration(hours: 2)));
      }
    });
    _formKey.currentState?.validate();
  }

  Future<void> _pickEnd() async {
    final picked = await pickDateTime(context, initial: _end ?? _start);
    if (picked == null || !mounted) return;
    setState(() => _setEnd(picked));
    _formKey.currentState?.validate();
  }

  EventDraft _buildDraft() {
    final maxText = _maxController.text.trim();
    return EventDraft(
      title: _titleController.text.trim(),
      description: _descriptionController.text.trim(),
      place: _placeController.text.trim(),
      start: _start!,
      end: _end!,
      maxParticipants: maxText.isEmpty ? null : int.parse(maxText),
      status: _status,
      coverUrl: _coverUrl,
    );
  }

  void _submit(BuildContext context) {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _errorMessage = null);
    final initial = widget.initial;
    if (initial == null) {
      context.read<CreateEventBloc>().add(CreateEventRequested(_buildDraft()));
    } else {
      context.read<UpdateEventBloc>().add(
        UpdateEventRequested(initial.id, _buildDraft()),
      );
    }
  }

  void _reloadList(BuildContext context) {
    context.read<EventsBloc>().add(const EventsLoadRequested());
  }

  void _onCreateState(BuildContext context, CreateEventState state) {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    switch (state) {
      case EventCreateSuccessState(:final event):
        _reloadList(context);
        navigator.pushReplacementNamed(
          AppRoutes.eventDetails,
          arguments: event.id,
        );
        showMessengerSnackBar(messenger, 'Захід створено');
      case EventCreateErrorState(:final message):
        setState(() => _errorMessage = message);
      default:
        break;
    }
  }

  void _onUpdateState(BuildContext context, UpdateEventState state) {
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    switch (state) {
      case EventUpdateSuccessState():
        _reloadList(context);
        navigator.pop();
        showMessengerSnackBar(messenger, 'Зміни збережено');
      case EventUpdateErrorState(:final message):
        setState(() => _errorMessage = message);
      default:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isEditing) {
      return BlocProvider(
        create: (context) => UpdateEventBloc(context.read<EventsRepository>()),
        child: BlocConsumer<UpdateEventBloc, UpdateEventState>(
          listener: _onUpdateState,
          builder: (context, state) =>
              _buildForm(context, saving: state is EventUpdatingState),
        ),
      );
    }
    return BlocProvider(
      create: (context) => CreateEventBloc(context.read<EventsRepository>()),
      child: BlocConsumer<CreateEventBloc, CreateEventState>(
        listener: _onCreateState,
        builder: (context, state) =>
            _buildForm(context, saving: state is EventCreatingState),
      ),
    );
  }

  Widget _buildForm(BuildContext context, {required bool saving}) {
    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.large),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 640),
          child: AppCard(
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _isEditing
                        ? 'РЕДАГУВАННЯ ІНІЦІАТИВИ'
                        : 'СТВОРЕННЯ ІНІЦІАТИВИ',
                    style: const TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  Text(
                    _isEditing
                        ? 'Редагування заходу'
                        : 'Новий волонтерський захід',
                    style: Theme.of(context).textTheme.headlineSmall
                        ?.copyWith(fontWeight: FontWeight.w800),
                  ),
                  const SizedBox(height: AppSpacing.large),
                  ImageUploadField(
                    folder:
                        'covers/${context.read<EventsRepository>().currentUserId}',
                    imageUrl: _coverUrl,
                    enabled: !saving,
                    onChanged: (url) => setState(() => _coverUrl = url),
                  ),
                  const SizedBox(height: AppSpacing.large),
                  if (_errorMessage != null) ...[
                    ErrorBanner(message: _errorMessage!),
                    const SizedBox(height: AppSpacing.medium),
                  ],
                  AppTextField(
                    controller: _titleController,
                    label: 'Назва заходу *',
                    helperText: 'Наприклад: Прибирання міського парку',
                    enabled: !saving,
                    textInputAction: TextInputAction.next,
                    textCapitalization: TextCapitalization.sentences,
                    validator: (value) {
                      final text = value?.trim() ?? '';
                      if (text.isEmpty) return 'Введіть назву заходу';
                      if (text.length < 3) return 'Мінімум 3 символи';
                      if (text.length > 100) return 'Максимум 100 символів';
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.medium),
                  AppTextField(
                    controller: _descriptionController,
                    label: 'Опис',
                    helperText:
                        'Розкажіть, що відбуватиметься і що взяти з собою',
                    minLines: 4,
                    maxLines: 6,
                    enabled: !saving,
                    textCapitalization: TextCapitalization.sentences,
                    validator: (value) => (value?.length ?? 0) > 1000
                        ? 'Максимум 1000 символів'
                        : null,
                  ),
                  const SizedBox(height: AppSpacing.medium),
                  AppTextField(
                    controller: _placeController,
                    label: 'Місце проведення *',
                    helperText: 'Вкажіть адресу, орієнтир або онлайн-посилання',
                    prefixIcon: Icons.place_outlined,
                    enabled: !saving,
                    textInputAction: TextInputAction.next,
                    validator: (value) {
                      final text = value?.trim() ?? '';
                      if (text.isEmpty) return 'Вкажіть місце проведення';
                      if (text.length > 150) return 'Максимум 150 символів';
                      return null;
                    },
                  ),
                  const SizedBox(height: AppSpacing.medium),
                  LayoutBuilder(
                    builder: (context, constraints) {
                      final start = AppTextField(
                        controller: _startController,
                        label: 'Початок *',
                        helperText: 'ДД.ММ.РРРР, ГГ:ХХ',
                        suffixIcon: Icons.calendar_today_outlined,
                        readOnly: true,
                        enabled: !saving,
                        onTap: _pickStart,
                        validator: (_) =>
                            _start == null ? 'Оберіть дату початку' : null,
                      );
                      final end = AppTextField(
                        controller: _endController,
                        label: 'Завершення *',
                        helperText: 'ДД.ММ.РРРР, ГГ:ХХ',
                        suffixIcon: Icons.calendar_today_outlined,
                        readOnly: true,
                        enabled: !saving,
                        onTap: _pickEnd,
                        validator: (_) {
                          if (_end == null) return 'Оберіть дату завершення';
                          if (_start != null && _end!.isBefore(_start!)) {
                            return 'Завершення не може бути раніше за початок';
                          }
                          return null;
                        },
                      );
                      if (constraints.maxWidth < 480) {
                        return Column(
                          children: [
                            start,
                            const SizedBox(height: AppSpacing.medium),
                            end,
                          ],
                        );
                      }
                      return Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(child: start),
                          const SizedBox(width: AppSpacing.medium),
                          Expanded(child: end),
                        ],
                      );
                    },
                  ),
                  const SizedBox(height: AppSpacing.medium),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_isEditing) ...[
                        Expanded(
                          child: DropdownButtonFormField<EventStatus>(
                            initialValue: _status,
                            decoration: InputDecoration(
                              labelText: 'Статус',
                              filled: true,
                              fillColor: AppColors.surface,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(
                                  AppSpacing.radiusMedium,
                                ),
                              ),
                            ),
                            items: [
                              for (final status in EventStatus.values)
                                DropdownMenuItem(
                                  value: status,
                                  child: Text(status.label),
                                ),
                            ],
                            onChanged: saving
                                ? null
                                : (value) {
                                    if (value != null)
                                      setState(() => _status = value);
                                  },
                          ),
                        ),
                        const SizedBox(width: AppSpacing.medium),
                      ],
                      Expanded(
                        child: AppTextField(
                          controller: _maxController,
                          label: 'Максимум учасників',
                          helperText: 'Необов’язково. Залиште порожнім, якщо ліміту немає',
                          suffixIcon: Icons.groups_outlined,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                          ],
                          enabled: !saving,
                          validator: (value) {
                            final text = value?.trim() ?? '';
                            if (text.isEmpty) return null;
                            final number = int.tryParse(text);
                            if (number == null || number < 1) {
                              return 'Введіть число більше за 0';
                            }
                            if (number > 10000) return 'Занадто велике число';
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.large),
                  const Divider(),
                  const SizedBox(height: AppSpacing.medium),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      AppTextButton(
                        label: 'Скасувати',
                        onPressed: saving
                            ? null
                            : () => Navigator.of(context).pop(),
                      ),
                      const SizedBox(width: AppSpacing.small),
                      AppFilledButton(
                        label: _isEditing ? 'Зберегти' : 'Створити захід',
                        icon: _isEditing ? Icons.check : Icons.add,
                        isLoading: saving,
                        onPressed: () => _submit(context),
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
  }
}
