import 'dart:convert';
import 'package:flutter/material.dart';
import '../../../core/services/haptic_service.dart';
import '../../story/providers/story_provider.dart';
import '../models/quiz_model.dart';

/// State management coordinator for the quiz challenge phase.
class QuizProvider extends ChangeNotifier {
  QuizModel? _quiz;
  int? _selectedIndex;
  bool? _isCorrect;
  bool _quizCompleted = false;
  int _starsCount = 120;
  int _wrongAttemptCount = 0;

  QuizProvider() {
    loadQuizFromJson();
  }

  // Getters
  QuizModel? get quiz => _quiz;
  int? get selectedIndex => _selectedIndex;
  bool? get isCorrect => _isCorrect;
  bool get quizCompleted => _quizCompleted;
  int get starsCount => _starsCount;
  int get wrongAttemptCount => _wrongAttemptCount;

  /// Loads multiple-choice challenge parameters from a JSON string payload.
  void loadQuizFromJson() {
    const String jsonSource = '''
    {
      "question": "What colour was Pip the Robot's lost gear?",
      "options": ["Red", "Green", "Blue", "Yellow"],
      "answer": "Blue"
    }
    ''';

    final Map<String, dynamic> data =
        jsonDecode(jsonSource) as Map<String, dynamic>;
    _quiz = QuizModel.fromJson(data);
    notifyListeners();
  }

  /// Processes user selection card taps, triggering haptics on wrongs.
  void submitAnswer(int index, StoryProvider storyProvider) {
    if (_quiz == null || _quizCompleted) return;

    _selectedIndex = index;
    if (_quiz!.isCorrectOption(index)) {
      _isCorrect = true;
      _quizCompleted = true;
      _starsCount += 1;
      HapticService.mediumImpact(); // Bouncy success haptic impact
      storyProvider.setBuddyCelebrating(); // Animate mascot to celebrate
    } else {
      _isCorrect = false;
      _wrongAttemptCount += 1;
      HapticService.vibrate(); // Vibrate on incorrect answer
      storyProvider.setBuddyQuizTime(true); // Worried encourager message
    }
    notifyListeners();
  }

  /// Resets quiz layout parameters.
  void resetQuiz() {
    _selectedIndex = null;
    _isCorrect = null;
    _quizCompleted = false;
    _wrongAttemptCount = 0;
    notifyListeners();
  }
}
