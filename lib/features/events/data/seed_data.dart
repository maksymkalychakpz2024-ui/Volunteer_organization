import 'package:volunteer_events_organizer/features/events/domain/event.dart';
import 'package:volunteer_events_organizer/features/events/domain/participant.dart';
import 'package:volunteer_events_organizer/features/events/domain/task_item.dart';

class SessionUser {
  const SessionUser({
    required this.id,
    required this.name,
    required this.email,
  });

  final String id;
  final String name;
  final String email;
}

class DirectoryUser {
  const DirectoryUser(this.id, this.name, this.email);

  final String id;
  final String name;
  final String email;
}

class SeedSnapshot {
  const SeedSnapshot({
    required this.events,
    required this.participants,
    required this.tasks,
  });

  final List<VolunteerEvent> events;
  final List<Participant> participants;
  final List<TaskItem> tasks;
}

abstract final class SeedData {
  static const List<DirectoryUser> directory = [
    DirectoryUser('u2', 'Олена Коваленко', 'olena.kovalenko@example.com'),
    DirectoryUser('u3', 'Андрій Мельник', 'andrii.melnyk@example.com'),
    DirectoryUser('u4', 'Марія Шевченко', 'maria.shevchenko@example.com'),
    DirectoryUser('u5', 'Тарас Бондаренко', 'taras.bondarenko@example.com'),
    DirectoryUser('u6', 'Дмитро Кравець', 'dmytro.kravets@example.com'),
    DirectoryUser('u7', 'Софія Гринюк', 'sofiia.hryniuk@example.com'),
  ];

  static DirectoryUser _user(String id) =>
      directory.firstWhere((user) => user.id == id);

