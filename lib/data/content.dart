import 'dart:convert';

import 'package:flutter/services.dart';

import 'dialogues.dart';
import 'fluency_lessons.dart';
import 'grammar_lessons.dart';
import 'linking_lessons.dart';
import 'mistake_lessons.dart';
import 'number_lessons.dart';
import 'quick_replies.dart';
import 'reading_lessons.dart';
import 'scenes.dart';
import 'sentence_lessons.dart';
import 'sentence_patterns.dart';
import 'slip_check.dart';
import 'sound_lessons.dart';
import 'story.dart';
import 'talk_topics.dart';
import 'tamil.dart';
import 'verb_lessons.dart';
import 'word_bank.dart';
import 'work_lessons.dart';
import 'writing_lessons.dart';

/// Loads the app's content (the word bank, lessons, conversations, sentence
/// patterns, quick replies, mistake-spotter rules and Tamil help) from the
/// JSON files in `assets/data/`. They ship inside the app, so nothing is
/// downloaded.
///
/// Call [load] once before the app starts. Tests read the same files
/// straight from disk and pass them to [install].
class Content {
  const Content._();

  /// Where the files are, relative to the project folder.
  static const String folder = 'assets/data';

  /// Every content file, by name without `.json`, with what reads it.
  static final Map<String, void Function(dynamic json)> _readers = {
    'word_bank': (j) => WordBank.load(j as List<dynamic>),
    'tamil': (j) => Tamil.load(j as Map<String, dynamic>),
    'dialogues': (j) => Dialogues.load(j as List<dynamic>),
    'story': (j) => Story.load(j as List<dynamic>),
    'sentence_patterns': (j) =>
        SentencePatterns.load(j as Map<String, dynamic>),
    'quick_replies': (j) => QuickReplies.load(j as List<dynamic>),
    'grammar_lessons': (j) => GrammarLessons.load(j as List<dynamic>),
    'linking_lessons': (j) => LinkingLessons.load(j as List<dynamic>),
    'mistake_lessons': (j) => MistakeLessons.load(j as List<dynamic>),
    'sound_lessons': (j) => SoundLessons.load(j as List<dynamic>),
    'verb_lessons': (j) => VerbLessons.load(j as Map<String, dynamic>),
    'number_lessons': (j) => NumberLessons.load(j as List<dynamic>),
    'reading_lessons': (j) => ReadingLessons.load(j as List<dynamic>),
    'writing_lessons': (j) => WritingLessons.load(j as List<dynamic>),
    'talk_topics': (j) => TalkTopics.load(j as List<dynamic>),
    'sentence_lessons': (j) => SentenceLessons.load(j as List<dynamic>),
    'work_lessons': (j) => WorkLessons.load(j as List<dynamic>),
    'fluency_lessons': (j) => FluencyLessons.load(j as List<dynamic>),
    'scenes': (j) => Scenes.load(j as List<dynamic>),
    'slip_rules': (j) => SlipCheck.load(j as Map<String, dynamic>),
  };

  /// The names of the content files, without `.json`.
  static Iterable<String> get files => _readers.keys;

  /// The asset path of the content file called [name].
  static String path(String name) => '$folder/$name.json';

  static bool _loaded = false;

  /// True once the content has been installed.
  static bool get isLoaded => _loaded;

  /// Reads every content file from [bundle] (the app's own assets when left
  /// out) and installs it.
  static Future<void> load([AssetBundle? bundle]) async {
    final assets = bundle ?? rootBundle;
    final texts = <String, String>{};
    for (final name in files) {
      // Not cached: each file is read once and kept as objects instead.
      texts[name] = await assets.loadString(path(name), cache: false);
    }
    install(texts);
  }

  /// Installs content from the text of each file, keyed by file name
  /// without `.json`. Every file must be there; if one is missing, nothing
  /// is changed.
  static void install(Map<String, String> texts) {
    for (final name in files) {
      if (!texts.containsKey(name)) {
        throw StateError('Missing content file ${path(name)}');
      }
    }
    for (final entry in _readers.entries) {
      entry.value(jsonDecode(texts[entry.key]!));
    }
    _loaded = true;
  }
}
