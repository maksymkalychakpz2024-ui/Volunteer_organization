import 'package:flutter/material.dart';
import 'package:volunteer_events_organizer/core/theme/app_colors.dart';

class EventCover extends StatelessWidget {
  const EventCover({
    super.key,
    required this.seed,
    this.imageUrl,
    this.height = 160,
    this.dimmed = false,
    this.borderRadius = BorderRadius.zero,
    this.child,
  });

  final String seed;
  final String? imageUrl;
  final double height;

  final bool dimmed;
  final BorderRadius borderRadius;
  final Widget? child;

  static const List<List<Color>> _palettes = [
    [Color(0xFF2E7D5B), Color(0xFF8CCFA9)],
    [Color(0xFF1F5B8A), Color(0xFF8BBFE8)],
    [Color(0xFF8A5A00), Color(0xFFF0C877)],
    [Color(0xFF5B3F8A), Color(0xFFBBA4E8)],
    [Color(0xFF8A2E4F), Color(0xFFE8A4BC)],
    [Color(0xFF3B6B6B), Color(0xFFA4D3D3)],
  ];

  static const List<IconData> _icons = [
    Icons.park_outlined,
    Icons.volunteer_activism_outlined,
    Icons.storefront_outlined,
    Icons.palette_outlined,
    Icons.directions_run,
    Icons.checkroom_outlined,
  ];

  int get _index => seed.codeUnits.fold<int>(0, (sum, unit) => sum + unit);

  @override
  Widget build(BuildContext context) {
    final palette = _palettes[_index % _palettes.length];
    final icon = _icons[_index % _icons.length];

    final url = imageUrl;
    final placeholder = _placeholder(palette, icon);

    return ClipRRect(
      borderRadius: borderRadius,
      child: SizedBox(
        height: height,
        width: double.infinity,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (url != null && url.isNotEmpty)
              Image.network(
                url,
                fit: BoxFit.cover,
                webHtmlElementStrategy: WebHtmlElementStrategy.fallback,
                errorBuilder: (context, error, stackTrace) => placeholder,
                loadingBuilder: (context, child, progress) =>
                    progress == null ? child : placeholder,
              )
            else
              placeholder,
            if (dimmed)
              ColoredBox(
                color: AppColors.pageBackground.withValues(alpha: 0.55),
              ),
            if (child != null) child!,
          ],
        ),
      ),
    );
  }

  Widget _placeholder(List<Color> palette, IconData icon) {
    return Stack(
      fit: StackFit.expand,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: palette,
            ),
          ),
        ),
        Center(
          child: Icon(
            icon,
            size: height * 0.4,
            color: Colors.white.withValues(alpha: 0.55),
          ),
        ),
      ],
    );
  }
}
