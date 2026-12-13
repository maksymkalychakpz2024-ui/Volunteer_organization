import 'package:flutter/material.dart';
import 'package:volunteer_events_organizer/core/theme/app_colors.dart';

class UserAvatar extends StatelessWidget {
  const UserAvatar({
    super.key,
    required this.initials,
    this.imageUrl,
    this.size = 96,
    this.onCameraTap,
  });

  final String initials;
  final String? imageUrl;
  final double size;
  final VoidCallback? onCameraTap;

  @override
  Widget build(BuildContext context) {
    final initialsView = Container(
      width: size,
      height: size,
      color: AppColors.primaryContainer,
      alignment: Alignment.center,
      child: Text(
        initials,
        style: TextStyle(
          fontSize: size * 0.28,
          fontWeight: FontWeight.w700,
          color: AppColors.primary,
        ),
      ),
    );
    final url = imageUrl;
    final hasImage = url != null && url.isNotEmpty;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Positioned.fill(
            child: ClipOval(
              child: hasImage
                  ? Image.network(
                      url,
                      fit: BoxFit.cover,

                      webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                      errorBuilder: (context, error, stackTrace) =>
                          initialsView,
                      loadingBuilder: (context, child, progress) =>
                          progress == null ? child : initialsView,
                    )
                  : initialsView,
            ),
          ),
          if (onCameraTap != null)
            Positioned(
              right: 0,
              bottom: 0,
              child: Material(
                color: AppColors.primary,
                shape: const CircleBorder(),
                child: InkWell(
                  customBorder: const CircleBorder(),
                  onTap: onCameraTap,
                  child: const SizedBox(
                    width: 32,
                    height: 32,
                    child: Icon(
                      Icons.photo_camera_outlined,
                      size: 16,
                      color: AppColors.onPrimary,
                    ),
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
