import 'package:flutter/material.dart';
import 'package:volunteer_events_organizer/core/widgets/status_chip.dart';
import 'package:volunteer_events_organizer/features/events/domain/event.dart';
import 'package:volunteer_events_organizer/features/events/domain/participant.dart';
import 'package:volunteer_events_organizer/features/events/domain/task_item.dart';

extension EventStatusTone on EventStatus {
  StatusChipTone get tone => switch (this) {
    EventStatus.planned => StatusChipTone.neutral,
    EventStatus.ongoing => StatusChipTone.success,
    EventStatus.finished => StatusChipTone.info,
    EventStatus.cancelled => StatusChipTone.danger,
  };
}

extension ParticipantStatusTone on ParticipantStatus {
  StatusChipTone get tone => switch (this) {
    ParticipantStatus.invited => StatusChipTone.warning,
    ParticipantStatus.confirmed => StatusChipTone.success,
    ParticipantStatus.declined => StatusChipTone.danger,
  };

  IconData get icon => switch (this) {
    ParticipantStatus.invited => Icons.mail_outline,
    ParticipantStatus.confirmed => Icons.check_circle_outline,
    ParticipantStatus.declined => Icons.cancel_outlined,
  };
}

extension TaskPriorityTone on TaskPriority {
  StatusChipTone get tone => switch (this) {
    TaskPriority.high => StatusChipTone.danger,
    TaskPriority.medium => StatusChipTone.neutral,
    TaskPriority.low => StatusChipTone.neutral,
  };
}

extension TaskStatusTone on TaskStatus {
  StatusChipTone get tone => switch (this) {
    TaskStatus.newTask => StatusChipTone.neutral,
    TaskStatus.inProgress => StatusChipTone.info,
    TaskStatus.done => StatusChipTone.success,
  };
}
