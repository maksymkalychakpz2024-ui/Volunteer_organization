import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:volunteer_events_organizer/core/errors/app_exception.dart';
import 'package:volunteer_events_organizer/features/events/data/events_repository.dart';
import 'package:volunteer_events_organizer/features/events/domain/event.dart';
import 'package:volunteer_events_organizer/features/events/domain/event_summary.dart';
import 'package:volunteer_events_organizer/features/events/domain/participant.dart';
import 'package:volunteer_events_organizer/features/events/domain/task_item.dart';

class FirestoreEventsRepository implements EventsRepository {
  FirestoreEventsRepository({FirebaseFirestore? firestore, FirebaseAuth? auth})
    : _db = firestore ?? FirebaseFirestore.instance,
      _auth = auth ?? FirebaseAuth.instance;

  final FirebaseFirestore _db;
  final FirebaseAuth _auth;

  bool _profileSynced = false;
  String? _syncedFor;

  CollectionReference<Map<String, dynamic>> get _users =>
      _db.collection('users');
  CollectionReference<Map<String, dynamic>> get _events =>
      _db.collection('events');

  CollectionReference<Map<String, dynamic>> _participants(String eventId) =>
      _events.doc(eventId).collection('participants');

  CollectionReference<Map<String, dynamic>> _tasks(String eventId) =>
      _events.doc(eventId).collection('tasks');

  User get _me {
    final user = _auth.currentUser;
    if (user == null) {
      throw const AppException('Сеанс завершено. Увійдіть знову');
    }
    return user;
  }

  @override
  String get currentUserId => _me.uid;

  String get _myName {
    final name = _me.displayName?.trim() ?? '';
    if (name.isNotEmpty) return name;
    return _me.email ?? 'Користувач';
  }

  String get _myEmail => (_me.email ?? '').toLowerCase();

  Future<T> _guard<T>(Future<T> Function() operation) async {
    try {
      await _ensureProfile();
      return await operation();
    } on FirebaseException catch (e) {
      throw AppException(switch (e.code) {
        'permission-denied' => 'Недостатньо прав для цієї дії',
        'unavailable' ||
        'deadline-exceeded' => 'Немає з’єднання із сервером. Спробуйте ще раз',
        'not-found' => 'Дані не знайдено. Можливо, їх уже видалено',
        _ => 'Помилка хмарного сховища (${e.code})',
      });
    }
  }

