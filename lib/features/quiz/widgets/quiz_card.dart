import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';
import '../models/quiz_model.dart';
import 'quiz_option_tile.dart';

/// Staggered container card showing question and list of choices.
class QuizCard extends StatelessWidget {
  final QuizModel quiz;
  final int? selectedIndex;
  final bool? isCorrect;
  final int wrongAttemptCount;
  final Function(int) onOptionSelected;

  const QuizCard({
    super.key,
    required this.quiz,
    required this.selectedIndex,
    required this.isCorrect,
    required this.wrongAttemptCount,
    required this.onOptionSelected,
  });

  @override
  Widget build(BuildContext context) {
    final card = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Quiz Title Badge
        Row(
          children: [
            const Icon(
              Icons.quiz_rounded,
              color: AppColors.accentYellow,
              size: 22,
            ),
            const SizedBox(width: 8),
            Text("QUIZ TIME!", style: AppTextStyles.badgeText),
          ],
        ),
        const SizedBox(height: 8),
        // Question Text
        Text(quiz.question, style: AppTextStyles.question),
        const SizedBox(height: 16),

        // Dynamically generated option cards based on JSON options length (supports 3-5+ options)
        ...List.generate(quiz.options.length, (index) {
          final isSelected = selectedIndex == index;
          final optionCorrect = isSelected ? isCorrect : null;

          return QuizOptionTile(
                text: quiz.options[index],
                index: index,
                isSelected: isSelected,
                isCorrect: optionCorrect,
                showCorrectHighlight: false,
                onTap: () => onOptionSelected(index),
              )
              .animate()
              .fadeIn(
                delay: (index * 120).ms,
                duration: const Duration(milliseconds: 400),
              )
              .slideY(begin: 0.15, end: 0, curve: Curves.easeOutCubic);
        }),
      ],
    );

    if (wrongAttemptCount == 0 || isCorrect == true) {
      return card;
    }

    return card
        .animate(key: ValueKey(wrongAttemptCount))
        .shakeX(
          amount: 12,
          duration: const Duration(milliseconds: 350),
          curve: Curves.easeInOut,
        );
  }
}
