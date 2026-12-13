import 'package:enfr/models/practice_sentence.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const sentence = PracticeSentence(
    en: "As it's nice out, shall we eat outside?",
    fr: "Comme il fait beau, on mange dehors ?",
  );

  test('ignores case, punctuation and spacing', () {
    expect(sentence.matches('  comme il fait beau on mange  dehors'), isTrue);
  });

  test('accepts either apostrophe', () {
    const hungry = PracticeSentence(en: 'I am hungry', fr: "J'ai faim.");
    expect(hungry.matches('J’ai faim'), isTrue);
  });

  test('accents count', () {
    const summer = PracticeSentence(en: 'In summer', fr: 'En été');
    expect(summer.matches('En ete'), isFalse);
  });

  test('rejects different wording', () {
    expect(
        sentence.matches('Puisqu\'il fait beau, on mange dehors ?'), isFalse);
  });
}
