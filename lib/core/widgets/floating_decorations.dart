import 'dart:math';
import 'package:flutter/material.dart';

/// Drifting clouds and twinkling stars scenery.
class FloatingDecorations extends StatefulWidget {
  final Widget child;

  const FloatingDecorations({super.key, required this.child});

  @override
  State<FloatingDecorations> createState() => _FloatingDecorationsState();
}

class _FloatingDecorationsState extends State<FloatingDecorations>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  final List<_CloudParticle> _clouds = [];
  final List<_StarParticle> _stars = [];
  final Random _random = Random();

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 20),
    )..repeat();

    // Initialize 3 clouds
    _clouds.add(_CloudParticle(yPercent: 0.12, size: 120, speed: 0.015, opacity: 0.25));
    _clouds.add(_CloudParticle(yPercent: 0.35, size: 180, speed: 0.008, opacity: 0.18));
    _clouds.add(_CloudParticle(yPercent: 0.70, size: 140, speed: 0.012, opacity: 0.22));

    // Initialize 10 stars/sparkles
    for (int i = 0; i < 10; i++) {
      _stars.add(_StarParticle(
        xPercent: _random.nextDouble(),
        yPercent: _random.nextDouble() * 0.9,
        size: 8 + _random.nextDouble() * 12,
        twinkleSpeed: 0.5 + _random.nextDouble() * 1.5,
        delay: _random.nextDouble() * 2,
        isSparkle: _random.nextBool(),
      ));
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _controller,
      builder: (context, child) {
        return Stack(
          children: [
            // Background Lavender-to-Cream Gradient
            Container(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFFF3EEFF), // Soft Lavender
                    Color(0xFFFFFDF9), // Soft Cream
                  ],
                ),
              ),
            ),
            // Twinkling Stars
            ..._stars.map((star) {
              final double time =
                  (_controller.value * 20 * star.twinkleSpeed) + star.delay;
              final double opacity =
                  ((sin(time) + 1.0) / 2.0) * 0.45 + 0.05; // range 0.05 - 0.5

              return Positioned(
                left: star.xPercent * MediaQuery.of(context).size.width,
                top: star.yPercent * MediaQuery.of(context).size.height,
                child: Opacity(
                  opacity: opacity,
                  child: star.isSparkle
                      ? Transform.rotate(
                          angle: _controller.value *
                              2 *
                              pi *
                              (star.twinkleSpeed > 1 ? 1 : -1),
                          child: Icon(Icons.star_rounded,
                              size: star.size, color: const Color(0xFFFFC857)),
                        )
                      : Icon(Icons.star_rounded,
                          size: star.size, color: Colors.white),
                ),
              );
            }),
            // Floating Clouds
            ..._clouds.map((cloud) {
              final double screenWidth = MediaQuery.of(context).size.width;
              // Update position based on animation value
              final double xPos = ((_controller.value *
                              screenWidth *
                              cloud.speed *
                              20) %
                          (screenWidth + cloud.size)) -
                      cloud.size;

              return Positioned(
                left: xPos,
                top: cloud.yPercent * MediaQuery.of(context).size.height,
                child: Opacity(
                  opacity: cloud.opacity,
                  child: Icon(
                    Icons.cloud_rounded,
                    size: cloud.size,
                    color: Colors.white,
                  ),
                ),
              );
            }),
            // Content
            widget.child,
          ],
        );
      },
    );
  }
}

class _CloudParticle {
  final double yPercent;
  final double size;
  final double speed;
  final double opacity;

  _CloudParticle({
    required this.yPercent,
    required this.size,
    required this.speed,
    required this.opacity,
  });
}

class _StarParticle {
  final double xPercent;
  final double yPercent;
  final double size;
  final double twinkleSpeed;
  final double delay;
  final bool isSparkle;

  _StarParticle({
    required this.xPercent,
    required this.yPercent,
    required this.size,
    required this.twinkleSpeed,
    required this.delay,
    required this.isSparkle,
  });
}
