# Peblo Story Buddy

A Flutter prototype for a kid-friendly story narration screen with native TTS, an animated AI buddy, and a JSON-driven quiz.

## Framework

I chose Flutter because the brief needs one polished animated experience across iOS and Android. Flutter also gives direct access to native text-to-speech through `flutter_tts`, haptics through platform channels, and predictable animation/rendering behavior without maintaining two separate UI implementations.

## Audio-to-Quiz Transition

The story flow is managed by `StoryProvider` as a small state machine: `idle -> preparing -> playing -> completed/error`. When the native TTS completion callback fires for the last sentence, the provider sets `AudioState.completed` and changes the buddy mood to `quizTime`. `StoryScreen` listens to that state and reveals `QuizCard` only when narration is complete, so the quiz cannot appear early.

## Data-Driven Quiz

The quiz is loaded from a backend-shaped JSON payload:

```json
{
  "question": "What colour was Pip the Robot's lost gear?",
  "options": ["Red", "Green", "Blue", "Yellow"],
  "answer": "Blue"
}
```

`QuizModel` parses `question`, `options`, and `answer`, then checks correctness by comparing the selected option text to `answer`. `QuizCard` renders `List.generate(quiz.options.length)`, so a future payload with 3, 4, or 5 options works without UI code changes.

## Caching

Current build: no remote audio is fetched, so there is no audio file cache. The app uses native/device TTS through `flutter_tts`; the story and quiz are local mock backend payloads.

If using a remote audio provider such as ElevenLabs, I would cache generated audio by a stable key such as `sha256(voiceId + storyText + speed + locale)`. The cache would live in app documents/cache storage with a small LRU policy and expiry, while still falling back to native TTS if the API or network failed.

## Loading and Failure States

Tapping **Read Me a Story** moves the button into a preparing state with a spinner before playback starts. If `flutter_tts.speak()` fails or the native error callback fires, the provider moves to `AudioState.error`; the screen shows a friendly retry card instead of hanging or crashing.

## Performance Profiling

Measured during development:

- Flutter static analysis: `flutter analyze`
- Widget/unit test stability: `flutter test`
- Animation risk areas: the buddy widget, confetti overlay, quiz shake, and staggered option animations

Changes made for lightweight runtime behavior:

- Provider/Consumer scopes keep story and quiz rebuilds localized.
- `Selector<StoryProvider, BuddyMood>` prevents the buddy from rebuilding for unrelated story text/progress changes.
- No bitmap asset bundle is required for the buddy; the placeholder character is vector-drawn in code.
- Quiz rendering is a simple generated list and only appears after narration completes.
- Native TTS avoids downloading or decoding remote audio in the base implementation.

Frame-timing screenshot: not currently checked into this repository. For a final submission, capture it from Flutter DevTools Performance while running the story flow on a representative mid-range Android device and add it as `docs/frame_timing.png`.

## Mid-Range Android Optimizations

The app stays small by avoiding heavy runtime dependencies, remote audio decoding, large image assets, and expensive layout work. Animations are short and mostly transform/opacity based. The story card uses fixed-height animated containers, and the quiz only builds the visible option widgets from the payload.

## AI Usage and Judgment

I used AI assistance to review the brief against the codebase, identify gaps, and implement the JSON-driven quiz contract plus focused tests.

One AI suggestion I changed: revealing the correct answer after a wrong tap. I rejected that because the brief says the child should be allowed to try again; showing the answer immediately would weaken the retry interaction. The final behavior shakes the card and gives haptic/visual feedback without exposing the correct option.

One thing that did not work initially: the new widget test failed because `flutter_animate` left pending timers in the test harness. I resolved it by settling the widget tree with `pumpAndSettle()` before asserting the rendered quiz options.

## Verification

```sh
flutter analyze
flutter test
```
