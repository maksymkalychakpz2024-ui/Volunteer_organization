import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volunteer_events_organizer/core/errors/app_exception.dart';
import 'package:volunteer_events_organizer/core/services/error_reporting_service.dart';
import 'package:volunteer_events_organizer/features/events/data/events_repository.dart';
import 'package:volunteer_events_organizer/features/events/domain/event.dart';

sealed class CreateEventEvent {
  const CreateEventEvent();
}

class CreateEventRequested extends CreateEventEvent {
  const CreateEventRequested(this.draft);

  final EventDraft draft;
}

sealed class CreateEventState {
  const CreateEventState();
}

class CreateEventInitial extends CreateEventState {
  const CreateEventInitial();
}

class EventCreatingState extends CreateEventState {
  const EventCreatingState();
}

class EventCreateErrorState extends CreateEventState {
  const EventCreateErrorState(this.message);

  final String message;
}

class EventCreateSuccessState extends CreateEventState {
  const EventCreateSuccessState(this.event);

  final VolunteerEvent event;
}

// ------------------------------------------------------------------- BLoC

class CreateEventBloc extends Bloc<CreateEventEvent, CreateEventState> {
  CreateEventBloc(this._repository) : super(const CreateEventInitial()) {
    on<CreateEventRequested>(_onCreate);
  }

  final EventsRepository _repository;

  Future<void> _onCreate(
    CreateEventRequested event,
    Emitter<CreateEventState> emit,
  ) async {
    emit(const EventCreatingState());
    try {
      final created = await _repository.createEvent(event.draft);
      emit(EventCreateSuccessState(created));
    } on AppException catch (e) {
      emit(EventCreateErrorState(e.message));
    } catch (error, stackTrace) {
      unawaited(ErrorReportingService.report(error, stackTrace));
      emit(
        const EventCreateErrorState(
          'Не вдалося створити захід. Спробуйте ще раз',
        ),
      );
    }
  }
}
