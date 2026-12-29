// Can, could, will, would, shall, should, have and had in detail.
import 'package:flutter_test/flutter_test.dart';

import 'package:sollunga/data/linking_lessons.dart';
import 'package:sollunga/data/tamil.dart';
import 'package:sollunga/data/verb_lessons.dart';

void main() {
  test('the modal verb lessons are complete, with Tamil help', () {
    final ids = VerbLessons.modals.map((l) => l.id).toList();
    expect(ids, [
      'verb-can-could',
      'verb-will-would',
      'verb-shall-should',
      'verb-would-could-should',
      'verb-let',
      'verb-modal-have-been',
      'verb-might-may-have',
    ]);
    final all = [
      ...VerbLessons.modals,
      VerbLessons.helpers.firstWhere((l) => l.id == 'verb-have-had-uses'),
    ];
    for (final l in all) {
      expect(l.rules.length, greaterThanOrEqualTo(7), reason: l.id);
      expect(l.examples.length, greaterThanOrEqualTo(8), reason: l.id);
      expect(l.uses.length, greaterThanOrEqualTo(4), reason: l.id);
      expect(l.questions, hasLength(6), reason: l.id);
      expect(Tamil.lesson(l.id), isNotNull, reason: l.id);
      for (final q in l.questions) {
        expect(q.options, contains(q.answer), reason: q.prompt);
      }
    }
    expect(VerbLessons.all, containsAll(all));
  });

  test('the gaps are taught: past habits, would rather, could for ideas', () {
    String text(String id) {
      final l = VerbLessons.all.firstWhere((l) => l.id == id);
      return [...l.rules, ...l.examples].join(' ');
    }

    expect(text('verb-will-would'), contains('would play cricket'));
    expect(text('verb-will-would'), contains("I'd rather"));
    expect(text('verb-can-could'), contains('You could try'));
    expect(text('verb-would-could-should'), contains('Will or would?'));
    expect(text('verb-have-had-uses'), contains('had better'));
  });

  test('every use of have is taught, with Tamil help', () {
    const ids = [
      'verb-modal-have-been',
      'verb-might-may-have',
      'verb-been-gone',
      'verb-have-to-forms',
      'verb-have-phrases',
    ];
    for (final id in ids) {
      final l = VerbLessons.all.firstWhere((l) => l.id == id);
      expect(l.rules.length, greaterThanOrEqualTo(7), reason: id);
      expect(l.examples.length, greaterThanOrEqualTo(8), reason: id);
      expect(l.questions, hasLength(6), reason: id);
      expect(Tamil.lesson(id), isNotNull, reason: id);
    }
    String text(String id) {
      final l = VerbLessons.all.firstWhere((l) => l.id == id);
      return [...l.rules, ...l.examples].join(' ');
    }

    expect(text('verb-modal-have-been'), contains('You should be careful'));
    expect(text('verb-modal-have-been'), contains('You should have been'));
    expect(text('verb-might-may-have'), contains('might have missed the bus'));
    expect(text('verb-been-gone'), contains('has gone to Goa'));
    expect(text('verb-have-to-forms'), contains("I'll have to"));
    expect(text('verb-have-to-forms'), contains("I've got to go"));
    expect(text('verb-have-phrases'), contains('have a look'));
    expect(text('verb-have-phrases'), contains('I have work to do'));
  });

  test('connecting words for speaking without stopping are taught', () {
    for (final id in ['link-keep-talking', 'link-steer-talk']) {
      final l = LinkingLessons.all.firstWhere((l) => l.id == id);
      expect(l.examples.length, greaterThanOrEqualTo(8), reason: id);
      expect(l.questions, hasLength(6), reason: id);
      expect(Tamil.lesson(id), isNotNull, reason: id);
    }
    final let = VerbLessons.modals.firstWhere((l) => l.id == 'verb-let');
    expect(let.rules.join(' '), contains("Let's"));
    expect(let.examples, contains('Let me know when you reach home.'));
  });
}
