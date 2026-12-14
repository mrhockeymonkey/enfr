import 'dart:io';

import 'package:enfr/models/lesson.dart';
import 'package:enfr/pages/sentences/widgets/lesson_sheet.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final files = Directory('assets/lessons')
      .listSync()
      .whereType<File>()
      .where((f) => f.path.endsWith('.md'));

  for (final file in files) {
    testWidgets('${file.path} renders without stray asterisks', (tester) async {
      final lesson = Lesson.fromMarkdown(file.readAsStringSync(),
          fileName: file.uri.pathSegments.last);
      await tester.pumpWidget(
          MaterialApp(home: Scaffold(body: LessonSheet(lesson: lesson))));

      final text = tester
          .widgetList<RichText>(find.byType(RichText))
          .map((w) => w.text.toPlainText())
          .join('\n');

      expect(text, contains(lesson.title));
      expect(RegExp(r'.{0,30}\*.{0,30}').allMatches(text).map((m) => m[0]),
          isEmpty);
    });
  }
}
