import 'dart:io';
import 'dart:math';

import 'package:enfr/constants/topics.dart';
import 'package:enfr/models/lesson.dart';
import 'package:enfr/services/sentence_generator_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final template = File('assets/prompts/sentences.md').readAsStringSync();
  String build(Lesson lesson, int seed) => SentenceGeneratorService.buildPrompt(
      template, lesson,
      random: Random(seed));

  const lesson = Lesson(
      title: 'La cause', content: 'LESSON TEXT', expressions: ['car', 'comme']);

  test('fills every placeholder', () {
    final prompt = build(lesson, 1);

    expect(prompt, contains('LESSON TEXT'));
    expect(prompt, matches(RegExp(r'must use "(car|comme)"')));
    expect(kSentenceTopics.any((t) => prompt.contains('this topic: $t.')),
        isTrue);
    expect(prompt, isNot(matches(RegExp(r'\{[A-Z_]+\}'))));
  });

  test('asks for something different from one request to the next', () {
    final prompts = {for (var i = 0; i < 20; i++) build(lesson, i)};

    expect(prompts.length, greaterThan(10));
  });

  test('asks for no expression when the lesson lists none', () {
    final prompt = build(const Lesson(title: 't', content: 'c'), 1);

    expect(prompt, isNot(contains('must use')));
    expect(prompt, isNot(contains('{EXPRESSION_RULE}')));
  });

  test('every bundled lesson lists its expressions', () {
    for (final file in Directory('assets/lessons').listSync().cast<File>()) {
      final bundled = Lesson.fromMarkdown(file.readAsStringSync(),
          fileName: file.uri.pathSegments.last);

      expect(bundled.expressions, isNotEmpty, reason: file.path);
      expect(bundled.content, startsWith('# '), reason: file.path);
    }
  });
}
