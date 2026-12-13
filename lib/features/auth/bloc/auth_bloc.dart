import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volunteer_events_organizer/core/services/analytics_service.dart';
import 'package:volunteer_events_organizer/features/auth/data/auth_exception.dart';
import 'package:volunteer_events_organizer/features/auth/data/auth_repository.dart';

sealed class AuthEvent {
  const AuthEvent();
}

class LoginSubmitted extends AuthEvent {
  const LoginSubmitted({required this.email, required this.password});

  final String email;
  final String password;
}

class RegisterSubmitted extends AuthEvent {
  const RegisterSubmitted({
    required this.email,
    required this.password,
    required this.displayName,
  });

  final String email;
  final String password;
  final String displayName;
}

class GoogleSignInRequested extends AuthEvent {
  const GoogleSignInRequested();
}

sealed class AuthState {
  const AuthState();
}

class AuthInitial extends AuthState {
  const AuthInitial();
}

class AuthLoading extends AuthState {
  const AuthLoading();
}

class AuthSuccess extends AuthState {
  const AuthSuccess(this.message);

  final String message;
}

class AuthFailure extends AuthState {
  const AuthFailure(this.message);

  final String message;
}

// ------------------------------------------------------------------- BLoC

class AuthBloc extends Bloc<AuthEvent, AuthState> {
  AuthBloc(this._repository) : super(const AuthInitial()) {
    on<LoginSubmitted>(_onLogin);
    on<RegisterSubmitted>(_onRegister);
    on<GoogleSignInRequested>(_onGoogle);
  }

  final AuthRepository _repository;

  Future<void> _onLogin(LoginSubmitted event, Emitter<AuthState> emit) async {
    emit(const AuthLoading());
    try {
      await _repository.signIn(email: event.email, password: event.password);
      unawaited(AnalyticsService.logLogin());
      emit(const AuthSuccess('Вхід виконано'));
    } on AuthException catch (e) {
      emit(AuthFailure(e.message));
    }
  }

  Future<void> _onRegister(
    RegisterSubmitted event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      await _repository.signUp(
        email: event.email,
        password: event.password,
        displayName: event.displayName,
      );
      unawaited(AnalyticsService.logSignUp());
      emit(const AuthSuccess('Обліковий запис створено'));
    } on AuthException catch (e) {
      emit(AuthFailure(e.message));
    }
  }

  Future<void> _onGoogle(
    GoogleSignInRequested event,
    Emitter<AuthState> emit,
  ) async {
    emit(const AuthLoading());
    try {
      final isNewUser = await _repository.signInWithGoogle();
      unawaited(
        isNewUser
            ? AnalyticsService.logSignUp(method: 'google')
            : AnalyticsService.logLogin(method: 'google'),
      );
      emit(
        AuthSuccess(isNewUser ? 'Обліковий запис створено' : 'Вхід виконано'),
      );
    } on AuthException catch (e) {
      emit(AuthFailure(e.message));
    }
  }
}
