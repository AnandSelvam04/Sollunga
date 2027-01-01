/// Why something is a slip, in English and Tamil, and the lesson on it.
class SlipNote {
  const SlipNote({
    required this.id,
    required this.title,
    required this.why,
    required this.tamil,
    required this.lessonId,
  });

  final String id;

  /// What to say, and what not to: "He doesn't, not he don't".
  final String title;
  final String why;
  final String tamil;

  /// The lesson that teaches it.
  final String lessonId;

  factory SlipNote.fromJson(Map<String, dynamic> json) => SlipNote(
        id: json['id'] as String,
        title: json['title'] as String,
        why: json['why'] as String,
        tamil: json['tamil'] as String,
        lessonId: json['lesson'] as String,
      );
}

/// What the mistake spotter found in something the learner said.
class SlipResult {
  const SlipResult({
    required this.said,
    required this.better,
    this.notes = const [],
  });

  /// What was heard.
  final String said;

  /// The same thing said right. Equal to [said] when nothing was found.
  final String better;

  /// One note for each kind of slip, in the order they were found.
  final List<SlipNote> notes;

  bool get hasSlips => notes.isNotEmpty;

  /// The most words [short] shows before it cuts.
  static const int shortWords = 18;

  /// [better], or just the part that changed when it is long, as it can be
  /// after a minute of talk.
  String get short {
    final a = said.split(' ');
    final b = better.split(' ');
    if (b.length <= shortWords) return better;
    bool same(String x, String y) => x.toLowerCase() == y.toLowerCase();
    var start = 0;
    while (start < a.length && start < b.length && same(a[start], b[start])) {
      start++;
    }
    var end = b.length;
    var endA = a.length;
    while (end > start && endA > start && same(a[endA - 1], b[end - 1])) {
      end--;
      endA--;
    }
    final from = start - 4 < 0 ? 0 : start - 4;
    final to = end + 4 > b.length ? b.length : end + 4;
    return [
      if (from > 0) '…',
      b.sublist(from, to).join(' '),
      if (to < b.length) '…',
    ].join(' ');
  }
}
