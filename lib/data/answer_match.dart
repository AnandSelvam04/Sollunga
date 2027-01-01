import '../models/scene.dart';
import 'speech_check.dart';

/// What kind of answer the learner gave.
enum AnswerKind {
  /// It fits one of the question's paths.
  path,

  /// It fits none, but the question is open and this is a real answer.
  open,

  /// The learner asked to hear the line again.
  repeat,

  /// The learner doesn't know what to say.
  unsure,

  /// Nothing was heard.
  silent,

  /// None of these.
  missed,
}

/// Works out what the learner meant by looking for words in their answer.
///
/// There is no AI here: each question has prepared paths, and this picks the
/// one that fits. It knows that "I don't like tea" is not asking for tea,
/// and that "no problem" means yes.
class AnswerMatch {
  const AnswerMatch._();

  /// What [heard] means as an answer to [node], and the path it takes.
  static (AnswerKind, ScenePath?) read(SceneNode node, String heard) {
    final h = SpeechCheck.words(heard);
    if (h.isEmpty) return (AnswerKind.silent, null);
    final path = pick(node, heard);
    if (path != null) return (AnswerKind.path, path);
    if (h.length <= 10 && _repeat.any((p) => _has(h, p))) {
      return (AnswerKind.repeat, null);
    }
    if (_unsure.any((p) => _has(h, p))) return (AnswerKind.unsure, null);
    final open = node.open;
    if (open != null && h.length >= node.openWords) {
      return (AnswerKind.open, open);
    }
    return (AnswerKind.missed, null);
  }

  /// The first of [node]'s paths that fits [heard], or null.
  static ScenePath? pick(SceneNode node, String heard) {
    final h = SpeechCheck.words(heard);
    final yes = yesNo(h);
    for (final path in node.paths) {
      for (final phrase in path.when) {
        final fits = switch (phrase) {
          '@yes' => yes == true,
          '@no' => yes == false,
          _ => mentions(h, phrase),
        };
        if (fits) return path;
      }
    }
    return null;
  }

  /// Whether the learner asked "What about you?".
  static bool asksBack(String heard) {
    final h = SpeechCheck.words(heard);
    return _askBack.any((p) => _has(h, p));
  }

  /// True for yes, false for no, and null when it is neither.
  static bool? yesNo(List<String> heard) {
    // "No problem" and "why not" mean yes, so they are taken out first.
    var text = ' ${heard.join(' ')} ';
    var agreed = false;
    for (final p in _yesPhrases) {
      if (text.contains(' $p ')) {
        text = text.replaceFirst(' $p ', ' ');
        agreed = true;
      }
    }
    final rest = text.trim().isEmpty ? const <String>[] : text.trim().split(' ');
    if (rest.isNotEmpty) {
      if (const {'no', 'nope', 'nah'}.contains(rest.first)) return false;
      if (_startYes.contains(rest.first)) return true;
    }
    if (rest.any(_no.contains)) return false;
    if (agreed || rest.any(_yes.contains)) return true;
    for (final p in _looseYes) {
      if (_has(heard, p)) return true;
    }
    if (heard.length <= 3 && _shortYes.any((p) => _has(heard, p))) return true;
    return null;
  }

  /// Whether [phrase] is in [heard] and the learner isn't saying no to it.
  static bool mentions(List<String> heard, String phrase) {
    final p = SpeechCheck.words(phrase);
    if (p.isEmpty) return false;
    final saysNo =
        p.any((w) => _notWords.contains(w) || w == 'no' || w == 'nothing');
    for (var i = 0; i + p.length <= heard.length; i++) {
      var same = true;
      for (var k = 0; k < p.length && same; k++) {
        same = _isForm(p[k], heard[i + k]);
      }
      if (!same) continue;
      if (saysNo) return true;
      // "I don't really like the red one": step back over small words to
      // see whether there is a "don't" in front.
      var j = i - 1;
      while (j >= 0 && _small.contains(heard[j])) {
        j--;
      }
      if (j >= 0 && _notWords.contains(heard[j])) continue;
      return true;
    }
    return false;
  }

  /// Whether [heard] is [word] or a regular form of it (shops, worked).
  static bool _isForm(String word, String heard) {
    if (word == heard) return true;
    if (word.length < 3 || word.contains(RegExp(r'\d'))) return false;
    final stem = word.substring(0, word.length - 1);
    return heard == '${word}s' ||
        heard == '${word}es' ||
        heard == '${word}ed' ||
        heard == '${word}ing' ||
        (word.endsWith('e') && (heard == '${word}d' || heard == '${stem}ing')) ||
        (word.endsWith('y') && (heard == '${stem}ies' || heard == '${stem}ied'));
  }

  /// Whether the words of [phrase] are in [heard], one after another.
  static bool _has(List<String> heard, String phrase) =>
      ' ${heard.join(' ')} '.contains(' $phrase ');

  // Every list below is written the way SpeechCheck.words returns words:
  // lowercase, with no apostrophes.

  static const Set<String> _notWords = {
    'not', 'dont', 'doesnt', 'didnt', 'cant', 'cannot', 'isnt', 'arent', //
    'wasnt', 'wont', 'never', 'without', 'havent', 'hasnt', 'hate',
  };

  /// Words that can stand between "don't" and the thing itself.
  static const Set<String> _small = {
    'any', 'the', 'a', 'an', 'really', 'to', 'very', 'too', 'so', 'much', //
    'like', 'want', 'have', 'eat', 'drink', 'need', 'take', 'it', 'with',
    'that', 'be', 'feel',
  };

  static const List<String> _yesPhrases = [
    'no problem', 'no problems', 'no issue', 'no issues', 'no worries', //
    'why not', 'dont mind', 'not a problem', 'not bad', 'cant wait',
    'no doubt',
  ];

  static const Set<String> _no = {
    'no', 'nope', 'nah', 'not', 'never', 'dont', 'cant', 'cannot', 'isnt', //
    'arent', 'wont', 'didnt', 'doesnt', 'havent', 'hasnt', 'wasnt',
    'wouldnt', 'nothing', 'none',
  };

  static const Set<String> _startYes = {
    'yes', 'yeah', 'yep', 'yup', 'ya', 'yah', 'sure', //
  };

  static const Set<String> _yes = {
    ..._startYes, 'ok', 'okay', 'definitely', 'certainly', 'absolutely', //
    'correct', 'alright', 'please',
  };

  static const List<String> _looseYes = [
    'of course', 'all right', 'sounds good', 'good idea', 'i think so', //
    'thats right', 'lets do it', 'id love to', 'that works', 'thats fine',
  ];

  /// These mean yes only when they are the whole answer.
  static const List<String> _shortYes = [
    'i do', 'i am', 'i did', 'i can', 'i will', 'i have', 'i would', //
  ];

  static const List<String> _repeat = [
    'say that again', 'say it again', 'repeat', 'pardon', 'come again', //
    'didnt understand', 'dont understand', 'did not understand',
    'do not understand', 'didnt get that', 'didnt catch', 'speak slowly',
    'more slowly', 'slow down', 'what does that mean', 'what do you mean',
    'one more time', 'cant hear', 'what did you say',
  ];

  static const List<String> _unsure = [
    'dont know', 'do not know', 'no idea', 'not sure', 'i forgot', //
    'cant say',
  ];

  static const List<String> _askBack = [
    'what about you', 'how about you', 'and you', 'and yours', //
    'what about yours',
  ];
}
