import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volunteer_events_organizer/core/errors/app_exception.dart';
import 'package:volunteer_events_organizer/core/services/error_reporting_service.dart';
import 'package:volunteer_events_organizer/features/events/data/events_preferences.dart';
import 'package:volunteer_events_organizer/features/events/data/events_repository.dart';
import 'package:volunteer_events_organizer/features/events/domain/event.dart';
import 'package:volunteer_events_organizer/features/events/domain/event_summary.dart';

sealed class EventsEvent {
  const EventsEvent();
}

class EventsLoadRequested extends EventsEvent {
  const EventsLoadRequested();
}

class EventsSearchChanged extends EventsEvent {
  const EventsSearchChanged(this.query);

  final String query;
}

class EventsFilterChanged extends EventsEvent {
  const EventsFilterChanged(this.filter);

  final EventsFilter filter;
}

class EventsStatusFilterToggled extends EventsEvent {
  const EventsStatusFilterToggled(this.status);

  final EventStatus status;
}

class EventsSortChanged extends EventsEvent {
  const EventsSortChanged(this.sort);

  final EventsSort sort;
}

class EventDeleteRequested extends EventsEvent {
  const EventDeleteRequested(this.eventId);

  final String eventId;
}

sealed class EventsAction {
  const EventsAction();
}

class EventDeletedAction extends EventsAction {
  const EventDeletedAction(this.eventId);

  final String eventId;
}

class EventsFailureAction extends EventsAction {
  const EventsFailureAction(this.message);

  final String message;
}

enum EventsStatus { initial, loading, loaded, failure }

class EventsState {
  const EventsState({
    this.status = EventsStatus.initial,
    this.events = const [],
    this.query = '',
    this.filter = EventsFilter.all,
    this.statusFilter,
    this.sort = EventsSort.dateAsc,
    this.isSaving = false,
    this.errorMessage,
    this.action,
  });

  final EventsStatus status;

  final List<EventSummary> events;
  final String query;
  final EventsFilter filter;
  final EventStatus? statusFilter;
  final EventsSort sort;

  final bool isSaving;

  final String? errorMessage;
  final EventsAction? action;

  List<EventSummary> get visibleEvents {
    final needle = query.trim().toLowerCase();
    final result = events.where((summary) {
      final event = summary.event;
      if (needle.isNotEmpty &&
          !event.title.toLowerCase().contains(needle) &&
          !event.place.toLowerCase().contains(needle)) {
        return false;
      }
      switch (filter) {
        case EventsFilter.organized:
          if (!summary.isOrganizer) return false;
        case EventsFilter.joined:
          if (summary.isOrganizer) return false;
        case EventsFilter.all:
          break;
      }
      if (statusFilter != null && event.status != statusFilter) return false;
      return true;
    }).toList();

    switch (sort) {
      case EventsSort.dateAsc:
        result.sort((a, b) => a.event.start.compareTo(b.event.start));
      case EventsSort.dateDesc:
        result.sort((a, b) => b.event.start.compareTo(a.event.start));
      case EventsSort.titleAsc:
        result.sort(
          (a, b) => a.event.title.toLowerCase().compareTo(
            b.event.title.toLowerCase(),
          ),
        );
    }
    return result;
  }

  bool get hasActiveFilters =>
      query.trim().isNotEmpty ||
      filter != EventsFilter.all ||
      statusFilter != null;

  EventsState copyWith({
    EventsStatus? status,
    List<EventSummary>? events,
    String? query,
    EventsFilter? filter,
    EventStatus? statusFilter,
    bool clearStatusFilter = false,
    EventsSort? sort,
    bool? isSaving,
    String? errorMessage,
    EventsAction? action,
  }) {
    return EventsState(
      status: status ?? this.status,
      events: events ?? this.events,
      query: query ?? this.query,
      filter: filter ?? this.filter,
      statusFilter: clearStatusFilter
          ? null
          : (statusFilter ?? this.statusFilter),
      sort: sort ?? this.sort,
      isSaving: isSaving ?? this.isSaving,
      errorMessage: errorMessage,
      action: action,
    );
  }
}

