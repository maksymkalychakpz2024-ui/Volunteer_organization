import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:volunteer_events_organizer/core/services/local_storage.dart';
import 'package:volunteer_events_organizer/features/events/bloc/create_event_bloc.dart';
import 'package:volunteer_events_organizer/features/events/bloc/event_details_bloc.dart';
import 'package:volunteer_events_organizer/features/events/bloc/events_bloc.dart';
import 'package:volunteer_events_organizer/features/events/bloc/update_event_bloc.dart';
import 'package:volunteer_events_organizer/features/events/data/events_preferences.dart';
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

Future<(LocalEventsRepository, LocalStorage)> _setup() async {
  SharedPreferences.setMockInitialValues({});
  final storage = LocalStorage(await SharedPreferences.getInstance());
  final repo = LocalEventsRepository(
    storage: storage,
    sessionUser: () => _me,
    latency: Duration.zero,
  );
  return (repo, storage);
}

void main() {
  group('EventsBloc', () {
    test('завантажує заходи й застосовує пошук та фільтри', () async {
      final (repo, storage) = await _setup();
      final bloc = EventsBloc(repo, EventsPreferences(storage));

      bloc.add(const EventsLoadRequested());
      await bloc.stream.firstWhere((s) => s.status == EventsStatus.loaded);
      expect(bloc.state.visibleEvents.length, 6);

      bloc.add(const EventsFilterChanged(EventsFilter.organized));
      await bloc.stream.first;
      expect(bloc.state.visibleEvents.length, 3);

      bloc.add(const EventsSearchChanged('ярмарок'));
      await bloc.stream.first;
      expect(bloc.state.visibleEvents.length, 1);
      expect(bloc.state.visibleEvents.first.event.title, 'Благодійний ярмарок');

      await bloc.close();
    });

    test(
      'сортує за назвою та зберігає фільтр і сортування на пристрої',
      () async {
        final (repo, storage) = await _setup();
        final preferences = EventsPreferences(storage);
        final bloc = EventsBloc(repo, preferences);

        bloc.add(const EventsLoadRequested());
        await bloc.stream.firstWhere((s) => s.status == EventsStatus.loaded);

        bloc.add(const EventsSortChanged(EventsSort.titleAsc));
        await bloc.stream.first;
        final titles = bloc.state.visibleEvents
            .map((e) => e.event.title)
            .toList();
        final sorted = [...titles]
          ..sort((a, b) => a.toLowerCase().compareTo(b.toLowerCase()));
        expect(titles, sorted);

        bloc.add(const EventsStatusFilterToggled(EventStatus.cancelled));
        await bloc.stream.first;
        await Future<void>.delayed(const Duration(milliseconds: 50));
        expect(preferences.sort, EventsSort.titleAsc);
        expect(preferences.statusName, EventStatus.cancelled.name);

        final restored = EventsBloc(repo, EventsPreferences(storage));
        expect(restored.state.sort, EventsSort.titleAsc);
        expect(restored.state.statusFilter, EventStatus.cancelled);

        await bloc.close();
        await restored.close();
      },
    );

    test(
      'видалення заходу повертає EventDeletedAction і оновлює список',
      () async {
        final (repo, storage) = await _setup();
        final bloc = EventsBloc(repo, EventsPreferences(storage));

        bloc.add(const EventsLoadRequested());
        await bloc.stream.firstWhere((s) => s.status == EventsStatus.loaded);

        bloc.add(const EventDeleteRequested('e1'));
        final state = await bloc.stream.firstWhere(
          (s) => s.action is EventDeletedAction,
        );
        expect(state.events.length, 5);
        expect(state.isSaving, isFalse);

        await bloc.close();
      },
    );
  });

  group('CreateEventBloc', () {
    EventDraft draft({DateTime? end}) => EventDraft(
      title: 'Новий захід',
      description: '',
      place: 'Львів',
      start: DateTime(2031, 1, 1, 10),
      end: end ?? DateTime(2031, 1, 1, 12),
      coverUrl: 'https://example.com/cover.jpg',
    );

    test('Creating → Success: захід створено разом з обкладинкою', () async {
      final (repo, _) = await _setup();
      final bloc = CreateEventBloc(repo);

      expectLater(
        bloc.stream,
        emitsInOrder([
          isA<EventCreatingState>(),
          isA<EventCreateSuccessState>(),
        ]),
      );
      bloc.add(CreateEventRequested(draft()));
      final done = await bloc.stream.firstWhere(
        (s) => s is EventCreateSuccessState,
      );

      expect(
        (done as EventCreateSuccessState).event.coverUrl,
        'https://example.com/cover.jpg',
      );
      await bloc.close();
    });

    test('Creating → Error: завершення раніше за початок', () async {
      final (repo, _) = await _setup();
      final bloc = CreateEventBloc(repo);

      bloc.add(CreateEventRequested(draft(end: DateTime(2031, 1, 1, 8))));
      final state = await bloc.stream.firstWhere(
        (s) => s is EventCreateErrorState,
      );
      expect((state as EventCreateErrorState).message, contains('раніше'));
      await bloc.close();
    });
  });

  group('UpdateEventBloc', () {
    test('Updating → Success: зміни збережено', () async {
      final (repo, _) = await _setup();
      final bloc = UpdateEventBloc(repo);
      final event = await repo.getEvent('e1');

      bloc.add(
        UpdateEventRequested(
          'e1',
          EventDraft(
            title: 'Змінена назва',
            description: event.description,
            place: event.place,
            start: event.start,
            end: event.end,
            status: EventStatus.ongoing,
          ),
        ),
      );
      final state = await bloc.stream.firstWhere(
        (s) => s is EventUpdateSuccessState,
      );
      expect((state as EventUpdateSuccessState).event.title, 'Змінена назва');
      expect(state.event.status, EventStatus.ongoing);
      await bloc.close();
    });

    test('Updating → Error: порожня назва', () async {
      final (repo, _) = await _setup();
      final bloc = UpdateEventBloc(repo);
      final event = await repo.getEvent('e1');

      bloc.add(
        UpdateEventRequested(
          'e1',
          EventDraft(
            title: '   ',
            description: '',
            place: event.place,
            start: event.start,
            end: event.end,
          ),
        ),
      );
      await bloc.stream.firstWhere((s) => s is EventUpdateErrorState);
      await bloc.close();
    });
  });

  group('EventDetailsBloc', () {
    test('завантажує захід, учасників і завдання', () async {
      final (repo, _) = await _setup();
      final bloc = EventDetailsBloc(repo, 'e1');

      bloc.add(const DetailsLoadRequested());
      final state = await bloc.stream.firstWhere(
        (s) => s.status == DetailsStatus.loaded,
      );

      expect(state.event?.id, 'e1');
      expect(state.isOrganizer, isTrue);
      expect(state.participants.length, 6);
      expect(state.tasks.length, 8);
      expect(state.registeredCount, 3);

      await bloc.close();
    });

    test('цикл статусів завдання та фільтр за статусом', () async {
      final (repo, _) = await _setup();
      final bloc = EventDetailsBloc(repo, 'e1');

      bloc.add(const DetailsLoadRequested());
      await bloc.stream.firstWhere((s) => s.status == DetailsStatus.loaded);

      bloc.add(const TaskStatusChanged('t3', TaskStatus.inProgress));
      final updated = await bloc.stream.firstWhere(
        (s) => s.action is DetailsSuccessAction,
      );
      expect(updated.taskById('t3')?.status, TaskStatus.inProgress);

      bloc.add(const TaskStatusFilterChanged(TaskStatus.done));
      await bloc.stream.first;
      expect(
        bloc.state.visibleTasks.every((t) => t.status == TaskStatus.done),
        isTrue,
      );

      await bloc.close();
    });

    test('додавання учасника з невідомим email повертає помилку', () async {
      final (repo, _) = await _setup();
      final bloc = EventDetailsBloc(repo, 'e1');

      bloc.add(const DetailsLoadRequested());
      await bloc.stream.firstWhere((s) => s.status == DetailsStatus.loaded);

      bloc.add(const ParticipantAddRequested('nobody@example.com'));
      final state = await bloc.stream.firstWhere(
        (s) => s.action is DetailsFailureAction,
      );
      expect(state.isBusy, isFalse);

      bloc.add(const ParticipantAddRequested('sofiia.hryniuk@example.com'));
      final ok = await bloc.stream.firstWhere(
        (s) => s.action is DetailsSuccessAction,
      );
      expect(
        ok.participants.any(
          (p) => p.userId == 'u7' && p.status == ParticipantStatus.invited,
        ),
        isTrue,
      );

      await bloc.close();
    });
  });
}
