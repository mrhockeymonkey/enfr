import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// A small icon button that copies [text] to the clipboard.
class CopyTextButton extends StatelessWidget {
  const CopyTextButton({super.key, required this.text});

  /// The text to copy.
  final String text;

  Future<void> _copy(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    await Clipboard.setData(ClipboardData(text: text));
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(const SnackBar(
        content: Text('Copied'),
        duration: Duration(seconds: 1),
      ));
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Copy text',
      icon: const Icon(Icons.copy),
      iconSize: 18,
      visualDensity: VisualDensity.compact,
      onPressed: () => _copy(context),
    );
  }
}
