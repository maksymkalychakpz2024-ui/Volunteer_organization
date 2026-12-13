import 'package:volunteer_events_organizer/features/media/domain/picked_image.dart';

abstract interface class MediaRepository {
  Future<String> uploadImage({
    required String folder,
    required PickedImage image,
  });

  Future<void> deleteByUrl(String url);
}

class ImageRules {
  const ImageRules._();

  static const int maxBytes = 5 * 1024 * 1024;
  static const Set<String> allowedMimeTypes = {
    'image/jpeg',
    'image/png',
    'image/webp',
  };

  static String? validate(PickedImage image) {
    if (!allowedMimeTypes.contains(image.mimeType)) {
      return 'Непідтримуваний формат. Оберіть JPEG, PNG або WebP';
    }
    if (image.sizeInBytes > maxBytes) {
      return 'Файл завеликий. Максимальний розмір — 5 МБ';
    }
    return null;
  }
}
