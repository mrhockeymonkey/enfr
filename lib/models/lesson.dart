/// A grammar lesson that practice sentences are generated from.
class Lesson {
  final String title;

  /// The whole markdown file.
  final String content;

  const Lesson({required this.title, required this.content});

  /// Titled by the first `# ` heading, or [fileName] without its extension if
  /// there is none.
  factory Lesson.fromMarkdown(String content, {required String fileName}) {
    final heading =
        RegExp(r'^# +(.+)$', multiLine: true).firstMatch(content)?.group(1);
    return Lesson(
      title: heading?.trim() ?? fileName.replaceAll(RegExp(r'\.md$'), ''),
      content: content,
    );
  }
}
