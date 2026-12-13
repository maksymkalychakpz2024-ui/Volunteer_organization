import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volunteer_events_organizer/core/navigation/app_routes.dart';
import 'package:volunteer_events_organizer/core/theme/app_colors.dart';
import 'package:volunteer_events_organizer/core/theme/app_spacing.dart';
import 'package:volunteer_events_organizer/core/utils/snackbars.dart';
import 'package:volunteer_events_organizer/core/widgets/widgets.dart';
import 'package:volunteer_events_organizer/features/events/bloc/event_details_bloc.dart';
import 'package:volunteer_events_organizer/features/events/bloc/events_bloc.dart';
import 'package:volunteer_events_organizer/features/events/data/events_repository.dart';
import 'package:volunteer_events_organizer/features/events/presentation/widgets/event_cover.dart';
import 'package:volunteer_events_organizer/features/events/presentation/widgets/overview_tab.dart';
import 'package:volunteer_events_organizer/features/events/presentation/widgets/participants_tab.dart';
import 'package:volunteer_events_organizer/features/events/presentation/widgets/status_tones.dart';
import 'package:volunteer_events_organizer/features/events/presentation/widgets/tasks_tab.dart';

class EventDetailsScreen extends StatelessWidget {
  const EventDetailsScreen({
    super.key,
    required this.eventId,
    this.initialTab = 0,
  });

  final String eventId;

  final int initialTab;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          EventDetailsBloc(context.read<EventsRepository>(), eventId)
            ..add(const DetailsLoadRequested()),
      child: _DetailsView(eventId: eventId, initialTab: initialTab),
    );
  }
}

class _DetailsView extends StatefulWidget {
  const _DetailsView({required this.eventId, required this.initialTab});

  final String eventId;
  final int initialTab;

  @override
  State<_DetailsView> createState() => _DetailsViewState();
}

class _DetailsViewState extends State<_DetailsView> {
  late int _tab = widget.initialTab;

