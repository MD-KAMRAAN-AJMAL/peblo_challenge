import 'dart:async';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';
import '../../../../core/theme/app_colors.dart';
import '../models/story_model.dart';

/// High-fidelity Vector-based Mascot Widget for Pip the AI Buddy using custom inline SVG.
class BuddyWidget extends StatefulWidget {
  final BuddyMood state;

  const BuddyWidget({
    super.key,
    required this.state,
  });

  @override
  State<BuddyWidget> createState() => _BuddyWidgetState();
}

class _BuddyWidgetState extends State<BuddyWidget> with TickerProviderStateMixin {
  late AnimationController _floatController;
  late AnimationController _blinkController;
  late AnimationController _armController;
  late AnimationController _soundWaveController;
  late AnimationController _sparkleController;
  late AnimationController _gearRotationController;
  late AnimationController _bounceController;

  late Animation<double> _floatTranslation;
  late Animation<double> _shadowScale;
  late Animation<double> _shadowOpacity;
  late Animation<double> _blinkScaleY;
  late Animation<double> _armRotation;

  late Animation<double> _sparkleRotation;
  late Animation<double> _gearRotation;
  late Animation<double> _bounceTranslation;

  Timer? _blinkTimer;
  Timer? _doubleBlinkTimer;
  final Random _random = Random();

