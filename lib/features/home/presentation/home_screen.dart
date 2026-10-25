import 'package:flutter/material.dart';
import 'package:volunteer_events_organizer/core/data/mock_data.dart';
import 'package:volunteer_events_organizer/core/theme/app_colors.dart';
import 'package:volunteer_events_organizer/core/theme/app_spacing.dart';
import 'package:volunteer_events_organizer/core/utils/snackbars.dart';
import 'package:volunteer_events_organizer/core/widgets/widgets.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AppShell(
      section: AppSection.home,
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.large),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1120),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _Greeting(),
                const SizedBox(height: AppSpacing.large),
                LayoutBuilder(
                  builder: (context, constraints) {
                    const events = _UpcomingEventsCard();
                    const tasks = _MyTasksCard();

                    if (constraints.maxWidth >= 800) {
                      return const Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(flex: 3, child: events),
                          SizedBox(width: AppSpacing.large),
                          Expanded(flex: 2, child: tasks),
                        ],
                      );
                    }
                    return const Column(
                      children: [
                        events,
                        SizedBox(height: AppSpacing.large),
                        tasks,
                      ],
                    );
                  },
                ),
                const SizedBox(height: AppSpacing.large),
                const _StatsRow(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _Greeting extends StatelessWidget {
  const _Greeting();

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Вітаємо, ${MockData.user.greetingName}!',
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
          onPressed: () => showComingSoon(context),
        ),
      ],
    );
  }
}

class _UpcomingEventsCard extends StatelessWidget {
  const _UpcomingEventsCard();

  @override
  Widget build(BuildContext context) {
    const events = MockData.upcomingEvents;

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
                onPressed: () => showComingSoon(context),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.medium),
          for (var i = 0; i < events.length; i++)
            Padding(
              padding: EdgeInsets.only(
                bottom: i == events.length - 1 ? 0 : AppSpacing.medium,
              ),
              child: EventTile(
                day: events[i].day,
                month: events[i].month,
                title: events[i].title,
                place: events[i].place,
                time: events[i].time,
                statusLabel: events[i].status,
                onTap: () => showComingSoon(context),
              ),
            ),
        ],
      ),
    );
  }
}

class _MyTasksCard extends StatefulWidget {
  const _MyTasksCard();

  @override
  State<_MyTasksCard> createState() => _MyTasksCardState();
}

class _MyTasksCardState extends State<_MyTasksCard> {
  TaskStatus _filter = TaskStatus.newTask;

  String _priorityLabel(TaskPriority priority) {
    switch (priority) {
      case TaskPriority.high:
        return 'Високий';
      case TaskPriority.medium:
        return 'Середній';
      case TaskPriority.low:
        return 'Низький';
    }
  }

  Widget _filterChip(String label, TaskStatus status) {
    return FilterChip(
      label: Text(label),
      selected: _filter == status,
      showCheckmark: true,
      checkmarkColor: AppColors.primary,
      selectedColor: AppColors.primaryContainer,
      backgroundColor: AppColors.chip,
      side: BorderSide.none,
      shape: const StadiumBorder(),
      labelStyle: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w600,
        color: AppColors.textSecondary,
      ),
      onSelected: (_) => setState(() => _filter = status),
    );
  }

  @override
  Widget build(BuildContext context) {
    final tasks = MockData.myTasks.where((task) => task.status == _filter).toList();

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
              _filterChip('Нові', TaskStatus.newTask),
              _filterChip('У роботі', TaskStatus.inProgress),
            ],
          ),
          const SizedBox(height: AppSpacing.medium),
          for (var i = 0; i < tasks.length; i++)
            Padding(
              padding: EdgeInsets.only(
                bottom: i == tasks.length - 1 ? 0 : AppSpacing.medium,
              ),
              child: TaskTile(
                title: tasks[i].title,
                eventTitle: tasks[i].eventTitle,
                dueLabel: tasks[i].due,
                priorityLabel: _priorityLabel(tasks[i].priority),
                priorityTone: tasks[i].priority == TaskPriority.high
                    ? StatusChipTone.danger
                    : StatusChipTone.neutral,
                onTap: () => showComingSoon(context),
              ),
            ),
        ],
      ),
    );
  }
}

class _StatsRow extends StatelessWidget {
  const _StatsRow();

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: StatCard(
            value: '${MockData.organizedEventsCount}',
            label: 'Заходів, які я організовую',
            icon: Icons.campaign_outlined,
          ),
        ),
        const SizedBox(width: AppSpacing.medium),
        Expanded(
          child: StatCard(
            value: '${MockData.participantEventsCount}',
            label: 'Заходів, де я учасник',
            icon: Icons.groups_outlined,
            iconBackground: AppColors.infoContainer,
            iconForeground: AppColors.info,
          ),
        ),
        const SizedBox(width: AppSpacing.medium),
        Expanded(
          child: StatCard(
            value: '${MockData.activeTasksCount}',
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
