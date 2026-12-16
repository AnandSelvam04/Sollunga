import 'dart:math';

/// One listening question: the phone says [speak], the learner picks
/// what they heard from [options].
class SoundQuestion {
  const SoundQuestion({
    required this.speak,
    required this.options,
    required this.answer,
    required this.why,
  });

  /// What the phone reads aloud.
  final String speak;
  final List<String> options;
  final String answer;

  /// A one-line reason shown after answering.
  final String why;

  factory SoundQuestion.fromJson(Map<String, dynamic> json) => SoundQuestion(
        speak: json['speak'] as String,
        options: _strings(json['options']),
        answer: json['answer'] as String,
        why: json['why'] as String,
      );

  Map<String, dynamic> toJson() =>
      {'speak': speak, 'options': options, 'answer': answer, 'why': why};
}

/// One word to say aloud, and the word it is often confused with.
class SayItem {
  const SayItem(this.word, [this.partner]);

  final String word;

  /// The word people often say by mistake, like "tin" for "thin".
  final String? partner;
}

/// A lesson on one English sound that is hard for Tamil speakers.
class SoundLesson {
  const SoundLesson({
    required this.id,
    required this.title,
    required this.summary,
    required this.tips,
    required this.tamil,
    this.pairs = const [],
    this.questions = const [],
    this.words = const [],
  });

  /// Stable key used to save the best listening score.
  final String id;
  final String title;

  /// One line shown in the lesson list.
  final String summary;

  /// How to make the sound, in a few short points.
  final List<String> tips;

  /// The same help in Tamil.
  final String tamil;

  /// Word pairs that differ only in this sound: the first word has the
  /// sound, the second is what people often say instead.
  final List<List<String>> pairs;

  /// Listening questions, for lessons that are not about word pairs.
  final List<SoundQuestion> questions;

  /// More words to say aloud.
  final List<String> words;

  /// Reads a lesson from JSON. Lists that are empty may be left out.
  factory SoundLesson.fromJson(Map<String, dynamic> json) => SoundLesson(
        id: json['id'] as String,
        title: json['title'] as String,
        summary: json['summary'] as String,
        tips: _strings(json['tips']),
        tamil: json['tamil'] as String,
        pairs: [
          for (final p in json['pairs'] as List? ?? const []) _strings(p)
        ],
        questions: [
          for (final q in json['questions'] as List? ?? const [])
            SoundQuestion.fromJson(q as Map<String, dynamic>)
        ],
        words: _strings(json['words']),
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'summary': summary,
        'tips': tips,
        'tamil': tamil,
        if (pairs.isNotEmpty) 'pairs': pairs,
        if (questions.isNotEmpty)
          'questions': [for (final q in questions) q.toJson()],
        if (words.isNotEmpty) 'words': words,
      };

  /// Questions in one listening round.
  static const int roundSize = 8;

  bool get hasListening => pairs.isNotEmpty || questions.isNotEmpty;

  /// How many questions one listening round has.
  int get listenCount =>
      (questions.isNotEmpty ? questions.length : pairs.length)
          .clamp(0, roundSize);

  /// A listening round: each question plays one word and asks which one it
  /// was.
  List<SoundQuestion> listenRound([Random? random]) {
    final r = random ?? Random();
    if (questions.isNotEmpty) {
      return (List<SoundQuestion>.of(questions)..shuffle(r))
          .take(roundSize)
          .toList();
    }
    final picked = (List<List<String>>.of(pairs)..shuffle(r)).take(roundSize);
    return [
      for (final pair in picked)
        () {
          final i = r.nextInt(2);
          return SoundQuestion(
            speak: pair[i],
            options: [pair[0], pair[1]],
            answer: pair[i],
            why: 'You heard "${pair[i]}". The other word was "${pair[1 - i]}".',
          );
        }(),
    ];
  }

  /// A speaking round: words from the pairs and the word list.
  List<SayItem> sayRound([Random? random]) {
    final r = random ?? Random();
    final items = <SayItem>[
      for (final pair in pairs) SayItem(pair[0], pair[1]),
      for (final w in words) SayItem(w),
    ]..shuffle(r);
    return items.take(roundSize).toList();
  }
}

/// Checks a word said aloud against what the phone heard.
class SoundCheck {
  const SoundCheck._();

  static List<String> words(String text) => text
      .toLowerCase()
      .replaceAll(RegExp(r"[^a-z' ]"), ' ')
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .toList();

  /// True when every word of [target] is in what was heard.
  static bool said(String target, String heard) {
    final h = words(heard);
    final t = words(target);
    return t.isNotEmpty && t.every(h.contains);
  }
}

List<String> _strings(Object? json) =>
    [for (final s in (json as List? ?? const [])) s as String];
