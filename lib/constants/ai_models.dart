// The models the app may use, all reached through OpenRouter. Settings can
// only choose from the lists in [AiModels]; nothing else is ever sent.

/// A chat model, with the settings the app always sends with it.
class TextModel {
  const TextModel({
    required this.id,
    required this.label,
    this.reasoningEffort,
  });

  /// The OpenRouter model id, e.g. `mistralai/mistral-small-2603`.
  final String id;

  /// The name shown in Settings.
  final String label;

  /// Sent as `reasoning.effort`, or null to leave the model's default.
  final String? reasoningEffort;
}

/// A voice offered in the Listen mode voice picker.
class Voice {
  const Voice(this.id, this.name);

  /// The provider's voice id, sent as `voice`.
  final String id;
  final String name;
}

/// A text-to-speech model and the voices it can speak with.
class SpeechModel {
  const SpeechModel({
    required this.id,
    required this.label,
    required this.voices,
  });

  /// The OpenRouter model id, e.g. `elevenlabs/eleven-multilingual-v2`.
  final String id;

  /// The name shown in Settings.
  final String label;

  /// The voices offered for this model. The first is the default.
  final List<Voice> voices;
}

abstract final class AiModels {
  static const mistralSmall4 = TextModel(
    id: 'mistralai/mistral-small-2603',
    label: 'Mistral Small 4',
    // Small 4 only takes none or high; none keeps replies quick.
    reasoningEffort: 'none',
  );

  /// Multilingual, so French text is pronounced as French. ElevenLabs voice
  /// library ids.
  static const elevenMultilingualV2 = SpeechModel(
    id: 'elevenlabs/eleven-multilingual-v2',
    label: 'ElevenLabs Multilingual v2',
    voices: [
      Voice('93nuHbke4dTER9x2pDwE', 'Adam'),
      Voice('GMiYOSKrjrtKjU1G8xyM', 'Kasandra'),
      Voice('KbgdAMqTSb5aaLUaXEm2', 'Antoine'),
      Voice('WW0JfNPk5DgcQdM0d6X6', 'Claudia'),
      Voice('UJCi4DDncuo0VJDSIegj', 'Amelie'),
      Voice('mVjOqyqTPfwlXPjV5sjX', 'Thierry'),
    ],
  );

  /// Chat models offered in Settings. The first is the default.
  static const textModels = [mistralSmall4];

  /// Speech models offered in Settings. The first is the default.
  static const speechModels = [elevenMultilingualV2];

  /// Sentence practice always uses this model, whatever Settings says: it
  /// relies on JSON mode and a quick reply.
  static const sentenceModel = mistralSmall4;

  /// The text model with [id], or the default if there is none.
  static TextModel textById(String? id) =>
      textModels.firstWhere((m) => m.id == id, orElse: () => textModels.first);

  /// The speech model with [id], or the default if there is none.
  static SpeechModel speechById(String? id) => speechModels.firstWhere(
    (m) => m.id == id,
    orElse: () => speechModels.first,
  );
}
