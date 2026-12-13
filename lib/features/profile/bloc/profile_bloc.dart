import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volunteer_events_organizer/core/services/analytics_service.dart';
import 'package:volunteer_events_organizer/features/auth/data/auth_exception.dart';
import 'package:volunteer_events_organizer/features/auth/data/auth_repository.dart';
import 'package:volunteer_events_organizer/features/profile/domain/user_profile.dart';

sealed class ProfileEvent {
  const ProfileEvent();
}

class ProfileLoadRequested extends ProfileEvent {
  const ProfileLoadRequested();
}

class ProfileUpdateSubmitted extends ProfileEvent {
  const ProfileUpdateSubmitted({required this.displayName, this.photoUrl});

  final String displayName;
  final String? photoUrl;
}

class ProfileGoogleLinkRequested extends ProfileEvent {
  const ProfileGoogleLinkRequested();
}

class ProfileLogoutRequested extends ProfileEvent {
  const ProfileLogoutRequested();
}

sealed class ProfileAction {
  const ProfileAction();
}

class ProfileSaved extends ProfileAction {
  const ProfileSaved();
}

class ProfileGoogleLinked extends ProfileAction {
  const ProfileGoogleLinked();
}

class ProfileLoggedOut extends ProfileAction {
  const ProfileLoggedOut();
}

enum ProfileStatus { loading, ready, saving, linking, loggingOut }

class ProfileState {
  const ProfileState({
    this.status = ProfileStatus.loading,
    this.profile,
    this.errorMessage,
    this.action,
  });

  final ProfileStatus status;
  final UserProfile? profile;

  final String? errorMessage;

  final ProfileAction? action;

  bool get isBusy =>
      status == ProfileStatus.saving ||
      status == ProfileStatus.linking ||
      status == ProfileStatus.loggingOut;

  ProfileState copyWith({
    ProfileStatus? status,
    UserProfile? profile,
    String? errorMessage,
    ProfileAction? action,
  }) {
    return ProfileState(
      status: status ?? this.status,
      profile: profile ?? this.profile,
      errorMessage: errorMessage,
      action: action,
    );
  }
}

// ------------------------------------------------------------------- BLoC

class ProfileBloc extends Bloc<ProfileEvent, ProfileState> {
  ProfileBloc(this._repository) : super(const ProfileState()) {
    on<ProfileLoadRequested>(_onLoad);
    on<ProfileUpdateSubmitted>(_onUpdate);
    on<ProfileGoogleLinkRequested>(_onLinkGoogle);
    on<ProfileLogoutRequested>(_onLogout);
  }

  final AuthRepository _repository;

  void _onLoad(ProfileLoadRequested event, Emitter<ProfileState> emit) {
    emit(
      state.copyWith(
        status: ProfileStatus.ready,
        profile: _repository.currentProfile,
      ),
    );
  }

  Future<void> _onUpdate(
    ProfileUpdateSubmitted event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(status: ProfileStatus.saving));
    try {
      final current = state.profile?.displayName ?? '';
      if (event.displayName != current) {
        await _repository.updateDisplayName(event.displayName);
      }
      final photo = event.photoUrl;
      if (photo != null) {
        await _repository.updatePhotoUrl(photo.isEmpty ? null : photo);
      }
      unawaited(AnalyticsService.logEvent('profile_updated'));
      emit(
        ProfileState(
          status: ProfileStatus.ready,
          profile: _repository.currentProfile,
          action: const ProfileSaved(),
        ),
      );
    } on AuthException catch (e) {
      emit(
        state.copyWith(status: ProfileStatus.ready, errorMessage: e.message),
      );
    }
  }

  Future<void> _onLinkGoogle(
    ProfileGoogleLinkRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(status: ProfileStatus.linking));
    try {
      await _repository.linkGoogle();
      unawaited(AnalyticsService.logEvent('google_linked'));
      emit(
        ProfileState(
          status: ProfileStatus.ready,
          profile: _repository.currentProfile,
          action: const ProfileGoogleLinked(),
        ),
      );
    } on AuthException catch (e) {
      emit(
        state.copyWith(status: ProfileStatus.ready, errorMessage: e.message),
      );
    }
  }

  Future<void> _onLogout(
    ProfileLogoutRequested event,
    Emitter<ProfileState> emit,
  ) async {
    emit(state.copyWith(status: ProfileStatus.loggingOut));
    try {
      await _repository.signOut();
      unawaited(AnalyticsService.logEvent('logout'));
      emit(
        ProfileState(
          status: ProfileStatus.ready,
          profile: state.profile,
          action: const ProfileLoggedOut(),
        ),
      );
    } on AuthException catch (e) {
      emit(
        state.copyWith(status: ProfileStatus.ready, errorMessage: e.message),
      );
    }
  }
}
