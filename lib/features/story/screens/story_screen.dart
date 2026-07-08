import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:provider/provider.dart';
import 'package:peblo_challenge/core/theme/app_colors.dart';
import 'package:peblo_challenge/core/theme/app_text_styles.dart';
import 'package:peblo_challenge/core/widgets/bouncy_button.dart';
import 'package:peblo_challenge/core/widgets/confetti_overlay.dart';
import 'package:peblo_challenge/core/widgets/floating_decorations.dart';
import 'package:peblo_challenge/features/quiz/providers/quiz_provider.dart';
import 'package:peblo_challenge/features/quiz/widgets/quiz_card.dart';
import 'package:peblo_challenge/features/quiz/widgets/success_overlay.dart';
import '../models/story_model.dart';
import '../providers/story_provider.dart';
import '../widgets/buddy_widget.dart';
import '../widgets/read_story_button.dart';
import '../widgets/speech_bubble.dart';
import '../widgets/story_card.dart';

/// Central screen layout binding story reading narration, buddy animations, and quizzes.
class StoryScreen extends StatelessWidget {
  const StoryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final storyProvider = Provider.of<StoryProvider>(context, listen: false);
    final quizProvider = Provider.of<QuizProvider>(context, listen: false);

    return Scaffold(
      body: FloatingDecorations(
        child: Consumer<QuizProvider>(
          builder: (context, qProv, child) {
            return ConfettiOverlay(
              active: qProv.quizCompleted,
              child: SafeArea(
                child: Column(
                  children: [
                    // 1. App Bar Header
                    _buildAppBar(context),

                    // 2. Scrollable Body
                    Expanded(
                      child: SingleChildScrollView(
                        physics: const BouncingScrollPhysics(),
                        padding: const EdgeInsets.symmetric(horizontal: 20),
                        child: Column(
                          children: [
                            const SizedBox(height: 16),

                            // 2a. Buddy Row (Selector isolates Buddy from highlight rebuilds)
                            Row(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Selector<StoryProvider, BuddyMood>(
                                  selector: (_, provider) => provider.buddyMood,
                                  builder: (context, mood, _) {
                                    return BuddyWidget(state: mood);
                                  },
                                ),
                                const SizedBox(width: 16),
                                Expanded(
                                  child: Consumer<StoryProvider>(
                                    builder: (context, sProv, _) {
                                      return SpeechBubble(
                                            text: sProv.buddySpeech,
                                          )
                                          .animate()
                                          .fadeIn(duration: 400.ms)
                                          .slideX(begin: 0.1, end: 0);
                                    },
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 24),

                            // 2b. Content Card Area (Conditional Error or Card layout)
                            Consumer<StoryProvider>(
                              builder: (context, sProv, _) {
                                if (sProv.hasError) {
                                  return _buildErrorCard(context, sProv);
                                }

                                final story = sProv.story;
                                if (story == null) {
                                  return const Center(
                                    child: CircularProgressIndicator(
                                      valueColor: AlwaysStoppedAnimation<Color>(
                                        AppColors.primary,
                                      ),
                                    ),
                                  );
                                }

                                final double progress = story.sentences.isEmpty
                                    ? 0.0
                                    : (sProv.currentSentenceIndex + 1) /
                                          story.sentences.length;

                                return Consumer<QuizProvider>(
                                  builder: (context, qProvSel, _) {
                                    return StoryCard(
                                      isReading:
                                          sProv.isReading ||
                                          sProv.isPaused ||
                                          qProvSel.quizCompleted ||
                                          sProv.isCompleted,
                                      title: story.title,
                                      sentences: story.sentences,
                                      currentSentenceIndex:
                                          sProv.currentSentenceIndex,
                                      progress: progress,
                                      isMinimized:
                                          qProvSel.selectedIndex != null ||
                                          sProv.isCompleted,
                                    );
                                  },
                                );
                              },
                            ).animate().scale(
                              delay: 150.ms,
                              duration: 400.ms,
                              curve: Curves.easeOutBack,
                            ),
                            const SizedBox(height: 24),

                            // 2c. Main Play CTA Panel
                            Consumer<StoryProvider>(
                              builder: (context, sProv, _) {
                                return Consumer<QuizProvider>(
                                  builder: (context, qProvSel, _) {
                                    if (qProvSel.quizCompleted ||
                                        sProv.isCompleted) {
                                      return const SizedBox.shrink();
                                    }
                                    return ReadStoryButton(
                                      state: sProv.audioState,
                                      onPressed: () {
                                        if (sProv.audioState ==
                                                AudioState.idle ||
                                            sProv.audioState ==
                                                AudioState.paused) {
                                          if (sProv.isPaused) {
                                            sProv.resumeReading();
                                          } else {
                                            sProv.startReading();
                                          }
                                        } else if (sProv.audioState ==
                                            AudioState.playing) {
                                          sProv.pauseReading();
                                        }
                                      },
                                      idleLabel: sProv.isPaused
                                          ? "Resume Narration"
                                          : "Read Me a Story",
                                      playingLabel: "Pause Narration",
                                    );
                                  },
                                );
                              },
                            ),

                            // 2e. Staggered Quiz layout (Displays only when reading completes)
                            Consumer<StoryProvider>(
                              builder: (context, sProv, _) {
                                return Consumer<QuizProvider>(
                                  builder: (context, qProvSel, _) {
                                    if (sProv.isCompleted &&
                                        qProvSel.quiz != null &&
                                        !qProvSel.quizCompleted) {
                                      return QuizCard(
                                        quiz: qProvSel.quiz!,
                                        selectedIndex: qProvSel.selectedIndex,
                                        isCorrect: qProvSel.isCorrect,
                                        wrongAttemptCount:
                                            qProvSel.wrongAttemptCount,
                                        onOptionSelected: (idx) =>
                                            qProvSel.submitAnswer(idx, sProv),
                                      );
                                    }
                                    return const SizedBox.shrink();
                                  },
                                );
                              },
                            ),

                            // 2f. Celebration success overlays
                            Consumer<QuizProvider>(
                              builder: (context, qProvSel, _) {
                                if (qProvSel.quizCompleted) {
                                  return SuccessOverlay(
                                    onContinue: () {
                                      quizProvider.resetQuiz();
                                      storyProvider.reset();
                                    },
                                  );
                                }
                                return const SizedBox.shrink();
                              },
                            ),
                            const SizedBox(height: 32),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      alignment: Alignment.center,
      child: const Column(
        children: [
          Text(
            "Peblo",
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 22,
              fontWeight: FontWeight.w900,
              color: AppColors.primary,
              letterSpacing: -0.5,
            ),
          ),
          Text(
            "AI STORY BUDDY",
            style: TextStyle(
              fontFamily: 'Poppins',
              fontSize: 10,
              fontWeight: FontWeight.w800,
              color: AppColors.darkPurple,
              letterSpacing: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorCard(BuildContext context, StoryProvider storyProvider) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: AppColors.errorRed.withValues(alpha: 0.06),
            blurRadius: 20,
            offset: const Offset(0, 8),
          ),
        ],
        border: Border.all(
          color: AppColors.errorRed.withValues(alpha: 0.15),
          width: 2.0,
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: const BoxDecoration(
              color: AppColors.errorBg,
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.warning_rounded,
              color: AppColors.errorRed,
              size: 32,
            ),
          ).animate().scale(duration: 400.ms, curve: Curves.elasticOut),
          const SizedBox(height: 20),
          Text(
            "Oops! I couldn't tell the story.",
            textAlign: TextAlign.center,
            style: AppTextStyles.question.copyWith(fontSize: 18),
          ).animate().fadeIn(duration: 350.ms),
          const SizedBox(height: 8),
          Text(
            "Let's try again.",
            textAlign: TextAlign.center,
            style: AppTextStyles.bodyLarge.copyWith(
              color: AppColors.darkPurple,
            ),
          ).animate().fadeIn(delay: 150.ms, duration: 350.ms),
          const SizedBox(height: 24),
          BouncyButton(
            onPressed: () {
              storyProvider.reset();
              storyProvider.startReading();
            },
            color: AppColors.accentYellow,
            shadowColor: AppColors.shadowYellow,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(
                  Icons.refresh_rounded,
                  color: AppColors.darkPurple,
                  size: 20,
                ),
                const SizedBox(width: 8),
                Text(
                  "Retry",
                  style: AppTextStyles.buttonText.copyWith(
                    color: AppColors.darkPurple,
                  ),
                ),
              ],
            ),
          ).animate().scale(
            delay: 300.ms,
            duration: 400.ms,
            curve: Curves.elasticOut,
          ),
        ],
      ),
    ).animate().fadeIn(duration: 400.ms).slideY(begin: 0.1, end: 0);
  }
}
