import 'package:volunteer_events_organizer/features/events/domain/event.dart';
import 'package:volunteer_events_organizer/features/events/domain/participant.dart';
import 'package:volunteer_events_organizer/features/events/domain/task_item.dart';

class EventSummary {
  const EventSummary({
    required this.event,
    required this.participantsCount,
    required this.myRole,
  });

  final VolunteerEvent event;

  final int participantsCount;

  final ParticipantRole? myRole;

  bool get isOrganizer => myRole == ParticipantRole.organizer;
}

class TaskWithEvent {
  const TaskWithEvent({required this.task, required this.eventTitle});

  final TaskItem task;
  final String eventTitle;
}

class HomeData {
  const HomeData({
    required this.upcomingEvents,
    required this.myTasks,
    required this.organizedCount,
    required this.joinedCount,
  });

  final List<EventSummary> upcomingEvents;

  final List<TaskWithEvent> myTasks;
  final int organizedCount;
  final int joinedCount;

  int get activeTasksCount => myTasks.length;
}
