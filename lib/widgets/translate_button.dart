import 'package:enfr/services/google_translate_url.dart';
import 'package:enfr/services/text_share.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

/// A small icon button that sends [text] to Google Translate.
///
/// The Google Translate Android app ignores the text in a translate.google.com
/// link and just opens empty, so on browsers that support it this uses the
/// native share sheet instead (pick "Translate" and the text arrives filled
/// in). Elsewhere it falls back to opening translate.google.com in a new tab.
class TranslateButton extends StatelessWidget {
  const TranslateButton({
    super.key,
    required this.text,
    this.from = 'fr',
    this.to = 'en',
  });

  /// The text to translate.
  final String text;

  /// Source and target language codes, used by the web fallback.
  final String from;
  final String to;

  Future<void> _translate() async {
    if (await shareText(text)) return;
    await launchUrl(
      googleTranslateUrl(text, from: from, to: to),
      webOnlyWindowName: '_blank',
    );
  }

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: 'Share to translate',
      icon: const Icon(Icons.share),
      iconSize: 18,
      visualDensity: VisualDensity.compact,
      onPressed: _translate,
    );
  }
}
