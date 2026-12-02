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

  /// Low reasoning effort for Mistral Large 4, which otherwise thinks at high.
  /// Null (nothing sent) for other models, as not all of them accept `low`.
  static ReasoningEffort? reasoningEffortFor(String model) =>
      model == 'mistral-large-latest' || model.startsWith('mistral-large-4')
          ? ReasoningEffort.low
          : null;
}
