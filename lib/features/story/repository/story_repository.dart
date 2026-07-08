import '../models/story_model.dart';

/// Repository interface to abstract story fetching logic.
abstract class StoryRepository {
  Future<StoryModel> getTodayStory();
}

/// Fake local repository implementation returning mock story data.
class LocalStoryRepository implements StoryRepository {
  @override
  Future<StoryModel> getTodayStory() async {
    // Simulate slight local disk latency
    await Future.delayed(const Duration(milliseconds: 100));
    return const StoryModel(
      id: 'story_1',
      title: "Today's Story",
      sentences: [
        "Once upon a time, a clever little robot named Pip lost his shiny blue gear in the Whispering Woods...",
      ],
    );
  }
}