// ------------------------------------------------------------------- BLoC

class EventsBloc extends Bloc<EventsEvent, EventsState> {
  EventsBloc(this._repository, this._preferences)
    : super(
        EventsState(
          filter: _preferences.filter,
          sort: _preferences.sort,
          statusFilter: _statusFromName(_preferences.statusName),
        ),
      ) {
    on<EventsLoadRequested>(_onLoad);
    on<EventsSearchChanged>(
      (event, emit) => emit(state.copyWith(query: event.query)),
    );
    on<EventsFilterChanged>(_onFilterChanged);
    on<EventsStatusFilterToggled>(_onStatusToggled);
    on<EventsSortChanged>(_onSortChanged);
    on<EventDeleteRequested>(_onDelete);
  }

  final EventsRepository _repository;
  final EventsPreferences _preferences;
  String? _loadedFor;

  static EventStatus? _statusFromName(String? name) {
    for (final status in EventStatus.values) {
      if (status.name == name) return status;
    }
    return null;
  }

  Future<void> _onLoad(
    EventsLoadRequested event,
    Emitter<EventsState> emit,
  ) async {
    final userId = _tryUserId();
    final sameUser = userId != null && userId == _loadedFor;
    emit(
      state.copyWith(
        status: sameUser && state.events.isNotEmpty
            ? state.status
            : EventsStatus.loading,
        events: sameUser ? state.events : const [],
      ),
    );
    try {
      final events = await _repository.getEvents();
      _loadedFor = _tryUserId();
      emit(state.copyWith(status: EventsStatus.loaded, events: events));
    } on AppException catch (e) {
      emit(
        state.copyWith(status: EventsStatus.failure, errorMessage: e.message),
      );
    } catch (error, stackTrace) {
      unawaited(ErrorReportingService.report(error, stackTrace));
      emit(
        state.copyWith(
          status: EventsStatus.failure,
          errorMessage: 'Не вдалося завантажити заходи. Спробуйте ще раз',
        ),
      );
    }
  }

  String? _tryUserId() {
    try {
      return _repository.currentUserId;
    } on AppException {
      return null;
    }
  }

  Future<void> _savePreferences() {
    return _preferences.save(
      filter: state.filter,
      sort: state.sort,
      statusName: state.statusFilter?.name,
    );
  }

  Future<void> _onFilterChanged(
    EventsFilterChanged event,
    Emitter<EventsState> emit,
  ) async {
    emit(state.copyWith(filter: event.filter));
    await _savePreferences();
  }

  Future<void> _onStatusToggled(
    EventsStatusFilterToggled event,
    Emitter<EventsState> emit,
  ) async {
    final same = state.statusFilter == event.status;
    emit(
      state.copyWith(
        statusFilter: same ? null : event.status,
        clearStatusFilter: same,
      ),
    );
    await _savePreferences();
  }

  Future<void> _onSortChanged(
    EventsSortChanged event,
    Emitter<EventsState> emit,
  ) async {
    emit(state.copyWith(sort: event.sort));
    await _savePreferences();
  }

  Future<void> _mutate(
    Emitter<EventsState> emit,
    Future<EventsAction> Function() operation,
  ) async {
    emit(state.copyWith(isSaving: true));
    try {
      final action = await operation();
      final events = await _repository.getEvents();
      emit(
        state.copyWith(
          status: EventsStatus.loaded,
          events: events,
          isSaving: false,
          action: action,
        ),
      );
    } on AppException catch (e) {
      emit(
        state.copyWith(isSaving: false, action: EventsFailureAction(e.message)),
      );
    } catch (error, stackTrace) {
      unawaited(ErrorReportingService.report(error, stackTrace));
      emit(
        state.copyWith(
          isSaving: false,
          action: const EventsFailureAction(
            'Не вдалося виконати дію. Спробуйте ще раз',
          ),
        ),
      );
    }
  }

  Future<void> _onDelete(
    EventDeleteRequested event,
    Emitter<EventsState> emit,
  ) {
    return _mutate(emit, () async {
      await _repository.deleteEvent(event.eventId);
      return EventDeletedAction(event.eventId);
    });
  }
}
