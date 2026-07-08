import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_text_styles.dart';

/// White card component showing the title, text content, and auto-scrolling sentence focus.
class StoryCard extends StatefulWidget {
  final bool isReading;
  final String title;
  final List<String> sentences;
  final int currentSentenceIndex;
  final double progress;
  final bool isMinimized;

  const StoryCard({
    super.key,
    required this.isReading,
    required this.title,
    required this.sentences,
    required this.currentSentenceIndex,
    required this.progress,
    this.isMinimized = false,
  });

  @override
  State<StoryCard> createState() => _StoryCardState();
}

class _StoryCardState extends State<StoryCard> {
  late List<GlobalKey> _sentenceKeys;

  @override
  void initState() {
    super.initState();
    _generateKeys();
  }

  void _generateKeys() {
    _sentenceKeys = List.generate(
      widget.sentences.length,
      (index) => GlobalKey(debugLabel: 'sentence_$index'),
    );
  }

  @override
  void didUpdateWidget(StoryCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    
    // Regenerate keys if sentences array changes length
    if (widget.sentences.length != oldWidget.sentences.length) {
      _generateKeys();
    }

    // Smoothly scroll the newly active sentence into focus (centered in viewport)
    if (widget.currentSentenceIndex != oldWidget.currentSentenceIndex &&
        widget.currentSentenceIndex >= 0 &&
        widget.currentSentenceIndex < _sentenceKeys.length) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final keyContext = _sentenceKeys[widget.currentSentenceIndex].currentContext;
        if (keyContext != null && mounted) {
          Scrollable.ensureVisible(
            keyContext,
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeInOutCubic,
            alignment: 0.5, // Center the narrating sentence vertically
          );
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final double targetHeight = widget.isReading
        ? (widget.isMinimized ? 155.0 : 255.0)
        : 255.0;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 400),
      curve: Curves.easeInOutCubic,
      width: double.infinity,
      height: targetHeight,
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.04),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
        border: Border.all(
          color: AppColors.primary.withValues(alpha: 0.06),
          width: 1.5,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Card Header
            Padding(
              padding: const EdgeInsets.only(left: 24, right: 24, top: 18, bottom: 6),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.title,
                    style: AppTextStyles.titleMedium.copyWith(
                      fontSize: 20,
                      fontWeight: FontWeight.w800,
                      color: AppColors.darkPurple,
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.all(5),
                    decoration: BoxDecoration(
                      color: AppColors.primary.withValues(alpha: 0.06),
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.menu_book_rounded,
                      color: AppColors.primary,
                      size: 16,
                    ),
                  ),
                ],
              ),
            ),

            // Reading Content list
            Expanded(
              child: SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: List.generate(widget.sentences.length, (index) {
                    final isCurrent = index == widget.currentSentenceIndex;
                    final isPast = index < widget.currentSentenceIndex;

                    return AnimatedContainer(
                      key: _sentenceKeys[index], // Assigned for ensureVisible mapping
                      duration: const Duration(milliseconds: 250),
                      width: double.infinity,
                      margin: const EdgeInsets.only(bottom: 8),
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                      decoration: BoxDecoration(
                        color: isCurrent
                            ? const Color(0xFFF3EEFF)
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isCurrent
                              ? AppColors.primary.withValues(alpha: 0.12)
                              : Colors.transparent,
                          width: 1.2,
                        ),
                      ),
                      child: Text(
                        widget.sentences[index],
                        style: AppTextStyles.storyText.copyWith(
                          fontSize: 18,
                          height: 1.55,
                          fontWeight: isCurrent ? FontWeight.w800 : FontWeight.w600,
                          color: isCurrent
                              ? AppColors.darkPurple
                              : isPast
                                  ? AppColors.darkPurple.withValues(alpha: 0.35)
                                  : AppColors.darkPurple,
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),

            // Linear Progress Indicator
            if (!widget.isMinimized && (widget.isReading || widget.progress > 0))
              Container(
                padding: const EdgeInsets.only(left: 24, right: 24, bottom: 16, top: 6),
                child: Row(
                  children: [
                    const Icon(
                      Icons.volume_up_rounded,
                      color: AppColors.successGreen,
                      size: 16,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(6),
                        child: LinearProgressIndicator(
                          value: widget.progress,
                          backgroundColor: AppColors.primary.withValues(alpha: 0.06),
                          valueColor: const AlwaysStoppedAnimation<Color>(AppColors.successGreen),
                          minHeight: 5,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      "${(widget.progress * 100).toInt()}%",
                      style: AppTextStyles.bodyMedium.copyWith(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: AppColors.successGreen,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}
