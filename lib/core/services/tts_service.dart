import 'package:flutter_tts/flutter_tts.dart';

/// Encapsulated service wrapper around flutter_tts.
class TtsService {
  final FlutterTts _flutterTts = FlutterTts();

  /// Initialize TTS callbacks to sync with state providers.
  void init({
    required Function() onStart,
    required Function() onComplete,
    required Function(String error) onError,
    required Function(int start, int end) onProgress,
  }) {
    _flutterTts.setStartHandler(() => onStart());
    _flutterTts.setCompletionHandler(() => onComplete());
    _flutterTts.setErrorHandler((message) => onError(message.toString()));
    _flutterTts.setProgressHandler(
      (text, start, end, word) => onProgress(start, end),
    );
  }

  /// Begins Text-to-Speech synthesis for the selected story body.
  Future<void> playStory(String text) async {
    final result = await _flutterTts.speak(text);
    if (result == 0) {
      throw StateError('Text-to-speech could not start.');
    }
  }

  /// Stops current speech output.
  Future<void> stop() async {
    await _flutterTts.stop();
  }

  /// Pauses current speech output.
  Future<void> pause() async {
    await _flutterTts.pause();
  }

  /// Cleanup TTS native hooks.
  void dispose() {
    _flutterTts.stop();
  }
}