  void _goBack() {
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop();
    } else {
      navigator.pushReplacementNamed(AppRoutes.events);
    }
  }

  void _onDetailsAction(BuildContext context, DetailsState state) {
    final action = state.action;
    switch (action) {
      case DetailsSuccessAction(:final message):
        showInfoSnackBar(context, message);
      case DetailsFailureAction(:final message):
        if (ModalRoute.of(context)?.isCurrent ?? false)
          showInfoSnackBar(context, message);
      case null:
        break;
    }
  }

  void _onEventsAction(BuildContext context, EventsState state) {
    final action = state.action;
    switch (action) {
      case EventDeletedAction(:final eventId) when eventId == widget.eventId:
        final messenger = ScaffoldMessenger.of(context);
        _goBack();
        showMessengerSnackBar(messenger, 'Захід видалено');
      case EventsFailureAction(:final message):
        if (ModalRoute.of(context)?.isCurrent ?? false)
          showInfoSnackBar(context, message);
      default:
        break;
    }
  }

  Future<void> _confirmDelete(DetailsState state) async {
    final event = state.event!;
    final confirmed = await showConfirmDialog(
      context,
      title: 'Видалити захід?',
      message:
          'Захід «${event.title}», його список учасників і всі завдання '
          'буде видалено безповоротно. Цю дію неможливо скасувати.',
      chips: [
        '${state.participants.length} учасників',
        '${state.tasks.length} завдань',
      ],
    );
    if (confirmed && mounted) {
      context.read<EventsBloc>().add(EventDeleteRequested(event.id));
    }
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      section: AppSection.events,
      child: MultiBlocListener(
        listeners: [
          BlocListener<EventDetailsBloc, DetailsState>(
            listenWhen: (previous, current) =>
                previous.action != current.action,
            listener: _onDetailsAction,
          ),
          BlocListener<EventsBloc, EventsState>(
            listenWhen: (previous, current) =>
                previous.action != current.action,
            listener: _onEventsAction,
          ),
        ],
        child: BlocBuilder<EventDetailsBloc, DetailsState>(
          builder: (context, state) {
            switch (state.status) {
              case DetailsStatus.loading:
                return const LoadingView(label: 'Завантаження заходу…');
              case DetailsStatus.failure:
                return Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ErrorStateView(
                      message:
                          state.errorMessage ?? 'Не вдалося завантажити захід',
                      onRetry: () => context.read<EventDetailsBloc>().add(
                        const DetailsLoadRequested(),
                      ),
                    ),
                    AppTextButton(
                      label: 'До списку заходів',
                      icon: Icons.arrow_back,
                      onPressed: _goBack,
                    ),
                  ],
                );
              case DetailsStatus.loaded:
                return _buildLoaded(context, state);
            }
          },
        ),
      ),
    );
  }

  Widget _buildLoaded(BuildContext context, DetailsState state) {
    final event = state.event!;
    final eventsSaving = context.select(
      (EventsBloc bloc) => bloc.state.isSaving,
    );

    return SingleChildScrollView(
      padding: const EdgeInsets.all(AppSpacing.large),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1120),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppTextButton(
                label: 'До списку заходів',
                icon: Icons.arrow_back,
                onPressed: _goBack,
              ),
              const SizedBox(height: AppSpacing.small),
              EventCover(
                seed: event.id,
                imageUrl: event.coverUrl,
                height: 200,
                dimmed: !event.status.isActive,
                borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
              ),
              const SizedBox(height: AppSpacing.large),
              Wrap(
                spacing: AppSpacing.medium,
                runSpacing: AppSpacing.medium,
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Wrap(
                    spacing: AppSpacing.medium,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      Text(
                        event.title,
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(fontWeight: FontWeight.w800),
                      ),
                      StatusChip(
                        label: event.status.label,
                        tone: event.status.tone,
                      ),
                    ],
                  ),
                  if (state.isOrganizer)
                    Wrap(
                      spacing: AppSpacing.small,
                      children: [
                        AppTonalButton(
                          label: 'Редагувати',
                          icon: Icons.edit_outlined,
                          onPressed: eventsSaving
                              ? null
                              : () async {
                                  final detailsBloc = context
                                      .read<EventDetailsBloc>();
                                  await Navigator.of(context).pushNamed(
                                    AppRoutes.eventEdit,
                                    arguments: event.id,
                                  );

                                  if (mounted) {
                                    detailsBloc.add(
                                      const DetailsLoadRequested(silent: true),
                                    );
                                  }
                                },
                        ),
                        AppTonalButton(
                          label: 'Видалити',
                          icon: Icons.delete_outline,
                          backgroundColor: AppColors.errorContainer,
                          foregroundColor: AppColors.error,
                          onPressed: eventsSaving
                              ? null
                              : () => _confirmDelete(state),
                        ),
                      ],
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.large),
              _TabBar(
                selected: _tab,
                labels: [
                  'Огляд',
                  'Учасники (${state.participants.length})',
                  'Завдання (${state.tasks.length})',
                ],
                onSelected: (index) => setState(() => _tab = index),
              ),
              const SizedBox(height: AppSpacing.large),
              switch (_tab) {
                1 => ParticipantsTab(state: state),
                2 => TasksTab(state: state),
                _ => OverviewTab(
                  state: state,
                  onOpenParticipants: () => setState(() => _tab = 1),
                  onOpenTasks: () => setState(() => _tab = 2),
                ),
              },
            ],
          ),
        ),
      ),
    );
  }
}

class _TabBar extends StatelessWidget {
  const _TabBar({
    required this.selected,
    required this.labels,
    required this.onSelected,
  });

  final int selected;
  final List<String> labels;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.xs),
      decoration: BoxDecoration(
        color: AppColors.chip.withValues(alpha: 0.6),
        borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
      ),
      child: Row(
        children: [
          for (var i = 0; i < labels.length; i++)
            Expanded(
              child: Material(
                color: i == selected ? AppColors.surface : Colors.transparent,
                borderRadius: BorderRadius.circular(AppSpacing.medium),
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppSpacing.medium),
                  onTap: () => onSelected(i),
                  child: SizedBox(
                    height: AppSpacing.controlHeight,
                    child: Center(
                      child: Text(
                        labels[i],
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: i == selected
                              ? FontWeight.w700
                              : FontWeight.w500,
                          color: i == selected
                              ? AppColors.primary
                              : AppColors.textSecondary,
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