  Future<void> _ensureProfile() async {
    final user = _me;
    if (_profileSynced && _syncedFor == user.uid) return;
    await _users.doc(user.uid).set({
      'displayName': _myName,
      'email': _myEmail,
      'photoUrl': user.photoURL,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
    _profileSynced = true;
    _syncedFor = user.uid;
  }

  VolunteerEvent _eventFrom(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data();
    if (data == null) {
      throw const AppException('Захід не знайдено. Можливо, його вже видалено');
    }
    return VolunteerEvent(
      id: doc.id,
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      place: data['place'] as String? ?? '',
      start: (data['start'] as Timestamp).toDate(),
      end: (data['end'] as Timestamp).toDate(),
      maxParticipants: (data['maxParticipants'] as num?)?.toInt(),
      status: _enumByName(
        EventStatus.values,
        data['status'],
        EventStatus.planned,
      ),
      organizerId: data['organizerId'] as String,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      coverUrl: data['coverUrl'] as String?,
    );
  }

  Participant _participantFrom(
    String eventId,
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data()!;
    return Participant(
      id: doc.id,
      eventId: eventId,
      userId: doc.id,
      name: data['name'] as String? ?? '',
      email: data['email'] as String? ?? '',
      role: _enumByName(
        ParticipantRole.values,
        data['role'],
        ParticipantRole.volunteer,
      ),
      status: _enumByName(
        ParticipantStatus.values,
        data['status'],
        ParticipantStatus.invited,
      ),
      addedAt: (data['addedAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  TaskItem _taskFrom(
    String eventId,
    DocumentSnapshot<Map<String, dynamic>> doc,
  ) {
    final data = doc.data()!;
    return TaskItem(
      id: doc.id,
      eventId: eventId,
      title: data['title'] as String? ?? '',
      description: data['description'] as String? ?? '',
      due: (data['due'] as Timestamp).toDate(),
      priority: _enumByName(
        TaskPriority.values,
        data['priority'],
        TaskPriority.medium,
      ),
      status: _enumByName(
        TaskStatus.values,
        data['status'],
        TaskStatus.newTask,
      ),
      assigneeId: data['assigneeId'] as String?,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
    );
  }

  static T _enumByName<T extends Enum>(
    List<T> values,
    Object? name,
    T fallback,
  ) {
    for (final value in values) {
      if (value.name == name) return value;
    }
    return fallback;
  }

  Future<VolunteerEvent> _eventOrThrow(String eventId) async {
    final doc = await _events.doc(eventId).get();
    if (!doc.exists) {
      throw const AppException('Захід не знайдено. Можливо, його вже видалено');
    }
    return _eventFrom(doc);
  }

  Future<VolunteerEvent> _organizedEvent(String eventId) async {
    final event = await _eventOrThrow(eventId);
    if (event.organizerId != _me.uid) {
      throw const AppException('Цю дію може виконати лише організатор заходу');
    }
    return event;
  }

  Future<int> _confirmedCount(String eventId) async {
    final result = await _participants(eventId)
        .where('status', isEqualTo: ParticipantStatus.confirmed.name)
        .count()
        .get();
    return result.count ?? 0;
  }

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

  Future<void> _unassignTasksOf(String eventId, String userId) async {
    final snapshot = await _tasks(eventId)
        .where('assigneeId', isEqualTo: userId)
        .get();
    if (snapshot.docs.isEmpty) return;
    final batch = _db.batch();
    for (final doc in snapshot.docs) {
      batch.update(doc.reference, {'assigneeId': null});
    }
    await batch.commit();
  }

  @override
  Future<List<EventSummary>> getEvents() => _guard(() async {
    final me = _me.uid;
    final snapshot = await _events
        .where('participantIds', arrayContains: me)
        .get();
    return Future.wait(
      snapshot.docs.map((doc) async {
        final event = _eventFrom(doc);
        final isOrganizer = event.organizerId == me;
        return EventSummary(
          event: event,
          participantsCount: await _confirmedCount(event.id),
          myRole: isOrganizer
              ? ParticipantRole.organizer
              : ParticipantRole.volunteer,
        );
      }),
    );
  });

  @override
  Future<VolunteerEvent> getEvent(String eventId) =>
      _guard(() => _eventOrThrow(eventId));

  @override
  Future<VolunteerEvent> createEvent(EventDraft draft) => _guard(() async {
    _validateDraft(draft);
    final me = _me.uid;
    final ref = _events.doc();
    final batch = _db.batch();
    batch.set(ref, {
      'title': draft.title.trim(),
      'description': draft.description.trim(),
      'place': draft.place.trim(),
      'start': Timestamp.fromDate(draft.start),
      'end': Timestamp.fromDate(draft.end),
      'maxParticipants': draft.maxParticipants,
      'status': EventStatus.planned.name,
      'organizerId': me,
      'coverUrl': draft.coverUrl,
      'participantIds': [me],
      'createdAt': FieldValue.serverTimestamp(),
    });
    batch.set(ref.collection('participants').doc(me), {
      'name': _myName,
      'email': _myEmail,
      'role': ParticipantRole.organizer.name,
      'status': ParticipantStatus.confirmed.name,
      'addedAt': FieldValue.serverTimestamp(),
    });
    await batch.commit();
    return _eventOrThrow(ref.id);
  });

  @override
  Future<VolunteerEvent> updateEvent(
    String eventId,
    EventDraft draft,
  ) => _guard(() async {
    await _organizedEvent(eventId);
    _validateDraft(draft);
    final max = draft.maxParticipants;
    if (max != null) {
      final confirmed = await _confirmedCount(eventId);
      if (max < confirmed) {
        throw AppException(
          'Ліміт не може бути меншим за кількість підтверджених учасників ($confirmed)',
        );
      }
    }
    await _events.doc(eventId).update({
      'title': draft.title.trim(),
      'description': draft.description.trim(),
      'place': draft.place.trim(),
      'start': Timestamp.fromDate(draft.start),
      'end': Timestamp.fromDate(draft.end),
      'maxParticipants': max,
      'status': draft.status.name,
      'coverUrl': draft.coverUrl,
    });
    return _eventOrThrow(eventId);
  });

  @override
  Future<void> deleteEvent(String eventId) => _guard(() async {
    await _organizedEvent(eventId);

    final refs = <DocumentReference<Map<String, dynamic>>>[
      ...(await _tasks(eventId).get()).docs.map((d) => d.reference),
      ...(await _participants(eventId).get()).docs.map((d) => d.reference),
    ];
    for (var i = 0; i < refs.length; i += 400) {
      final batch = _db.batch();
      for (final ref in refs.skip(i).take(400)) {
        batch.delete(ref);
      }
      await batch.commit();
    }
    await _events.doc(eventId).delete();
  });

  @override
  Future<List<Participant>> getParticipants(String eventId) => _guard(() async {
    await _eventOrThrow(eventId);
    final snapshot = await _participants(eventId).get();
    final list =
        snapshot.docs.map((doc) => _participantFrom(eventId, doc)).toList()
          ..sort((a, b) {
            if (a.isOrganizer != b.isOrganizer) return a.isOrganizer ? -1 : 1;
            return a.name.toLowerCase().compareTo(b.name.toLowerCase());
          });
    return list;
  });

  @override
  Future<void> addParticipant(String eventId, String email) => _guard(() async {
    await _organizedEvent(eventId);
    final normalized = email.trim().toLowerCase();
    final found = await _users
        .where('email', isEqualTo: normalized)
        .limit(1)
        .get();
    if (found.docs.isEmpty) {
      throw const AppException('Користувача з таким email не знайдено');
    }
    final user = found.docs.first;
    final existing = await _participants(eventId).doc(user.id).get();
    if (existing.exists) {
      throw const AppException('Цей користувач уже є у списку учасників');
    }
    final batch = _db.batch();
    batch.set(_participants(eventId).doc(user.id), {
      'name': user.data()['displayName'] ?? normalized,
      'email': normalized,
      'role': ParticipantRole.volunteer.name,
      'status': ParticipantStatus.invited.name,
      'addedAt': FieldValue.serverTimestamp(),
    });
    batch.update(_events.doc(eventId), {
      'participantIds': FieldValue.arrayUnion([user.id]),
    });
    await batch.commit();
  });

  @override
  Future<void> setParticipantStatus(
    String eventId,
    String participantId,
    ParticipantStatus status,
  ) => _guard(() async {
    await _organizedEvent(eventId);
    final doc = await _participants(eventId).doc(participantId).get();
    if (!doc.exists) throw const AppException('Учасника не знайдено');
    if (_participantFrom(eventId, doc).isOrganizer) {
      throw const AppException('Статус організатора змінити не можна');
    }
    final batch = _db.batch();
    batch.update(doc.reference, {'status': status.name});

    batch.update(_events.doc(eventId), {
      'participantIds': status == ParticipantStatus.declined
          ? FieldValue.arrayRemove([participantId])
          : FieldValue.arrayUnion([participantId]),
    });
    await batch.commit();
    if (status != ParticipantStatus.confirmed) {
      await _unassignTasksOf(eventId, participantId);
    }
  });

  @override
  Future<void> removeParticipant(String eventId, String participantId) =>
      _guard(() async {
        await _organizedEvent(eventId);
        final doc = await _participants(eventId).doc(participantId).get();
        if (!doc.exists) throw const AppException('Учасника не знайдено');
        if (_participantFrom(eventId, doc).isOrganizer) {
          throw const AppException('Організатора видалити зі списку не можна');
        }
        final batch = _db.batch();
        batch.delete(doc.reference);
        batch.update(_events.doc(eventId), {
          'participantIds': FieldValue.arrayRemove([participantId]),
        });
        await batch.commit();
        await _unassignTasksOf(eventId, participantId);
      });

  @override
  Future<void> join(String eventId) => _guard(() async {
    final event = await _eventOrThrow(eventId);
    final me = _me.uid;
    final ref = _participants(eventId).doc(me);
    final existing = await ref.get();
    if (existing.exists) {
      final participant = _participantFrom(eventId, existing);
      if (participant.status == ParticipantStatus.declined) {
        throw const AppException(
          'Організатор відхилив вашу участь у цьому заході',
        );
      }
      if (participant.status == ParticipantStatus.invited) {
        await ref.update({'status': ParticipantStatus.confirmed.name});
      }
      return;
    }
    final max = event.maxParticipants;
    if (max != null && await _confirmedCount(eventId) >= max) {
      throw const AppException('Досягнуто ліміту учасників');
    }
    final batch = _db.batch();
    batch.set(ref, {
      'name': _myName,
      'email': _myEmail,
      'role': ParticipantRole.volunteer.name,
      'status': ParticipantStatus.confirmed.name,
      'addedAt': FieldValue.serverTimestamp(),
    });
    batch.update(_events.doc(eventId), {
      'participantIds': FieldValue.arrayUnion([me]),
    });
    await batch.commit();
  });

  @override
  Future<void> leave(String eventId) => _guard(() async {
    final event = await _eventOrThrow(eventId);
    final me = _me.uid;
    if (event.organizerId == me) {
      throw const AppException('Організатор не може залишити власний захід');
    }

    await _unassignTasksOf(eventId, me);
    final batch = _db.batch();
    batch.delete(_participants(eventId).doc(me));
    batch.update(_events.doc(eventId), {
      'participantIds': FieldValue.arrayRemove([me]),
    });
    await batch.commit();
  });

  @override
  Future<List<TaskItem>> getTasks(String eventId) => _guard(() async {
    await _eventOrThrow(eventId);
    final snapshot = await _tasks(eventId).get();
    return snapshot.docs.map((doc) => _taskFrom(eventId, doc)).toList()
      ..sort((a, b) => a.due.compareTo(b.due));
  });

  @override
  Future<void> saveTask(TaskDraft draft) => _guard(() async {
    await _organizedEvent(draft.eventId);
    if (draft.title.trim().isEmpty) {
      throw const AppException('Введіть назву завдання');
    }
    final fields = {
      'title': draft.title.trim(),
      'description': draft.description.trim(),
      'due': Timestamp.fromDate(draft.due),
      'priority': draft.priority.name,
    };
    final id = draft.id;
    if (id == null) {
      await _tasks(draft.eventId).add({
        ...fields,
        'status': TaskStatus.newTask.name,
        'assigneeId': null,
        'createdAt': FieldValue.serverTimestamp(),
      });
    } else {
      await _tasks(draft.eventId).doc(id).update(fields);
    }
  });

  @override
  Future<void> deleteTask(String eventId, String taskId) => _guard(() async {
    await _organizedEvent(eventId);
    await _tasks(eventId).doc(taskId).delete();
  });

  @override
  Future<void> assignTask(String eventId, String taskId, String? assigneeId) =>
      _guard(() async {
        await _organizedEvent(eventId);
        if (assigneeId != null) {
          final doc = await _participants(eventId).doc(assigneeId).get();
          if (!doc.exists || !_participantFrom(eventId, doc).isConfirmed) {
            throw const AppException(
              'Призначити завдання можна лише підтвердженому учаснику заходу',
            );
          }
        }
        await _tasks(eventId).doc(taskId).update({'assigneeId': assigneeId});
      });

  @override
  Future<void> setTaskStatus(
    String eventId,
    String taskId,
    TaskStatus status,
  ) => _guard(() async {
    final event = await _eventOrThrow(eventId);
    final doc = await _tasks(eventId).doc(taskId).get();
    if (!doc.exists) throw const AppException('Завдання не знайдено');
    final task = _taskFrom(eventId, doc);
    final me = _me.uid;
    if (event.organizerId != me && task.assigneeId != me) {
      throw const AppException(
        'Змінювати статус може лише виконавець або організатор',
      );
    }
    await doc.reference.update({'status': status.name});
  });

  @override
  Future<HomeData> getHomeData() async {
    final summaries = await getEvents();
    final me = _me.uid;

    final upcoming = summaries.where((s) => s.event.status.isActive).toList()
      ..sort((a, b) => a.event.start.compareTo(b.event.start));

    final myTasks = <TaskWithEvent>[];
    final perEvent = await _guard(
      () => Future.wait(
        summaries.map((summary) async {
          final snapshot = await _tasks(summary.event.id)
              .where('assigneeId', isEqualTo: me)
              .get();
          return [
            for (final doc in snapshot.docs)
              TaskWithEvent(
                task: _taskFrom(summary.event.id, doc),
                eventTitle: summary.event.title,
              ),
          ];
        }),
      ),
    );
    for (final list in perEvent) {
      myTasks.addAll(list.where((item) => !item.task.isDone));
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
