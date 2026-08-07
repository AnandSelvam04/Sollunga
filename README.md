# Sollunga 🎮📚

**Sollunga** is a fun, fast-paced mobile game for learning English — built with
Flutter. Play short rounds, earn XP, level up, and keep your streak alive while
you sharpen your vocabulary, spelling, and word sense.

> *"Sollunga"* means *"say it / tell me"* in Tamil — because the best way to
> learn a language is to play with it.

## ✨ Features

- **6 game modes**, all generated from a single offline word bank:
  | Mode | What you do |
  | --- | --- |
  | 🟪 **Word Match** | Pick the correct meaning of a word |
  | 🟩 **Synonyms** | Choose a word that means the same |
  | 🟧 **Word Scramble** | Unscramble jumbled letters |
  | 🟥 **Fill the Blank** | Complete the sentence with the right word |
  | 🟦 **Spell It** | Read the clue and type the word correctly |
  | 🟣 **Sentence Builder** | Arrange scrambled words into a correct sentence — trains you to *form* sentences, not just recognise words |
- **Spaced repetition (SM-2)** — a **Daily Review** brings back the words you
  find trickiest, right when you're about to forget them. Missed words re-enter
  the queue until you get them right; mastered words are spaced further out.
- **130+ items across 12 topics** — everyday sets (Emotions, Describing People,
  Nature & Weather, Actions, Thinking & Learning, Time & Amount, Places &
  Things, People & Society) **plus advanced packs for serious learners**:
  Advanced (C1–C2) vocabulary, Idioms, Phrasal Verbs, and Collocations.
  Multi-word items only appear in the game modes that suit them (e.g. idioms
  are never scrambled letter-by-letter), and collocations quiz the exact
  partner word (*make* a decision, not *do*). Filter practice to any topic —
  picking a topic gives full access regardless of level.
- **XP, levels & streaks** — earn 10 XP per correct answer plus a perfect-round
  bonus. Levels unlock progressively harder vocabulary.
- **Progress that sticks** — XP, level, streak, per-mode best scores, and the
  full review schedule are saved locally with `shared_preferences`.
- **Polished feel** — light **and** dark themes (follows the system), animated
  question transitions and progress bars, haptics + click sounds, a results
  medal, and confetti for good rounds.
- **100% offline** — no accounts, no network, no ads.

## 🏗️ Project structure

```
lib/
├── main.dart                     # Entry point
├── app.dart                      # Root MaterialApp + Providers + theming
├── theme/app_theme.dart          # Light/dark ThemeData & colours
├── models/
│   ├── word_entry.dart           # A vocabulary item (+ topic, id)
│   ├── topic.dart                # The 8 topics + their styling
│   ├── game_mode.dart            # The 5 modes + their styling
│   ├── question.dart             # A single rendered challenge
│   └── word_memory.dart          # Spaced-repetition state (SM-2)
├── data/
│   ├── word_bank.dart            # Offline vocabulary by topic (easy → hard)
│   └── question_generator.dart   # Builds single-mode & mixed review rounds
├── state/
│   ├── progress_controller.dart  # XP / level / streak (ChangeNotifier)
│   └── srs_controller.dart       # Review scheduling & persistence
├── screens/
│   ├── home_screen.dart          # Stats, Daily Review, topics, mode picker
│   ├── game_screen.dart          # Gameplay for all modes
│   └── result_screen.dart        # Score, XP, confetti
└── widgets/                      # Reusable UI pieces
test/
├── game_logic_test.dart          # Unit tests: generator, SRS, progress
└── app_smoke_test.dart           # Widget tests: boot & start a round
```

## 🚀 Getting started

You'll need the [Flutter SDK](https://docs.flutter.dev/get-started/install)
(3.3 or newer).

The Android, iOS and web platform folders are already included, so there's no
`flutter create` step.

```bash
# 1. Fetch dependencies
flutter pub get

# 2. Run it
flutter run            # on a connected device / emulator
flutter run -d chrome  # in the browser
```

### Run the tests

```bash
flutter test
```

### Build a release

```bash
flutter build apk       # Android (one universal APK)
flutter build web       # Web
flutter build ios       # iOS (on macOS)
```

#### Split-per-ABI APKs (smaller downloads)

Produce a separate, smaller APK per CPU architecture instead of one fat
universal APK:

```bash
flutter build apk --split-per-abi --release
```

Outputs land in `build/app/outputs/flutter-apk/`:

| File | Install on |
| --- | --- |
| `app-arm64-v8a-release.apk` | modern 64-bit phones (most devices) |
| `app-armeabi-v7a-release.apk` | older 32-bit phones |
| `app-x86_64-release.apk` | emulators / x86 devices |

`android/app/build.gradle` assigns each ABI a distinct, correctly-ordered
`versionCode`, so all three can be uploaded together to the Play Store.

> **Build requirements:** the Android SDK plus **Java 17** (this project's
> Gradle 7.6.3 wrapper doesn't support Java 21). Don't have a local Android
> toolchain? Push the branch and run the **"Build split APKs"** GitHub Action
> (`.github/workflows/build-apk.yml`) — it builds all three APKs on CI and
> uploads them as downloadable artifacts.

### App icon & splash screen

The launcher icon and native splash are generated from the source art in
`assets/` (a purple→teal sparkle mark). To regenerate after changing the art:

```bash
dart run flutter_launcher_icons        # app icons (Android/iOS/web)
dart run flutter_native_splash:create  # native splash screens
```

## 🧩 Adding your own words

Open `lib/data/word_bank.dart` and add a `WordEntry`:

```dart
WordEntry(
  word: 'radiant',
  meaning: 'sending out light; shining brightly',
  synonyms: ['glowing', 'bright', 'beaming'],
  example: 'Her ___ smile lit up the room.',
  difficulty: 2, // 1 easy · 2 medium · 3 hard
),
```

Every game mode picks it up automatically — meanings become quiz options,
synonyms drive the synonym round, the word gets scrambled, and the `___` in the
example becomes a fill-in-the-blank.

## 🛠️ Tech

- **Flutter** + **Material 3**
- **provider** for state management
- **shared_preferences** for persistence
- **confetti** for celebrations

## 📄 License

Released under the MIT License — see below.

```
MIT License — Copyright (c) 2026
Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files, to deal in the Software
without restriction, including the rights to use, copy, modify, merge, publish,
distribute, sublicense, and/or sell copies of the Software.
THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND.
```
