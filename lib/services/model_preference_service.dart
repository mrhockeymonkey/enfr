import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:mistralai_dart/mistralai_dart.dart';

class ModelPreferenceService {
  static const _key = 'mistral_model';
  static const defaultModel = 'mistral-large-latest';
  static const _storage = FlutterSecureStorage(
    webOptions: WebOptions(dbName: 'enfr', publicKey: _key),
  );

  static Future<String> loadModel() async =>
      await _storage.read(key: _key) ?? defaultModel;
  static Future<void> saveModel(String model) =>
      _storage.write(key: _key, value: model);

  static const _effortKey = 'mistral_reasoning_effort';

  /// Reasoning efforts offered in Settings. Not every model accepts every
  /// value (e.g. Small 4 takes `none`/`high`), so the API may reject a
  /// mismatch.
  static const selectableEfforts = [
    ReasoningEffort.none,
    ReasoningEffort.low,
    ReasoningEffort.medium,
    ReasoningEffort.high,
  ];

  /// The effort chosen in Settings, or null for "Auto".
  static Future<ReasoningEffort?> loadReasoningEffort() async {
    final stored = await _storage.read(key: _effortKey);
    for (final effort in selectableEfforts) {
      if (effort.value == stored) return effort;
    }
    return null;
  }

  static Future<void> saveReasoningEffort(ReasoningEffort? effort) =>
      effort == null
          ? _storage.delete(key: _effortKey)
          : _storage.write(key: _effortKey, value: effort.value);

  /// The effort to send for [model]: the Settings choice if there is one,
  /// otherwise `low` for Mistral Large 4 (which thinks at high by default) and
  /// null (nothing sent) for other models, as not all of them accept `low`.
  static Future<ReasoningEffort?> reasoningEffortFor(String model) async {
    final chosen = await loadReasoningEffort();
    if (chosen != null) return chosen;
    return model == 'mistral-large-latest' ||
            model.startsWith('mistral-large-4')
        ? ReasoningEffort.low
        : null;
  }
}
