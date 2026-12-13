import 'package:enfr/models/lesson.dart';
import 'package:flutter/services.dart';

class LessonRepository {
  static const _folder = 'assets/lessons/';

  /// Every bundled lesson, ordered by title.
  static Future<List<Lesson>> loadAll() async {
    final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
    final paths = manifest
        .listAssets()
        .where((p) => p.startsWith(_folder) && p.endsWith('.md'));
    final lessons = [
      for (final path in paths)
        Lesson.fromMarkdown(
          await rootBundle.loadString(path),
          fileName: path.substring(_folder.length),
        ),
    ];
    return lessons..sort((a, b) => a.title.compareTo(b.title));
  }
}
