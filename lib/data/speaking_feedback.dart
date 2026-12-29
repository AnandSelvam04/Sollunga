/// Simple feedback on a minute of free talk, from the words the phone
/// heard: which connecting words were used, and which words came up too
/// often.
class SpeakingFeedback {
  const SpeakingFeedback._();

  /// Connecting words that keep talk flowing, longest first so that
  /// "on top of that" is found before "that".
  static const List<String> connectors = [
    'on the other hand',
    'on top of that',
    'as a result',
    'for example',
    'the thing is',
    'after that',
    'because',
    'although',
    'however',
    'actually',
    'basically',
    'anyway',
    'finally',
    'first',
    'then',
    'also',
    'plus',
    'but',
    'so',
  ];

  static const Set<String> _small = {
    'i',
    'a',
    'an',
    'the',
    'and',
    'to',
    'of',
    'in',
    'on',
    'is',
    'it',
    'my',
    'we',
    'was',
    'am',
    'are',
    'for',
    'at',
    'with',
    'he',
    'she',
    'they',
    'you',
    'that',
    'this',
    'so',
    'but',
    'me',
    'be',
    'have',
    'has',
    'do',
  };

  static String _clean(String text) =>
      ' ${text.toLowerCase().replaceAll(RegExp(r"[^a-z' ]"), ' ').replaceAll(RegExp(r'\s+'), ' ').trim()} ';

  /// The connecting words found in [text], in the order of [connectors].
  static List<String> connectorsUsed(String text) {
    final t = _clean(text);
    return [
      for (final c in connectors)
        if (t.contains(' $c ')) c,
    ];
  }

  /// Words (not small ones like "the") said [times] times or more.
  static List<String> repeated(String text, {int times = 4}) {
    final counts = <String, int>{};
    for (final w in _clean(text).trim().split(' ')) {
      if (w.length < 3 || _small.contains(w)) continue;
      counts[w] = (counts[w] ?? 0) + 1;
    }
    final out = [
      for (final e in counts.entries)
        if (e.value >= times) e.key,
    ]..sort((a, b) => counts[b]!.compareTo(counts[a]!));
    return out;
  }
}
