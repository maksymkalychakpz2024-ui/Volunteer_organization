import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:volunteer_events_organizer/core/config/app_env.dart';
import 'package:volunteer_events_organizer/core/services/app_bloc_observer.dart';
import 'package:volunteer_events_organizer/core/services/app_logger.dart';

void main() {
  group('AppEnv (значення за замовчуванням = dev)', () {
    test('середовище development', () {
      expect(AppEnv.name, 'development');
      expect(AppEnv.isProduction, isFalse);
      expect(AppEnv.label, 'DEV');
    });

    test('dev: журнал і позначка увімкнені, аналітика вимкнена', () {
      expect(AppEnv.enableLogging, isTrue);
      expect(AppEnv.showEnvBanner, isTrue);
      expect(AppEnv.analyticsEnabled, isFalse);
      expect(AppEnv.appName, 'VolunteerEvent-DEV');
    });
  });

  group('AppLogger та AppBlocObserver', () {
    late List<String> lines;
    late BlocObserver previousObserver;
    late void Function(String) previousSink;

    setUp(() {
      lines = [];
      previousObserver = Bloc.observer;
      previousSink = AppLogger.sink;
      AppLogger.sink = lines.add;
      Bloc.observer = AppBlocObserver();
    });

    tearDown(() {
      Bloc.observer = previousObserver;
      AppLogger.sink = previousSink;
    });

    test('повідомлення отримує позначку середовища', () {
      AppLogger.log('привіт');
      expect(lines, ['[DEV] привіт']);
    });

    test('спостерігач журналює зміну стану лише за типами', () async {
      final cubit = _CounterCubit();
      cubit.increment();
      await cubit.close();
      expect(lines, hasLength(1));
      expect(lines.single, '[DEV] _CounterCubit: int → int');
    });
  });
}

class _CounterCubit extends Cubit<int> {
  _CounterCubit() : super(0);

  void increment() => emit(state + 1);
}
