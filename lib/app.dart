import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'core/theme/app_theme.dart';
import 'features/quiz/providers/quiz_provider.dart';
import 'features/story/providers/story_provider.dart';
import 'features/story/repository/story_repository.dart';
import 'features/story/screens/story_screen.dart';

/// Root Application Widget configuring providers and routing.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Inject Story State Provider bound with its local repository dependencies
        ChangeNotifierProvider<StoryProvider>(
          create: (_) => StoryProvider(
            repository: LocalStoryRepository(),
          ),
        ),
        // Inject Quiz Provider
        ChangeNotifierProvider<QuizProvider>(
          create: (_) => QuizProvider(),
        ),
      ],
      child: MaterialApp(
        title: 'Peblo AI Story Buddy',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const StoryScreen(),
      ),
    );
  }
}
