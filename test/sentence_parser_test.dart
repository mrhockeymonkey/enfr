import 'package:enfr/services/sentence_parser.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('reads each sentence pair', () {
    final sentences = parseSentences(
        '{"sentences": [{"en": "I am hungry", "fr": "J\'ai faim"}, '
        '{"en": "I have a dog", "fr": " J\'ai un chien "}]}');

    expect(sentences.map((s) => s.en), ['I am hungry', 'I have a dog']);
    expect(sentences.map((s) => s.fr), ["J'ai faim", "J'ai un chien"]);
  });

  test('skips incomplete entries', () {
    final sentences = parseSentences('{"sentences": [{"en": "No French"}, '
        '{"en": "", "fr": "Vide"}, "text", {"en": "Yes", "fr": "Oui"}]}');

    expect(sentences.single.fr, 'Oui');
  });

  test('removes markdown emphasis', () {
    final sentences = parseSentences(
        '{"sentences": [{"fr": "Il pleut, **ainsi** je reste.", '
        '"en": "It rains, *so* I stay."}]}');

    expect(sentences.single.fr, 'Il pleut, ainsi je reste.');
    expect(sentences.single.en, 'It rains, so I stay.');
  });

  test('throws when the reply has no usable sentences', () {
    for (final raw in ['', 'not json', '[]', '{"sentences": []}', '{}']) {
      expect(() => parseSentences(raw), throwsFormatException, reason: raw);
    }
  });
}
