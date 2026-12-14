import 'package:enfr/models/lesson.dart';
import 'package:enfr/services/lesson_search.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Lesson.fromMarkdown', () {
    test('takes its title from the first top-level heading', () {
      final lesson = Lesson.fromMarkdown(
          '## Not this\n# La cause \n# Nor this',
          fileName: 'cause.md');

      expect(lesson.title, 'La cause');
    });

    test('falls back to the file name', () {
      final lesson =
          Lesson.fromMarkdown('No heading', fileName: 'cause.md');

      expect(lesson.title, 'cause');
    });
  });

  group('searchLessons', () {
    const lessons = [
      Lesson(title: "L'expression de la cause", content: ''),
      Lesson(title: "L'expression de la conséquence", content: ''),
    ];
    List<String> titles(String query) =>
        [for (final l in searchLessons(lessons, query)) l.title];

    test('ignores case and accents', () {
      expect(titles('CONSEQ'), ["L'expression de la conséquence"]);
    });

    test('returns everything for an empty query', () {
      expect(titles('  '), hasLength(2));
    });

    test('can match nothing', () {
      expect(titles('subjonctif'), isEmpty);
    });
  });
}
