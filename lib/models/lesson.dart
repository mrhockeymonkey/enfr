/// A grammar lesson that practice sentences are generated from.
class Lesson {
  final String title;

  /// The markdown, without its front matter.
  final String content;

  /// The expressions the lesson teaches, from its front matter.
  final List<String> expressions;

  const Lesson({
    required this.title,
    required this.content,
    this.expressions = const [],
  });

  /// Titled by the first `# ` heading, or [fileName] without its extension if
  /// there is none. The file may start with front matter listing expressions:
  ///
  ///     ---
  ///     expressions: parce que, comme, puisque
  ///     ---
  factory Lesson.fromMarkdown(String source, {required String fileName}) {
    final frontMatter =
        RegExp(r'^---\r?\n(.*?)\r?\n---\r?\n\s*', dotAll: true)
            .firstMatch(source);
    final content =
        frontMatter == null ? source : source.substring(frontMatter.end);
    final list = RegExp(r'^expressions:(.*)$', multiLine: true)
        .firstMatch(frontMatter?.group(1) ?? '')
        ?.group(1);
    final heading =
        RegExp(r'^# +(.+)$', multiLine: true).firstMatch(content)?.group(1);
    return Lesson(
      title: heading?.trim() ?? fileName.replaceAll(RegExp(r'\.md$'), ''),
      content: content,
      expressions: [
        for (final e in list?.split(',') ?? const <String>[])
          if (e.trim().isNotEmpty) e.trim()
      ],
    );
  }
}