  static SeedSnapshot build(SessionUser me, DateTime now) {
    final today = DateTime(now.year, now.month, now.day);
    DateTime at(int days, int hour, [int minute = 0]) =>
        today.add(Duration(days: days, hours: hour, minutes: minute));

    final events = <VolunteerEvent>[
      VolunteerEvent(
        id: 'e1',
        title: 'Прибирання міського парку',
        description:
            'Спільне прибирання території парку. Беремо рукавиці та мішки з '
            'собою, інвентар видаємо на місці. Кінцева точка — зона відпочинку біля озера.',
        place: 'Парк Стрийський, Львів',
        start: at(3, 10),
        end: at(3, 14),
        maxParticipants: 20,
        organizerId: me.id,
        createdAt: now,
      ),
      VolunteerEvent(
        id: 'e2',
        title: 'Збір допомоги для притулку',
        description:
            'Збираємо корм, ковдри та ліки для тварин міського притулку.',
        place: 'Площа Ринок',
        start: at(5, 14),
        end: at(5, 17),
        maxParticipants: 15,
        organizerId: 'u2',
        createdAt: now,
      ),
      VolunteerEvent(
        id: 'e3',
        title: 'Благодійний ярмарок',
        description:
            'Ярмарок виробів ручної роботи, кошти йдуть на потреби ЗСУ.',
        place: 'Арсенал',
        start: at(9, 12),
        end: at(9, 18),
        maxParticipants: 40,
        organizerId: me.id,
        createdAt: now,
      ),
      VolunteerEvent(
        id: 'e4',
        title: 'Майстер-клас для дітей',
        description:
            'Творчі майстер-класи для дітей з родин, які переїхали до Львова.',
        place: 'Центр «Простір»',
        start: now.subtract(const Duration(hours: 1)),
        end: now.add(const Duration(hours: 2)),
        status: EventStatus.ongoing,
        organizerId: 'u3',
        createdAt: now,
      ),
      VolunteerEvent(
        id: 'e5',
        title: 'Осінній волонтерський забіг',
        description:
            'Благодійний забіг парком. Усі внески передано на потреби громади.',
        place: 'Парк Шевченківський гай',
        start: at(-10, 9),
        end: at(-10, 13),
        status: EventStatus.finished,
        organizerId: me.id,
        createdAt: now,
      ),
      VolunteerEvent(
        id: 'e6',
        title: 'Збір одягу для переселенців',
        description: 'Захід скасовано через відсутність приміщення.',
        place: 'Бібліотека на Личаківській',
        start: at(-3, 11),
        end: at(-3, 15),
        status: EventStatus.cancelled,
        organizerId: 'u2',
        createdAt: now,
      ),
    ];

    final participants = <Participant>[];
    var counter = 0;

    Participant person(
      String eventId,
      String userId,
      ParticipantStatus status, {
      ParticipantRole role = ParticipantRole.volunteer,
    }) {
      final isMe = userId == me.id;
      final directoryUser = isMe ? null : _user(userId);
      counter++;
      return Participant(
        id: 'p$counter',
        eventId: eventId,
        userId: userId,
        name: isMe ? me.name : directoryUser!.name,
        email: isMe ? me.email : directoryUser!.email,
        role: role,
        status: status,
        addedAt: now,
      );
    }

    const confirmed = ParticipantStatus.confirmed;
    const invited = ParticipantStatus.invited;
    const declined = ParticipantStatus.declined;
    const organizer = ParticipantRole.organizer;

    participants.addAll([
      person('e1', me.id, confirmed, role: organizer),
      person('e1', 'u2', confirmed),
      person('e1', 'u3', confirmed),
      person('e1', 'u4', invited),
      person('e1', 'u5', invited),
      person('e1', 'u6', declined),
      person('e2', 'u2', confirmed, role: organizer),
      person('e2', me.id, confirmed),
      person('e2', 'u3', confirmed),
      person('e3', me.id, confirmed, role: organizer),
      person('e3', 'u4', confirmed),
      person('e3', 'u5', confirmed),
      person('e3', 'u2', invited),
      person('e4', 'u3', confirmed, role: organizer),
      person('e4', me.id, confirmed),
      person('e4', 'u6', confirmed),
      person('e5', me.id, confirmed, role: organizer),
      person('e5', 'u2', confirmed),
      person('e5', 'u3', confirmed),
      person('e5', 'u4', confirmed),
      person('e6', 'u2', confirmed, role: organizer),
      person('e6', me.id, confirmed),
      person('e6', 'u7', confirmed),
    ]);

    var taskCounter = 0;
    TaskItem task(
      String eventId,
      String title,
      DateTime due,
      TaskPriority priority,
      TaskStatus status, {
      String? assigneeId,
      String description = '',
    }) {
      taskCounter++;
      return TaskItem(
        id: 't$taskCounter',
        eventId: eventId,
        title: title,
        description: description,
        due: due,
        priority: priority,
        status: status,
        assigneeId: assigneeId,
        createdAt: now,
      );
    }

    const high = TaskPriority.high;
    const medium = TaskPriority.medium;
    const low = TaskPriority.low;
    const newTask = TaskStatus.newTask;
    const inProgress = TaskStatus.inProgress;
    const done = TaskStatus.done;

    final tasks = <TaskItem>[
      task(
        'e1',
        'Зібрати контейнери для сміття',
        at(2, 18),
        high,
        inProgress,
        assigneeId: me.id,
      ),
      task(
        'e1',
        'Підготувати оголошення',
        at(1, 18),
        medium,
        done,
        assigneeId: 'u3',
      ),
      task(
        'e1',
        'Домовитися про транспорт',
        at(2, 12),
        high,
        newTask,
        assigneeId: 'u2',
      ),
      task(
        'e1',
        'Закупити рукавиці та мішки',
        at(1, 12),
        high,
        done,
        assigneeId: me.id,
      ),
      task(
        'e1',
        'Узгодити територію з адміністрацією парку',
        at(0, 18),
        medium,
        done,
        assigneeId: me.id,
      ),
      task(
        'e1',
        'Підготувати інвентар',
        at(2, 9),
        medium,
        done,
        assigneeId: 'u3',
      ),
      task('e1', 'Скласти схему зон прибирання', at(2, 16), low, newTask),
      task(
        'e1',
        'Організувати воду для учасників',
        at(3, 8),
        low,
        done,
        assigneeId: 'u3',
      ),
      task(
        'e2',
        'Домовитися про транспорт',
        at(4, 12),
        high,
        newTask,
        assigneeId: me.id,
      ),
      task(
        'e2',
        'Зібрати корм і ліки',
        at(4, 18),
        medium,
        newTask,
        assigneeId: 'u3',
      ),
      task(
        'e3',
        'Підготувати оголошення',
        at(8, 12),
        medium,
        newTask,
        assigneeId: me.id,
      ),
      task('e3', 'Замовити столи й намети', at(7, 12), high, newTask),
      task(
        'e4',
        'Підготувати матеріали для майстер-класу',
        at(0, 23),
        medium,
        inProgress,
        assigneeId: me.id,
      ),
      task(
        'e5',
        'Підбити підсумки забігу',
        at(-8, 18),
        low,
        done,
        assigneeId: me.id,
      ),
    ];

    return SeedSnapshot(
      events: events,
      participants: participants,
      tasks: tasks,
    );
  }
}