  @override
  void initState() {
    super.initState();

    // 1. Continuous Floating Scenery (6px, 3s loop)
    _floatController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _floatTranslation = Tween<double>(begin: -3.0, end: 3.0).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOutCubic),
    );

    _shadowScale = Tween<double>(begin: 0.85, end: 1.05).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOutCubic),
    );
    _shadowOpacity = Tween<double>(begin: 0.12, end: 0.20).animate(
      CurvedAnimation(parent: _floatController, curve: Curves.easeInOutCubic),
    );

    // 2. Eyes blinking
    _blinkController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 160),
    );
    _blinkScaleY = Tween<double>(begin: 1.0, end: 0.0).animate(
      CurvedAnimation(parent: _blinkController, curve: Curves.easeInOut),
    );

    _startBlinkTimer();

    // 3. Pointing arm
    _armController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );

    _armRotation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _armController, curve: Curves.easeOutBack),
    );



    // 4. Sound waves speaking
    _soundWaveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );

    // 5. Stars rotating
    _sparkleController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
    _sparkleRotation = Tween<double>(begin: 0.0, end: 2 * pi).animate(_sparkleController);

    // 6. Thinking gear
    _gearRotationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    );
    _gearRotation = Tween<double>(begin: 0.0, end: 2 * pi).animate(_gearRotationController);

    // 7. Bounce jump
    _bounceController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 600),
    );
    _bounceTranslation = TweenSequence<double>([
      TweenSequenceItem(
          tween: Tween<double>(begin: 0.0, end: -14.0)
              .chain(CurveTween(curve: Curves.easeOutCubic)),
          weight: 45),
      TweenSequenceItem(
          tween: Tween<double>(begin: -14.0, end: 0.0)
              .chain(CurveTween(curve: Curves.bounceOut)),
          weight: 55),
    ]).animate(_bounceController);

    _syncStateAnimations();
  }

  void _startBlinkTimer() {
    _blinkTimer?.cancel();
    _scheduleNextBlink();
  }

  void _scheduleNextBlink() {
    final int delaySeconds = 4 + _random.nextInt(3);
    _blinkTimer = Timer(Duration(seconds: delaySeconds), () {
      if (mounted) {
        if (widget.state != BuddyMood.speaking && widget.state != BuddyMood.error) {
          _blinkController.forward().then((_) {
            _blinkController.reverse().then((_) {
              if (_random.nextDouble() > 0.6) {
                _doubleBlinkTimer = Timer(const Duration(milliseconds: 120), () {
                  if (mounted) {
                    _blinkController.forward().then((_) => _blinkController.reverse());
                  }
                });
              }
            });
          });
        }
        _scheduleNextBlink();
      }
    });
  }

  void _syncStateAnimations() {
    if (widget.state == BuddyMood.speaking) {
      _soundWaveController.repeat(reverse: true);
    } else {
      _soundWaveController.stop();
    }

    if (widget.state == BuddyMood.quizTime) {
      _armController.forward();
    } else {
      _armController.reverse();
    }

    if (widget.state == BuddyMood.preparing) {
      _gearRotationController.repeat();
    } else {
      _gearRotationController.stop();
    }

    if (widget.state == BuddyMood.celebrating) {
      _bounceController.repeat();
    } else {
      _bounceController.stop();
      _bounceController.value = 0.0;
    }
  }

  @override
  void didUpdateWidget(BuddyWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncStateAnimations();

    if (widget.state == BuddyMood.quizTime && oldWidget.state != BuddyMood.quizTime) {
      _bounceController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _floatController.dispose();
    _blinkController.dispose();
    _armController.dispose();
    _soundWaveController.dispose();
    _sparkleController.dispose();
    _gearRotationController.dispose();
    _bounceController.dispose();
    _blinkTimer?.cancel();
    _doubleBlinkTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: Listenable.merge([
        _floatController,
        _blinkController,
        _armController,
        _soundWaveController,
        _sparkleController,
        _gearRotationController,
        _bounceController,
      ]),
      builder: (context, child) {
        final bool isPreparing = widget.state == BuddyMood.preparing;

        return SizedBox(
          width: 110,
          height: 140,
          child: Stack(
            alignment: Alignment.center,
            clipBehavior: Clip.none,
            children: [
              _buildBackgroundGlow(),
              if (widget.state != BuddyMood.error) _buildSparkleParticles(),
              if (isPreparing) _buildThinkingGear(),
              _buildFloorShadow(),

              // Floating Robot body layers
              Positioned(
                bottom: 14 + _floatTranslation.value + _bounceTranslation.value,
                child: Stack(
                  alignment: Alignment.center,
                  clipBehavior: Clip.none,
                  children: [
                    _buildRobotVectorBody(),

                    if (widget.state == BuddyMood.speaking)
                      Positioned(
                        right: -16,
                        top: 24,
                        child: _buildSoundWaveWidget(),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildBackgroundGlow() {
    final bool isError = widget.state == BuddyMood.error;
    return Container(
      width: 90,
      height: 90,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        gradient: RadialGradient(
          colors: [
            isError
                ? AppColors.accentYellow.withValues(alpha: 0.18)
                : AppColors.successGreen.withValues(alpha: 0.25),
            AppColors.primary.withValues(alpha: 0.08),
            Colors.transparent,
          ],
          stops: const [0.0, 0.6, 1.0],
        ),
      ),
    );
  }

  Widget _buildSparkleParticles() {
    return Transform.rotate(
      angle: _sparkleRotation.value,
      child: Stack(
        children: [
          Positioned(
            left: 10,
            top: 20,
            child: Icon(Icons.star_rounded, size: 8, color: AppColors.accentYellow.withValues(alpha: 0.6)),
          ),
          Positioned(
            right: 8,
            bottom: 30,
            child: Icon(Icons.star_rounded, size: 10, color: AppColors.accentYellow.withValues(alpha: 0.7)),
          ),
          Positioned(
            right: 14,
            top: 15,
            child: Transform.rotate(
              angle: pi / 4,
              child: Icon(Icons.star_rounded, size: 7, color: Colors.white.withValues(alpha: 0.8)),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildThinkingGear() {
    return Positioned(
      top: -6,
      child: RotationTransition(
        turns: _gearRotation,
        child: Container(
          padding: const EdgeInsets.all(4),
          decoration: const BoxDecoration(
            color: AppColors.accentYellow,
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.settings_rounded,
            color: Colors.white,
            size: 16,
          ),
        ),
      ),
    );
  }

  Widget _buildFloorShadow() {
    return Positioned(
      bottom: 2,
      child: Transform.scale(
        scaleX: _shadowScale.value * (1.0 - (_bounceTranslation.value * 0.02)),
        scaleY: _shadowScale.value * 0.8 * (1.0 - (_bounceTranslation.value * 0.02)),
        child: Opacity(
          opacity: _shadowOpacity.value * (1.0 + (_bounceTranslation.value * 0.03)),
          child: Container(
            width: 55,
            height: 8,
            decoration: const BoxDecoration(
              color: AppColors.darkPurple,
              borderRadius: BorderRadius.all(Radius.elliptical(55, 8)),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRobotVectorBody() {
    final bool isError = widget.state == BuddyMood.error;
    final double headTiltAngle = isError ? -0.08 : 0.0;

    // 1. Calculate dynamic Vector mouth height based on sound wave
    final double mouthHt = widget.state == BuddyMood.speaking
        ? 3.0 + 7.0 * sin(_soundWaveController.value * 2 * pi).abs()
        : 5.0;

    // 2. Calculate dynamic Vector arm angles (in degrees)
    double leftArmDeg = 0.0;
    double rightArmDeg = 0.0;

    if (widget.state == BuddyMood.celebrating) {
      leftArmDeg = -135.0;
      rightArmDeg = 135.0;
    } else if (widget.state == BuddyMood.quizTime) {
      leftArmDeg = 0.0;
      rightArmDeg = -35.0 - (_armRotation.value * 25.0); // Pointing wiggles!
    }

    final double blinkScale = _blinkScaleY.value;

    // 3. Inject eye path based on state
    String eyePathXml = "";
    if (widget.state == BuddyMood.speaking) {
      eyePathXml = '''
      <!-- Closed curved eyes -->
      <path d="M 40 45 Q 48 37 56 45" stroke="#7C52C5" stroke-width="3" fill="none" stroke-linecap="round" />
      <path d="M 64 45 Q 72 37 80 45" stroke="#7C52C5" stroke-width="3" fill="none" stroke-linecap="round" />
      ''';
    } else if (widget.state == BuddyMood.quizTime || widget.state == BuddyMood.celebrating) {
      eyePathXml = '''
      <!-- Star excited eyes -->
      <path d="M 48 37 L 50 42 L 55 42 L 51 45 L 53 50 L 48 47 L 43 50 L 45 45 L 41 42 L 46 42 Z" fill="#FFC857" />
      <path d="M 72 37 L 74 42 L 79 42 L 75 45 L 77 50 L 72 47 L 67 50 L 69 45 L 65 42 L 70 42 Z" fill="#FFC857" />
      ''';
    } else if (widget.state == BuddyMood.error) {
      eyePathXml = '''
      <!-- Concerned surprised eyes -->
      <path d="M 38 33 L 48 36" stroke="#FFA62B" stroke-width="2.5" stroke-linecap="round" />
      <path d="M 82 33 L 72 36" stroke="#FFA62B" stroke-width="2.5" stroke-linecap="round" />
      <circle cx="48" cy="45" r="9" fill="#FFA62B" />
      <circle cx="48" cy="45" r="3" fill="#FFFFFF" />
      <circle cx="72" cy="45" r="9" fill="#FFA62B" />
      <circle cx="72" cy="45" r="3" fill="#FFFFFF" />
      ''';
    } else {
      eyePathXml = '''
      <!-- Standard Blinking vector eyes -->
      <g transform="translate(48, 45) scale(1, $blinkScale)">
        <circle cx="0" cy="0" r="10" fill="#2C1E5C" />
        <circle cx="0" cy="0" r="8" fill="url(#eyeGrad)" />
        <circle cx="0" cy="0" r="8" stroke="#46DACB" stroke-width="1" fill="none" opacity="0.3" />
        <circle cx="-3" cy="-3" r="3.2" fill="#FFFFFF" />
        <circle cx="3" cy="3" r="1.5" fill="#FFFFFF" />
      </g>
      <g transform="translate(72, 45) scale(1, $blinkScale)">
        <circle cx="0" cy="0" r="10" fill="#2C1E5C" />
        <circle cx="0" cy="0" r="8" fill="url(#eyeGrad)" />
        <circle cx="0" cy="0" r="8" stroke="#46DACB" stroke-width="1" fill="none" opacity="0.3" />
        <circle cx="-3" cy="-3" r="3.2" fill="#FFFFFF" />
        <circle cx="3" cy="3" r="1.5" fill="#FFFFFF" />
      </g>
      ''';
    }

    // 4. Inject mouth based on state
    String mouthPathXml = "";
    if (widget.state == BuddyMood.speaking) {
      mouthPathXml = '''
      <rect x="55" y="${59.0 - mouthHt / 2.0}" width="10" height="$mouthHt" rx="5" fill="#7C52C5" />
      ''';
    } else if (widget.state == BuddyMood.celebrating) {
      mouthPathXml = '''
      <path d="M 54 58 Q 60 69 66 58 Z" fill="#FFA62B" stroke="#7C52C5" stroke-width="1.5" />
      ''';
    } else if (widget.state == BuddyMood.error) {
      mouthPathXml = '''
      <path d="M 55 60 Q 60 56 65 60" stroke="#FFA62B" stroke-width="2.5" fill="none" stroke-linecap="round" />
      ''';
    } else {
      mouthPathXml = '''
      <path d="M 54 59 Q 60 65 66 59" stroke="#7C52C5" stroke-width="2.5" fill="none" stroke-linecap="round" />
      ''';
    }

    // Assemble the complete vector robot SVG string
    final String svgString = '''
<svg viewBox="0 0 120 130" width="100%" height="100%" xmlns="http://www.w3.org/2000/svg">
  <defs>
    <linearGradient id="headGrad" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="#FFFFFF" />
      <stop offset="100%" stop-color="#D7E0EE" />
    </linearGradient>
    <linearGradient id="bodyGrad" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0%" stop-color="#FFFFFF" />
      <stop offset="100%" stop-color="#CCD5E6" />
    </linearGradient>
    <linearGradient id="purpleGrad" x1="0" y1="0" x2="1" y2="1">
      <stop offset="0%" stop-color="#A57EE8" />
      <stop offset="100%" stop-color="#7C52C5" />
    </linearGradient>
    <linearGradient id="tealGrad" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0%" stop-color="#46DACB" />
      <stop offset="100%" stop-color="#28AB9E" />
    </linearGradient>
    <linearGradient id="visorGrad" x1="0" y1="0" x2="0" y2="1">
      <stop offset="0%" stop-color="#EDE9FA" />
      <stop offset="100%" stop-color="#D2C7F5" />
    </linearGradient>
    <radialGradient id="eyeGrad" cx="50%" cy="50%" r="50%">
      <stop offset="0%" stop-color="#4D3B8E" />
      <stop offset="80%" stop-color="#1B0F47" />
      <stop offset="100%" stop-color="#0A0421" />
    </radialGradient>
  </defs>

  <!-- Left Arm (Dynamic rotation around shoulder) -->
  <g transform="translate(33, 82) rotate($leftArmDeg, 5, 4)">
    <rect x="0" y="0" width="10" height="28" rx="5" fill="url(#bodyGrad)" stroke="#7C52C5" stroke-width="1" />
    <circle cx="5" cy="4" r="5" fill="url(#purpleGrad)" />
    <rect x="0" y="20" width="10" height="3" fill="url(#tealGrad)" />
  </g>

  <!-- Right Arm (Dynamic rotation around shoulder) -->
  <g transform="translate(77, 82) rotate($rightArmDeg, 5, 4)">
    <rect x="0" y="0" width="10" height="28" rx="5" fill="url(#bodyGrad)" stroke="#7C52C5" stroke-width="1" />
    <circle cx="5" cy="4" r="5" fill="url(#purpleGrad)" />
    <rect x="0" y="20" width="10" height="3" fill="url(#tealGrad)" />
  </g>

  <!-- Torso Base Connection -->
  <rect x="52" y="80" width="16" height="8" rx="3" fill="url(#purpleGrad)" />

  <!-- Torso Jet Bottom Nozzle -->
  <path d="M 46 112 Q 60 126 74 112 Z" fill="url(#tealGrad)" />

  <!-- Main Torso Capsule -->
  <rect x="36" y="82" width="48" height="32" rx="16" fill="url(#bodyGrad)" stroke="#B3C0D6" stroke-width="1.5" />
  
  <!-- Chest Button badge -->
  <circle cx="60" cy="98" r="9" fill="url(#purpleGrad)" />
  <circle cx="60" cy="98" r="6" fill="url(#tealGrad)" />

  <!-- Left Ear screw bolt -->
  <g transform="translate(14, 46)">
    <rect x="0" y="0" width="6" height="14" rx="2" fill="url(#tealGrad)" />
    <rect x="3" y="1" width="5" height="12" rx="2" fill="url(#purpleGrad)" />
  </g>

  <!-- Right Ear screw bolt -->
  <g transform="translate(100, 46)">
    <rect x="2" y="0" width="6" height="14" rx="2" fill="url(#tealGrad)" />
    <rect x="0" y="1" width="5" height="12" rx="2" fill="url(#purpleGrad)" />
  </g>

  <!-- Main Rounded Head -->
  <rect x="20" y="12" width="80" height="70" rx="35" fill="url(#headGrad)" stroke="#B3C0D6" stroke-width="1.5" />

  <!-- Purple dome cap patch -->
  <path d="M 40 14.5 Q 60 5 80 14.5 Q 74 22 60 22 Q 46 22 40 14.5 Z" fill="url(#purpleGrad)" />

  <!-- Visor panel border & body -->
  <rect x="26" y="24" width="68" height="46" rx="23" fill="url(#visorGrad)" stroke="#FFFFFF" stroke-width="1" />

  <!-- Dynamic Vector Eyes -->
  $eyePathXml

  <!-- Dynamic Vector Mouth -->
  $mouthPathXml

</svg>
''';

    return Transform.rotate(
      angle: headTiltAngle,
      child: SizedBox(
        width: 86,
        height: 104,
        child: SvgPicture.string(
          svgString,
          fit: BoxFit.contain,
        ),
      ),
    );
  }

  Widget _buildSoundWaveWidget() {
    final double animValue = _soundWaveController.value;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xFF1E0E3D).withValues(alpha: 0.85),
        borderRadius: BorderRadius.circular(10),
        border: Border.all(
          color: AppColors.successGreen.withValues(alpha: 0.3),
          width: 1,
        ),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: List.generate(4, (index) {
          final double scale =
              0.3 + 0.7 * sin((animValue * 2 * pi) + (index * pi / 2)).abs();
          return Container(
            width: 3,
            height: 16 * scale,
            margin: const EdgeInsets.symmetric(horizontal: 1.5),
            decoration: BoxDecoration(
              color: AppColors.successGreen,
              borderRadius: BorderRadius.circular(1.5),
            ),
          );
        }),
      ),
    );
  }
}
