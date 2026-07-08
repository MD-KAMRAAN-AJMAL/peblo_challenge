import 'dart:math';
import 'package:flutter/material.dart';

/// Overlay widget showing falling confetti and stars particle canvas.
class ConfettiOverlay extends StatefulWidget {
  final bool active;
  final Widget child;

  const ConfettiOverlay({
    super.key,
    required this.active,
    required this.child,
  });

  @override
  State<ConfettiOverlay> createState() => _ConfettiOverlayState();
}

class _ConfettiOverlayState extends State<ConfettiOverlay>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<_ConfettiParticle> _particles = [];
  final List<_StarParticle> _starParticles = [];
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 4),
    );

    if (widget.active) {
      _initializeCelebration();
    }
  }

  @override
  void didUpdateWidget(ConfettiOverlay oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.active && !oldWidget.active) {
      _initializeCelebration();
    } else if (!widget.active && oldWidget.active) {
      _controller.stop();
      _particles.clear();
      _starParticles.clear();
    }
  }

  void _initializeCelebration() {
    _particles.clear();
    _starParticles.clear();

    final List<Color> colors = [
      const Color(0xFF6F2BC2), // Purple
      const Color(0xFFFFC857), // Yellow Accent
      const Color(0xFF38C976), // Success Green
      const Color(0xFFFF6B6B), // Error Red
      const Color(0xFF8E4BFF), // Light Purple
      const Color(0xFF00D2FF), // Cyan Accent
    ];

    for (int i = 0; i < 40; i++) {
      _particles.add(_ConfettiParticle(
        x: _random.nextDouble(),
        y: -0.1 - _random.nextDouble() * 0.4,
        size: 6 + _random.nextDouble() * 8,
        speed: 1.5 + _random.nextDouble() * 2.5,
        drift: -0.8 + _random.nextDouble() * 1.6,
        rotationSpeed: -3 + _random.nextDouble() * 6,
        color: colors[_random.nextInt(colors.length)],
        shape: _random.nextBool()
            ? _ConfettiShape.rectangle
            : _ConfettiShape.circle,
      ));
    }

    for (int i = 0; i < 15; i++) {
      final double angle = _random.nextDouble() * 2 * pi;
      final double speed = 2.0 + _random.nextDouble() * 4.0;
      _starParticles.add(_StarParticle(
        x: 0.5,
        y: 0.4,
        vx: cos(angle) * speed * 0.003,
        vy: (sin(angle) * speed * 0.003) - 0.002,
        size: 12 + _random.nextDouble() * 16,
        rotation: _random.nextDouble() * 2 * pi,
        rotationSpeed: -2 + _random.nextDouble() * 4,
        scaleSpeed: 1.0 + _random.nextDouble() * 2.0,
      ));
    }

    _controller.forward(from: 0.0);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        if (widget.active)
          IgnorePointer(
            child: AnimatedBuilder(
              animation: _controller,
              builder: (context, child) {
                return CustomPaint(
                  painter: _CelebrationPainter(
                    particles: _particles,
                    stars: _starParticles,
                    progress: _controller.value,
                  ),
                  size: Size.infinite,
                );
              },
            ),
          ),
      ],
    );
  }
}

enum _ConfettiShape { rectangle, circle }

class _ConfettiParticle {
  double x;
  double y;
  final double size;
  final double speed;
  final double drift;
  final double rotationSpeed;
  final Color color;
  final _ConfettiShape shape;

  _ConfettiParticle({
    required this.x,
    required this.y,
    required this.size,
    required this.speed,
    required this.drift,
    required this.rotationSpeed,
    required this.color,
    required this.shape,
  });
}

class _StarParticle {
  double x;
  double y;
  final double vx;
  final double vy;
  final double size;
  double rotation;
  final double rotationSpeed;
  final double scaleSpeed;

  _StarParticle({
    required this.x,
    required this.y,
    required this.vx,
    required this.vy,
    required this.size,
    required this.rotation,
    required this.rotationSpeed,
    required this.scaleSpeed,
  });
}

class _CelebrationPainter extends CustomPainter {
  final List<_ConfettiParticle> particles;
  final List<_StarParticle> stars;
  final double progress;

  _CelebrationPainter({
    required this.particles,
    required this.stars,
    required this.progress,
  });

  @override
  void paint(Canvas canvas, Size size) {
    if (progress == 0.0) return;

    final Paint paint = Paint()..style = PaintingStyle.fill;

    // 1. Draw Confetti particles
    for (var p in particles) {
      final double currY = size.height * (p.y + (progress * p.speed * 1.6));
      final double currX = size.width * (p.x) +
          (sin(progress * 8 + p.size) * 20 * p.drift);
      final double rotation = progress * 2 * pi * p.rotationSpeed;

      if (currY < 0 || currY > size.height) continue;

      paint.color = p.color;

      canvas.save();
      canvas.translate(currX, currY);
      canvas.rotate(rotation);

      if (p.shape == _ConfettiShape.rectangle) {
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
                center: Offset.zero, width: p.size * 1.5, height: p.size * 0.7),
            Radius.circular(p.size * 0.2),
          ),
          paint,
        );
      } else {
        canvas.drawCircle(Offset.zero, p.size / 2, paint);
      }
      canvas.restore();
    }

    // 2. Draw Golden Stars bursting
    final starPaint = Paint()
      ..color = const Color(0xFFFFC857)
      ..style = PaintingStyle.fill;

    final double starOpacity = max(0.0, 1.0 - (progress * 1.3));
    starPaint.color =
        const Color(0xFFFFC857).withValues(alpha: starOpacity); // Modern values conversion

    for (var s in stars) {
      final double currX = size.width * (s.x + (s.vx * progress * 80));
      final double currY = size.height * (s.y + (s.vy * progress * 80));
      final double scale = min(1.0, progress * s.scaleSpeed);
      final double rotation = s.rotation + (progress * s.rotationSpeed * pi);

      canvas.save();
      canvas.translate(currX, currY);
      canvas.rotate(rotation);
      canvas.scale(scale);

      _drawStarShape(canvas, Offset.zero, s.size, starPaint);
      canvas.restore();
    }
  }

  void _drawStarShape(Canvas canvas, Offset center, double size, Paint paint) {
    final Path path = Path();
    final double halfSize = size / 2;
    final double innerSize = size * 0.4 / 2;
    final int points = 5;

    for (int i = 0; i < points * 2; i++) {
      final double r = i.isEven ? halfSize : innerSize;
      final double angle = (i * pi / points) - (pi / 2);
      final double x = center.dx + r * cos(angle);
      final double y = center.dy + r * sin(angle);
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
  bool shouldRepaint(covariant CustomPainter oldDelegate) => true;
}
