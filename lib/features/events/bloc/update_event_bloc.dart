import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volunteer_events_organizer/core/errors/app_exception.dart';
import 'package:volunteer_events_organizer/core/services/error_reporting_service.dart';
import 'package:volunteer_events_organizer/features/events/data/events_repository.dart';
import 'package:volunteer_events_organizer/features/events/domain/event.dart';

sealed class UpdateEventEvent {
  const UpdateEventEvent();
}

class UpdateEventRequested extends UpdateEventEvent {
  const UpdateEventRequested(this.eventId, this.draft);

  final String eventId;
  final EventDraft draft;
}

sealed class UpdateEventState {
  const UpdateEventState();
}

class UpdateEventInitial extends UpdateEventState {
  const UpdateEventInitial();
}

class EventUpdatingState extends UpdateEventState {
  const EventUpdatingState();
}

class EventUpdateErrorState extends UpdateEventState {
  const EventUpdateErrorState(this.message);

  final String message;
}

class EventUpdateSuccessState extends UpdateEventState {
  const EventUpdateSuccessState(this.event);

  final VolunteerEvent event;
}

// ------------------------------------------------------------------- BLoC

class UpdateEventBloc extends Bloc<UpdateEventEvent, UpdateEventState> {
  UpdateEventBloc(this._repository) : super(const UpdateEventInitial()) {
    on<UpdateEventRequested>(_onUpdate);
  }

  final EventsRepository _repository;

  Future<void> _onUpdate(
    UpdateEventRequested event,
    Emitter<UpdateEventState> emit,
  ) async {
    emit(const EventUpdatingState());
    try {
      final updated = await _repository.updateEvent(event.eventId, event.draft);
      emit(EventUpdateSuccessState(updated));
    } on AppException catch (e) {
      emit(EventUpdateErrorState(e.message));
    } catch (error, stackTrace) {
      unawaited(ErrorReportingService.report(error, stackTrace));
      emit(
        const EventUpdateErrorState(
          'Не вдалося зберегти зміни. Спробуйте ще раз',
        ),
      );
    }
  }
}
