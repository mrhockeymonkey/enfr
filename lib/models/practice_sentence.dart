/// A sentence to translate into French.
class PracticeSentence {
  final String en;

  /// The model's translation. Other translations may be just as good.
  final String fr;

  const PracticeSentence({required this.en, required this.fr});

  /// Whether [input] is [fr], ignoring case, punctuation, apostrophe style and
  /// spacing. Accents and hyphens count.
  bool matches(String input) => _normalise(input) == _normalise(fr);

  static String _normalise(String s) => s
      .toLowerCase()
      .replaceAll('’', "'")
      .replaceAll(RegExp(r'[.,;:!?…«»"“”]'), ' ')
      .replaceAll(RegExp(r'\s+'), ' ')
      .trim();
}
