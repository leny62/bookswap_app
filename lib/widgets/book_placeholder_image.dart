import 'package:flutter/material.dart';
import '../utils/theme.dart';

class BookPlaceholderImage extends StatelessWidget {
  final double? width;
  final double? height;
  final BorderRadius borderRadius;

  const BookPlaceholderImage({
    super.key,
    this.width,
    this.height,
    this.borderRadius = const BorderRadius.all(Radius.circular(8)),
  });

  @override
  Widget build(BuildContext context) {
    final resolvedHeight = height ?? 200;
    final resolvedWidth = width ?? resolvedHeight * 0.7;

    return SizedBox(
      width: width,
      height: height,
      child: ClipRRect(
        borderRadius: borderRadius,
        child: Stack(
          fit: StackFit.expand,
          children: [
            CustomPaint(
              painter: _BookPlaceholderPainter(),
            ),
            Align(
              alignment: Alignment.bottomCenter,
              child: Container(
                height: resolvedHeight * 0.2,
                decoration: BoxDecoration(
                  color: AppTheme.primaryDark,
                  borderRadius: BorderRadius.only(
                    bottomLeft: borderRadius.bottomLeft,
                    bottomRight: borderRadius.bottomRight,
                  ),
                ),
              ),
            ),
            Center(
              child: Icon(
                Icons.menu_book_rounded,
                size: (resolvedWidth) * 0.45,
                color: AppTheme.accentYellow,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BookPlaceholderPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final gradient = const LinearGradient(
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
      colors: [
        Color(0xFF2E2E48),
        Color(0xFF1E1E2E),
      ],
    );

    final rect = Offset.zero & size;
    final paint = Paint()..shader = gradient.createShader(rect);
    canvas.drawRect(rect, paint);

    final stripePaint = Paint()
      ..color = AppTheme.primaryDark.withValues(alpha: 0.35)
      ..style = PaintingStyle.fill;

    final stripeWidth = size.width * 0.18;
    final spacing = size.width * 0.12;
    double x = spacing;

    while (x < size.width) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(x, size.height * 0.18, stripeWidth, size.height * 0.6),
          const Radius.circular(6),
        ),
        stripePaint,
      );
      x += stripeWidth + spacing;
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
