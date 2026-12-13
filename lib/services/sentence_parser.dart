import 'dart:convert';

import 'package:enfr/models/practice_sentence.dart';

/// Reads `{"sentences": [{"en": ..., "fr": ...}]}`, skipping entries that lack
/// either language. Throws a [FormatException] if none are usable.
List<PracticeSentence> parseSentences(String raw) {
  final json = jsonDecode(raw);
  final items = json is Map ? json['sentences'] : null;
  final sentences = <PracticeSentence>[];
  if (items is List) {
    for (final item in items) {
      if (item is! Map) continue;
      final en = item['en'];
      final fr = item['fr'];
      if (en is! String || fr is! String) continue;
      if (en.trim().isEmpty || fr.trim().isEmpty) continue;
      sentences.add(PracticeSentence(en: en.trim(), fr: fr.trim()));
    }
  }
  if (sentences.isEmpty) {
    throw const FormatException('No sentences in the reply');
  }
  return sentences;
}
