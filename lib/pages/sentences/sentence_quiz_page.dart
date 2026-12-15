import 'package:enfr/data/lesson_repository.dart';
import 'package:enfr/models/lesson.dart';
import 'package:enfr/models/practice_sentence.dart';
import 'package:enfr/pages/sentences/lesson_picker_page.dart';
import 'package:enfr/pages/sentences/widgets/lesson_sheet.dart';
import 'package:enfr/pages/sentences/widgets/sentence_card.dart';
import 'package:enfr/services/ai_settings_service.dart'
    show MissingApiKeyException;
import 'package:enfr/services/sentence_generator_service.dart';
import 'package:enfr/widgets/question_switcher.dart';
import 'package:flutter/material.dart';

class SentenceQuizPage extends StatefulWidget {
  const SentenceQuizPage({super.key});

  @override
  State<SentenceQuizPage> createState() => _SentenceQuizPageState();
}

class _SentenceQuizPageState extends State<SentenceQuizPage> {
  List<Lesson> _lessons = const [];

  /// The lesson to practise; null until the lessons have loaded.
  Lesson? _lesson;

  /// Null before Start is pressed, while loading and after a failure.
  List<PracticeSentence>? _sentences;
  String? _error;
  bool _loading = false;
  int _index = 0;

  /// Counts requests, so that a reply for an abandoned one is ignored.
  int _request = 0;

  @override
  void initState() {
    super.initState();
    _loadLessons();
  }

  Future<void> _loadLessons() async {
    final lessons = await LessonRepository.loadAll();
    if (!mounted) return;
    setState(() {
      _lessons = lessons;
      _lesson = lessons.first;
    });
  }

  /// Fetches sentences for the selected lesson and starts on the first.
  Future<void> _start() async {
    final lesson = _lesson!;
    final request = ++_request;
    setState(() {
      _sentences = null;
      _error = null;
      _loading = true;
      _index = 0;
    });
    List<PracticeSentence>? sentences;
    String? error;
    try {
      sentences = await SentenceGeneratorService.generate(lesson);
    } on MissingApiKeyException {
      error = 'Add your OpenRouter API key in Settings first';
    } catch (e) {
      error = "Couldn't get sentences: $e";
    }
    if (!mounted || request != _request) return;
    setState(() {
      _sentences = sentences;
      _error = error;
      _loading = false;
    });
  }

  void _showLesson() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => LessonSheet(lesson: _lesson!),
    );
  }

  Future<void> _changeLesson() async {
    final picked = await Navigator.push<Lesson>(
      context,
      MaterialPageRoute(
        builder: (_) =>
            LessonPickerPage(lessons: _lessons, selected: _lesson!),
      ),
    );
    if (!mounted || picked == null || picked == _lesson) return;
    _request++;
    setState(() {
      _lesson = picked;
      _sentences = null;
      _error = null;
      _loading = false;
      _index = 0;
    });
  }

  @override
  Widget build(BuildContext context) {
    final lesson = _lesson;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sentences'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          // Counts as part of the answer box, so that tapping it leaves the
          // box focused and typing can carry on once the sheet is closed.
          TextFieldTapRegion(
            child: IconButton(
              icon: const Icon(Icons.help_outline),
              tooltip: 'Show lesson',
              onPressed: lesson == null ? null : _showLesson,
            ),
          ),
          IconButton(
            icon: const Icon(Icons.swap_horiz),
            tooltip: 'Change lesson',
            onPressed: lesson == null ? null : _changeLesson,
          ),
        ],
      ),
      body: lesson == null
          ? const Center(child: CircularProgressIndicator())
          : Column(
              children: [
                _lessonInfo(context, lesson),
                Expanded(
                  child: Center(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 480),
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(24),
                        child: _buildContent(context),
                      ),
                    ),
                  ),
                ),
              ],
            ),
    );
  }

  Widget _lessonInfo(BuildContext context, Lesson lesson) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 4),
      child: Row(
        children: [
          const Icon(Icons.menu_book, size: 14),
          const SizedBox(width: 4),
          Expanded(
            child: Text(
              lesson.title,
              style: theme.textTheme.bodySmall
                  ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildContent(BuildContext context) {
    if (_loading) return const CircularProgressIndicator();
    if (_error != null) return _buildError(context);
    final sentences = _sentences;
    if (sentences == null) return _buildStart(context);
    if (_index >= sentences.length) {
      return _buildFinished(context, sentences.length);
    }
    final sentence = sentences[_index];
    return QuestionSwitcher(
      child: SentenceCard(
        key: ValueKey(sentence),
        sentence: sentence,
        number: _index + 1,
        total: sentences.length,
        onAdvance: () => setState(() => _index++),
      ),
    );
  }

  Widget _buildStart(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: [
        Icon(Icons.translate,
            size: 64, color: Theme.of(context).colorScheme.primary),
        const Text(
          'Translate sentences from this lesson into French.',
          textAlign: TextAlign.center,
        ),
        FilledButton.icon(
          onPressed: _start,
          icon: const Icon(Icons.play_arrow),
          label: const Text('Start'),
        ),
      ],
    );
  }

  Widget _buildError(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      spacing: 16,
      children: [
        Text(
          _error!,
          style: TextStyle(color: Theme.of(context).colorScheme.error),
          textAlign: TextAlign.center,
        ),
        FilledButton(onPressed: _start, child: const Text('Try again')),
      ],
    );
  }

  Widget _buildFinished(BuildContext context, int total) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.check_circle, size: 64, color: theme.colorScheme.primary),
        const SizedBox(height: 16),
        Text(
          'Done — $total sentences',
          style: theme.textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 32),
        FilledButton(onPressed: _start, child: const Text('New sentences')),
        const SizedBox(height: 8),
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Back'),
        ),
      ],
    );
  }
}
