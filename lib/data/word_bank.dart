import '../models/word_entry.dart';

/// The offline vocabulary used to generate every question. Words are grouped
/// loosely by difficulty (1 easy → 3 hard) so levels can scale up.
///
/// Kept as plain Dart so the app works fully offline with zero setup.
class WordBank {
  const WordBank._();

  static const List<WordEntry> words = [
    // ---- Difficulty 1 (everyday words) ------------------------------------
    WordEntry(
      word: 'brave',
      meaning: 'ready to face danger or pain without fear',
      synonyms: ['bold', 'courageous', 'fearless'],
      example: 'The ___ firefighter ran into the burning house.',
      difficulty: 1,
    ),
    WordEntry(
      word: 'happy',
      meaning: 'feeling or showing pleasure and joy',
      synonyms: ['glad', 'cheerful', 'joyful'],
      example: 'She was ___ to see her old friends again.',
      difficulty: 1,
    ),
    WordEntry(
      word: 'quick',
      meaning: 'moving or happening fast',
      synonyms: ['fast', 'rapid', 'swift'],
      example: 'He gave a ___ answer before the bell rang.',
      difficulty: 1,
    ),
    WordEntry(
      word: 'tiny',
      meaning: 'extremely small',
      synonyms: ['small', 'little', 'miniature'],
      example: 'A ___ ant carried the huge crumb away.',
      difficulty: 1,
    ),
    WordEntry(
      word: 'bright',
      meaning: 'giving out a lot of light',
      synonyms: ['shiny', 'radiant', 'luminous'],
      example: 'The ___ sun made us squint at the beach.',
      difficulty: 1,
    ),
    WordEntry(
      word: 'kind',
      meaning: 'gentle, caring and friendly to others',
      synonyms: ['gentle', 'caring', 'considerate'],
      example: 'It was ___ of you to help the lost puppy.',
      difficulty: 1,
    ),
    WordEntry(
      word: 'calm',
      meaning: 'peaceful and not worried or excited',
      synonyms: ['peaceful', 'serene', 'relaxed'],
      example: 'Take a deep breath and stay ___.',
      difficulty: 1,
    ),
    WordEntry(
      word: 'clever',
      meaning: 'quick to understand and learn',
      synonyms: ['smart', 'bright', 'sharp'],
      example: 'The ___ fox found a way out of the trap.',
      difficulty: 1,
    ),

    // ---- Difficulty 2 (school / intermediate) -----------------------------
    WordEntry(
      word: 'ancient',
      meaning: 'belonging to the very distant past',
      synonyms: ['old', 'antique', 'aged'],
      example: 'We explored the ruins of an ___ temple.',
      difficulty: 2,
    ),
    WordEntry(
      word: 'curious',
      meaning: 'eager to know or learn something',
      synonyms: ['inquisitive', 'interested', 'nosy'],
      example: 'The ___ child asked a hundred questions.',
      difficulty: 2,
    ),
    WordEntry(
      word: 'generous',
      meaning: 'willing to give more than is expected',
      synonyms: ['giving', 'charitable', 'kind'],
      example: 'A ___ donor paid for the whole library.',
      difficulty: 2,
    ),
    WordEntry(
      word: 'fragile',
      meaning: 'easily broken or damaged',
      synonyms: ['delicate', 'brittle', 'breakable'],
      example: 'Handle the ___ glass vase with care.',
      difficulty: 2,
    ),
    WordEntry(
      word: 'enormous',
      meaning: 'very large in size or amount',
      synonyms: ['huge', 'gigantic', 'massive'],
      example: 'An ___ whale glided past the boat.',
      difficulty: 2,
    ),
    WordEntry(
      word: 'silent',
      meaning: 'making no sound at all',
      synonyms: ['quiet', 'noiseless', 'still'],
      example: 'The library was completely ___.',
      difficulty: 2,
    ),
    WordEntry(
      word: 'honest',
      meaning: 'truthful and free from deceit',
      synonyms: ['truthful', 'sincere', 'genuine'],
      example: 'An ___ answer is always the best choice.',
      difficulty: 2,
    ),
    WordEntry(
      word: 'gloomy',
      meaning: 'dark, sad or without hope',
      synonyms: ['dark', 'dismal', 'dreary'],
      example: 'The sky turned ___ before the storm.',
      difficulty: 2,
    ),

    // ---- Difficulty 3 (advanced) ------------------------------------------
    WordEntry(
      word: 'diligent',
      meaning: 'showing careful and steady effort',
      synonyms: ['hardworking', 'industrious', 'persistent'],
      example: 'Her ___ study paid off with top marks.',
      difficulty: 3,
    ),
    WordEntry(
      word: 'reluctant',
      meaning: 'unwilling and hesitant to do something',
      synonyms: ['unwilling', 'hesitant', 'grudging'],
      example: 'He was ___ to leave the warm bed.',
      difficulty: 3,
    ),
    WordEntry(
      word: 'abundant',
      meaning: 'existing in large quantities; plentiful',
      synonyms: ['plentiful', 'ample', 'copious'],
      example: 'Fresh fruit was ___ at the market.',
      difficulty: 3,
    ),
    WordEntry(
      word: 'inevitable',
      meaning: 'certain to happen and impossible to avoid',
      synonyms: ['unavoidable', 'certain', 'destined'],
      example: 'With no practice, defeat felt ___.',
      difficulty: 3,
    ),
    WordEntry(
      word: 'meticulous',
      meaning: 'very careful about small details',
      synonyms: ['thorough', 'precise', 'careful'],
      example: 'The artist was ___ about every brushstroke.',
      difficulty: 3,
    ),
    WordEntry(
      word: 'resilient',
      meaning: 'able to recover quickly from difficulty',
      synonyms: ['tough', 'strong', 'adaptable'],
      example: 'A ___ team bounced back after the loss.',
      difficulty: 3,
    ),
    WordEntry(
      word: 'eloquent',
      meaning: 'fluent and persuasive in speaking',
      synonyms: ['articulate', 'expressive', 'fluent'],
      example: 'Her ___ speech moved the whole crowd.',
      difficulty: 3,
    ),
    WordEntry(
      word: 'transparent',
      meaning: 'clear enough to see through; easy to understand',
      synonyms: ['clear', 'see-through', 'obvious'],
      example: 'The water was so ___ we saw the fish.',
      difficulty: 3,
    ),
  ];

  /// Every distinct meaning, used as decoy options in the meaning game.
  static List<String> get allMeanings =>
      words.map((w) => w.meaning).toList(growable: false);
}
