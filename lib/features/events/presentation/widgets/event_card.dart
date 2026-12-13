import 'package:flutter/material.dart';
import 'package:volunteer_events_organizer/core/theme/app_colors.dart';
import 'package:volunteer_events_organizer/core/theme/app_spacing.dart';
import 'package:volunteer_events_organizer/core/utils/date_format.dart';
import 'package:volunteer_events_organizer/core/widgets/status_chip.dart';
import 'package:volunteer_events_organizer/features/events/domain/event.dart';
import 'package:volunteer_events_organizer/features/events/domain/event_summary.dart';
import 'package:volunteer_events_organizer/features/events/domain/participant.dart';
import 'package:volunteer_events_organizer/features/events/presentation/widgets/event_cover.dart';
import 'package:volunteer_events_organizer/features/events/presentation/widgets/status_tones.dart';

class EventCard extends StatelessWidget {
  const EventCard({super.key, required this.summary, required this.onTap});

  final EventSummary summary;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final event = summary.event;
    final inactive =
        !event.status.isActive && event.status != EventStatus.planned;
    final radius = BorderRadius.circular(AppSpacing.radiusLarge);
    final titleStyle = TextStyle(
      fontSize: 16,
      fontWeight: FontWeight.w700,
      color: inactive ? AppColors.textSecondary : AppColors.textPrimary,
      decoration: event.status == EventStatus.cancelled
          ? TextDecoration.lineThrough
          : null,
    );

    return Material(
      color: AppColors.surface,
      elevation: 1,
      shadowColor: const Color(0x33000000),
      borderRadius: radius,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            EventCover(
              seed: event.id,
              imageUrl: event.coverUrl,
              height: 128,
              dimmed: inactive,
              child: Positioned(
                top: AppSpacing.small,
                right: AppSpacing.small,
                child: StatusChip(
                  label: event.status.label,
                  tone: event.status.tone,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(AppSpacing.medium),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    event.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: titleStyle,
                  ),
                  const SizedBox(height: AppSpacing.small),
                  _InfoRow(
                    icon: Icons.calendar_today_outlined,
                    text:
                        '${formatDayMonth(event.start)}, ${formatTime(event.start)}',
                  ),
                  const SizedBox(height: AppSpacing.xs),
                  _InfoRow(icon: Icons.place_outlined, text: event.place),
                ],
              ),
            ),
            const Spacer(),
            Container(
              color: AppColors.tile,
              padding: const EdgeInsets.symmetric(
                horizontal: AppSpacing.medium,
                vertical: AppSpacing.small,
              ),
              child: Row(
                children: [
                  const Icon(
                    Icons.groups_outlined,
                    size: 16,
                    color: AppColors.textSecondary,
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Expanded(
                    child: Text(
                      _participantsLabel(summary.participantsCount),
                      style: const TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ),
                  if (summary.myRole != null)
                    StatusChip(
                      label: summary.isOrganizer ? 'Організатор' : 'Учасник',
                      tone: summary.myRole == ParticipantRole.organizer
                          ? StatusChipTone.primary
                          : StatusChipTone.neutral,
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  static String _participantsLabel(int count) {
    final lastTwo = count % 100;
    final last = count % 10;
    if (lastTwo >= 11 && lastTwo <= 14) return '$count учасників';
    if (last == 1) return '$count учасник';
    if (last >= 2 && last <= 4) return '$count учасники';
    return '$count учасників';
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 16, color: AppColors.textSecondary),
        const SizedBox(width: AppSpacing.small),
        Expanded(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              color: AppColors.textSecondary,
            ),
          ),
        ),
      ],
    );
  }
}
