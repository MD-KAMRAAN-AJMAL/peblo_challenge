import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../../../../core/widgets/bouncy_button.dart';

/// Celebration card overlay displayed upon solving the quiz correctly.
class SuccessOverlay extends StatelessWidget {
  final VoidCallback onContinue;

  const SuccessOverlay({
    super.key,
    required this.onContinue,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColors.successGreen.withValues(alpha: 0.08),
            blurRadius: 24,
            offset: const Offset(0, 10),
          ),
        ],
        border: Border.all(
          color: AppColors.successGreen.withValues(alpha: 0.12),
          width: 2.0,
        ),
      ),
      child: Column(
        children: [
          // Glowing Gear Success Badge
          Container(
            width: 90,
            height: 90,
            decoration: BoxDecoration(
              color: AppColors.successBg,
              shape: BoxShape.circle,
              border: Border.all(
                color: AppColors.successGreen.withValues(alpha: 0.2),
                width: 4,
              ),
            ),
            alignment: Alignment.center,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Icon(
                  Icons.settings_rounded,
                  color: const Color(0xFF00D2FF), // Pip's shiny blue gear
                  size: 44,
                )
                    .animate(onPlay: (controller) => controller.repeat())
                    .rotate(duration: const Duration(seconds: 10)),
                const Positioned(
                  top: 2,
                  right: 2,
                  child: Icon(Icons.star_rounded,
                      color: AppColors.accentYellow, size: 16),
                ),
              ],
            ),
          ).animate().scale(duration: const Duration(milliseconds: 500), curve: Curves.elasticOut),
          const SizedBox(height: 20),

          // Headline
          Text(
            "Amazing!",
            style: AppTextStyles.titleLarge.copyWith(
              color: AppColors.successGreen,
            ),
          )
              .animate()
              .fadeIn(delay: const Duration(milliseconds: 200), duration: const Duration(milliseconds: 400))
              .slideY(begin: 0.15, end: 0),
          const SizedBox(height: 8),

          // Subtitle
          Text(
            "Pip found his shiny blue gear!",
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyLarge.copyWith(
              color: AppColors.darkPurple,
            ),
          )
              .animate()
              .fadeIn(delay: const Duration(milliseconds: 400), duration: const Duration(milliseconds: 400))
              .slideY(begin: 0.15, end: 0),
          const SizedBox(height: 24),

          // Bouncy Continue Button
          BouncyButton(
            onPressed: onContinue,
            color: AppColors.successGreen,
            shadowColor: AppColors.successGreenShadow,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  "Continue",
                  style: AppTextStyles.buttonText,
                ),
                const SizedBox(width: 8),
                const Icon(Icons.arrow_forward_rounded,
                    color: Colors.white, size: 20),
              ],
            ),
          ).animate().scale(
                delay: const Duration(milliseconds: 600),
                duration: const Duration(milliseconds: 450),
                curve: Curves.elasticOut,
              ),
        ],
      ),
    ).animate().fadeIn(duration: const Duration(milliseconds: 400)).slideY(begin: 0.1, end: 0);
  }
}
