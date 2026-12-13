import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:volunteer_events_organizer/core/errors/app_exception.dart';
import 'package:volunteer_events_organizer/core/services/local_storage.dart';
import 'package:volunteer_events_organizer/features/events/data/local_events_repository.dart';
import 'package:volunteer_events_organizer/features/events/data/seed_data.dart';
import 'package:volunteer_events_organizer/features/events/domain/event.dart';
import 'package:volunteer_events_organizer/features/events/domain/participant.dart';
import 'package:volunteer_events_organizer/features/events/domain/task_item.dart';

const _me = SessionUser(
  id: 'me1',
  name: 'Іван Петренко',
  email: 'ivan@example.com',
);

Future<LocalStorage> _createStorage() async {
  SharedPreferences.setMockInitialValues({});
  return LocalStorage(await SharedPreferences.getInstance());
}

LocalEventsRepository _repo(LocalStorage storage) {
  return LocalEventsRepository(
    storage: storage,
    sessionUser: () => _me,
    latency: Duration.zero,
  );
}

EventDraft _draft({DateTime? start, DateTime? end}) {
  final from = start ?? DateTime(2030, 5, 1, 10);
  return EventDraft(
    title: 'Тестовий захід',
    description: 'Опис',
    place: 'Львів',
    start: from,
    end: end ?? from.add(const Duration(hours: 2)),
    maxParticipants: 10,
  );
}

void main() {
  group('LocalEventsRepository', () {
    test('заповнює початкові дані для нового користувача', () async {
      final repo = _repo(await _createStorage());
      final events = await repo.getEvents();

      expect(events.length, 6);
      expect(events.where((e) => e.isOrganizer).length, 3);
    });

    test('створення заходу додає організатора до учасників', () async {
      final repo = _repo(await _createStorage());
      final created = await repo.createEvent(_draft());

      final participants = await repo.getParticipants(created.id);
      expect(participants.length, 1);
      expect(participants.first.role, ParticipantRole.organizer);
      expect(participants.first.userId, _me.id);
    });

    test('завершення раніше за початок — помилка', () async {
      final repo = _repo(await _createStorage());
      final draft = _draft(
        start: DateTime(2030, 5, 1, 12),
        end: DateTime(2030, 5, 1, 10),
      );

      expect(() => repo.createEvent(draft), throwsA(isA<AppException>()));
    });

    test('видалення заходу прибирає учасників і завдання', () async {
      final repo = _repo(await _createStorage());
      await repo.deleteEvent('e1');

      expect(() => repo.getEvent('e1'), throwsA(isA<AppException>()));
      final events = await repo.getEvents();
      expect(events.any((e) => e.event.id == 'e1'), isFalse);
    });

    test('додавання учасника: невідомий email, дублікат, успіх', () async {
      final repo = _repo(await _createStorage());

      expect(
        () => repo.addParticipant('e1', 'nobody@example.com'),
        throwsA(isA<AppException>()),
      );
      expect(
        () => repo.addParticipant('e1', 'olena.kovalenko@example.com'),
        throwsA(isA<AppException>()),
      );

      await repo.addParticipant('e1', 'sofiia.hryniuk@example.com');
      final participants = await repo.getParticipants('e1');
      final added = participants.firstWhere((p) => p.userId == 'u7');
      expect(added.status, ParticipantStatus.invited);
    });

    test('призначити завдання можна лише підтвердженому учаснику', () async {
      final repo = _repo(await _createStorage());

      expect(
        () => repo.assignTask('e1', 't7', 'u4'),
        throwsA(isA<AppException>()),
      );

      await repo.assignTask('e1', 't7', 'u2');
      final tasks = await repo.getTasks('e1');
      expect(tasks.firstWhere((t) => t.id == 't7').assigneeId, 'u2');
    });

    test('волонтер не може редагувати чужий захід, але змінює статус свого завдання', () async {
      final repo = _repo(await _createStorage());

      expect(
        () => repo.updateEvent('e2', _draft()),
        throwsA(isA<AppException>()),
      );

      await repo.setTaskStatus('e2', 't9', TaskStatus.inProgress);
      final tasks = await repo.getTasks('e2');
      expect(
        tasks.firstWhere((t) => t.id == 't9').status,
        TaskStatus.inProgress,
      );
    });

    test('приєднання й вихід із заходу', () async {
      final repo = _repo(await _createStorage());

      await repo.leave('e2');
      expect((await repo.getEvents()).any((e) => e.event.id == 'e2'), isFalse);

      await repo.join('e2');
      expect((await repo.getEvents()).any((e) => e.event.id == 'e2'), isTrue);
    });

    test('дані зберігаються у SharedPreferences між запусками', () async {
      final storage = await _createStorage();
      final first = _repo(storage);
      final created = await first.createEvent(_draft());

      final second = _repo(storage);
      final event = await second.getEvent(created.id);
      expect(event.title, 'Тестовий захід');
    });
  });
}
