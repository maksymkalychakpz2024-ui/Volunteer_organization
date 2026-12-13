import 'dart:async';

import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volunteer_events_organizer/core/errors/app_exception.dart';
import 'package:volunteer_events_organizer/core/services/error_reporting_service.dart';
import 'package:volunteer_events_organizer/features/media/data/media_repository.dart';
import 'package:volunteer_events_organizer/features/media/domain/picked_image.dart';

sealed class ImageUploadEvent {
  const ImageUploadEvent();
}

class ImageUploadRequested extends ImageUploadEvent {
  const ImageUploadRequested({required this.folder, required this.image});

  final String folder;
  final PickedImage image;
}

class ImageUploadReset extends ImageUploadEvent {
  const ImageUploadReset();
}

sealed class ImageUploadState {
  const ImageUploadState();
}

class ImageUploadIdle extends ImageUploadState {
  const ImageUploadIdle();
}

class ImageUploading extends ImageUploadState {
  const ImageUploading();
}

class ImageUploadSuccess extends ImageUploadState {
  const ImageUploadSuccess(this.url);

  final String url;
}

class ImageUploadFailure extends ImageUploadState {
  const ImageUploadFailure(this.message);

  final String message;
}

// ------------------------------------------------------------------- BLoC

/// [MediaRepository]: Idle → Uploading → Success / Failure.
class ImageUploadBloc extends Bloc<ImageUploadEvent, ImageUploadState> {
  ImageUploadBloc(this._repository) : super(const ImageUploadIdle()) {
    on<ImageUploadRequested>(_onUpload);
    on<ImageUploadReset>((event, emit) => emit(const ImageUploadIdle()));
  }

  final MediaRepository _repository;

  Future<void> _onUpload(
    ImageUploadRequested event,
    Emitter<ImageUploadState> emit,
  ) async {
    final error = ImageRules.validate(event.image);
    if (error != null) {
      emit(ImageUploadFailure(error));
      return;
    }
    emit(const ImageUploading());
    try {
      final url = await _repository.uploadImage(
        folder: event.folder,
        image: event.image,
      );
      emit(ImageUploadSuccess(url));
    } on AppException catch (e) {
      emit(ImageUploadFailure(e.message));
    } catch (error, stackTrace) {
      unawaited(ErrorReportingService.report(error, stackTrace));
      emit(
        const ImageUploadFailure(
          'Не вдалося завантажити файл. Спробуйте ще раз',
        ),
      );
    }
  }
}
