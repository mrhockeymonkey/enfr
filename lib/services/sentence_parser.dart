import 'dart:convert';

import 'package:enfr/models/practice_sentence.dart';

/// Reads `{"sentences": [{"en": ..., "fr": ...}]}`, skipping entries that lack
/// either language. Throws a [FormatException] if none are usable.
///
/// Asterisks are removed, as the model sometimes copies the lesson's bold.
List<PracticeSentence> parseSentences(String raw) {
  final json = jsonDecode(raw);
  final items = json is Map ? json['sentences'] : null;
  final sentences = <PracticeSentence>[];
  if (items is List) {
    for (final item in items) {
      if (item is! Map) continue;
      final en = _clean(item['en']);
      final fr = _clean(item['fr']);
      if (en == null || fr == null) continue;
      sentences.add(PracticeSentence(en: en, fr: fr));
    }
  }
  if (sentences.isEmpty) {
    throw const FormatException('No sentences in the reply');
  }
  return sentences;
}

/// The sentence without markdown emphasis, or null if there is none.
String? _clean(Object? value) {
  if (value is! String) return null;
  final text = value.replaceAll('*', '').trim();
  return text.isEmpty ? null : text;
}
