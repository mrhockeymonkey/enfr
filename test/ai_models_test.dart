import 'package:enfr/constants/ai_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('every list has a default and unique ids', () {
    expect(AiModels.textModels, isNotEmpty);
    expect(AiModels.speechModels, isNotEmpty);
    final textIds = AiModels.textModels.map((m) => m.id);
    final speechIds = AiModels.speechModels.map((m) => m.id);
    expect(textIds.toSet(), hasLength(textIds.length));
    expect(speechIds.toSet(), hasLength(speechIds.length));
  });

  test('every speech model has voices with unique ids', () {
    for (final model in AiModels.speechModels) {
      final ids = model.voices.map((v) => v.id);
      expect(ids, isNotEmpty, reason: model.id);
      expect(ids.toSet(), hasLength(ids.length), reason: model.id);
    }
  });

  test('lookups find a model by id and fall back to the default', () {
    final text = AiModels.textModels.last;
    final speech = AiModels.speechModels.last;
    expect(AiModels.textById(text.id), same(text));
    expect(AiModels.speechById(speech.id), same(speech));
    expect(AiModels.textById('gone/model'), same(AiModels.textModels.first));
    expect(AiModels.textById(null), same(AiModels.textModels.first));
    expect(
      AiModels.speechById('gone/model'),
      same(AiModels.speechModels.first),
    );
  });

  test('the sentence model is in the catalog', () {
    expect(AiModels.textModels, contains(AiModels.sentenceModel));
  });
}
