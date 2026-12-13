import 'dart:convert';

import 'package:volunteer_events_organizer/core/errors/app_exception.dart';
import 'package:volunteer_events_organizer/core/services/local_storage.dart';
import 'package:volunteer_events_organizer/features/events/data/events_repository.dart';
import 'package:volunteer_events_organizer/features/events/data/seed_data.dart';
import 'package:volunteer_events_organizer/features/events/domain/event.dart';
import 'package:volunteer_events_organizer/features/events/domain/event_summary.dart';
import 'package:volunteer_events_organizer/features/events/domain/participant.dart';
import 'package:volunteer_events_organizer/features/events/domain/task_item.dart';

class LocalEventsRepository implements EventsRepository {
  LocalEventsRepository({
    required LocalStorage storage,
    required SessionUser? Function() sessionUser,
    this.latency = const Duration(milliseconds: 350),
  }) : _storage = storage,
       _sessionUser = sessionUser;

  final LocalStorage _storage;
  final SessionUser? Function() _sessionUser;

  final Duration latency;

  static const String _storageKeyPrefix = 'volunteer.data.v1.';

  List<VolunteerEvent> _events = [];
  List<Participant> _participants = [];
  List<TaskItem> _tasks = [];
  String? _loadedFor;
  int _idCounter = 0;

  SessionUser get _me {
    final user = _sessionUser();
    if (user == null) {
      throw const AppException('Сеанс завершено. Увійдіть знову');
    }
    return user;
  }

  @override
  String get currentUserId => _me.id;

  Future<void> _ensureLoaded() async {
    await Future<void>.delayed(latency);
    final me = _me;
    if (_loadedFor == me.id) return;

    final raw = _storage.readString('$_storageKeyPrefix${me.id}');
    if (raw != null) {
      try {
        final json = jsonDecode(raw) as Map<String, dynamic>;
        _events = _decodeList(json['events'], VolunteerEvent.fromJson);
        _participants = _decodeList(json['participants'], Participant.fromJson);
        _tasks = _decodeList(json['tasks'], TaskItem.fromJson);
        _loadedFor = me.id;
        return;
      } catch (_) {}
    }
    final seed = SeedData.build(me, DateTime.now());
    _events = [...seed.events];
    _participants = [...seed.participants];
    _tasks = [...seed.tasks];
    _loadedFor = me.id;
    await _persist();
  }

