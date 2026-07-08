/// Finite state machine values for audio narration playback.
enum AudioState { idle, preparing, playing, paused, completed, error }

/// Emotional mascot mood values for Pip the AI Buddy.
enum BuddyMood { idle, preparing, speaking, quizTime, celebrating, error }

/// Immutable model representing the active educational story.
class StoryModel {
  final String id;
  final String title;
  final List<String> sentences;

  const StoryModel({
    required this.id,
    required this.title,
    required this.sentences,
  });

  /// Factory constructor to support parsing database/api payloads.
  factory StoryModel.fromJson(Map<String, dynamic> json) {
    return StoryModel(
      id: json['id'] as String,
      title: json['title'] as String,
      sentences: List<String>.from(json['sentences'] as List),
    );
  }

  /// Serialization output.
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'sentences': sentences,
    };
  }
}
