// Sentences people use in meetings, from opening to closing.
import 'package:flutter_test/flutter_test.dart';

import 'package:sollunga/data/dialogues.dart';
import 'package:sollunga/data/quick_replies.dart';
import 'package:sollunga/data/sentence_patterns.dart';
import 'package:sollunga/data/tamil.dart';
import 'package:sollunga/data/word_bank.dart';
import 'package:sollunga/data/work_lessons.dart';

void main() {
  test('meeting lessons cover a meeting from start to end, with Tamil', () {
    const ids = [
      'work-meeting-phrases',
      'work-running-meeting',
      'work-updates',
      'work-meeting-opinions',
      'work-meeting-clarify',
      'work-online-meetings-more',
    ];
    final text = StringBuffer();
    for (final id in ids) {
      final l = WorkLessons.all.firstWhere((l) => l.id == id);
      expect(l.questions, hasLength(6), reason: id);
      expect(l.examples.length, greaterThanOrEqualTo(8), reason: id);
      expect(Tamil.lesson(id), isNotNull, reason: id);
    }
    for (final l in WorkLessons.all) {
      text.writeAll([...l.rules, ...l.examples], ' ');
    }
    final all = text.toString();
    for (final s in [
      'bring up',
      'heads-up',
      'jump in',
      'chime in',
      "Let's get started",
      'Could you elaborate on that?',
      'Sorry, could you repeat that?',
      'I see your point, but',
      "Let's circle back",
      "I'll get back to you on that",
      "Let's take this offline",
      "you're on mute",
      "Let's wrap up",
    ]) {
      expect(all.toLowerCase(), contains(s.toLowerCase()), reason: s);
    }
  });

  test('meeting patterns, replies, words and a conversation', () {
    final patterns = SentencePatterns.inGroup('In meetings').map((p) => p.id);
    expect(
        patterns,
        containsAll([
          'bring-up',
          'heads-up',
          'jump-in',
          'follow-up',
          'elaborate',
          'get-back-to-you',
        ]));
    final replies = QuickReplies.all.map((r) => r.id);
    expect(replies, containsAll(['meeting-update', 'meeting-elaborate']));
    for (final w in ['heads-up', 'chime in', 'circle back', 'blocker']) {
      expect(WordBank.words.any((x) => x.word == w), isTrue, reason: w);
      expect(Tamil.word(w), isNotNull, reason: w);
    }
    final talk = Dialogues.all.firstWhere((d) => d.id == 'long-weekly-meeting');
    expect(talk.lines.length, greaterThanOrEqualTo(12));
  });
}
