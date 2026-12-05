import 'package:enfr/services/google_translate_url.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('googleTranslateUrl fills in languages and encodes the text', () {
    final url = googleTranslateUrl("Je m'appelle Léa & toi ?");
    expect(url.host, 'translate.google.com');
    expect(url.queryParameters, {
      'sl': 'fr',
      'tl': 'en',
      'text': "Je m'appelle Léa & toi ?",
      'op': 'translate',
    });
  });

  test('googleTranslateUrl honours custom languages', () {
    final url = googleTranslateUrl('hello', from: 'en', to: 'fr');
    expect(url.queryParameters['sl'], 'en');
    expect(url.queryParameters['tl'], 'fr');
  });
}
