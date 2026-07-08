import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

/// Individual option card with state highlight overlays and press physics.
class QuizOptionTile extends StatefulWidget {
  final String text;
  final int index;
  final bool isSelected;
  final bool? isCorrect;
  final bool showCorrectHighlight;
  final VoidCallback onTap;

  const QuizOptionTile({
    super.key,
    required this.text,
    required this.index,
    required this.isSelected,
    required this.isCorrect,
    required this.showCorrectHighlight,
    required this.onTap,
  });

  @override
  State<QuizOptionTile> createState() => _QuizOptionTileState();
}

class _QuizOptionTileState extends State<QuizOptionTile>
    with TickerProviderStateMixin {
  late AnimationController _shakeController;
  late Animation<double> _shakeAnimation;

  late AnimationController _checkScaleController;
  late Animation<double> _checkScaleAnimation;

  double _pressScale = 1.0;

  @override
  void initState() {
    super.initState();

    _shakeController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _shakeAnimation = TweenSequence<double>([
      TweenSequenceItem(tween: Tween<double>(begin: 0.0, end: -8.0), weight: 1),
      TweenSequenceItem(tween: Tween<double>(begin: -8.0, end: 8.0), weight: 2),
      TweenSequenceItem(tween: Tween<double>(begin: 8.0, end: -6.0), weight: 2),
      TweenSequenceItem(tween: Tween<double>(begin: -6.0, end: 6.0), weight: 2),
      TweenSequenceItem(tween: Tween<double>(begin: 6.0, end: 0.0), weight: 1),
    ]).animate(
      CurvedAnimation(parent: _shakeController, curve: Curves.easeInOut),
    );

    _checkScaleController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 250),
    );

    _checkScaleAnimation = CurvedAnimation(
      parent: _checkScaleController,
      curve: Curves.elasticOut,
    );

    if (widget.isSelected && widget.isCorrect == true) {
      _checkScaleController.forward(from: 1.0);
    }
  }

  @override
  void didUpdateWidget(QuizOptionTile oldWidget) {
    super.didUpdateWidget(oldWidget);

    if (widget.isSelected &&
        widget.isCorrect == false &&
        oldWidget.isCorrect != false) {
      _shakeController.forward(from: 0.0);
    }

    if (widget.isSelected &&
        widget.isCorrect == true &&
        oldWidget.isCorrect != true) {
      _checkScaleController.forward(from: 0.0);
    }
  }

  @override
  void dispose() {
    _shakeController.dispose();
    _checkScaleController.dispose();
    super.dispose();
  }

  void _handleTapDown(TapDownDetails details) {
    if (widget.isCorrect != true) {
      setState(() => _pressScale = 0.98);
    }
  }

  void _handleTapUp(TapUpDetails details) {
    if (widget.isCorrect != true) {
      setState(() => _pressScale = 1.0);
      widget.onTap();
    }
  }

  void _handleTapCancel() {
    if (_pressScale != 1.0) {
      setState(() => _pressScale = 1.0);
    }
  }

  @override
  Widget build(BuildContext context) {
    Color borderC = AppColors.borderLavender;
    Color bgC = Colors.white;
    Color textC = AppColors.darkPurple;
    List<BoxShadow> shadows = [
      BoxShadow(
        color: AppColors.primary.withValues(alpha: 0.03),
        blurRadius: 10,
        offset: const Offset(0, 4),
      ),
    ];

    if (widget.isSelected) {
      if (widget.isCorrect == true) {
        borderC = AppColors.successGreen;
        bgC = AppColors.successBg;
        textC = const Color(0xFF1E5235);
        shadows = [
          BoxShadow(
            color: AppColors.successGreen.withValues(alpha: 0.15),
            blurRadius: 14,
            spreadRadius: 1,
            offset: const Offset(0, 6),
          ),
        ];
      } else if (widget.isCorrect == false) {
        borderC = AppColors.errorRed;
        bgC = AppColors.errorBg;
        textC = const Color(0xFF7A2B2B);
        shadows = [
          BoxShadow(
            color: AppColors.errorRed.withValues(alpha: 0.12),
            blurRadius: 14,
            spreadRadius: 1,
            offset: const Offset(0, 6),
          ),
        ];
      }
    } else if (widget.showCorrectHighlight) {
      borderC = AppColors.successGreen.withValues(alpha: 0.45);
      bgC = AppColors.successBg.withValues(alpha: 0.5);
      textC = const Color(0xFF1E5235);
    }

    return AnimatedBuilder(
      animation: _shakeAnimation,
      builder: (context, child) {
        return Transform.translate(
          offset: Offset(_shakeAnimation.value, 0),
          child: AnimatedScale(
            scale: _pressScale,
            duration: const Duration(milliseconds: 150),
            curve: Curves.easeOutCubic,
            child: Container(
              margin: const EdgeInsets.only(bottom: 12.0),
              decoration: BoxDecoration(
                color: bgC,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: borderC, width: 2.5),
                boxShadow: shadows,
              ),
              child: InkWell(
                onTapDown: _handleTapDown,
                onTapUp: _handleTapUp,
                onTapCancel: _handleTapCancel,
                borderRadius: BorderRadius.circular(18),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
                  child: Row(
                    children: [
                      // Letter prefix indicator
                      Container(
                        width: 28,
                        height: 28,
                        decoration: BoxDecoration(
                          color: widget.isSelected
                              ? (widget.isCorrect == true
                                  ? AppColors.successGreen
                                  : AppColors.errorRed)
                              : AppColors.primary.withValues(alpha: 0.06),
                          shape: BoxShape.circle,
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          String.fromCharCode(65 + widget.index), // A, B, C...
                          style: AppTextStyles.badgeText.copyWith(
                            fontSize: 13,
                            color: widget.isSelected ? Colors.white : AppColors.primary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Text description
                      Expanded(
                        child: Text(
                          widget.text,
                          style: AppTextStyles.bodyLarge.copyWith(
                            fontSize: 15,
                            fontWeight: FontWeight.w600,
                            color: textC,
                          ),
                        ),
                      ),
                      const SizedBox(width: 12),

                      // Right Radio circle
                      _buildRightRadioElement(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildRightRadioElement() {
    final bool isSelected = widget.isSelected;
    final bool? isCorrect = widget.isCorrect;

    Color radioBorderColor = AppColors.borderLavender;
    Color? radioBgColor;
    Widget? innerWidget;

    if (isSelected) {
      if (isCorrect == true) {
        radioBorderColor = AppColors.successGreen;
        radioBgColor = AppColors.successGreen;
        innerWidget = ScaleTransition(
          scale: _checkScaleAnimation,
          child: const Icon(
            Icons.check_rounded,
            color: Colors.white,
            size: 16,
          ),
        );
      } else if (isCorrect == false) {
        radioBorderColor = AppColors.errorRed;
        radioBgColor = AppColors.errorRed;
        innerWidget = const Icon(
          Icons.close_rounded,
          color: Colors.white,
          size: 16,
        );
      }
    } else if (widget.showCorrectHighlight) {
      radioBorderColor = AppColors.successGreen.withValues(alpha: 0.5);
    }

    return Container(
      width: 24,
      height: 24,
      decoration: BoxDecoration(
        color: radioBgColor,
        shape: BoxShape.circle,
        border: Border.all(
          color: radioBorderColor,
          width: isSelected ? 0.0 : 2.0,
        ),
      ),
      child: Center(child: innerWidget),
    );
  }
}
