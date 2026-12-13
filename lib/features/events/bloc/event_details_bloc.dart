import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volunteer_events_organizer/core/errors/app_exception.dart';
import 'package:volunteer_events_organizer/core/services/error_reporting_service.dart';
import 'package:volunteer_events_organizer/features/events/data/events_repository.dart';
import 'package:volunteer_events_organizer/features/events/domain/event.dart';
import 'package:volunteer_events_organizer/features/events/domain/participant.dart';
import 'package:volunteer_events_organizer/features/events/domain/task_item.dart';

sealed class EventDetailsEvent {
  const EventDetailsEvent();
}

class DetailsLoadRequested extends EventDetailsEvent {
  const DetailsLoadRequested({this.silent = false});

  final bool silent;
}

class ParticipantAddRequested extends EventDetailsEvent {
  const ParticipantAddRequested(this.email);

  final String email;
}

class ParticipantStatusChanged extends EventDetailsEvent {
  const ParticipantStatusChanged(this.participantId, this.status);

  final String participantId;
  final ParticipantStatus status;
}

class ParticipantRemoveRequested extends EventDetailsEvent {
  const ParticipantRemoveRequested(this.participantId);

  final String participantId;
}

class JoinRequested extends EventDetailsEvent {
  const JoinRequested();
}

class LeaveRequested extends EventDetailsEvent {
  const LeaveRequested();
}

class TaskSaveRequested extends EventDetailsEvent {
  const TaskSaveRequested(this.draft);

  final TaskDraft draft;
}

class TaskDeleteRequested extends EventDetailsEvent {
  const TaskDeleteRequested(this.taskId);

  final String taskId;
}

class TaskAssignRequested extends EventDetailsEvent {
  const TaskAssignRequested(this.taskId, this.assigneeId);

  final String taskId;

  final String? assigneeId;
}

class TaskStatusChanged extends EventDetailsEvent {
  const TaskStatusChanged(this.taskId, this.status);

  final String taskId;
  final TaskStatus status;
}

class TaskStatusFilterChanged extends EventDetailsEvent {
  const TaskStatusFilterChanged(this.status);

  final TaskStatus? status;
}

class TaskAssigneeFilterChanged extends EventDetailsEvent {
  const TaskAssigneeFilterChanged(this.assigneeFilter);

  final String? assigneeFilter;
}

sealed class DetailsAction {
  const DetailsAction();
}

class DetailsSuccessAction extends DetailsAction {
  const DetailsSuccessAction(this.message, {this.closesDialog = false});

  final String message;
  final bool closesDialog;
}

class DetailsFailureAction extends DetailsAction {
  const DetailsFailureAction(this.message);

  final String message;
}

enum DetailsStatus { loading, loaded, failure }

class DetailsState {
  const DetailsState({
    this.status = DetailsStatus.loading,
    this.event,
    this.participants = const [],
    this.tasks = const [],
    this.currentUserId = '',
    this.taskStatusFilter,
    this.assigneeFilter,
    this.isBusy = false,
    this.errorMessage,
    this.action,
  });

  static const String unassigned = '_unassigned';

  final DetailsStatus status;
  final VolunteerEvent? event;
  final List<Participant> participants;
  final List<TaskItem> tasks;
  final String currentUserId;
  final TaskStatus? taskStatusFilter;
  final String? assigneeFilter;

  final bool isBusy;
  final String? errorMessage;
  final DetailsAction? action;

  bool get isOrganizer => event != null && event!.organizerId == currentUserId;

  Participant? get myParticipation {
    for (final p in participants) {
      if (p.userId == currentUserId) return p;
    }
    return null;
  }

  List<Participant> get confirmedParticipants =>
      participants.where((p) => p.isConfirmed).toList();

  int get registeredCount => confirmedParticipants.length;

  int? get maxParticipants => event?.maxParticipants;

  bool get isFull =>
      maxParticipants != null && registeredCount >= maxParticipants!;

  bool get canJoin => !isOrganizer && myParticipation == null;

  bool get canLeave => !isOrganizer && myParticipation != null;

  int get doneTasksCount => tasks.where((t) => t.isDone).length;

  List<TaskItem> get visibleTasks {
    return tasks.where((task) {
      if (taskStatusFilter != null && task.status != taskStatusFilter)
        return false;
      final assignee = assigneeFilter;
      if (assignee == unassigned) return task.assigneeId == null;
      if (assignee != null) return task.assigneeId == assignee;
      return true;
    }).toList();
  }

  Participant? participantById(String? userId) {
    if (userId == null) return null;
    for (final p in participants) {
      if (p.userId == userId) return p;
    }
    return null;
  }

  TaskItem? taskById(String? id) {
    for (final t in tasks) {
      if (t.id == id) return t;
    }
    return null;
  }

  DetailsState copyWith({
    DetailsStatus? status,
    VolunteerEvent? event,
    List<Participant>? participants,
    List<TaskItem>? tasks,
    String? currentUserId,
    TaskStatus? taskStatusFilter,
    bool clearTaskStatusFilter = false,
    String? assigneeFilter,
    bool clearAssigneeFilter = false,
    bool? isBusy,
    String? errorMessage,
    DetailsAction? action,
  }) {
    return DetailsState(
      status: status ?? this.status,
      event: event ?? this.event,
      participants: participants ?? this.participants,
      tasks: tasks ?? this.tasks,
      currentUserId: currentUserId ?? this.currentUserId,
      taskStatusFilter: clearTaskStatusFilter
          ? null
          : (taskStatusFilter ?? this.taskStatusFilter),
      assigneeFilter: clearAssigneeFilter
          ? null
          : (assigneeFilter ?? this.assigneeFilter),
      isBusy: isBusy ?? this.isBusy,
      errorMessage: errorMessage,
      action: action,
    );
  }
}

