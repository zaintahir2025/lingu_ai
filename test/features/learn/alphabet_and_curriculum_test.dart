import 'package:flutter_test/flutter_test.dart';
import 'package:lingu_ai/core/providers/target_language_provider.dart';
import 'package:lingu_ai/features/learn/data/alphabet_data.dart';
import 'package:lingu_ai/features/learn/data/language_curriculum.dart';

void main() {
  group('Top 5 languages & from-scratch alphabet curriculum', () {
    const expectedCodes = ['en', 'es', 'fr', 'ja', 'de'];

    test('TargetLanguages contains exactly the top 5 most learned languages', () {
      expect(TargetLanguages.languages.keys.toList(), expectedCodes);
    });

    for (final code in expectedCodes) {
      test('Language $code has alphabet letters and vocabulary lessons', () {
        final script = AlphabetData.forLanguage(code);
        expect(script.letters.length, greaterThanOrEqualTo(26));
        for (final letter in script.letters) {
          expect(letter.character.isNotEmpty, isTrue);
          expect(letter.phonetic.isNotEmpty, isTrue);
          expect(letter.exampleWord.isNotEmpty, isTrue);
        }

        final vocab = LanguageCurriculum.forLanguage(code);
        expect(vocab.length, greaterThanOrEqualTo(30));
      });
    }
  });
}
