import 'dart:math';

import 'package:enfr/constants/ai_models.dart';
import 'package:enfr/constants/prompts.dart';
import 'package:enfr/constants/topics.dart';
import 'package:enfr/data/prompt_repository.dart';
import 'package:enfr/models/lesson.dart';
import 'package:enfr/models/practice_sentence.dart';
import 'package:enfr/services/ai_settings_service.dart';
import 'package:enfr/services/open_router_client.dart';
import 'package:enfr/services/sentence_parser.dart';

class SentenceGeneratorService {
  /// Fills [template] for [lesson], with a random topic and one of the lesson's
  /// expressions so that each request asks for something different.
  static String buildPrompt(String template, Lesson lesson, {Random? random}) {
    final rng = random ?? Random();
    T pick<T>(List<T> items) => items[rng.nextInt(items.length)];
    final rule = lesson.expressions.isEmpty
        ? ''
        : 'In the first sentence, the French must use '
              '"${pick(lesson.expressions)}". ';
    // The lesson goes in last, so its text is never searched for placeholders.
    return template
        .replaceFirst(kSentencesPromptTopicPlaceholder, pick(kSentenceTopics))
        .replaceFirst(kSentencesPromptExpressionRulePlaceholder, rule)
        .replaceFirst(kSentencesPromptLessonPlaceholder, lesson.content);
  }

  static Future<List<PracticeSentence>> generate(Lesson lesson) async {
    final key = await AiSettingsService.requireKey();
    final prompt = buildPrompt(PromptRepository.sentencesPrompt, lesson);

    final client = OpenRouterClient();
    try {
      return parseSentences(
        await client.chat(
          apiKey: key,
          // Fixed, so the model chosen in Settings does not apply here.
          model: AiModels.sentenceModel,
          temperature: 0.3,
          jsonMode: true,
          messages: [ChatMessage.user(prompt)],
        ),
      );
    } finally {
      client.close();
    }
  }
}
