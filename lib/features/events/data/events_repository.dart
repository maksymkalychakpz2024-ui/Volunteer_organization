import 'package:volunteer_events_organizer/features/events/domain/event.dart';
import 'package:volunteer_events_organizer/features/events/domain/event_summary.dart';
import 'package:volunteer_events_organizer/features/events/domain/participant.dart';
import 'package:volunteer_events_organizer/features/events/domain/task_item.dart';

abstract interface class EventsRepository {
  String get currentUserId;

  Future<List<EventSummary>> getEvents();
  Future<VolunteerEvent> getEvent(String eventId);
  Future<VolunteerEvent> createEvent(EventDraft draft);
  Future<VolunteerEvent> updateEvent(String eventId, EventDraft draft);
  Future<void> deleteEvent(String eventId);

  Future<List<Participant>> getParticipants(String eventId);
  Future<void> addParticipant(String eventId, String email);
  Future<void> setParticipantStatus(
    String eventId,
    String participantId,
    ParticipantStatus status,
  );
  Future<void> removeParticipant(String eventId, String participantId);
  Future<void> join(String eventId);
  Future<void> leave(String eventId);

  Future<List<TaskItem>> getTasks(String eventId);
  Future<void> saveTask(TaskDraft draft);
  Future<void> deleteTask(String eventId, String taskId);
  Future<void> assignTask(String eventId, String taskId, String? assigneeId);
  Future<void> setTaskStatus(String eventId, String taskId, TaskStatus status);

  Future<HomeData> getHomeData();
}
