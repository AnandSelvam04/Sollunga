import 'dialogue.dart';

/// One chapter of the story: a conversation to listen to, with the new
/// words it uses and a Tamil summary.
class StoryChapter {
  const StoryChapter({
    required this.dialogue,
    required this.words,
    required this.tamil,
  });

  /// The conversation, played and checked like any listening practice.
  final Dialogue dialogue;

  /// New words and phrases, each with its Tamil meaning.
  final List<(String, String)> words;

  /// What happens in the chapter, in Tamil.
  final String tamil;

  String get id => dialogue.id;
  String get title => dialogue.title;

  factory StoryChapter.fromJson(Map<String, dynamic> json) => StoryChapter(
        dialogue: Dialogue.fromJson(json),
        words: [
          for (final w in json['words'] as List)
            ((w as List)[0] as String, w[1] as String),
        ],
        tamil: json['tamil'] as String,
      );
}
