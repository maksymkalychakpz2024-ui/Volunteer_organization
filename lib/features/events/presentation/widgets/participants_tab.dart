import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volunteer_events_organizer/core/theme/app_colors.dart';
import 'package:volunteer_events_organizer/core/theme/app_spacing.dart';
import 'package:volunteer_events_organizer/core/widgets/widgets.dart';
import 'package:volunteer_events_organizer/features/events/bloc/event_details_bloc.dart';
import 'package:volunteer_events_organizer/features/events/domain/participant.dart';
import 'package:volunteer_events_organizer/features/events/presentation/widgets/add_participant_dialog.dart';
import 'package:volunteer_events_organizer/features/events/presentation/widgets/person_avatar.dart';
import 'package:volunteer_events_organizer/features/events/presentation/widgets/status_tones.dart';

class ParticipantsTab extends StatelessWidget {
  const ParticipantsTab({super.key, required this.state});

  final DetailsState state;

  @override
  Widget build(BuildContext context) {
    final max = state.maxParticipants;
    final ratio = max == null || max == 0
        ? null
        : (state.registeredCount / max).clamp(0.0, 1.0);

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
                      max == null
                          ? 'Учасників: ${state.registeredCount}'
                          : '${state.registeredCount} із $max учасників',
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (ratio != null) ...[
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
                    if (state.canJoin && state.isFull) ...[
                      const SizedBox(height: AppSpacing.small),
                      const Text(
                        'Ліміт учасників досягнуто, приєднатися неможливо',
                        style: TextStyle(fontSize: 12, color: AppColors.error),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.medium),
              _buildAction(context),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.medium),
        AppCard(
          padding: EdgeInsets.zero,
          child: ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: state.participants.length,
            separatorBuilder: (context, index) => const Divider(),
            itemBuilder: (context, index) => _ParticipantRow(
              participant: state.participants[index],
              state: state,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildAction(BuildContext context) {
    final bloc = context.read<EventDetailsBloc>();

    if (state.isOrganizer) {
      return AppFilledButton(
        label: 'Додати учасника',
        icon: Icons.person_add_alt_outlined,
        onPressed: state.isBusy
            ? null
            : () => showAddParticipantDialog(context),
      );
    }
    if (state.canJoin) {
      final active = state.event?.status.isActive ?? false;
      return AppFilledButton(
        label: 'Приєднатися',
        icon: Icons.add,
        onPressed: state.isBusy || state.isFull || !active
            ? null
            : () => bloc.add(const JoinRequested()),
      );
    }
    if (state.canLeave) {
      return AppTonalButton(
        label: 'Залишити захід',
        icon: Icons.logout,
        backgroundColor: AppColors.errorContainer,
        foregroundColor: AppColors.error,
        onPressed: state.isBusy
            ? null
            : () async {
                final confirmed = await showConfirmDialog(
                  context,
                  title: 'Залишити захід?',
                  message:
                      'Вас буде видалено зі списку учасників, а призначені '
                      'вам завдання стануть вільними.',
                  confirmLabel: 'Залишити',
                  icon: Icons.logout,
                );
                if (confirmed) bloc.add(const LeaveRequested());
              },
      );
    }
    return const SizedBox.shrink();
  }
}

class _ParticipantRow extends StatelessWidget {
  const _ParticipantRow({required this.participant, required this.state});

  final Participant participant;
  final DetailsState state;

  @override
  Widget build(BuildContext context) {
    final isMe = participant.userId == state.currentUserId;
    final canManage = state.isOrganizer && !participant.isOrganizer;

    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.medium,
        vertical: AppSpacing.small,
      ),
      child: Row(
        children: [
          PersonAvatar(
            initials: participant.initials,
            seed: participant.userId,
          ),
          const SizedBox(width: AppSpacing.medium),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isMe ? '${participant.name} (Ви)' : participant.name,
                  style: const TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                Text(
                  participant.email,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpacing.small),
          StatusChip(
            label: participant.role.label,
            tone: participant.isOrganizer
                ? StatusChipTone.primary
                : StatusChipTone.neutral,
          ),
          const SizedBox(width: AppSpacing.small),
          SizedBox(
            width: 128,
            child: Align(
              alignment: Alignment.centerLeft,
              child: StatusChip(
                label: participant.status.label,
                tone: participant.status.tone,
                icon: participant.status.icon,
              ),
            ),
          ),
          SizedBox(width: 48, child: canManage ? _menu(context) : null),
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
          case 'confirm':
            bloc.add(
              ParticipantStatusChanged(
                participant.id,
                ParticipantStatus.confirmed,
              ),
            );
          case 'decline':
            bloc.add(
              ParticipantStatusChanged(
                participant.id,
                ParticipantStatus.declined,
              ),
            );
          case 'remove':
            final confirmed = await showConfirmDialog(
              context,
              title: 'Видалити учасника?',
              message:
                  '${participant.name} буде видалено зі списку учасників заходу.',
              icon: Icons.person_remove_outlined,
            );
            if (confirmed) bloc.add(ParticipantRemoveRequested(participant.id));
        }
      },
      itemBuilder: (context) => [
        if (participant.status != ParticipantStatus.confirmed)
          const PopupMenuItem(value: 'confirm', child: Text('Підтвердити')),
        if (participant.status != ParticipantStatus.declined)
          const PopupMenuItem(value: 'decline', child: Text('Відхилити')),
        const PopupMenuItem(value: 'remove', child: Text('Видалити зі списку')),
      ],
    );
  }
}
