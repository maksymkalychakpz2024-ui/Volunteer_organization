import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:volunteer_events_organizer/core/data/avatar_presets.dart';
import 'package:volunteer_events_organizer/core/theme/app_colors.dart';
import 'package:volunteer_events_organizer/core/theme/app_spacing.dart';
import 'package:volunteer_events_organizer/core/utils/validators.dart';
import 'package:volunteer_events_organizer/core/widgets/widgets.dart';
import 'package:volunteer_events_organizer/features/auth/data/auth_repository.dart';
import 'package:volunteer_events_organizer/features/media/presentation/image_upload_field.dart';

class PhotoPickerDialog extends StatefulWidget {
  const PhotoPickerDialog({super.key, this.currentUrl});

  final String? currentUrl;

  @override
  State<PhotoPickerDialog> createState() => _PhotoPickerDialogState();
}

class _PhotoPickerDialogState extends State<PhotoPickerDialog> {
  final _formKey = GlobalKey<FormState>();
  final _urlController = TextEditingController();

  String? _selectedUrl;
  String? _previewUrl;
  String? _uploadedUrl;

  @override
  void initState() {
    super.initState();
    _selectedUrl = widget.currentUrl;
  }

  @override
  void dispose() {
    _urlController.dispose();
    super.dispose();
  }

  void _showPreview() {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _previewUrl = _urlController.text.trim();
      _selectedUrl = _previewUrl;
    });
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.radiusLarge),
      ),
      title: const Text('Фото профілю'),
      content: SizedBox(
        width: 480,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ImageUploadField(
                folder:
                    'avatars/${context.read<AuthRepository>().currentProfile?.id ?? 'user'}',
                imageUrl: _uploadedUrl,
                title: 'Завантажте власне фото',
                onChanged: (url) => setState(() {
                  _uploadedUrl = url;
                  _selectedUrl = url;
                  _previewUrl = null;
                }),
              ),
              const SizedBox(height: AppSpacing.large),
              const Text(
                'або оберіть готовий аватар',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: AppSpacing.small),
              Wrap(
                spacing: AppSpacing.small,
                runSpacing: AppSpacing.small,
                children: [
                  for (final url in AvatarPresets.urls)
                    _PresetTile(
                      url: url,
                      selected: _selectedUrl == url,
                      onTap: () => setState(() {
                        _selectedUrl = url;
                        _previewUrl = null;
                      }),
                    ),
                ],
              ),
              const SizedBox(height: AppSpacing.large),
              const Text(
                'або вставте посилання на зображення',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: AppSpacing.small),
              Form(
                key: _formKey,
                child: AppTextField(
                  controller: _urlController,
                  label: 'Посилання на зображення (https://)',
                  prefixIcon: Icons.link,
                  keyboardType: TextInputType.url,
                  textInputAction: TextInputAction.done,
                  validator: Validators.httpsUrl,
                  onSubmitted: (_) => _showPreview(),
                ),
              ),
              const SizedBox(height: AppSpacing.small),
              Row(
                children: [
                  AppTonalButton(
                    label: 'Переглянути',
                    icon: Icons.visibility_outlined,
                    onPressed: _showPreview,
                  ),
                  if (_previewUrl != null) ...[
                    const SizedBox(width: AppSpacing.medium),
                    UserAvatar(initials: '?', imageUrl: _previewUrl, size: 64),
                  ],
                ],
              ),
            ],
          ),
        ),
      ),
      actionsPadding: const EdgeInsets.all(AppSpacing.medium),
      actions: [
        if (widget.currentUrl != null && widget.currentUrl!.isNotEmpty)
          TextButton(
            style: TextButton.styleFrom(foregroundColor: AppColors.error),
            onPressed: () => Navigator.of(context).pop(''),
            child: const Text('Видалити фото'),
          ),
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Скасувати'),
        ),
        AppFilledButton(
          label: 'Застосувати',
          onPressed: (_selectedUrl == null || _selectedUrl!.isEmpty)
              ? null
              : () => Navigator.of(context).pop(_selectedUrl),
        ),
      ],
    );
  }
}

class _PresetTile extends StatelessWidget {
  const _PresetTile({
    required this.url,
    required this.selected,
    required this.onTap,
  });

  final String url;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      customBorder: const CircleBorder(),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: selected ? AppColors.primary : Colors.transparent,
            width: 2,
          ),
        ),
        child: UserAvatar(initials: '?', imageUrl: url, size: 56),
      ),
    );
  }
}