// ------------------------------------------------------------------- BLoC

class EventDetailsBloc extends Bloc<EventDetailsEvent, DetailsState> {
  EventDetailsBloc(this._repository, this.eventId)
    : super(const DetailsState()) {
    on<DetailsLoadRequested>(_onLoad);
    on<ParticipantAddRequested>(
      (e, emit) => _mutate(
        emit,
        () => _repository.addParticipant(eventId, e.email),
        success: 'Учасника додано зі статусом «Запрошено»',
        closesDialog: true,
      ),
    );
    on<ParticipantStatusChanged>(
      (e, emit) => _mutate(
        emit,
        () => _repository.setParticipantStatus(
          eventId,
          e.participantId,
          e.status,
        ),
        success: 'Статус учасника оновлено',
      ),
    );
    on<ParticipantRemoveRequested>(
      (e, emit) => _mutate(
        emit,
        () => _repository.removeParticipant(eventId, e.participantId),
        success: 'Учасника видалено зі списку',
      ),
    );
    on<JoinRequested>(
      (e, emit) => _mutate(
        emit,
        () => _repository.join(eventId),
        success: 'Ви приєдналися до заходу',
      ),
    );
    on<LeaveRequested>(
      (e, emit) => _mutate(
        emit,
        () => _repository.leave(eventId),
        success: 'Ви залишили захід',
      ),
    );
    on<TaskSaveRequested>(
      (e, emit) => _mutate(
        emit,
        () => _repository.saveTask(e.draft),
        success: e.draft.id == null ? 'Завдання створено' : 'Завдання оновлено',
      ),
    );
    on<TaskDeleteRequested>(
      (e, emit) => _mutate(
        emit,
        () => _repository.deleteTask(eventId, e.taskId),
        success: 'Завдання видалено',
      ),
    );
    on<TaskAssignRequested>(
      (e, emit) => _mutate(
        emit,
        () => _repository.assignTask(eventId, e.taskId, e.assigneeId),
        success: e.assigneeId == null
            ? 'Призначення знято'
            : 'Виконавця призначено',
        closesDialog: true,
      ),
    );
    on<TaskStatusChanged>(
      (e, emit) => _mutate(
        emit,
        () => _repository.setTaskStatus(eventId, e.taskId, e.status),
        success: 'Статус завдання: ${e.status.label}',
      ),
    );
    on<TaskStatusFilterChanged>(
      (e, emit) => emit(
        state.copyWith(
          taskStatusFilter: e.status,
          clearTaskStatusFilter: e.status == null,
        ),
      ),
    );
    on<TaskAssigneeFilterChanged>(
      (e, emit) => emit(
        state.copyWith(
          assigneeFilter: e.assigneeFilter,
          clearAssigneeFilter: e.assigneeFilter == null,
        ),
      ),
    );
  }

  final EventsRepository _repository;
  final String eventId;

  Future<void> _onLoad(
    DetailsLoadRequested event,
    Emitter<DetailsState> emit,
  ) async {
    if (!event.silent) emit(state.copyWith(status: DetailsStatus.loading));
    try {
      emit(await _fetch(state));
    } on AppException catch (e) {
      emit(
        state.copyWith(status: DetailsStatus.failure, errorMessage: e.message),
      );
    } catch (error, stackTrace) {
      unawaited(ErrorReportingService.report(error, stackTrace));
      emit(
        state.copyWith(
          status: DetailsStatus.failure,
          errorMessage: 'Не вдалося завантажити захід. Спробуйте ще раз',
        ),
      );
    }
  }

  Future<DetailsState> _fetch(
    DetailsState base, {
    DetailsAction? action,
  }) async {
    final event = await _repository.getEvent(eventId);
    final participants = await _repository.getParticipants(eventId);
    final tasks = await _repository.getTasks(eventId);
    return base.copyWith(
      status: DetailsStatus.loaded,
      event: event,
      participants: participants,
      tasks: tasks,
      currentUserId: _repository.currentUserId,
      isBusy: false,
      action: action,
    );
  }

  Future<void> _mutate(
    Emitter<DetailsState> emit,
    Future<void> Function() operation, {
    required String success,
    bool closesDialog = false,
  }) async {
    emit(state.copyWith(isBusy: true));
    try {
      await operation();
      emit(
        await _fetch(
          state,
          action: DetailsSuccessAction(success, closesDialog: closesDialog),
        ),
      );
    } on AppException catch (e) {
      emit(
        state.copyWith(isBusy: false, action: DetailsFailureAction(e.message)),
      );
    } catch (error, stackTrace) {
      unawaited(ErrorReportingService.report(error, stackTrace));
      emit(
        state.copyWith(
          isBusy: false,
          action: const DetailsFailureAction(
            'Не вдалося виконати дію. Спробуйте ще раз',
          ),
        ),
      );
    }
  }
}
