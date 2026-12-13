import 'dart:async';

import 'package:http/http.dart' as http;
import 'package:volunteer_events_organizer/core/config/supabase_config.dart';
import 'package:volunteer_events_organizer/core/errors/app_exception.dart';
import 'package:volunteer_events_organizer/features/media/data/media_repository.dart';
import 'package:volunteer_events_organizer/features/media/domain/picked_image.dart';

class SupabaseMediaRepository implements MediaRepository {
  SupabaseMediaRepository({http.Client? client})
    : _client = client ?? http.Client();

  final http.Client _client;

  String get _base => SupabaseConfig.url.replaceAll(RegExp(r'/+$'), '');

  Map<String, String> get _authHeaders => {
    'apikey': SupabaseConfig.anonKey,

    if (SupabaseConfig.anonKey.startsWith('eyJ'))
      'Authorization': 'Bearer ${SupabaseConfig.anonKey}',
  };

  @override
  Future<String> uploadImage({
    required String folder,
    required PickedImage image,
  }) async {
    final error = ImageRules.validate(image);
    if (error != null) throw AppException(error);
    if (!SupabaseConfig.isConfigured) {
      throw const AppException(
        'Хмарне сховище не налаштовано (SupabaseConfig)',
      );
    }

    final path =
        '$folder/${DateTime.now().millisecondsSinceEpoch}.${image.extension}';
    final uri = Uri.parse(
      '$_base/storage/v1/object/${SupabaseConfig.bucket}/$path',
    );
    try {
      final response = await _client
          .post(
            uri,
            headers: {
              ..._authHeaders,
              'Content-Type': image.mimeType,
              'x-upsert': 'true',
            },
            body: image.bytes,
          )
          .timeout(const Duration(seconds: 30));
      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw AppException(_messageFor(response.statusCode));
      }
    } on TimeoutException {
      throw const AppException('Час очікування вичерпано. Спробуйте ще раз');
    } on http.ClientException {
      throw const AppException(
        'Немає з’єднання із сервером. Перевірте інтернет',
      );
    }
    return '$_base/storage/v1/object/public/${SupabaseConfig.bucket}/$path';
  }

  @override
  Future<void> deleteByUrl(String url) async {
    final marker = '/object/public/${SupabaseConfig.bucket}/';
    final index = url.indexOf(marker);
    if (index < 0 || !SupabaseConfig.isConfigured) return;
    final path = url.substring(index + marker.length);
    try {
      await _client.delete(
        Uri.parse('$_base/storage/v1/object/${SupabaseConfig.bucket}/$path'),
        headers: _authHeaders,
      );
    } catch (_) {}
  }

  String _messageFor(int status) {
    return switch (status) {
      400 || 413 => 'Сервер відхилив файл. Перевірте формат і розмір',
      401 || 403 => 'Немає доступу до сховища. Перевірте політики Storage',
      404 => 'Bucket не знайдено. Перевірте його назву',
      _ => 'Не вдалося завантажити файл (код $status)',
    };
  }
}
