import "dart:math" as math;

import "package:flutter/material.dart";

import "package:playbondhu/core/theme/app_theme.dart";

/// Stylized football with a gentle floating motion (no external assets).
class AnimatedSportsBall extends StatelessWidget {
  const AnimatedSportsBall({
    required this.animation,
    super.key,
    this.size = 120,
  });

  final Animation<double> animation;
  final double size;

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: animation,
      builder: (context, child) {
        final t = animation.value;
        final bounce = math.sin(t * math.pi * 2) * 0.06;
        final scale = 1 + math.sin(t * math.pi * 2 + 0.5) * 0.04;
        return Transform.translate(
          offset: Offset(0, bounce * size),
          child: Transform.rotate(
            angle: t * math.pi * 0.35,
            child: Transform.scale(
              scale: scale,
              child: child,
            ),
          ),
        );
      },
      child: CustomPaint(
        size: Size(size, size),
        painter: _FootballPainter(),
      ),
    );
  }
}

class _FootballPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width * 0.46;

    final shadow = Paint()
      ..color = Colors.black.withValues(alpha: 0.35)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 10);
    canvas.drawOval(
      Rect.fromCenter(
        center: center.translate(0, radius * 0.55),
        width: radius * 1.5,
        height: radius * 0.45,
      ),
      shadow,
    );

    final base = Paint()
      ..shader = RadialGradient(
        colors: [
          const Color(0xFFF8FAFC),
          const Color(0xFFE2E8F0),
          const Color(0xFFCBD5E1),
        ],
        stops: const [0.0, 0.55, 1.0],
        center: const Alignment(-0.25, -0.35),
        radius: 1.1,
      ).createShader(Rect.fromCircle(center: center, radius: radius));
    canvas.drawCircle(center, radius, base);

    final line = Paint()
      ..color = const Color(0xFF1E293B).withValues(alpha: 0.88)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.028;

    canvas.save();
    canvas.translate(center.dx, center.dy);
    for (var i = 0; i < 5; i++) {
      canvas.drawArc(
        Rect.fromCircle(center: Offset.zero, radius: radius * 0.72),
        (i * 2 * math.pi / 5) - 0.35,
        0.7,
        false,
        line,
      );
    }
    canvas.drawCircle(Offset.zero, radius * 0.22, line);
    canvas.restore();

    final seam = Paint()
      ..color = AppTheme.primaryGreen.withValues(alpha: 0.35)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.02;
    canvas.drawCircle(center, radius * 0.92, seam);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
