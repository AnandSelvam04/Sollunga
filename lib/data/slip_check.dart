// The rules themselves are in assets/data/slip_rules.json.
import '../models/slip.dart';

/// Spots common slips in what the learner says, like "he don't" or "discuss
/// about", and gives the sentence said right.
///
/// It only knows the slips it has a rule for, and each rule is written to
/// stay quiet when a sentence could be right, because being told off for
/// good English is worse than a slip that goes unnoticed. The phone writes
/// speech without commas or full stops, so the rules can't rely on them.
class SlipCheck {
  const SlipCheck._();

  static List<SlipNote> _notes = const [];
  static List<_Rule> _rules = const [];

  /// Every kind of slip it can spot.
  static List<SlipNote> get notes => _notes;

  static int get ruleCount => _rules.length;

  /// Replaces the rules with what is in [json], from
  /// `assets/data/slip_rules.json`:
  ///
  /// - `maps`: wrong and right forms, like `went` to `go`.
  /// - `lists`: pieces of pattern used in many rules. `{name}` in a rule
  ///   stands for the list, and `{map:name}` for every word in a map.
  /// - `notes`: why each kind of slip is wrong, in English and Tamil.
  /// - `rules`: what to `find` and how to `fix` it. In `fix`, `$1` is the
  ///   first group found and `{1:name}` is that group looked up in a map.
  static void load(Map<String, dynamic> json) {
    final maps = {
      for (final e in (json['maps'] as Map<String, dynamic>).entries)
        e.key: {
          for (final w in (e.value as Map<String, dynamic>).entries)
            w.key: w.value as String,
        },
    };
    final lists = {
      for (final e in (json['lists'] as Map<String, dynamic>).entries)
        e.key: e.value as String,
    };
    _notes = List.unmodifiable([
      for (final n in json['notes'] as List)
        SlipNote.fromJson(n as Map<String, dynamic>),
    ]);
    final byId = {for (final n in _notes) n.id: n};
    _rules = List.unmodifiable([
      for (final r in (json['rules'] as List).cast<Map<String, dynamic>>())
        _Rule(
          note: byId[r['note'] as String]!,
          find: RegExp(_expand(r['find'] as String, maps, lists),
              caseSensitive: false),
          fix: r['fix'] as String,
          maps: maps,
          capital: (r['capital'] as num?)?.toInt(),
        ),
    ]);
  }

  static final RegExp _piece = RegExp(r'\{(map:)?([a-z]+)\}');

  static String _expand(String find, Map<String, Map<String, String>> maps,
      Map<String, String> lists) {
    var out = find;
    // Lists can use other lists, so go round until none is left.
    while (_piece.hasMatch(out)) {
      out = out.replaceAllMapped(_piece, (m) {
        final name = m[2]!;
        if (m[1] == null) return lists[name]!;
        final words = maps[name]!.keys.toList()
          ..sort((a, b) => b.length.compareTo(a.length));
        return '(?:${words.join('|')})';
      });
    }
    return out;
  }

  /// Short forms typed without their apostrophe.
  static const Map<String, String> _short = {
    'dont': "don't",
    'doesnt': "doesn't",
    'didnt': "didn't",
    'cant': "can't",
    'wont': "won't",
    'isnt': "isn't",
    'havent': "haven't",
    'hasnt': "hasn't",
    'im': "I'm",
    'ive': "I've",
  };
  static final RegExp _shortForm =
      RegExp('\\b(?:${_short.keys.join('|')})\\b', caseSensitive: false);

  static String _tidy(String text) => text
      .replaceAll(RegExp('[’‘`]'), "'")
      .replaceAllMapped(_shortForm, (m) => _short[m[0]!.toLowerCase()]!)
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();

  /// Looks for slips in [heard].
  static SlipResult check(String heard) {
    final text = _tidy(heard);
    final found = <SlipNote>[];
    final sentences = [
      for (final m in RegExp(r'[^.?!]+[.?!]*\s*').allMatches(text))
        _fix(m[0]!.trimRight(), found),
    ];
    return SlipResult(
      said: text,
      better: found.isEmpty ? text : sentences.join(' '),
      notes: List.unmodifiable(found),
    );
  }

  /// Every answer in [heard] that has a slip, leaving out repeats.
  static List<SlipResult> checkAll(Iterable<String> heard) {
    final seen = <String>{};
    return [
      for (final text in heard)
        if (check(text) case final r when r.hasSlips && seen.add(r.better)) r,
    ];
  }

  /// [sentence] said right. Adds the kinds of slip it had to [found].
  static String _fix(String sentence, List<SlipNote> found) {
    var text = sentence;
    var changed = false;
    for (final rule in _rules) {
      // A slip can be made more than once, but never go round for ever.
      for (var i = 0; i < 3; i++) {
        final next = rule.apply(text);
        if (next == null || next == text) break;
        text = next;
        changed = true;
        if (!found.contains(rule.note)) found.add(rule.note);
      }
    }
    return changed ? _capitals(text) : sentence;
  }

  static String _capitals(String text) => text
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim()
      .replaceAll(RegExp(r"\bi\b(?=\s|'|$|[.?!,])"), 'I')
      .replaceFirstMapped(
          RegExp('^[^A-Za-z]*[a-z]'), (m) => m[0]!.toUpperCase());
}

class _Rule {
  const _Rule({
    required this.note,
    required this.find,
    required this.fix,
    required this.maps,
    this.capital,
  });

  final SlipNote note;
  final RegExp find;
  final String fix;
  final Map<String, Map<String, String>> maps;

  /// A group that must start with a capital letter, because it is a name.
  final int? capital;

  static final RegExp _slot = RegExp(r'\$(\d)|\{(\d):([a-z]+)\}');

  /// [text] with the first slip put right, or null when there is none.
  String? apply(String text) {
    final m = find.firstMatch(text);
    if (m == null) return null;
    final name = capital;
    if (name != null && !RegExp('^[A-Z]').hasMatch(m[name] ?? '')) return null;
    final right = fix.replaceAllMapped(_slot, (s) {
      if (s[1] != null) return m[int.parse(s[1]!)] ?? '';
      final word = (m[int.parse(s[2]!)] ?? '').toLowerCase();
      return maps[s[3]!]![word]!;
    });
    return text.replaceRange(m.start, m.end, right);
  }
}
