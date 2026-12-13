// The sentence patterns themselves are in assets/data/sentence_patterns.json.
import '../models/sentence_pattern.dart';

/// Ready-made sentence starts, grouped by what they help you say.
class SentencePatterns {
  const SentencePatterns._();

  static List<String> _groups = const [];

  /// The groups, in the order they are shown.
  static List<String> get groups => _groups;

  static List<SentencePattern> _all = const [];

  /// Every pattern, in order.
  static List<SentencePattern> get all => _all;

  /// Replaces the groups and patterns with those in [json], from
  /// `assets/data/sentence_patterns.json`.
  static void load(Map<String, dynamic> json) {
    _groups = List.unmodifiable(
        [for (final g in json['groups'] as List) g as String]);
    _all = List.unmodifiable([
      for (final p in json['patterns'] as List)
        SentencePattern.fromJson(p as Map<String, dynamic>),
    ]);
  }

  /// The patterns in [group], in order.
  static List<SentencePattern> inGroup(String group) =>
      all.where((p) => p.group == group).toList();
}
