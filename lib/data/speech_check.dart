import 'dart:math' as math;

/// Pure helpers that judge what the learner said in speaking practice.
///
/// Phones hear speech imperfectly, so matching is forgiving: case,
/// punctuation and apostrophes are ignored, small spelling differences in
/// what was heard still count, and common verb forms (made, took, looking)
/// count as using the base word.
class SpeechCheck {
  const SpeechCheck._();

  /// Splits [text] into lowercase words with punctuation removed.
  static List<String> words(String text) => text
      .toLowerCase()
      .replaceAll(RegExp(r"[’']"), '')
      .replaceAll(RegExp(r'[^a-z0-9\s]'), ' ')
      .split(RegExp(r'\s+'))
      .where((w) => w.isNotEmpty)
      .toList();

  /// For each word of [target], whether it was heard in [heard], in order.
  static List<bool> matchedWords(String target, String heard) {
    final t = words(target);
    final h = words(heard);
    // Longest common subsequence with forgiving word matches.
    final table =
        List.generate(t.length + 1, (_) => List.filled(h.length + 1, 0));
    for (var i = t.length - 1; i >= 0; i--) {
      for (var j = h.length - 1; j >= 0; j--) {
        table[i][j] = _close(t[i], h[j])
            ? table[i + 1][j + 1] + 1
            : math.max(table[i + 1][j], table[i][j + 1]);
      }
    }
    final matched = List.filled(t.length, false);
    var i = 0, j = 0;
    while (i < t.length && j < h.length) {
      if (_close(t[i], h[j])) {
        matched[i] = true;
        i++;
        j++;
      } else if (table[i + 1][j] >= table[i][j + 1]) {
        i++;
      } else {
        j++;
      }
    }
    return matched;
  }

  /// How closely [heard] matches [target], from 0 to 100. Extra words that
  /// were said but not in the target lower the score a little.
  static int sentenceScore(String target, String heard) {
    final t = words(target);
    final h = words(heard);
    if (t.isEmpty || h.isEmpty) return 0;
    final hits = matchedWords(target, heard).where((m) => m).length;
    final extra = math.max(0, h.length - hits);
    final score = (hits - extra * 0.5) / t.length;
    return (score.clamp(0.0, 1.0) * 100).round();
  }

  /// The score needed to pass reading a sentence aloud.
  static const int passScore = 70;

  /// Whether [heard] is a sentence of its own that uses [item] (a word or a
  /// multi-word phrase). The item's words must appear in order, and the
  /// sentence must have at least [minExtraWords] words besides the item.
  static bool usesItem(String item, String heard, {int minExtraWords = 2}) {
    final target = words(item);
    final h = words(heard);
    if (target.isEmpty || h.length < target.length + minExtraWords) {
      return false;
    }
    // Find the item's words in order, allowing up to one filler word between
    // them ("make a big mistake", "look it up").
    for (var start = 0; start < h.length; start++) {
      if (!_sameWord(target.first, h[start])) continue;
      var pos = start;
      var found = true;
      for (var k = 1; k < target.length && found; k++) {
        // The next word must come right after, or after one filler word.
        if (pos + 1 < h.length && _sameWord(target[k], h[pos + 1])) {
          pos += 1;
        } else if (pos + 2 < h.length && _sameWord(target[k], h[pos + 2])) {
          pos += 2;
        } else {
          found = false;
        }
      }
      if (found) return true;
    }
    return false;
  }

  /// A word heard counts as the target word when it is close in spelling, a
  /// regular form of it (jumps, jumped, jumping) or a common irregular form.
  static bool _sameWord(String target, String heard) {
    if (_close(target, heard)) return true;
    final forms = _irregular[target];
    if (forms != null && forms.contains(heard)) return true;
    final stem = target.endsWith('e') && target.length > 3
        ? target.substring(0, target.length - 1)
        : target;
    if (stem.length >= 3 && heard.startsWith(stem)) {
      final rest = heard.substring(stem.length);
      return const {
            's',
            'es',
            'd',
            'ed',
            'ing',
            'er',
            'est',
            'ly',
            'ies',
            'ied',
            'y',
          }.contains(rest) ||
          (rest.length >= 3 &&
              rest[0] == stem[stem.length - 1] &&
              const {'ed', 'ing', 'er'}.contains(rest.substring(1)));
    }
    return false;
  }

