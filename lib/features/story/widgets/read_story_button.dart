import 'dart:math';
import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../models/story_model.dart';

/// Primary action button managing the read/pause/resume voice trigger flow.
class ReadStoryButton extends StatefulWidget {
  final AudioState state;
  final VoidCallback? onPressed;
  final String idleLabel;
  final String playingLabel;
  final double height;

  const ReadStoryButton({
    super.key,
    required this.state,
    required this.onPressed,
    this.idleLabel = "Read Me a Story",
    this.playingLabel = "Pause Narration",
    this.height = 58.0,
  });

  @override
  State<ReadStoryButton> createState() => _ReadStoryButtonState();
}

class _ReadStoryButtonState extends State<ReadStoryButton>
    with TickerProviderStateMixin {
  double _scale = 1.0;
  late AnimationController _waveController;
  late AnimationController _spinnerController;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1400),
    );

    _spinnerController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1000),
    );

    _syncAnimations();
  }

  void _syncAnimations() {
    if (widget.state == AudioState.playing) {
      _waveController.repeat();
      _spinnerController.stop();
    } else if (widget.state == AudioState.preparing) {
      _waveController.stop();
      _spinnerController.repeat();
    } else {
      _waveController.stop();
      _spinnerController.stop();
    }
  }

  @override
  void didUpdateWidget(ReadStoryButton oldWidget) {
    super.didUpdateWidget(oldWidget);
    _syncAnimations();
  }

  @override
  void dispose() {
    _waveController.dispose();
    _spinnerController.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    if (widget.state != AudioState.error &&
        widget.state != AudioState.preparing &&
        widget.onPressed != null) {
      setState(() => _scale = 0.94);
    }
  }

  void _handleTapUp(TapUpDetails details) {
    if (widget.state != AudioState.error &&
        widget.state != AudioState.preparing &&
        widget.onPressed != null) {
      setState(() => _scale = 1.0);
      widget.onPressed!();
    }
  }

  void _handleTapCancel() {
    if (_scale != 1.0) {
      setState(() => _scale = 1.0);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bool isCompleted = widget.state == AudioState.completed;
    final bool isPreparing = widget.state == AudioState.preparing;
    final bool isDisabled = widget.state == AudioState.error;
    final double opacity = isCompleted ? 0.0 : 1.0;

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOut,
      opacity: opacity,
      child: IgnorePointer(
        ignoring: isCompleted || isDisabled || isPreparing,
        child: Center(
          child: GestureDetector(
            onTapDown: _handleTapDown,
            onTapUp: _handleTapUp,
            onTapCancel: _handleTapCancel,
            child: AnimatedScale(
              scale: _scale,
              duration: const Duration(milliseconds: 150),
              curve: Curves.easeOutCubic,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final double maxWidth =
                      constraints.maxWidth > 0 ? constraints.maxWidth : 300.0;
                  final double targetWidth = maxWidth;

                  return AnimatedContainer(
                    duration: const Duration(milliseconds: 350),
                    curve: Curves.easeOutBack,
                    width: targetWidth,
                    height: widget.height,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(widget.height / 2),
                      gradient: isDisabled
                          ? null
                          : const LinearGradient(
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                              colors: [
                                AppColors.primary,
                                Color(0xFF8E4BFF),
                              ],
                            ),
                      color: isDisabled
                          ? AppColors.primary.withValues(alpha: 0.4)
                          : null,
                      boxShadow: [
                        if (!isDisabled && !isCompleted)
                          BoxShadow(
                            color: AppColors.primary.withValues(alpha: 0.24),
                            blurRadius: 18,
                            offset: const Offset(0, 8),
                          ),
                      ],
                    ),
                    child: Center(
                      child: isPreparing
                          ? _buildPreparingContent()
                          : _buildButtonContent(targetWidth),
                    ),
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLoader() {
    return AnimatedBuilder(
      animation: _spinnerController,
      builder: (context, child) {
        return Transform.rotate(
          angle: _spinnerController.value * 2 * pi,
          child: SizedBox(
            width: 22,
            height: 22,
            child: CircularProgressIndicator(
              valueColor: const AlwaysStoppedAnimation<Color>(
                AppColors.accentYellow,
              ),
              backgroundColor: Colors.white.withValues(alpha: 0.2),
              strokeWidth: 2.5,
            ),
          ),
        );
      },
    );
  }

  Widget _buildPreparingContent() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        _buildLoader(),
        const SizedBox(width: 10),
        Text(
          "Preparing Story...",
          style: AppTextStyles.buttonText.copyWith(letterSpacing: 0.2),
        ),
      ],
    );
  }

  Widget _buildButtonContent(double width) {
    final isPlaying = widget.state == AudioState.playing;
    final String textLabel = isPlaying ? widget.playingLabel : widget.idleLabel;

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      physics: const NeverScrollableScrollPhysics(),
      child: Container(
        width: width,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            _buildSpeakerIcon(),
            const SizedBox(width: 10),
            Text(
              textLabel,
              style: AppTextStyles.buttonText.copyWith(letterSpacing: 0.2),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildSpeakerIcon() {
    final isPlaying = widget.state == AudioState.playing;
    final iconColor = widget.state == AudioState.error
        ? Colors.white.withValues(alpha: 0.7)
        : Colors.white;

    if (!isPlaying) {
      return Icon(
        Icons.volume_up_rounded,
        color: iconColor,
        size: 22,
      );
    }

    return Stack(
      alignment: Alignment.center,
      clipBehavior: Clip.none,
      children: [
        AnimatedBuilder(
          animation: _waveController,
          builder: (context, child) {
            final double value = _waveController.value;
            return Stack(
              alignment: Alignment.center,
              children: List.generate(2, (index) {
                final double delayFactor = index == 0 ? 0.0 : 0.5;
                final double currentVal = (value + delayFactor) % 1.0;
                final double scale = 1.0 + (currentVal * 1.2);
                final double opacity = 1.0 - currentVal;

                return Transform.scale(
                  scale: scale,
                  child: Opacity(
                    opacity: max(0.0, min(1.0, opacity * 0.45)),
                    child: Container(
                      width: 22,
                      height: 22,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: AppColors.accentYellow,
                          width: 2.0,
                        ),
                      ),
                    ),
                  ),
                );
              }),
            );
          },
        ),
        Icon(
          Icons.volume_up_rounded,
          color: iconColor,
          size: 22,
        ),
      ],
    );
  }
}
