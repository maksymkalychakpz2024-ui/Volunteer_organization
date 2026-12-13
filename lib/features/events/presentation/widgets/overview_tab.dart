import 'package:flutter/material.dart';
import 'package:volunteer_events_organizer/core/theme/app_colors.dart';
import 'package:volunteer_events_organizer/core/theme/app_spacing.dart';
import 'package:volunteer_events_organizer/core/utils/date_format.dart';
import 'package:volunteer_events_organizer/core/widgets/widgets.dart';
import 'package:volunteer_events_organizer/features/events/bloc/event_details_bloc.dart';

class OverviewTab extends StatelessWidget {
  const OverviewTab({
    super.key,
    required this.state,
    required this.onOpenParticipants,
    required this.onOpenTasks,
  });

  final DetailsState state;
  final VoidCallback onOpenParticipants;
  final VoidCallback onOpenTasks;

  @override
  Widget build(BuildContext context) {
    final event = state.event!;

    final about = AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionTitle(icon: Icons.info_outline, title: 'Про захід'),
          const SizedBox(height: AppSpacing.medium),
          Text(
            event.description.isEmpty ? 'Опис не додано.' : event.description,
            style: const TextStyle(fontSize: 14, height: 1.5),
          ),
        ],
      ),
    );

    final organizer = state.participantById(event.organizerId);
    final details = AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionTitle(icon: Icons.event_note_outlined, title: 'Деталі'),
          const SizedBox(height: AppSpacing.medium),
          Wrap(
            spacing: AppSpacing.medium,
            runSpacing: AppSpacing.medium,
            children: [
              _DetailTile(
                icon: Icons.schedule,
                label: 'Початок',
                value: formatLongDateTime(event.start),
              ),
              _DetailTile(
                icon: Icons.event_available_outlined,
                label: 'Завершення',
                value: formatLongDateTime(event.end),
              ),
              _DetailTile(
                icon: Icons.place_outlined,
                label: 'Місце',
                value: event.place,
              ),
              _DetailTile(
                icon: Icons.person_outline,
                label: 'Організатор',
                value: organizer == null
                    ? '—'
                    : '${organizer.name}${state.isOrganizer ? ' (Ви)' : ''}',
              ),
            ],
          ),
        ],
      ),
    );

    final max = state.maxParticipants;
    final participantsRatio = max == null || max == 0
        ? null
        : (state.registeredCount / max).clamp(0.0, 1.0);
    final participantsCard = _SummaryCard(
      title: 'Учасники',
      value: max == null
          ? '${state.registeredCount}'
          : '${state.registeredCount} / $max',
      caption: max == null ? 'ліміт не встановлено' : 'зареєстровано учасників',
      progress: participantsRatio,
      buttonLabel: 'Переглянути всіх',
      onPressed: onOpenParticipants,
    );

    final total = state.tasks.length;
    final tasksCard = _SummaryCard(
      title: 'Завдання',
      value: total == 0 ? '0' : '${state.doneTasksCount} з $total виконано',
      caption: total == 0
          ? 'завдань ще немає'
          : '${(state.doneTasksCount * 100 / total).round()}% завдань закрито',
      progress: total == 0 ? null : state.doneTasksCount / total,
      buttonLabel: 'Усі завдання',
      onPressed: onOpenTasks,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 800) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                flex: 3,
                child: Column(
                  children: [
                    about,
                    const SizedBox(height: AppSpacing.medium),
                    details,
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.medium),
              Expanded(
                flex: 2,
                child: Column(
                  children: [
                    participantsCard,
                    const SizedBox(height: AppSpacing.medium),
                    tasksCard,
                  ],
                ),
              ),
            ],
          );
        }
        return Column(
          children: [
            about,
            const SizedBox(height: AppSpacing.medium),
            details,
            const SizedBox(height: AppSpacing.medium),
            participantsCard,
            const SizedBox(height: AppSpacing.medium),
            tasksCard,
          ],
        );
      },
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.icon, required this.title});

  final IconData icon;
  final String title;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        IconBadge(icon: icon, size: 40),
        const SizedBox(width: AppSpacing.small),
        Text(
          title,
          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700),
        ),
      ],
    );
  }
}

class _DetailTile extends StatelessWidget {
  const _DetailTile({
    required this.icon,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return ConstrainedBox(
      constraints: const BoxConstraints(minWidth: 220, maxWidth: 320),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.medium),
        decoration: BoxDecoration(
          color: AppColors.tile,
          borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconBadge(icon: icon, size: 40),
            const SizedBox(width: AppSpacing.small),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    label,
                    style: const TextStyle(
                      fontSize: 11,
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  const _SummaryCard({
    required this.title,
    required this.value,
    required this.caption,
    required this.progress,
    required this.buttonLabel,
    required this.onPressed,
  });

  final String title;
  final String value;
  final String caption;
  final double? progress;
  final String buttonLabel;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: AppSpacing.small),
          Text(
            value,
            style: const TextStyle(fontSize: 24, fontWeight: FontWeight.w800),
          ),
          Text(
            caption,
            style: const TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
            ),
          ),
          if (progress != null) ...[
            const SizedBox(height: AppSpacing.small),
            ClipRRect(
              borderRadius: BorderRadius.circular(AppSpacing.small),
              child: LinearProgressIndicator(
                value: progress,
                minHeight: 8,
                backgroundColor: AppColors.chip,
                color: AppColors.primary,
              ),
            ),
          ],
          const SizedBox(height: AppSpacing.medium),
          AppTonalButton(label: buttonLabel, onPressed: onPressed),
        ],
      ),
    );
  }
}
