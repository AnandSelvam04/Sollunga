// The topics themselves are in assets/data/talk_topics.json.
import '../models/talk_topic.dart';

/// Topics to talk about for one minute, from beginner to advanced.
class TalkTopics {
  const TalkTopics._();

  static List<TalkTopic> _all = const [];

  /// Every topic, from beginner to advanced.
  static List<TalkTopic> get all => _all;

  /// Replaces the list with the topics in [json], from
  /// `assets/data/talk_topics.json`.
  static void load(List<dynamic> json) {
    _all = List.unmodifiable([
      for (final x in json) TalkTopic.fromJson(x as Map<String, dynamic>),
    ]);
  }
}
