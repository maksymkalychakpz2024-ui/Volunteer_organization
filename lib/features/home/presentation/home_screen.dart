import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volunteer_events_organizer/core/navigation/app_routes.dart';
import 'package:volunteer_events_organizer/core/theme/app_colors.dart';
import 'package:volunteer_events_organizer/core/theme/app_spacing.dart';
import 'package:volunteer_events_organizer/core/utils/date_format.dart';
import 'package:volunteer_events_organizer/core/utils/name_utils.dart';
import 'package:volunteer_events_organizer/core/widgets/widgets.dart';
import 'package:volunteer_events_organizer/features/auth/data/auth_repository.dart';
import 'package:volunteer_events_organizer/features/events/data/events_repository.dart';
import 'package:volunteer_events_organizer/features/events/domain/task_item.dart';
import 'package:volunteer_events_organizer/features/events/presentation/widgets/status_tones.dart';
import 'package:volunteer_events_organizer/features/home/bloc/home_bloc.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) =>
          HomeBloc(context.read<EventsRepository>())
            ..add(const HomeLoadRequested()),
      child: const _HomeView(),
    );
  }
}

class _HomeView extends StatelessWidget {
  const _HomeView();

  Future<void> _open(
    BuildContext context,
    String route, {
    Object? arguments,
  }) async {
    final bloc = context.read<HomeBloc>();
    await Navigator.of(context).pushNamed(route, arguments: arguments);
    if (!bloc.isClosed) bloc.add(const HomeLoadRequested(silent: true));
  }

  @override
  Widget build(BuildContext context) {
    return AppShell(
      section: AppSection.home,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.large),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: BlocBuilder<HomeBloc, HomeState>(
              builder: (context, state) {
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _Greeting(
                      onCreate: () => _open(context, AppRoutes.eventCreate),
                    ),
                    const SizedBox(height: AppSpacing.large),
                    if (state.status == HomeStatus.loading)
                      const LoadingView()
                    else if (state.status == HomeStatus.failure)
                      ErrorStateView(
                        message:
                            state.errorMessage ?? 'Не вдалося завантажити дані',
                        onRetry: () => context.read<HomeBloc>().add(
                          const HomeLoadRequested(),
                        ),
                      )
                    else ...[
                      LayoutBuilder(
                        builder: (context, constraints) {
                          final events = _UpcomingEventsCard(
                            state: state,
                            onOpen: (id) => _open(
                              context,
                              AppRoutes.eventDetails,
                              arguments: id,
                            ),
                          );
                          final tasks = _MyTasksCard(
                            state: state,
                            onOpen: (id) => _open(
                              context,
                              AppRoutes.eventDetails,
                              arguments: id,
                            ),
                          );

                          if (constraints.maxWidth >= 800) {
                            return Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Expanded(flex: 3, child: events),
                                const SizedBox(width: AppSpacing.large),
                                Expanded(flex: 2, child: tasks),
                              ],
                            );
                          }
                          return Column(
                            children: [
                              events,
                              const SizedBox(height: AppSpacing.large),
                              tasks,
                            ],
                          );
                        },
                      ),
                      const SizedBox(height: AppSpacing.large),
                      _StatsRow(state: state),
                    ],
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting({required this.onCreate});

  final VoidCallback onCreate;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    final firstName = splitDisplayName(
      AuthRepository.instance.currentUser?.displayName,
    ).first;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                firstName.isEmpty ? 'Вітаємо!' : 'Вітаємо, $firstName!',
                style: textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: AppSpacing.small),
              Text(
                'Ось що відбувається у ваших заходах',
                style: textTheme.bodyMedium?.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.medium),
        AppFilledButton(
          label: 'Створити захід',
          icon: Icons.add,
          onPressed: onCreate,
        ),
      ],
    );
  }
}

class _UpcomingEventsCard extends StatelessWidget {
  const _UpcomingEventsCard({required this.state, required this.onOpen});

  final HomeState state;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final events = state.data?.upcomingEvents ?? const [];

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Expanded(
                child: Text(
                  'Найближчі заходи',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                ),
              ),
              AppTextButton(
                label: 'Усі заходи',
                onPressed: () => AppShell.goTo(context, AppSection.events),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.medium),
          if (events.isEmpty)
            const _HintText('У вас поки немає заходів')
          else
            for (var i = 0; i < events.length; i++)
              Padding(
                padding: EdgeInsets.only(
                  bottom: i == events.length - 1 ? 0 : AppSpacing.medium,
                ),
                child: EventTile(
                  day: '${events[i].event.start.day}',
                  month: monthShort(events[i].event.start),
                  title: events[i].event.title,
                  place: events[i].event.place,
                  time: formatTime(events[i].event.start),
                  statusLabel: events[i].event.status.label,
                  onTap: () => onOpen(events[i].event.id),
                ),
              ),
        ],
      ),
    );
  }
}

class _MyTasksCard extends StatelessWidget {
  const _MyTasksCard({required this.state, required this.onOpen});

  final HomeState state;
  final ValueChanged<String> onOpen;

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<HomeBloc>();
    final tasks = state.filteredTasks;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Мої завдання',
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpacing.medium),
          Wrap(
            spacing: AppSpacing.small,
            runSpacing: AppSpacing.small,
            children: [
              AppFilterChip(
                label: 'Нові',
                selected: state.taskFilter == TaskStatus.newTask,
                onSelected: () =>
                    bloc.add(const HomeTaskFilterChanged(TaskStatus.newTask)),
              ),
              AppFilterChip(
                label: 'У роботі',
                selected: state.taskFilter == TaskStatus.inProgress,
                onSelected: () => bloc.add(
                  const HomeTaskFilterChanged(TaskStatus.inProgress),
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.medium),
          if (tasks.isEmpty)
            const _HintText('Немає завдань у цьому статусі')
          else
            for (var i = 0; i < tasks.length; i++)
              Padding(
                padding: EdgeInsets.only(
                  bottom: i == tasks.length - 1 ? 0 : AppSpacing.medium,
                ),
                child: TaskTile(
                  title: tasks[i].task.title,
                  eventTitle: tasks[i].eventTitle,
                  dueLabel: formatDue(tasks[i].task.due),
                  priorityLabel: tasks[i].task.priority.label,
                  priorityTone: tasks[i].task.priority.tone,
                  onTap: () => onOpen(tasks[i].task.eventId),
                ),
              ),
        ],
      ),
    );
  }
}

class _HintText extends StatelessWidget {
  const _HintText(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: AppSpacing.large),
      child: Center(
        child: Text(
          text,
          style: const TextStyle(color: AppColors.textSecondary),
        ),
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow({required this.state});

  final HomeState state;

  @override
  Widget build(BuildContext context) {
    final data = state.data;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: StatCard(
            value: '${data?.organizedCount ?? 0}',
            label: 'Заходів, які я організовую',
            icon: Icons.campaign_outlined,
          ),
        ),
        const SizedBox(width: AppSpacing.medium),
        Expanded(
          child: StatCard(
            value: '${data?.joinedCount ?? 0}',
            label: 'Заходів, де я учасник',
            icon: Icons.groups_outlined,
            iconBackground: AppColors.infoContainer,
            iconForeground: AppColors.info,
          ),
        ),
        const SizedBox(width: AppSpacing.medium),
        Expanded(
          child: StatCard(
            value: '${data?.activeTasksCount ?? 0}',
            label: 'Моїх активних завдань',
            icon: Icons.task_alt,
            iconBackground: AppColors.successContainer,
            iconForeground: AppColors.primary,
          ),
        ),
      ],
    );
  }
}
