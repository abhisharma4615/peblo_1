# Peblo AI Story Buddy & Quiz Component

A single-screen, kid-first gamified mobile application built in Flutter. This project features a dual-engine Text-To-Speech narration system with word highlighting, an interactive data-driven quiz engine, custom haptic-animated feedback, and heavy performance tuning for mid-range Android devices (~3GB RAM).

---

## 🛠️ Tech Stack & Architecture

- **Framework**: Flutter (Dart) — Chosen for native compilation, robust animation tooling, and high-performance rendering.
- **State Management**: `provider` — Selected for its lightweight footprint, efficiency, and ease of lifecycle management.
- **Dependencies**:
  - `flutter_tts`: Native Text-to-Speech engine (offline-first).
  - `audioplayers`: Handles cached MP3 audio playback.
  - `path_provider`: Locates device paths for caching.
  - `http`: Handles API communication with ElevenLabs.
  - `crypto`: Generates MD5 hashes for cached files.
  - `confetti`: Handles celebratory success particles.

---

## 📖 Challenge Questions & Answers

### 1. Which framework did you choose and why?
I chose **Flutter** for several technical and UX reasons:
- **Unified Engine**: Flutter compiles directly to ARM machine code for both Android and iOS, providing native-level performance.
- **Impeller/Skia Rendering**: Flutter's hardware-accelerated rendering enables high-fps (60fps) animations on mid-range devices.
- **Rich Layout System**: Custom widgets like `WidgetSpan` let us build features like bubble-wrapped word highlighting without breaking word-wrap rules in text layouts.

### 2. How did you manage the transition state between audio ending and quiz appearing?
- **State Listeners**: The `TtsService` hooks into native TTS completion (`setCompletionHandler`) and the AudioPlayer state (`PlayerState.completed`).
- **Provider Update**: On completion, it triggers `StoryProvider.onSpeechComplete()`, which changes `quizState` from `hidden` to `active` and fires `notifyListeners()`.
- **UI Transition**: In `main.dart`, we wrap the quiz card inside an `AnimatedSwitcher` configured with a slide-up translation and fade-in opacity:
  ```dart
  SlideTransition(
    position: Tween<Offset>(begin: Offset(0, 0.25), end: Offset.zero)
      .animate(CurvedAnimation(parent: animation, curve: Curves.easeOutBack)),
    child: child,
  )
  ```
  This creates a bouncy, kid-friendly entry transition when the voice finishes reading.

### 3. How did you build the quiz to be data-driven (how it handles a different question / option count)?
- **JSON Modeling**: The quiz data is parsed from a JSON schema into a `QuizModel`.
- **Dynamic Options Map**: The option buttons are built using a mapped list loop:
  ```dart
  ...quiz.options.map((option) => Padding(
        padding: const EdgeInsets.only(bottom: 12.0),
        child: _buildOptionButton(context, provider, option),
      ))
  ```
  Whether the JSON serves 3, 4, or 5 options, the UI adjusts dynamically. Option selection, correct/incorrect UI updates, and shake animations automatically bind to the dynamic options, requiring zero layout adjustments.

### 4. Your caching approach (and how you'd cache remote audio if applicable)?
- **Unique Hash Keys**: When ElevenLabs is used, the system hashes the combination of the `storyText` and the selected `voiceId` using MD5 (`crypto` library).
- **Disk Caching**: We save the file to the local documents directory under `elevenlabs_cache/elevenlabs_{md5}.mp3`.
- **Playback Engine**: The app checks if the file exists on disk. If found, it skips the network and plays the file instantly from disk via `DeviceFileSource`. If not found, it downloads the bytes from `api.elevenlabs.io/v1/text-to-speech/{voiceId}`, writes the file, and caches it for subsequent playbacks.
- **Cache Management**: A "Clear Audio Cache" button is built into the settings dialog.

### 5. How you handled audio loading and failure states?
- **Loading State**: When a user clicks "Read Me a Story", the state updates to `preparing`. The button disables clicks and shows a circular loading indicator.
- **Graceful Error Fallbacks**: If the ElevenLabs call fails (due to timeout, bad API key, or no internet), the system:
  1. Catches the exception.
  2. Notifies the user via a friendly warning banner on the screen.
  3. **Falls back automatically to Native TTS** to narrate the story offline.
  This ensures the app never freezes, crashes, or hangs.

### 6. Your performance profiling: what you measured, what you changed, before/after?
- **Before**: In early animation tests, triggering the shaking card and playing confetti particles simultaneously caused frame drops down to 40fps on mid-range profiles due to full-screen repaints.
- **What We Changed**:
  - **Repaint boundaries**: Wrapped both `ShakeWidget` and `ConfettiOverlay` in `RepaintBoundary` widgets. This isolates the repaint layers from the main UI (the story bubble text and robot image do not rebuild or repaint during particles/translations).
  - **Sine Curve Translation**: Replaced heavy external animation wrappers with a direct `Transform.translate` driven by a mathematical sine curve `math.sin(progress * 3 * 2 * pi)`.
- **After**: Frame rate remained locked at **60fps** during simultaneous shake and confetti animations.

### 7. How you optimized to stay lightweight on mid-range Android devices?
- **Zero Memory Leaks**: All controllers (`AnimationController`, `TextEditingController`) and streams are explicitly closed in `dispose()`.
- **Pre-computed Substrings**: The word index positions in the story paragraph are computed once at startup (`_precomputeWordIndices`) rather than scanning substring locations inside high-frequency progress callbacks, saving CPU cycles.
- **Lightweight Package List**: Strictly limited external packages to core essentials to minimize APK size.

### 8. AI Usage & Judgment
- **Assistance Used**: I used AI generation to create high-quality, friendly 3D cartoon assets for Pip the Robot (`assets/pip_robot_idle.png` and `assets/pip_robot_happy.png`) and to draft the mathematical model for the custom sine-wave shake curve.
- **Refinement & Rejections**: I rejected an initial design using Lottie JSON files for Pip the Robot. While Lottie looks nice, the animation rendering overhead on low-end 3GB RAM devices can consume excess CPU. I chose instead to use a dynamic image swap (`idle` and `happy` pngs) combined with lightweight scale and fade transitions, which is far more performant.

---

## 🚀 Getting Started

### Prerequisites
- Flutter SDK installed.
- An Android or iOS device / emulator.

### Run the App
1. Clone this repository.
2. Navigate to the project root.
3. Install dependencies:
   ```bash
   flutter pub get
   ```
4. Run the application:
   ```bash
   flutter run
   ```

### Running Tests
To run unit and smoke tests:
```bash
flutter test
```
