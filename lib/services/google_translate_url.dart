/// Builds a Google Translate web URL that opens with [text] already filled in.
Uri googleTranslateUrl(
  String text, {
  String from = 'fr',
  String to = 'en',
}) =>
    Uri.https('translate.google.com', '/', {
      'sl': from,
      'tl': to,
      'text': text,
      'op': 'translate',
    });
