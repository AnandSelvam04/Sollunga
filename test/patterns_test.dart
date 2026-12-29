import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sollunga/data/quick_replies.dart';
import 'package:sollunga/data/reply_check.dart';
import 'package:sollunga/data/sentence_patterns.dart';
import 'package:sollunga/data/tamil.dart';
import 'package:sollunga/screens/patterns_screen.dart';
import 'package:sollunga/state/progress_controller.dart';

void main() {
  group('sentence patterns', () {
    test('there are enough, with unique ids, in known groups', () {
      expect(SentencePatterns.all.length, greaterThanOrEqualTo(56));
      final ids = SentencePatterns.all.map((p) => p.id).toSet();
      expect(ids.length, SentencePatterns.all.length);
      for (final p in SentencePatterns.all) {
        expect(SentencePatterns.groups, contains(p.group));
        expect(p.level, inInclusiveRange(1, 3));
        expect(p.examples, hasLength(5));
        expect(p.prompts, hasLength(3));
        expect(p.keys, isNotEmpty);
      }
      for (final g in SentencePatterns.groups) {
        expect(SentencePatterns.inGroup(g), isNotEmpty);
      }
    });

    test('every example sentence counts as using its own pattern', () {
      for (final p in SentencePatterns.all) {
        for (final e in p.examples) {
          expect(ReplyCheck.usesPattern(p, e), isTrue, reason: '${p.id}: "$e"');
        }
      }
    });

    test('the check needs the pattern and a real sentence', () {
      final p = SentencePatterns.all.firstWhere((p) => p.id == 'planning-to');
      expect(ReplyCheck.usesPattern(p, "I'm planning to visit Ooty"), isTrue);
      expect(ReplyCheck.usesPattern(p, 'I am planning to cook fish'), isTrue);
      expect(ReplyCheck.usesPattern(p, 'planning to'), isFalse);
      expect(ReplyCheck.usesPattern(p, 'I will visit Ooty next week'), isFalse);

      final unsure =
          SentencePatterns.all.firstWhere((p) => p.id == 'not-sure-whether');
      expect(
          ReplyCheck.usesPattern(unsure, "I'm not sure if I can come"), isTrue);
    });

    test('the everyday patterns are all there, with Tamil', () {
      final ids = SentencePatterns.all.map((p) => p.id).toSet();
      const everyday = [
        'id-rather',
        'used-to-doing',
        'dont-mind',
        'time-to',
        'it-takes',
        'about-to',
        'cant-wait',
        'supposed-to',
        'have-you-ever',
        'how-long-been',
        'what-if',
        'wondering-if',
        'would-you-mind',
        'had-better',
        'worth-doing',
        'so-that',
        'instead-of',
        'make-sure',
        'too-to',
        'sorry-to-hear',
        'thank-you-for',
        'im-afraid',
        'there-is',
        'no-matter',
      ];
      expect(ids, containsAll(everyday));
      for (final id in everyday) {
        expect(Tamil.lesson(id), isNotNull, reason: id);
      }
    });

    test('mixed practice uses different patterns', () {
      final tasks = PatternsScreen.mixedTasks(Random(1));
      expect(tasks, hasLength(PatternsScreen.mixedRound));
      expect(tasks.map((t) => t.pattern.id).toSet().length, tasks.length);
      for (final t in tasks) {
        expect(t.pattern.prompts, contains(t.prompt));
      }
    });
  });

  group('quick replies', () {
    test('prompts have unique ids and full sample answers', () {
      expect(QuickReplies.all.length, greaterThanOrEqualTo(30));
      final ids = QuickReplies.all.map((q) => q.id).toSet();
      expect(ids.length, QuickReplies.all.length);
      for (final q in QuickReplies.all) {
        expect(q.answers, hasLength(3));
        for (final a in q.answers) {
          expect(ReplyCheck.isFullReply(a), isTrue, reason: '${q.id}: "$a"');
        }
      }
    });

    test('a full reply needs at least three words', () {
      expect(ReplyCheck.isFullReply('Yes'), isFalse);
      expect(ReplyCheck.isFullReply('Yes sure'), isFalse);
      expect(ReplyCheck.isFullReply("Yes, I'm free"), isTrue);
    });
  });

  test('pattern best scores are saved and cleared', () async {
    SharedPreferences.setMockInitialValues({});
    final progress = ProgressController();
    await Future<void>.delayed(Duration.zero);
    await progress.recordPattern('planning-to', correct: 2, total: 3);
    await progress.recordPattern('planning-to', correct: 1, total: 3);
    expect(progress.patternBest('planning-to'), 2);

    final again = ProgressController();
    await Future<void>.delayed(Duration.zero);
    expect(again.patternBest('planning-to'), 2);

    await again.resetAll();
    expect(again.patternBest('planning-to'), 0);
    final prefs = await SharedPreferences.getInstance();
    expect(
        prefs.getKeys().where((k) => k.startsWith('pattern_best_')), isEmpty);
  });
}
