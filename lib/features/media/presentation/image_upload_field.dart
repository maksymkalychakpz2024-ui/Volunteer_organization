import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import 'package:volunteer_events_organizer/core/theme/app_colors.dart';
import 'package:volunteer_events_organizer/core/theme/app_spacing.dart';
import 'package:volunteer_events_organizer/core/widgets/widgets.dart';
import 'package:volunteer_events_organizer/features/media/bloc/image_upload_bloc.dart';
import 'package:volunteer_events_organizer/features/media/data/media_repository.dart';
import 'package:volunteer_events_organizer/features/media/domain/picked_image.dart';

Future<PickedImage?> pickImageFromDevice() async {
  final file = await ImagePicker().pickImage(source: ImageSource.gallery);
  if (file == null) return null;
  final bytes = await file.readAsBytes();
  return PickedImage(
    fileName: file.name,
    bytes: bytes,
    mimeType: _mimeTypeOf(file),
  );
}

String _mimeTypeOf(XFile file) {
  final reported = file.mimeType;
  if (reported != null && reported.isNotEmpty) return reported.toLowerCase();
  final name = file.name.toLowerCase();
  if (name.endsWith('.png')) return 'image/png';
  if (name.endsWith('.webp')) return 'image/webp';
  if (name.endsWith('.jpg') || name.endsWith('.jpeg')) return 'image/jpeg';
  return 'application/octet-stream';
}

class ImageUploadField extends StatelessWidget {
  const ImageUploadField({
    super.key,
    required this.folder,
    required this.imageUrl,
    required this.onChanged,
    this.enabled = true,
    this.title = 'Додайте обкладинку (необов’язково)',
  });

  final String folder;
  final String? imageUrl;
  final ValueChanged<String?> onChanged;
  final bool enabled;
  final String title;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => ImageUploadBloc(context.read<MediaRepository>()),
      child: _Body(
        folder: folder,
        imageUrl: imageUrl,
        onChanged: onChanged,
        enabled: enabled,
        title: title,
      ),
    );
  }
}

class _Body extends StatelessWidget {
  const _Body({
    required this.folder,
    required this.imageUrl,
    required this.onChanged,
    required this.enabled,
    required this.title,
  });

  final String folder;
  final String? imageUrl;
  final ValueChanged<String?> onChanged;
  final bool enabled;
  final String title;

  Future<void> _pick(BuildContext context) async {
    final bloc = context.read<ImageUploadBloc>();
    final image = await pickImageFromDevice();
    if (image == null) return;
    bloc.add(ImageUploadRequested(folder: folder, image: image));
  }

  @override
  Widget build(BuildContext context) {
    final url = imageUrl;
    final hasImage = url != null && url.isNotEmpty;

    return BlocConsumer<ImageUploadBloc, ImageUploadState>(
      listener: (context, state) {
        if (state is ImageUploadSuccess) onChanged(state.url);
      },
      builder: (context, state) {
        final uploading = state is ImageUploading;
        return Container(
          width: double.infinity,
          padding: const EdgeInsets.all(AppSpacing.medium),
          decoration: BoxDecoration(
            color: AppColors.tile,
            borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
            border: Border.all(color: AppColors.outline.withValues(alpha: 0.5)),
          ),
          child: Column(
            children: [
              if (hasImage)
                ClipRRect(
                  borderRadius: BorderRadius.circular(AppSpacing.radiusMedium),
                  child: SizedBox(
                    height: 160,
                    width: double.infinity,
                    child: Image.network(
                      url,
                      fit: BoxFit.cover,
                      webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                      errorBuilder: (context, error, stackTrace) =>
                          const Center(
                            child: Icon(Icons.broken_image_outlined),
                          ),
                    ),
                  ),
                )
              else ...[
                const IconBadge(icon: Icons.add_photo_alternate_outlined),
                const SizedBox(height: AppSpacing.small),
                Text(
                  title,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: AppSpacing.xs),
                const Text(
                  'JPEG, PNG або WebP, до 5 МБ',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
              const SizedBox(height: AppSpacing.medium),
              if (uploading)
                const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                    SizedBox(width: AppSpacing.small),
                    Text('Завантаження файлу…'),
                  ],
                )
              else
                Wrap(
                  spacing: AppSpacing.small,
                  runSpacing: AppSpacing.small,
                  alignment: WrapAlignment.center,
                  children: [
                    AppTonalButton(
                      label: hasImage ? 'Замінити файл' : 'Обрати файл',
                      icon: Icons.upload_file_outlined,
                      onPressed: enabled ? () => _pick(context) : null,
                    ),
                    if (hasImage)
                      AppTextButton(
                        label: 'Видалити',
                        icon: Icons.delete_outline,
                        onPressed: enabled
                            ? () {
                                context.read<ImageUploadBloc>().add(
                                  const ImageUploadReset(),
                                );
                                onChanged(null);
                              }
                            : null,
                      ),
                  ],
                ),
              if (state is ImageUploadFailure) ...[
                const SizedBox(height: AppSpacing.small),
                ErrorBanner(message: state.message),
              ],
            ],
          ),
        );
      },
    );
  }
}
