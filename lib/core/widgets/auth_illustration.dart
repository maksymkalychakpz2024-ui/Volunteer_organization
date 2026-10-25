import 'package:flutter/material.dart';
import 'package:volunteer_events_organizer/core/theme/app_colors.dart';

class AuthIllustration extends StatelessWidget {
  const AuthIllustration({super.key, this.size = 280});

  final double size;

  @override
  Widget build(BuildContext context) {
    final scale = size / 280;

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        children: [
          CustomPaint(
            size: Size.square(size),
            painter: _IllustrationPainter(),
          ),
          Positioned(
            left: 116 * scale,
            top: 38 * scale,
            child: Container(
              width: 48 * scale,
              height: 48 * scale,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: Icon(
                Icons.favorite,
                color: AppColors.primary,
                size: 24 * scale,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IllustrationPainter extends CustomPainter {
  Paint _paint(Color color) => Paint()..color = color;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 280;
    Offset p(double x, double y) => Offset(x * s, y * s);

    // Кільця на фоні
    canvas.drawCircle(p(140, 140), 135 * s, _paint(Colors.white.withValues(alpha: 0.55)));
    canvas.drawCircle(p(140, 140), 110 * s, _paint(const Color(0xFFDCEEE5)));

    // Світла «тінь» під фігурами
    canvas.drawOval(
      Rect.fromCenter(center: p(140, 200), width: 224 * s, height: 100 * s),
      _paint(const Color(0xFFB9D6C9).withValues(alpha: 0.6)),
    );

    // Бічні фігури
    final sideColor = _paint(const Color(0xFF4D6558));
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(52 * s, 140 * s, 100 * s, 74 * s),
        topLeft: Radius.circular(50 * s),
        topRight: Radius.circular(50 * s),
      ),
      sideColor,
    );
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(128 * s, 140 * s, 100 * s, 74 * s),
        topLeft: Radius.circular(50 * s),
        topRight: Radius.circular(50 * s),
      ),
      sideColor,
    );

    // Центральна фігура
    final mainColor = _paint(AppColors.primary);
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(104 * s, 134 * s, 72 * s, 88 * s),
        topLeft: Radius.circular(36 * s),
        topRight: Radius.circular(36 * s),
      ),
      mainColor,
    );

    // Голови
    canvas.drawCircle(p(82, 114), 19 * s, mainColor);
    canvas.drawCircle(p(198, 114), 19 * s, mainColor);
    canvas.drawCircle(p(140, 104), 22 * s, mainColor);

    // Основа
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(30 * s, 232 * s, 220 * s, 8 * s),
        Radius.circular(4 * s),
      ),
      _paint(const Color(0xFFD5E2DA)),
    );

    // Іскорка зверху
    final c = p(140, 22);
    final r = 10 * s;
    final star = Path()
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx, c.dy, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx, c.dy, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(star, mainColor);

    // Декоративні точки
    canvas.drawCircle(p(46, 76), 4 * s, mainColor);
    canvas.drawCircle(p(234, 80), 3 * s, mainColor);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
