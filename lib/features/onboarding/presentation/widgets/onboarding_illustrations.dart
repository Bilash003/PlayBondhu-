import "dart:math" as math;

import "package:flutter/material.dart";

import "package:playbondhu/core/theme/app_theme.dart";

enum OnboardingIllustrationKind { turf, players, shop }

class OnboardingIllustration extends StatelessWidget {
  const OnboardingIllustration({
    required this.kind,
    super.key,
    this.height = 260,
  });

  final OnboardingIllustrationKind kind;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: switch (kind) {
          OnboardingIllustrationKind.turf => _TurfPainter(),
          OnboardingIllustrationKind.players => _PlayersPainter(),
          OnboardingIllustrationKind.shop => _ShopPainter(),
        },
      ),
    );
  }
}

class _TurfPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final field = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.08,
        size.height * 0.18,
        size.width * 0.84,
        size.height * 0.62,
      ),
      const Radius.circular(16),
    );

    final turfGrad = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [
          const Color(0xFF14532D),
          const Color(0xFF166534),
          AppTheme.primaryGreen.withValues(alpha: 0.85),
        ],
      ).createShader(field.outerRect);

    canvas.drawRRect(field, turfGrad);

    final line = Paint()
      ..color = Colors.white.withValues(alpha: 0.82)
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.008;

    final inner = field.deflate(10);
    final innerRect = inner.outerRect;
    canvas.drawRRect(
      RRect.fromRectAndRadius(innerRect, const Radius.circular(10)),
      line,
    );

    final midX = innerRect.center.dx;
    canvas.drawLine(
      Offset(midX, innerRect.top),
      Offset(midX, innerRect.bottom),
      line,
    );

    final circleR = innerRect.height * 0.18;
    canvas.drawCircle(innerRect.center, circleR, line);

    final goalW = size.width * 0.07;
    final goalH = innerRect.height * 0.22;
    final leftGoal = Rect.fromCenter(
      center: Offset(innerRect.left + goalW / 2, innerRect.center.dy),
      width: goalW,
      height: goalH,
    );
    final rightGoal = Rect.fromCenter(
      center: Offset(innerRect.right - goalW / 2, innerRect.center.dy),
      width: goalW,
      height: goalH,
    );
    canvas.drawRect(leftGoal, line);
    canvas.drawRect(rightGoal, line);

    final flood = Paint()
      ..color = AppTheme.primaryGreen.withValues(alpha: 0.25)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 28);
    canvas.drawCircle(
      Offset(size.width * 0.72, size.height * 0.12),
      size.width * 0.18,
      flood,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _PlayersPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    void drawPlayer({
      required Offset center,
      required Color shirt,
      required double scale,
    }) {
      final body = Paint()..color = shirt;
      final skin = Paint()..color = const Color(0xFFFCD9B6);
      final shorts = Paint()..color = const Color(0xFF1E293B);

      final s = size.width * 0.08 * scale;
      canvas.drawCircle(center.translate(0, -s * 2.2), s * 0.9, skin);
      final torso = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: center.translate(0, -s * 0.4),
          width: s * 2.1,
          height: s * 2.8,
        ),
        Radius.circular(s * 0.5),
      );
      canvas.drawRRect(torso, body);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: center.translate(0, s * 1.6),
            width: s * 2.2,
            height: s * 1.4,
          ),
          Radius.circular(s * 0.35),
        ),
        shorts,
      );
    }

    final ground = Paint()
      ..shader = LinearGradient(
        colors: [
          AppTheme.cardDark.withValues(alpha: 0.2),
          AppTheme.cardDark.withValues(alpha: 0.55),
        ],
      ).createShader(Rect.fromLTWH(0, size.height * 0.55, size.width, size.height));

    canvas.drawArc(
      Rect.fromCenter(
        center: Offset(size.width * 0.5, size.height * 0.95),
        width: size.width * 1.4,
        height: size.height * 0.55,
      ),
      math.pi * 1.05,
      math.pi * 0.9,
      true,
      ground,
    );

    drawPlayer(
      center: Offset(size.width * 0.28, size.height * 0.48),
      shirt: const Color(0xFF3B82F6),
      scale: 1,
    );
    drawPlayer(
      center: Offset(size.width * 0.52, size.height * 0.42),
      shirt: AppTheme.primaryGreen,
      scale: 1.05,
    );
    drawPlayer(
      center: Offset(size.width * 0.74, size.height * 0.48),
      shirt: const Color(0xFFF59E0B),
      scale: 1,
    );

    final ballCenter = Offset(size.width * 0.5, size.height * 0.62);
    final ballR = size.width * 0.065;
    final ball = Paint()
      ..shader = RadialGradient(
        colors: [
          Colors.white,
          const Color(0xFFE2E8F0),
        ],
      ).createShader(Rect.fromCircle(center: ballCenter, radius: ballR));
    canvas.drawCircle(ballCenter, ballR, ball);
    final seam = Paint()
      ..color = const Color(0xFF334155)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    canvas.drawCircle(ballCenter, ballR * 0.45, seam);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _ShopPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final booth = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        size.width * 0.14,
        size.height * 0.28,
        size.width * 0.72,
        size.height * 0.48,
      ),
      const Radius.circular(12),
    );

    final stall = Paint()..color = AppTheme.cardDark;
    canvas.drawRRect(booth, stall);

    final boothRect = booth.outerRect;
    final awningRect = Rect.fromLTWH(
      boothRect.left - 10,
      boothRect.top - 16,
      boothRect.width + 20,
      28,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(awningRect, const Radius.circular(8)),
      Paint()
        ..shader = LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            AppTheme.primaryGreen,
            const Color(0xFF15803D),
            const Color(0xFF0F172A),
          ],
          stops: const [0.0, 0.55, 1.0],
        ).createShader(awningRect),
    );

    final shelf = Paint()..color = const Color(0xFF334155);
    final innerW = boothRect.width - 32;
    canvas.drawRect(
      Rect.fromLTWH(
        boothRect.left + 16,
        boothRect.top + 52,
        innerW,
        8,
      ),
      shelf,
    );
    canvas.drawRect(
      Rect.fromLTWH(
        boothRect.left + 16,
        boothRect.top + 118,
        innerW,
        8,
      ),
      shelf,
    );

    final shirt = Path()
      ..moveTo(boothRect.left + 48, boothRect.top + 40)
      ..lineTo(boothRect.left + 88, boothRect.top + 40)
      ..lineTo(boothRect.left + 92, boothRect.top + 100)
      ..lineTo(boothRect.left + 44, boothRect.top + 100)
      ..close();
    canvas.drawPath(shirt, Paint()..color = AppTheme.primaryGreen.withValues(alpha: 0.9));
    canvas.drawCircle(
      Offset(boothRect.left + 68, boothRect.top + 58),
      10,
      Paint()..color = const Color(0xFF0F172A).withValues(alpha: 0.35),
    );

    final boot = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        boothRect.left + 120,
        boothRect.top + 128,
        38,
        18,
      ),
      const Radius.circular(6),
    );
    canvas.drawRRect(boot, Paint()..color = const Color(0xFF1E293B));

    final miniBall = Offset(boothRect.right - 72, boothRect.top + 138);
    canvas.drawCircle(
      miniBall,
      14,
      Paint()..color = Colors.white.withValues(alpha: 0.95),
    );
    canvas.drawCircle(
      miniBall,
      6,
      Paint()
        ..color = const Color(0xFF334155)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    final glow = Paint()
      ..color = AppTheme.accentAmber.withValues(alpha: 0.15)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 24);
    canvas.drawCircle(
      Offset(size.width * 0.22, size.height * 0.2),
      size.width * 0.12,
      glow,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
