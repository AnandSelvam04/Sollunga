# Sollunga 🎮📚

**Sollunga** is a fun, fast-paced mobile game for learning English — built with
Flutter. Play short rounds, earn XP, level up, and keep your streak alive while
you sharpen your vocabulary, spelling, and word sense.

> *"Sollunga"* means *"say it / tell me"* in Tamil — because the best way to
> learn a language is to play with it.

## ✨ Features

- **5 game modes**, all generated from a single offline word bank:
  | Mode | What you do |
  | --- | --- |
  | 🟪 **Word Match** | Pick the correct meaning of a word |
  | 🟩 **Synonyms** | Choose a word that means the same |
  | 🟧 **Word Scramble** | Unscramble jumbled letters |
  | 🟥 **Fill the Blank** | Complete the sentence with the right word |
  | 🟦 **Spell It** | Read the clue and type the word correctly |
- **XP, levels & streaks** — earn 10 XP per correct answer plus a perfect-round
  bonus. Levels unlock progressively harder vocabulary.
- **Progress that sticks** — XP, level, streak and per-mode best scores are
  saved locally with `shared_preferences`.
- **Delightful feedback** — instant right/wrong colours, haptics, a results
  medal, and confetti for good rounds.
- **100% offline** — no accounts, no network, no ads.

## 🏗️ Project structure

```
lib/
├── main.dart                     # Entry point
├── app.dart                      # Root MaterialApp + Provider
├── theme/app_theme.dart          # Colours & ThemeData
├── models/
│   ├── word_entry.dart           # A vocabulary item
│   ├── game_mode.dart            # The 5 modes + their styling
│   └── question.dart             # A single rendered challenge
├── data/
│   ├── word_bank.dart            # Offline vocabulary (easy → hard)
│   └── question_generator.dart   # Builds shuffled rounds per mode
├── state/
│   └── progress_controller.dart  # XP / level / streak (ChangeNotifier)
├── screens/
│   ├── home_screen.dart          # Stats + mode picker
│   ├── game_screen.dart          # Gameplay for all modes
│   └── result_screen.dart        # Score, XP, confetti
└── widgets/                      # Reusable UI pieces
test/
└── game_logic_test.dart          # Unit tests for generator & progress
```

## 🚀 Getting started

You'll need the [Flutter SDK](https://docs.flutter.dev/get-started/install)
(3.3 or newer).

```bash
# 1. Fetch dependencies
flutter pub get

# 2. Generate the native platform folders (android/ios/desktop)
#    web/ is already included, so you can skip this to run on the web.
flutter create .

# 3. Run it
flutter run            # on a connected device / emulator
flutter run -d chrome  # in the browser
```

### Run the tests

```bash
flutter test
```

### Build a release

```bash
flutter build apk       # Android
flutter build web       # Web
flutter build ios       # iOS (on macOS)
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
