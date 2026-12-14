import 'package:enfr/models/lesson.dart';
import 'package:flutter/material.dart';
import 'package:gpt_markdown/gpt_markdown.dart';

/// Pull-up sheet showing the whole of a lesson, to refresh the memory.
class LessonSheet extends StatelessWidget {
  final Lesson lesson;

  const LessonSheet({super.key, required this.lesson});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final textTheme = theme.textTheme;
    TextStyle? heading(TextStyle? style) =>
        style?.copyWith(fontWeight: FontWeight.bold);

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      minChildSize: 0.3,
      maxChildSize: 0.95,
      builder: (context, scrollController) => SingleChildScrollView(
        controller: scrollController,
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        // Smaller headings than the defaults, which suit a full page.
        child: GptMarkdownTheme(
          gptThemeData: GptMarkdownThemeData(
            brightness: theme.brightness,
            h1: heading(textTheme.titleLarge),
            h2: heading(textTheme.titleMedium),
            h3: heading(textTheme.titleSmall),
          ),
          child: SelectionArea(
            child: GptMarkdown(
              lesson.content,
              style: textTheme.bodyMedium,
              components: _fixItalic(MarkdownComponent.components),
              inlineComponents: _fixItalic(MarkdownComponent.inlineComponents),
            ),
          ),
        ),
      ),
    );
  }
}

List<MarkdownComponent> _fixItalic(List<MarkdownComponent> components) => [
      for (final c in components) c is ItalicMd ? _ItalicAroundBold() : c,
    ];

/// The package's italic ends at the first asterisk of any **bold** inside it,
/// which the lessons' examples are full of. This one steps over bold.
class _ItalicAroundBold extends ItalicMd {
  @override
  RegExp get exp => RegExp(
        r'(?<!\*)\*(?![\s*])((?:\*\*.+?\*\*|[^*])+?)(?<!\s)\*(?!\*)',
        dotAll: true,
      );
}
