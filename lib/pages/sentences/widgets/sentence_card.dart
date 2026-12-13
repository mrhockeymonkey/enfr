import 'package:enfr/models/practice_sentence.dart';
import 'package:flutter/material.dart';

// TODO: the first sentence is nearly always "He stayed home because he was
// tired". Every request to Mistral is identical, temperature is low (0.3), and
// the replies follow the lesson's order, which starts with "parce que".
// Possible fix, in sentence_generator_service.dart: add something random to
// each request, such as a topic (travel, work, food).

/// One English sentence and a box to type its French into.
class SentenceCard extends StatefulWidget {
  final PracticeSentence sentence;
  final int number;
  final int total;
  final VoidCallback onAdvance;

  const SentenceCard({
    super.key,
    required this.sentence,
    required this.number,
    required this.total,
    required this.onAdvance,
  });

  @override
  State<SentenceCard> createState() => _SentenceCardState();
}

class _SentenceCardState extends State<SentenceCard> {
  final _controller = TextEditingController();
  final _focusNode = FocusNode();

  /// Null until the answer is showing, then whether the typed one matched it.
  /// Fixed at that point, so later edits to the field don't change the verdict.
  bool? _correct;

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _submit(String value) {
    if (_correct != null) {
      widget.onAdvance();
    } else if (value.trim().isNotEmpty) {
      _reveal();
    } else {
      _focusNode.requestFocus();
    }
  }

  void _reveal() {
    setState(() => _correct = widget.sentence.matches(_controller.text));
    // Submitting drops focus; keep it so that Enter moves on.
    _focusNode.requestFocus();
  }

  void _retry() {
    setState(() => _correct = null);
    _controller.selection = TextSelection(
      baseOffset: 0,
      extentOffset: _controller.text.length,
    );
    _focusNode.requestFocus();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          'Question ${widget.number} of ${widget.total}',
          style: theme.textTheme.bodySmall
              ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
        const SizedBox(height: 16),
        Text(
          widget.sentence.en,
          style: theme.textTheme.headlineSmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: 24),
        TextField(
          controller: _controller,
          focusNode: _focusNode,
          autofocus: true,
          autocorrect: false,
          enableSuggestions: false,
          // Wraps long answers, while Enter still submits.
          keyboardType: TextInputType.text,
          textInputAction: TextInputAction.done,
          minLines: 1,
          maxLines: 4,
          decoration: const InputDecoration(
            hintText: 'En français…',
            border: OutlineInputBorder(),
          ),
          onSubmitted: _submit,
        ),
        const SizedBox(height: 16),
        if (_correct case final correct?)
          ..._buildResult(theme, correct)
        else
          TextButton(onPressed: _reveal, child: const Text('Reveal')),
      ],
    );
  }

  List<Widget> _buildResult(ThemeData theme, bool correct) {
    final next = FilledButton(
      onPressed: widget.onAdvance,
      child: const Text('Next'),
    );
    return [
      Text(
        correct ? 'Correct' : 'Suggested answer',
        style: theme.textTheme.labelLarge
            ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
      ),
      const SizedBox(height: 4),
      Text(
        widget.sentence.fr,
        style: theme.textTheme.titleLarge?.copyWith(
          color: Colors.green.shade800,
          fontWeight: FontWeight.bold,
        ),
        textAlign: TextAlign.center,
      ),
      const SizedBox(height: 16),
      if (correct)
        next
      else
        Row(
          mainAxisSize: MainAxisSize.min,
          spacing: 12,
          children: [
            TextButton(onPressed: _retry, child: const Text('Retry')),
            next,
          ],
        ),
    ];
  }
}
