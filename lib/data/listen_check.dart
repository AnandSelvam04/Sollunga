import 'speech_check.dart';

/// Judges a line the learner typed from what they heard.
///
/// Typing is checked the same forgiving way as speech (case, punctuation
/// and small spelling slips don't count against you), and numbers typed as
/// digits match numbers written as words.
class ListenCheck {
  const ListenCheck._();

  /// Score needed for a typed line to count as right.
  static const int passScore = 75;

  static const _ones = [
    'zero',
    'one',
    'two',
    'three',
    'four',
    'five',
    'six',
    'seven',
    'eight',
    'nine',
    'ten',
    'eleven',
    'twelve',
    'thirteen',
    'fourteen',
    'fifteen',
    'sixteen',
    'seventeen',
    'eighteen',
    'nineteen',
  ];
  static const _tens = [
    '',
    '',
    'twenty',
    'thirty',
    'forty',
    'fifty',
    'sixty',
    'seventy',
    'eighty',
    'ninety',
  ];

  /// Writes a whole number from 0 to 9999 in words, or returns it unchanged.
  static String numberInWords(int n) {
    if (n < 0 || n > 9999) return '$n';
    if (n < 20) return _ones[n];
    if (n < 100) {
      return n % 10 == 0
          ? _tens[n ~/ 10]
          : '${_tens[n ~/ 10]} ${_ones[n % 10]}';
    }
    if (n < 1000) {
      final rest = n % 100;
      return '${_ones[n ~/ 100]} hundred'
          '${rest == 0 ? '' : ' and ${numberInWords(rest)}'}';
    }
    final rest = n % 1000;
    return '${numberInWords(n ~/ 1000)} thousand'
        '${rest == 0 ? '' : rest < 100 ? ' and ${numberInWords(rest)}' : ' ${numberInWords(rest)}'}';
  }

  /// [text] with every run of digits written out in words.
  static String spellNumbers(String text) => text.replaceAllMapped(
        RegExp(r'\d+'),
        (m) => numberInWords(int.parse(m.group(0)!)),
      );

  /// How closely [typed] matches [target], from 0 to 100.
  static int score(String target, String typed) =>
      SpeechCheck.sentenceScore(spellNumbers(target), spellNumbers(typed));

  /// For each word of [target], whether the learner typed it.
  static List<bool> matched(String target, String typed) =>
      SpeechCheck.matchedWords(spellNumbers(target), spellNumbers(typed));

  static bool passes(String target, String typed) =>
      score(target, typed) >= passScore;
}
