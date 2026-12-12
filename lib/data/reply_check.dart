import '../models/sentence_pattern.dart';
import 'speech_check.dart';

/// Judges the learner's own sentences in pattern practice and quick replies.
class ReplyCheck {
  const ReplyCheck._();

  /// Words besides the pattern's fixed words that make a real sentence.
  static const int patternExtraWords = 2;

  /// Whether [heard] is a sentence that uses [pattern]'s fixed words.
  static bool usesPattern(SentencePattern pattern, String heard) =>
      pattern.keys.any((k) =>
          SpeechCheck.usesItem(k, heard, minExtraWords: patternExtraWords));

  /// Seconds the learner has to start answering in quick replies.
  static const int replySeconds = 8;

  /// Words needed for a full answer rather than a bare "yes".
  static const int minReplyWords = 3;

  /// Whether [heard] is a full answer, not just one or two words.
  static bool isFullReply(String heard) =>
      SpeechCheck.words(heard).length >= minReplyWords;
}
