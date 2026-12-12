import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:sollunga/data/dialogues.dart';
import 'package:sollunga/data/listen_check.dart';
import 'package:sollunga/state/progress_controller.dart';

void main() {
  group('Dialogues', () {
    test('there are at least 20 conversations with unique ids', () {
      expect(Dialogues.all.length, greaterThanOrEqualTo(20));
      final ids = Dialogues.all.map((d) => d.id).toSet();
      expect(ids.length, Dialogues.all.length);
    });

    test('every conversation is well formed', () {
      for (final d in Dialogues.all) {
        expect(d.speakers.length, greaterThanOrEqualTo(2), reason: d.id);
        expect(d.lines.length, greaterThanOrEqualTo(5), reason: d.id);
        expect(d.questions, isNotEmpty, reason: d.id);
        for (final q in d.questions) {
          expect(q.options, contains(q.answer), reason: q.prompt);
          expect(q.options.toSet().length, q.options.length, reason: q.prompt);
        }
        expect(d.dictation, isNotEmpty, reason: d.id);
        for (final i in d.dictation) {
          expect(i, inInclusiveRange(0, d.lines.length - 1), reason: d.id);
        }
        expect(d.total, d.questions.length + d.dictation.length);
      }
    });

    test('conversations go from beginner to advanced', () {
      final levels = Dialogues.all.map((d) => d.level).toList();
      expect(levels, List.of(levels)..sort());
      expect(levels.toSet(), {1, 2, 3});
    });
  });

  group('ListenCheck', () {
    test('typing the line counts, ignoring case and punctuation', () {
      expect(
          ListenCheck.score('One cup of tea, please. Not too sweet.',
              'one cup of tea please not too sweet'),
          100);
    });

    test('numbers typed as digits match numbers in words', () {
      expect(ListenCheck.numberInWords(30), 'thirty');
      expect(ListenCheck.numberInWords(450), 'four hundred and fifty');
      expect(ListenCheck.numberInWords(18000), '18000');
      expect(ListenCheck.passes('That is thirty rupees.', 'That is 30 rupees'),
          isTrue);
    });

    test('a small typing slip still passes, a wrong line does not', () {
      expect(
          ListenCheck.passes('Go straight and turn left at the temple.',
              'Go strait and turn left at the temple'),
          isTrue);
      expect(
          ListenCheck.passes(
              'Go straight and turn left at the temple.', 'turn right'),
          isFalse);
    });

    test('marks the words that were missed', () {
      expect(ListenCheck.matched('That is thirty rupees.', 'That is rupees'),
          [true, true, false, true]);
    });
  });

  test('listening keeps the best score, gives XP and resets', () async {
    SharedPreferences.setMockInitialValues({});
    final progress = ProgressController();
    await Future<void>.delayed(Duration.zero);
    final d = Dialogues.all.first;

    final xp = await progress.recordListening(d.id, correct: 4, total: 5);
    expect(xp, greaterThan(0));
    await progress.recordListening(d.id, correct: 2, total: 5);
    expect(progress.listenBest(d.id), 4);

    final restarted = ProgressController();
    await Future<void>.delayed(Duration.zero);
    expect(restarted.listenBest(d.id), 4);

    await restarted.resetAll();
    expect(restarted.listenBest(d.id), 0);
  });
}
