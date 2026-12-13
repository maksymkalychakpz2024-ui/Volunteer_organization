import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volunteer_events_organizer/core/services/app_logger.dart';

class AppBlocObserver extends BlocObserver {
  @override
  void onEvent(Bloc<dynamic, dynamic> bloc, Object? event) {
    super.onEvent(bloc, event);
    AppLogger.log('${bloc.runtimeType} ← ${event.runtimeType}');
  }

  @override
  void onChange(BlocBase<dynamic> bloc, Change<dynamic> change) {
    super.onChange(bloc, change);
    AppLogger.log(
      '${bloc.runtimeType}: ${change.currentState.runtimeType} → ${change.nextState.runtimeType}',
    );
  }

  @override
  void onError(BlocBase<dynamic> bloc, Object error, StackTrace stackTrace) {
    AppLogger.log('${bloc.runtimeType} помилка: ${error.runtimeType}');
    super.onError(bloc, error, stackTrace);
  }
}
