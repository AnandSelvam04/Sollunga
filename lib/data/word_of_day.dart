import '../models/topic.dart';
import '../models/word_entry.dart';
import 'tamil.dart';
import 'word_bank.dart';

/// One useful word or phrase a day, the same for everyone on that day.
class WordOfDay {
  const WordOfDay._();

  /// Topics with words people use every day.
  static const Set<Topic> _topics = {
    Topic.everyday,
    Topic.phrases,
    Topic.daily,
    Topic.situations,
    Topic.food,
    Topic.travel,
    Topic.work,
    Topic.health,
    Topic.emotions,
    Topic.people,
    Topic.places,
    Topic.time,
    Topic.actions,
    Topic.idioms,
    Topic.phrasal,
  };

  static List<WordEntry> get _pool => [
        for (final w in WordBank.words)
          if (_topics.contains(w.topic) && Tamil.word(w.word) != null) w,
      ];

  /// The word for the calendar day of [day]. Days follow a fixed shuffle of
  /// the word list, so each day differs from the one before.
  static WordEntry? forDay(DateTime day) {
    final pool = _pool;
    if (pool.isEmpty) return null;
    final days = DateTime.utc(day.year, day.month, day.day)
        .difference(DateTime.utc(2024))
        .inDays;
    // 7919 is prime and doesn't divide the pool size, so the steps visit
    // every word before any repeats.
    var step = 7919 % pool.length;
    if (step == 0) step = 1;
    return pool[(days * step) % pool.length];
  }

  /// The example sentence with the word filled in.
  static String example(WordEntry w) => w.example.replaceAll('___', w.word);

  /// The reminder text for [day], with that day's word.
  static String reminderBody(DateTime day) {
    final w = forDay(day);
    if (w == null)
      return "Today's plan takes 5 minutes. Keep your streak going!";
    final tamil = Tamil.word(w.word);
    return 'Word of the day: ${w.word} = $tamil. '
        "Open Sollunga for today's plan.";
  }
}
