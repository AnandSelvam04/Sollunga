// The extra words and phrases for everyday conversation.
import 'package:flutter_test/flutter_test.dart';

import 'package:sollunga/data/tamil.dart';
import 'package:sollunga/data/word_bank.dart';

void main() {
  test('the everyday words are in the bank with Tamil meanings', () {
    expect(WordBank.words.length, greaterThanOrEqualTo(1470));
    const sample = [
      'electricity',
      'power cut',
      'voice note',
      'loose change',
      'traffic jam',
      'petrol bunk',
      'sore throat',
      'same to you',
      'action items',
      'share your screen',
      'please find attached',
      'kitchen',
      'homework',
      'elephant',
      'airport',
      'laptop',
    ];
    final words = WordBank.words.map((w) => w.word.toLowerCase()).toSet();
    for (final w in sample) {
      expect(words, contains(w));
      expect(Tamil.word(w), isNotNull, reason: w);
    }
  });
}
