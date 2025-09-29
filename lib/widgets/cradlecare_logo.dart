import 'package:flutter/material.dart';

class CradleCareLogo extends StatelessWidget {
  final double size;
  final bool showText;
  final Color? backgroundColor;

  const CradleCareLogo({
    super.key,
    this.size = 100,
    this.showText = true,
    this.backgroundColor,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: size,
          height: size,
          decoration: BoxDecoration(
            color: backgroundColor ?? Colors.transparent,
            shape: BoxShape.circle,
            boxShadow: [
              BoxShadow(
                color: Colors.blue.withOpacity(0.2),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipOval(
            child: Image.asset(
              'assets/images/logo.png',
              width: size,
              height: size,
              fit: BoxFit.cover,
              errorBuilder: (context, error, stackTrace) {
                // Fallback to custom painted logo if image fails to load
                return CustomPaint(
                  painter: CradleCareLogoPainter(),
                  size: Size(size, size),
                );
              },
            ),
          ),
        ),
        if (showText) ...[
          const SizedBox(height: 16),
          Text(
            'CradleCare',
            style: Theme.of(context).textTheme.headlineMedium?.copyWith(
              fontWeight: FontWeight.bold,
              color: Colors.blue[800],
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Your journey, our support',
            style: Theme.of(
              context,
            ).textTheme.bodyMedium?.copyWith(color: Colors.grey[600]),
          ),
        ],
      ],
    );
  }
}

class CradleCareLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()..style = PaintingStyle.fill;
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    // Draw protective hands (left)
    paint.color = const Color(0xFF4ECDC4);
    final leftHandPath = Path();
    leftHandPath.moveTo(radius * 0.3, radius * 0.6);
    leftHandPath.quadraticBezierTo(
      radius * 0.2,
      radius * 0.5,
      radius * 0.15,
      radius * 0.6,
    );
    leftHandPath.quadraticBezierTo(
      radius * 0.1,
      radius * 0.7,
      radius * 0.15,
      radius * 0.8,
    );
    leftHandPath.lineTo(radius * 0.4, radius * 1.0);
    leftHandPath.quadraticBezierTo(
      radius * 0.45,
      radius * 1.05,
      radius * 0.5,
      radius * 1.0,
    );
    leftHandPath.lineTo(radius * 0.7, radius * 0.8);
    leftHandPath.quadraticBezierTo(
      radius * 0.75,
      radius * 0.7,
      radius * 0.7,
      radius * 0.6,
    );
    leftHandPath.close();
    canvas.drawPath(leftHandPath, paint);

    // Draw protective hands (right)
    final rightHandPath = Path();
    rightHandPath.moveTo(radius * 1.7, radius * 0.6);
    rightHandPath.quadraticBezierTo(
      radius * 1.8,
      radius * 0.5,
      radius * 1.85,
      radius * 0.6,
    );
    rightHandPath.quadraticBezierTo(
      radius * 1.9,
      radius * 0.7,
      radius * 1.85,
      radius * 0.8,
    );
    rightHandPath.lineTo(radius * 1.6, radius * 1.0);
    rightHandPath.quadraticBezierTo(
      radius * 1.55,
      radius * 1.05,
      radius * 1.5,
      radius * 1.0,
    );
    rightHandPath.lineTo(radius * 1.3, radius * 0.8);
    rightHandPath.quadraticBezierTo(
      radius * 1.25,
      radius * 0.7,
      radius * 1.3,
      radius * 0.6,
    );
    rightHandPath.close();
    canvas.drawPath(rightHandPath, paint);

    // Draw main cradle
    paint.shader = LinearGradient(
      colors: [const Color(0xFF6B73FF), const Color(0xFF9B59B6)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ).createShader(Rect.fromCircle(center: center, radius: radius));

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx, center.dy + radius * 0.2),
        width: radius * 0.9,
        height: radius * 0.5,
      ),
      paint,
    );

    // Draw baby silhouette
    paint.shader = null;
    paint.color = const Color(0xFFFFE4E1);
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(center.dx, center.dy + radius * 0.2),
        width: radius * 0.4,
        height: radius * 0.24,
      ),
      paint,
    );

    // Draw baby head
    paint.color = const Color(0xFFFFB6C1);
    canvas.drawCircle(
      Offset(center.dx - radius * 0.05, center.dy + radius * 0.1),
      radius * 0.12,
      paint,
    );

    // Draw heart above cradle
    paint.shader = LinearGradient(
      colors: [const Color(0xFFFF6B9D), const Color(0xFFFF8E8E)],
      begin: Alignment.topLeft,
      end: Alignment.bottomRight,
    ).createShader(Rect.fromCircle(center: center, radius: radius));

    final heartPath = Path();
    final heartCenter = Offset(center.dx, center.dy - radius * 0.3);
    heartPath.moveTo(heartCenter.dx, heartCenter.dy);
    heartPath.cubicTo(
      heartCenter.dx - radius * 0.1,
      heartCenter.dy - radius * 0.1,
      heartCenter.dx - radius * 0.3,
      heartCenter.dy - radius * 0.1,
      heartCenter.dx - radius * 0.3,
      heartCenter.dy + radius * 0.05,
    );
    heartPath.cubicTo(
      heartCenter.dx - radius * 0.3,
      heartCenter.dy + radius * 0.2,
      heartCenter.dx,
      heartCenter.dy + radius * 0.35,
      heartCenter.dx,
      heartCenter.dy + radius * 0.35,
    );
    heartPath.cubicTo(
      heartCenter.dx,
      heartCenter.dy + radius * 0.35,
      heartCenter.dx + radius * 0.3,
      heartCenter.dy + radius * 0.2,
      heartCenter.dx + radius * 0.3,
      heartCenter.dy + radius * 0.05,
    );
    heartPath.cubicTo(
      heartCenter.dx + radius * 0.3,
      heartCenter.dy - radius * 0.1,
      heartCenter.dx + radius * 0.1,
      heartCenter.dy - radius * 0.1,
      heartCenter.dx,
      heartCenter.dy,
    );
    heartPath.close();
    canvas.drawPath(heartPath, paint);

    // Draw decorative stars
    paint.shader = null;
    paint.color = const Color(0xFFFFD700).withOpacity(0.6);
    _drawStar(canvas, paint, Offset(radius * 0.7, radius * 0.5), radius * 0.08);
    _drawStar(
      canvas,
      paint,
      Offset(radius * 1.3, radius * 0.45),
      radius * 0.08,
    );
    _drawStar(canvas, paint, Offset(radius * 0.5, radius * 1.0), radius * 0.08);
    _drawStar(
      canvas,
      paint,
      Offset(radius * 1.5, radius * 0.95),
      radius * 0.08,
    );
  }

  void _drawStar(Canvas canvas, Paint paint, Offset center, double radius) {
    final path = Path();
    const double angle = 2 * 3.14159 / 5;

    for (int i = 0; i < 5; i++) {
      final double x =
          center.dx +
          radius *
              0.8 *
              (i % 2 == 0 ? 1 : 0.4) *
              (i == 0
                  ? 0
                  : (i == 1 || i == 4 ? 0.951 : (i == 2 ? 0.309 : -0.809)) *
                        (i == 1 || i == 2 ? 1 : -1));
      final double y =
          center.dy +
          radius *
              0.8 *
              (i % 2 == 0 ? 1 : 0.4) *
              (i == 0
                  ? -1
                  : (i == 1 || i == 4 ? -0.309 : (i == 2 ? 0.951 : 0.951)) *
                        (i == 3 || i == 4 ? 1 : 1));

      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}

// Simple logo widget without container styling
class SimpleCradleCareLogo extends StatelessWidget {
  final double size;
  final BoxFit fit;

  const SimpleCradleCareLogo({
    super.key,
    this.size = 100,
    this.fit = BoxFit.contain,
  });

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      'assets/images/logo.png',
      width: size,
      height: size,
      fit: fit,
      errorBuilder: (context, error, stackTrace) {
        // Fallback to a simple icon if image fails to load
        return Icon(Icons.child_care, size: size, color: Colors.blue[800]);
      },
    );
  }
}
