import 'package:enfr/constants/ai_models.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

class MissingApiKeyException implements Exception {
  const MissingApiKeyException();
}

/// The OpenRouter key and the model and voice choices made in Settings.
class AiSettingsService {
  static const _keyKey = 'openrouter_api_key';
  static const _textModelKey = 'text_model';
  static const _speechModelKey = 'speech_model';
  static const _voiceKey = 'voice';

  // Dev-only fallback, compiled in via `--dart-define-from-file=dev_keys.json`.
  // Empty in CI/production builds, which never pass the flag.
  static const _devKey = String.fromEnvironment('OPENROUTER_API_KEY');

  static FlutterSecureStorage _storage(String key) => FlutterSecureStorage(
    webOptions: WebOptions(dbName: 'enfr', publicKey: key),
  );

  static Future<String?> _read(String key) => _storage(key).read(key: key);
  static Future<void> _write(String key, String value) =>
      _storage(key).write(key: key, value: value);

  static Future<String?> loadKey() async {
    final stored = await _read(_keyKey);
    if (stored != null && stored.isNotEmpty) return stored;
    return _devKey.isEmpty ? null : _devKey;
  }

  /// The key, or throws [MissingApiKeyException] if there is none.
  static Future<String> requireKey() async {
    final key = await loadKey();
    if (key == null || key.isEmpty) throw const MissingApiKeyException();
    return key;
  }

  static Future<void> saveKey(String key) => _write(_keyKey, key);
  static Future<void> clearKey() => _storage(_keyKey).delete(key: _keyKey);

  static Future<TextModel> loadTextModel() async =>
      AiModels.textById(await _read(_textModelKey));
  static Future<void> saveTextModel(TextModel model) =>
      _write(_textModelKey, model.id);

  static Future<SpeechModel> loadSpeechModel() async =>
      AiModels.speechById(await _read(_speechModelKey));
  static Future<void> saveSpeechModel(SpeechModel model) =>
      _write(_speechModelKey, model.id);

  /// The saved voice if [model] offers it, otherwise the model's default.
  static Future<Voice> loadVoice(SpeechModel model) async {
    final saved = await _read(_voiceKey);
    return model.voices.firstWhere(
      (v) => v.id == saved,
      orElse: () => model.voices.first,
    );
  }

  static Future<void> saveVoice(Voice voice) => _write(_voiceKey, voice.id);
}
