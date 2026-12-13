import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:volunteer_events_organizer/core/errors/app_exception.dart';
import 'package:volunteer_events_organizer/features/media/bloc/image_upload_bloc.dart';
import 'package:volunteer_events_organizer/features/media/data/media_repository.dart';
import 'package:volunteer_events_organizer/features/media/domain/picked_image.dart';

class _FakeMediaRepository implements MediaRepository {
  _FakeMediaRepository({this.fail = false});

  final bool fail;
  String? lastFolder;

  @override
  Future<String> uploadImage({
    required String folder,
    required PickedImage image,
  }) async {
    lastFolder = folder;
    if (fail) throw const AppException('Немає доступу до сховища');
    return 'https://storage.example.com/$folder/${image.fileName}';
  }

  @override
  Future<void> deleteByUrl(String url) async {}
}

PickedImage _image({String mime = 'image/png', int size = 1024}) =>
    PickedImage(fileName: 'photo.png', bytes: Uint8List(size), mimeType: mime);

void main() {
  group('ImageRules', () {
    test('приймає JPEG, PNG і WebP до 5 МБ', () {
      expect(ImageRules.validate(_image(mime: 'image/jpeg')), isNull);
      expect(ImageRules.validate(_image(mime: 'image/png')), isNull);
      expect(ImageRules.validate(_image(mime: 'image/webp')), isNull);
    });

    test('відхиляє інший формат і завеликий файл', () {
      expect(
        ImageRules.validate(_image(mime: 'image/gif')),
        contains('формат'),
      );
      expect(
        ImageRules.validate(_image(size: ImageRules.maxBytes + 1)),
        contains('5 МБ'),
      );
    });
  });

  group('ImageUploadBloc', () {
    test('Uploading → Success з посиланням на файл', () async {
      final repo = _FakeMediaRepository();
      final bloc = ImageUploadBloc(repo);

      expectLater(
        bloc.stream,
        emitsInOrder([isA<ImageUploading>(), isA<ImageUploadSuccess>()]),
      );
      bloc.add(ImageUploadRequested(folder: 'covers/u1', image: _image()));
      final state = await bloc.stream.firstWhere(
        (s) => s is ImageUploadSuccess,
      );

      expect(
        (state as ImageUploadSuccess).url,
        'https://storage.example.com/covers/u1/photo.png',
      );
      expect(repo.lastFolder, 'covers/u1');
      await bloc.close();
    });

    test(
      'Failure, якщо формат не підходить: репозиторій не викликається',
      () async {
        final repo = _FakeMediaRepository();
        final bloc = ImageUploadBloc(repo);

        bloc.add(
          ImageUploadRequested(
            folder: 'covers/u1',
            image: _image(mime: 'image/gif'),
          ),
        );
        await bloc.stream.firstWhere((s) => s is ImageUploadFailure);
        expect(repo.lastFolder, isNull);
        await bloc.close();
      },
    );

    test('Failure, якщо сховище повернуло помилку', () async {
      final bloc = ImageUploadBloc(_FakeMediaRepository(fail: true));

      bloc.add(ImageUploadRequested(folder: 'covers/u1', image: _image()));
      final state = await bloc.stream.firstWhere(
        (s) => s is ImageUploadFailure,
      );
      expect((state as ImageUploadFailure).message, 'Немає доступу до сховища');
      await bloc.close();
    });
  });
}
