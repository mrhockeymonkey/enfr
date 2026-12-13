import 'package:enfr/constants/prompts.dart';
import 'package:enfr/data/prompt_repository.dart';
import 'package:enfr/models/lesson.dart';
import 'package:enfr/models/practice_sentence.dart';
import 'package:enfr/services/api_key_service.dart';
import 'package:enfr/services/correction_service.dart'
    show MissingApiKeyException;
import 'package:enfr/services/sentence_parser.dart';
import 'package:mistralai_dart/mistralai_dart.dart';

class SentenceGeneratorService {
  /// Fixed, so the model chosen in Settings does not apply here.
  static const _model = 'mistral-small-2603';

  static Future<List<PracticeSentence>> generate(Lesson lesson) async {
    final key = await ApiKeyService.loadKey();
    if (key == null || key.isEmpty) {
      throw const MissingApiKeyException();
    }
    final prompt = PromptRepository.sentencesPrompt
        .replaceFirst(kSentencesPromptLessonPlaceholder, lesson.content);

    final client = MistralClient.withApiKey(key);
    final ChatCompletionResponse response;
    try {
      response = await client.chat.create(
        request: ChatCompletionRequest(
          model: _model,
          temperature: 0.3,
          reasoningEffort: ReasoningEffort.none,
          responseFormat: ResponseFormat.jsonObject,
          messages: [ChatMessage.user(prompt)],
        ),
      );
    } finally {
      client.close();
    }

    return parseSentences(response.text ?? '');
  }
}
