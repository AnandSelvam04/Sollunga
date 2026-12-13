import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sollunga/data/content.dart';
import 'package:sollunga/data/dialogues.dart';
import 'package:sollunga/data/sound_lessons.dart';
import 'package:sollunga/data/tamil.dart';
import 'package:sollunga/data/verb_lessons.dart';
import 'package:sollunga/data/word_bank.dart';
import 'package:sollunga/models/word_entry.dart';

/// Serves the content files from disk, the way the app's asset bundle does.
class _DiskBundle extends CachingAssetBundle {
  final List<String> asked = [];

  @override
  Future<ByteData> load(String key) async {
    asked.add(key);
    final bytes = File(key).readAsBytesSync();
    return ByteData.sublistView(Uint8List.fromList(bytes));
  }
}

void main() {
  group('Content', () {
    test('every content file is listed in pubspec.yaml as an asset', () {
      final pubspec = File('pubspec.yaml').readAsStringSync();
      expect(pubspec, contains('- ${Content.folder}/'));
      for (final name in Content.files) {
        expect(File(Content.path(name)).existsSync(), isTrue, reason: name);
      }
    });

    test('loads from the asset bundle, the way the app starts', () async {
      final bundle = _DiskBundle();
      final before = WordBank.words.length;
      await Content.load(bundle);
      expect(bundle.asked, [for (final n in Content.files) Content.path(n)]);
      expect(WordBank.words.length, before);
      expect(Content.isLoaded, isTrue);
    });

    test('a missing file is reported by name', () {
      expect(
        () => Content.install({'word_bank': '[]'}),
        throwsA(isA<StateError>().having(
            (e) => e.message, 'message', contains('tamil.json'))),
      );
    });

    test('content is read in, not empty', () {
      expect(WordBank.words, isNotEmpty);
      expect(Dialogues.all, isNotEmpty);
      expect(SoundLessons.all, isNotEmpty);
      expect(VerbLessons.all, isNotEmpty);
      expect(Tamil.word('hungry'), isNotNull);
    });

    test('the word bank round-trips through JSON unchanged', () {
      final raw = jsonDecode(
              File(Content.path('word_bank')).readAsStringSync())
          as List<dynamic>;
      expect(raw.length, WordBank.words.length);
      for (var i = 0; i < raw.length; i++) {
        expect(WordBank.words[i].toJson(), raw[i]);
      }
      // Left-out fields take their defaults.
      final plain = WordEntry.fromJson({
        'word': 'x',
        'meaning': 'm',
        'synonyms': <String>[],
        'example': '___',
        'topic': 'everyday',
      });
      expect(plain.kind, WordKind.word);
      expect(plain.difficulty, 1);
      expect(plain.distractors, isEmpty);
    });
  });
}
