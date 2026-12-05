import 'package:flutter/material.dart';
import 'package:url_launcher/link.dart';

/// Builds a Google Translate link that opens with [text] already filled in.
Uri googleTranslateUrl(
  String text, {
  String from = 'fr',
  String to = 'en',
}) =>
    Uri.https('translate.google.com', '/', {
      'sl': from,
      'tl': to,
      'text': text,
      'op': 'translate',
    });

/// A small icon button that opens [text] in Google Translate.
///
/// It is a real link (an `<a>` on web) rather than a `launchUrl` call, so a
/// tap on Android can hand off to the Google Translate app if it is installed
/// and otherwise opens translate.google.com in a new tab.
class TranslateButton extends StatelessWidget {
  const TranslateButton({
    super.key,
    required this.text,
    this.from = 'fr',
    this.to = 'en',
  });

  /// The text to translate.
  final String text;

  /// Source and target language codes.
  final String from;
  final String to;

  @override
  Widget build(BuildContext context) {
    return Link(
      uri: googleTranslateUrl(text, from: from, to: to),
      target: LinkTarget.blank,
      builder: (context, followLink) => IconButton(
        tooltip: 'Translate with Google Translate',
        icon: const Icon(Icons.translate),
        iconSize: 18,
        visualDensity: VisualDensity.compact,
        onPressed: followLink,
      ),
    );
  }
}
