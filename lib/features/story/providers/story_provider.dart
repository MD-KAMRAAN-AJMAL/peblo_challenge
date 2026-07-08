import 'package:flutter/material.dart';
import '../../../core/services/tts_service.dart';
import '../models/story_model.dart';
import '../repository/story_repository.dart';

/// State management coordinator for the story reading phase.
class StoryProvider extends ChangeNotifier {
  final StoryRepository _repository;
  final TtsService _ttsService = TtsService();

  StoryModel? _story;
  AudioState _audioState = AudioState.idle;
  BuddyMood _buddyMood = BuddyMood.idle;
  int _currentSentenceIndex = -1;
  bool _simulateErrorMode = false;
  String _buddySpeech =
      "Hi, I'm Pip! Let's read this magical story together! Tap below to start! 📖✨";

  StoryProvider({required this._repository}) {
    _initTts();
    _loadStory();
  }

  // Getters
  StoryModel? get story => _story;
  AudioState get audioState => _audioState;
  BuddyMood get buddyMood => _buddyMood;
  int get currentSentenceIndex => _currentSentenceIndex;
  bool get simulateErrorMode => _simulateErrorMode;
  String get buddySpeech => _buddySpeech;

  bool get isLoading => _story == null;
  bool get isReading => _audioState == AudioState.playing;
  bool get isPaused => _audioState == AudioState.paused;
  bool get hasError => _audioState == AudioState.error;
  bool get isCompleted => _audioState == AudioState.completed;

  void _initTts() {
    _ttsService.init(
      onStart: _onTtsStart,
      onComplete: _onTtsComplete,
      onError: _onTtsError,
      onProgress: _onTtsProgress,
    );
  }

  Future<void> _loadStory() async {
    _story = await _repository.getTodayStory();
    notifyListeners();
  }

  /// Toggle TTS Error Simulation state.
  void toggleErrorMode() {
    _simulateErrorMode = !_simulateErrorMode;
    notifyListeners();
  }

  /// Begins narration flow.
  Future<void> startReading() async {
    if (_story == null) return;

    _audioState = AudioState.preparing;
    _buddyMood = BuddyMood.preparing;
    _currentSentenceIndex = 0;
    _buddySpeech = "Let me gather my magical thoughts... 🤖✨";
    notifyListeners();

    // Simulate network buffering
    await Future.delayed(const Duration(milliseconds: 1600));

    if (_audioState != AudioState.preparing) return;

    if (_simulateErrorMode) {
      _audioState = AudioState.error;
      _buddyMood = BuddyMood.error;
      _buddySpeech = "Oops! I couldn't tell the story. Let's try again. 🛠️";
      notifyListeners();
    } else {
      _speakCurrentSentence();
    }
  }

  Future<void> _speakCurrentSentence() async {
    if (_story == null ||
        _currentSentenceIndex < 0 ||
        _currentSentenceIndex >= _story!.sentences.length) {
      return;
    }

    final sentenceText = _story!.sentences[_currentSentenceIndex];
    _audioState = AudioState.playing;
    _buddyMood = BuddyMood.speaking;
    _buddySpeech =
        "Listening... Pip is reading out loud! Follow the highlighted sentence! 🎧";
    notifyListeners();

    try {
      await _ttsService.playStory(sentenceText);
    } catch (error) {
      _onTtsError(error.toString());
    }
  }

  /// Pauses narration playback.
  Future<void> pauseReading() async {
    await _ttsService.stop();
    _audioState = AudioState.paused;
    _buddyMood = BuddyMood.idle;
    _buddySpeech = "Paused! Tap resume when you are ready to continue! ⏸️";
    notifyListeners();
  }

  /// Resumes narration playback.
  Future<void> resumeReading() async {
    _speakCurrentSentence();
  }

  /// Skips directly to the quiz.
  Future<void> skipReading() async {
    await _ttsService.stop();
    _currentSentenceIndex = (_story?.sentences.length ?? 1) - 1;
    _audioState = AudioState.completed;
    _buddyMood = BuddyMood.quizTime;
    _buddySpeech =
        "Amazing reading! Now, let's test your brain with a quick quiz! 🧠⚡";
    notifyListeners();
  }

  /// Resets reading and buddy state back to default start page.
  void reset() {
    _ttsService.stop();
    _currentSentenceIndex = -1;
    _audioState = AudioState.idle;
    _buddyMood = BuddyMood.idle;
    _buddySpeech =
        "Hi, I'm Pip! Let's read this magical story together! Tap below to start! 📖✨";
    notifyListeners();
  }

  // TTS Callback Handlers
  void _onTtsStart() {}

  void _onTtsComplete() {
    if (_story == null) return;

    if (_currentSentenceIndex < _story!.sentences.length - 1) {
      // Advance to next sentence
      _currentSentenceIndex++;
      _speakCurrentSentence();
    } else {
      // Finished final sentence
      _audioState = AudioState.completed;
      _buddyMood = BuddyMood.quizTime;
      _buddySpeech =
          "Amazing reading! Now, let's test your brain with a quick quiz! 🧠⚡";
      notifyListeners();
    }
  }

  void _onTtsError(String error) {
    _audioState = AudioState.error;
    _buddyMood = BuddyMood.error;
    _buddySpeech = "Oops! I couldn't tell the story. Let's try again. 🛠️";
    notifyListeners();
  }

  void _onTtsProgress(int start, int end) {}

  /// Trigger buddy celebration (called from Quiz Provider).
  void setBuddyCelebrating() {
    _buddyMood = BuddyMood.celebrating;
    _buddySpeech =
        "YAY! That's correct! You are a storytelling superstar! +1 Star! 🌟🎉";
    notifyListeners();
  }

  /// Trigger buddy quizTime state (called from Quiz Provider on wrong selection).
  void setBuddyQuizTime(bool isIncorrectRetry) {
    _buddyMood = BuddyMood.quizTime;
    if (isIncorrectRetry) {
      _buddySpeech = "Oh, close! Let's think again, you can do it! 💪";
    }
    notifyListeners();
  }

  @override
  void dispose() {
    _ttsService.dispose();
    super.dispose();
  }
}
