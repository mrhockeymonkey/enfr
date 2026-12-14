import 'package:enfr/models/lesson.dart';
import 'package:enfr/services/verb_search.dart';

/// Lessons whose title contains [query], ignoring case and accents. An empty
/// query returns [lessons] unchanged.
List<Lesson> searchLessons(List<Lesson> lessons, String query) {
  final q = foldForSearch(query.trim());
  if (q.isEmpty) return lessons;
  return [
    for (final lesson in lessons)
      if (foldForSearch(lesson.title).contains(q)) lesson
  ];
}