  List<T> _decodeList<T>(
    Object? source,
    T Function(Map<String, dynamic>) fromJson,
  ) {
    return (source as List<dynamic>)
        .map((item) => fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> _persist() async {
    final json = {
      'events': _events.map((e) => e.toJson()).toList(),
      'participants': _participants.map((p) => p.toJson()).toList(),
      'tasks': _tasks.map((t) => t.toJson()).toList(),
    };
    await _storage.writeString('$_storageKeyPrefix${_me.id}', jsonEncode(json));
  }

  String _newId(String prefix) {
    _idCounter++;
    return '$prefix${DateTime.now().microsecondsSinceEpoch}$_idCounter';
  }

  VolunteerEvent _eventOrThrow(String eventId) {
    for (final event in _events) {
      if (event.id == eventId) return event;
    }
    throw const AppException('Захід не знайдено. Можливо, його вже видалено');
  }

  VolunteerEvent _organizedEvent(String eventId) {
    final event = _eventOrThrow(eventId);
    if (event.organizerId != _me.id) {
      throw const AppException('Цю дію може виконати лише організатор заходу');
    }
    return event;
  }

  Participant? _participantOf(String eventId, String userId) {
    for (final p in _participants) {
      if (p.eventId == eventId && p.userId == userId) return p;
    }
    return null;
  }

  int _confirmedCount(String eventId) => _participants
      .where(
        (p) => p.eventId == eventId && p.status == ParticipantStatus.confirmed,
      )
      .length;

  void _validateDraft(EventDraft draft) {
    if (draft.title.trim().isEmpty) {
      throw const AppException('Введіть назву заходу');
    }
    if (draft.place.trim().isEmpty) {
      throw const AppException('Вкажіть місце проведення');
    }
    if (draft.end.isBefore(draft.start)) {
      throw const AppException('Завершення не може бути раніше за початок');
    }
    final max = draft.maxParticipants;
    if (max != null && max < 1) {
      throw const AppException(
        'Максимальна кількість учасників має бути більшою за 0',
      );
    }
  }

  @override
  Future<List<EventSummary>> getEvents() async {
    await _ensureLoaded();
    final me = _me.id;
    final result = <EventSummary>[];
    for (final event in _events) {
      final mine = _participantOf(event.id, me);
      final isOrganizer = event.organizerId == me;
      if (!isOrganizer &&
          (mine == null || mine.status == ParticipantStatus.declined)) {
        continue;
      }
      result.add(
        EventSummary(
          event: event,
          participantsCount: _confirmedCount(event.id),
          myRole: isOrganizer ? ParticipantRole.organizer : mine!.role,
        ),
      );
    }
    return result;
  }

  @override
  Future<VolunteerEvent> getEvent(String eventId) async {
    await _ensureLoaded();
    return _eventOrThrow(eventId);
  }

  @override
  Future<VolunteerEvent> createEvent(EventDraft draft) async {
    await _ensureLoaded();
    _validateDraft(draft);
    final me = _me;
    final now = DateTime.now();
    final event = VolunteerEvent(
      id: _newId('e'),
      title: draft.title.trim(),
      description: draft.description.trim(),
      place: draft.place.trim(),
      start: draft.start,
      end: draft.end,
      maxParticipants: draft.maxParticipants,
      status: EventStatus.planned,
      organizerId: me.id,
      createdAt: now,
      coverUrl: draft.coverUrl,
    );
    _events.add(event);
    _participants.add(
      Participant(
        id: _newId('p'),
        eventId: event.id,
        userId: me.id,
        name: me.name,
        email: me.email,
        role: ParticipantRole.organizer,
        status: ParticipantStatus.confirmed,
        addedAt: now,
      ),
    );
    await _persist();
    return event;
  }

  @override
  Future<VolunteerEvent> updateEvent(String eventId, EventDraft draft) async {
    await _ensureLoaded();
    final current = _organizedEvent(eventId);
    _validateDraft(draft);
    final max = draft.maxParticipants;
    if (max != null && max < _confirmedCount(eventId)) {
      throw AppException(
        'Ліміт не може бути меншим за кількість підтверджених учасників '
        '(${_confirmedCount(eventId)})',
      );
    }
    final updated = current.copyWith(
      title: draft.title.trim(),
      description: draft.description.trim(),
      place: draft.place.trim(),
      start: draft.start,
      end: draft.end,
      maxParticipants: max,
      clearMaxParticipants: max == null,
      status: draft.status,
      coverUrl: draft.coverUrl,
      clearCoverUrl: draft.coverUrl == null,
    );
    _events[_events.indexWhere((e) => e.id == eventId)] = updated;
    await _persist();
    return updated;
  }

  @override
  Future<void> deleteEvent(String eventId) async {
    await _ensureLoaded();
    _organizedEvent(eventId);
    _events.removeWhere((e) => e.id == eventId);
    _participants.removeWhere((p) => p.eventId == eventId);
    _tasks.removeWhere((t) => t.eventId == eventId);
    await _persist();
  }

  @override
  Future<List<Participant>> getParticipants(String eventId) async {
    await _ensureLoaded();
    _eventOrThrow(eventId);
    final list = _participants.where((p) => p.eventId == eventId).toList()
      ..sort((a, b) {
        if (a.isOrganizer != b.isOrganizer) return a.isOrganizer ? -1 : 1;
        return a.name.toLowerCase().compareTo(b.name.toLowerCase());
      });
    return list;
  }

  @override
  Future<void> addParticipant(String eventId, String email) async {
    await _ensureLoaded();
    _organizedEvent(eventId);
    final normalized = email.trim().toLowerCase();

    DirectoryUser? found;
    for (final user in SeedData.directory) {
      if (user.email.toLowerCase() == normalized) found = user;
    }
    if (found == null) {
      throw const AppException('Користувача з таким email не знайдено');
    }
    if (_participantOf(eventId, found.id) != null) {
      throw const AppException('Цей користувач уже є у списку учасників');
    }
    _participants.add(
      Participant(
        id: _newId('p'),
        eventId: eventId,
        userId: found.id,
        name: found.name,
        email: found.email,
        role: ParticipantRole.volunteer,
        status: ParticipantStatus.invited,
        addedAt: DateTime.now(),
      ),
    );
    await _persist();
  }

  @override
  Future<void> setParticipantStatus(
    String eventId,
    String participantId,
    ParticipantStatus status,
  ) async {
    await _ensureLoaded();
    _organizedEvent(eventId);
    final index = _participants.indexWhere((p) => p.id == participantId);
    if (index < 0) throw const AppException('Учасника не знайдено');
    if (_participants[index].isOrganizer) {
      throw const AppException('Статус організатора змінити не можна');
    }
    _participants[index] = _participants[index].copyWith(status: status);
    if (status != ParticipantStatus.confirmed) {
      _unassignTasksOf(eventId, _participants[index].userId);
    }
    await _persist();
  }

  @override
  Future<void> removeParticipant(String eventId, String participantId) async {
    await _ensureLoaded();
    _organizedEvent(eventId);
    final index = _participants.indexWhere((p) => p.id == participantId);
    if (index < 0) throw const AppException('Учасника не знайдено');
    final participant = _participants[index];
    if (participant.isOrganizer) {
      throw const AppException('Організатора видалити зі списку не можна');
    }
    _participants.removeAt(index);
    _unassignTasksOf(eventId, participant.userId);
    await _persist();
  }

  @override
  Future<void> join(String eventId) async {
    await _ensureLoaded();
    final event = _eventOrThrow(eventId);
    final me = _me;
    final existing = _participantOf(eventId, me.id);
    if (existing != null) {
      if (existing.status == ParticipantStatus.declined) {
        throw const AppException(
          'Організатор відхилив вашу участь у цьому заході',
        );
      }
      if (existing.status == ParticipantStatus.invited) {
        final index = _participants.indexOf(existing);
        _participants[index] = existing.copyWith(
          status: ParticipantStatus.confirmed,
        );
        await _persist();
      }
      return;
    }
    final max = event.maxParticipants;
    if (max != null && _confirmedCount(eventId) >= max) {
      throw const AppException('Досягнуто ліміту учасників');
    }
    _participants.add(
      Participant(
        id: _newId('p'),
        eventId: eventId,
        userId: me.id,
        name: me.name,
        email: me.email,
        role: ParticipantRole.volunteer,
        status: ParticipantStatus.confirmed,
        addedAt: DateTime.now(),
      ),
    );
    await _persist();
  }

  @override
  Future<void> leave(String eventId) async {
    await _ensureLoaded();
    final event = _eventOrThrow(eventId);
    final me = _me;
    if (event.organizerId == me.id) {
      throw const AppException('Організатор не може залишити власний захід');
    }
    _participants.removeWhere((p) => p.eventId == eventId && p.userId == me.id);
    _unassignTasksOf(eventId, me.id);
    await _persist();
  }

  void _unassignTasksOf(String eventId, String userId) {
    for (var i = 0; i < _tasks.length; i++) {
      final task = _tasks[i];
      if (task.eventId == eventId && task.assigneeId == userId) {
        _tasks[i] = task.copyWith(clearAssignee: true);
      }
    }
  }

  @override
  Future<List<TaskItem>> getTasks(String eventId) async {
    await _ensureLoaded();
    _eventOrThrow(eventId);
    final list = _tasks.where((t) => t.eventId == eventId).toList()
      ..sort((a, b) => a.due.compareTo(b.due));
    return list;
  }

  @override
  Future<void> saveTask(TaskDraft draft) async {
    await _ensureLoaded();
    _organizedEvent(draft.eventId);
    if (draft.title.trim().isEmpty) {
      throw const AppException('Введіть назву завдання');
    }
    if (draft.id == null) {
      _tasks.add(
        TaskItem(
          id: _newId('t'),
          eventId: draft.eventId,
          title: draft.title.trim(),
          description: draft.description.trim(),
          due: draft.due,
          priority: draft.priority,
          status: TaskStatus.newTask,
          createdAt: DateTime.now(),
        ),
      );
    } else {
      final index = _tasks.indexWhere((t) => t.id == draft.id);
      if (index < 0) throw const AppException('Завдання не знайдено');
      _tasks[index] = _tasks[index].copyWith(
        title: draft.title.trim(),
        description: draft.description.trim(),
        due: draft.due,
        priority: draft.priority,
      );
    }
    await _persist();
  }

  @override
  Future<void> deleteTask(String eventId, String taskId) async {
    await _ensureLoaded();
    _organizedEvent(eventId);
    _tasks.removeWhere((t) => t.id == taskId);
    await _persist();
  }

  @override
  Future<void> assignTask(
    String eventId,
    String taskId,
    String? assigneeId,
  ) async {
    await _ensureLoaded();
    _organizedEvent(eventId);
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index < 0) throw const AppException('Завдання не знайдено');
    if (assigneeId == null) {
      _tasks[index] = _tasks[index].copyWith(clearAssignee: true);
    } else {
      final participant = _participantOf(eventId, assigneeId);
      if (participant == null || !participant.isConfirmed) {
        throw const AppException(
          'Призначити завдання можна лише підтвердженому учаснику заходу',
        );
      }
      _tasks[index] = _tasks[index].copyWith(assigneeId: assigneeId);
    }
    await _persist();
  }

  @override
  Future<void> setTaskStatus(
    String eventId,
    String taskId,
    TaskStatus status,
  ) async {
    await _ensureLoaded();
    final event = _eventOrThrow(eventId);
    final index = _tasks.indexWhere((t) => t.id == taskId);
    if (index < 0) throw const AppException('Завдання не знайдено');
    final task = _tasks[index];
    final me = _me.id;
    if (event.organizerId != me && task.assigneeId != me) {
      throw const AppException(
        'Змінювати статус може лише виконавець або організатор',
      );
    }
    _tasks[index] = task.copyWith(status: status);
    await _persist();
  }

  @override
  Future<HomeData> getHomeData() async {
    final summaries = await getEvents();
    final me = _me.id;

    final upcoming = summaries.where((s) => s.event.status.isActive).toList()
      ..sort((a, b) => a.event.start.compareTo(b.event.start));

    final myTasks = <TaskWithEvent>[];
    for (final task in _tasks) {
      if (task.assigneeId != me || task.isDone) continue;
      final matching = _events.where((e) => e.id == task.eventId);
      if (matching.isEmpty) continue;
      myTasks.add(TaskWithEvent(task: task, eventTitle: matching.first.title));
    }
    myTasks.sort((a, b) => a.task.due.compareTo(b.task.due));

    return HomeData(
      upcomingEvents: upcoming.take(3).toList(),
      myTasks: myTasks,
      organizedCount: summaries.where((s) => s.isOrganizer).length,
      joinedCount: summaries.where((s) => !s.isOrganizer).length,
    );
  }
}