  /// True when two words are the same or differ by a small spelling slip.
  static bool _close(String a, String b) {
    if (a == b) return true;
    if (a.length < 4 || b.length < 4) return false;
    final limit = a.length >= 8 ? 2 : 1;
    return _distance(a, b) <= limit;
  }

  static int _distance(String a, String b) {
    var prev = List<int>.generate(b.length + 1, (i) => i);
    for (var i = 1; i <= a.length; i++) {
      final cur = List<int>.filled(b.length + 1, 0)..[0] = i;
      for (var j = 1; j <= b.length; j++) {
        final cost = a[i - 1] == b[j - 1] ? 0 : 1;
        cur[j] =
            math.min(math.min(cur[j - 1] + 1, prev[j] + 1), prev[j - 1] + cost);
      }
      prev = cur;
    }
    return prev[b.length];
  }

  static const Map<String, Set<String>> _irregular = {
    'be': {
      'am',
      'is',
      'are',
      'was',
      'were',
      'been',
      'im',
      'youre',
      'hes',
      'shes',
      'its',
      'theyre',
    },
    'have': {'has', 'had', 'having', 'ive', 'weve', 'theyve'},
    'do': {'does', 'did', 'done', 'doing'},
    'go': {'goes', 'went', 'gone', 'going'},
    'make': {'made', 'making', 'makes'},
    'take': {'took', 'taken', 'taking', 'takes'},
    'give': {'gave', 'given', 'giving', 'gives'},
    'get': {'got', 'gotten', 'getting', 'gets'},
    'come': {'came', 'coming', 'comes'},
    'catch': {'caught'},
    'bring': {'brought'},
    'buy': {'bought'},
    'think': {'thought'},
    'teach': {'taught'},
    'keep': {'kept'},
    'sleep': {'slept'},
    'feel': {'felt'},
    'leave': {'left'},
    'meet': {'met'},
    'pay': {'paid'},
    'say': {'said'},
    'tell': {'told'},
    'sell': {'sold'},
    'find': {'found'},
    'hold': {'held'},
    'stand': {'stood'},
    'understand': {'understood'},
    'run': {'ran', 'running'},
    'sit': {'sat', 'sitting'},
    'put': {'putting'},
    'cut': {'cutting'},
    'set': {'setting'},
    'hit': {'hitting'},
    'let': {'letting'},
    'break': {'broke', 'broken'},
    'wake': {'woke', 'woken'},
    'speak': {'spoke', 'spoken'},
    'choose': {'chose', 'chosen'},
    'forget': {'forgot', 'forgotten', 'forgetting'},
    'throw': {'threw', 'thrown'},
    'know': {'knew', 'known'},
    'grow': {'grew', 'grown'},
    'see': {'saw', 'seen'},
    'eat': {'ate', 'eaten'},
    'write': {'wrote', 'written', 'writing'},
    'ride': {'rode', 'ridden'},
    'drive': {'drove', 'driven'},
    'hang': {'hung'},
    'fall': {'fell', 'fallen'},
    'begin': {'began', 'begun', 'beginning'},
    'swim': {'swam', 'swum', 'swimming'},
    'learn': {'learnt'},
    'burn': {'burnt'},
    'spill': {'spilt'},
    'lend': {'lent'},
    'send': {'sent'},
    'spend': {'spent'},
    'build': {'built'},
    'lose': {'lost'},
    'shut': {'shutting'},
    'beat': {'beaten'},
    'bite': {'bit', 'bitten'},
    'hide': {'hid', 'hidden'},
    'shake': {'shook', 'shaken'},
    'steal': {'stole', 'stolen'},
    'tear': {'tore', 'torn'},
    'wear': {'wore', 'worn'},
    'draw': {'drew', 'drawn'},
    'fly': {'flew', 'flown', 'flies'},
    'carry': {'carried', 'carries'},
    'hurry': {'hurried', 'hurries'},
    'worry': {'worried', 'worries'},
    'study': {'studied', 'studies'},
    'your': {'yours', 'my', 'his', 'her', 'their', 'our'},
    'yourself': {'myself', 'himself', 'herself', 'themselves', 'ourselves'},
    'you': {'i', 'me', 'him', 'her', 'them', 'us', 'we', 'they'},
  };
}
