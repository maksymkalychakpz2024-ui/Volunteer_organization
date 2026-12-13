import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volunteer_events_organizer/core/errors/app_exception.dart';
import 'package:volunteer_events_organizer/core/services/error_reporting_service.dart';
import 'package:volunteer_events_organizer/features/events/data/events_repository.dart';
import 'package:volunteer_events_organizer/features/events/domain/event_summary.dart';
import 'package:volunteer_events_organizer/features/events/domain/task_item.dart';

sealed class HomeEvent {
  const HomeEvent();
}

class HomeLoadRequested extends HomeEvent {
  const HomeLoadRequested({this.silent = false});

  final bool silent;
}

class HomeTaskFilterChanged extends HomeEvent {
  const HomeTaskFilterChanged(this.status);

  final TaskStatus status;
}

enum HomeStatus { loading, loaded, failure }

class HomeState {
  const HomeState({
    this.status = HomeStatus.loading,
    this.data,
    this.taskFilter = TaskStatus.newTask,
    this.errorMessage,
  });

  final HomeStatus status;
  final HomeData? data;
  final TaskStatus taskFilter;
  final String? errorMessage;

  List<TaskWithEvent> get filteredTasks =>
      data?.myTasks.where((t) => t.task.status == taskFilter).toList() ??
      const [];

  HomeState copyWith({
    HomeStatus? status,
    HomeData? data,
    TaskStatus? taskFilter,
    String? errorMessage,
  }) {
    return HomeState(
      status: status ?? this.status,
      data: data ?? this.data,
      taskFilter: taskFilter ?? this.taskFilter,
      errorMessage: errorMessage,
    );
  }
}

// ------------------------------------------------------------------- BLoC

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc(this._repository) : super(const HomeState()) {
    on<HomeLoadRequested>(_onLoad);
    on<HomeTaskFilterChanged>(
      (event, emit) => emit(state.copyWith(taskFilter: event.status)),
    );
  }

  final EventsRepository _repository;

  Future<void> _onLoad(HomeLoadRequested event, Emitter<HomeState> emit) async {
    if (!event.silent) emit(state.copyWith(status: HomeStatus.loading));
    try {
      final data = await _repository.getHomeData();
      emit(state.copyWith(status: HomeStatus.loaded, data: data));
    } on AppException catch (e) {
      emit(state.copyWith(status: HomeStatus.failure, errorMessage: e.message));
    } catch (error, stackTrace) {
      unawaited(ErrorReportingService.report(error, stackTrace));
      emit(
        state.copyWith(
          status: HomeStatus.failure,
          errorMessage: 'Не вдалося завантажити дані. Спробуйте ще раз',
        ),
      );
    }
  }
}
