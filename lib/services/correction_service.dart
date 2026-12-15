import 'package:enfr/constants/prompts.dart';
import 'package:enfr/data/prompt_repository.dart';
import 'package:enfr/models/correction.dart';
import 'package:enfr/services/ai_settings_service.dart';
import 'package:enfr/services/correction_parser.dart';
import 'package:enfr/services/open_router_client.dart';

class CorrectionService {
  static Future<List<Correction>> checkEntry(
    String content, {
    List<Correction> previous = const [],
  }) async {
    final key = await AiSettingsService.requireKey();
    final model = await AiSettingsService.loadTextModel();

    final prompt = PromptRepository.correctionPrompt
        .replaceFirst(kCorrectionPromptEntryPlaceholder, content)
        .replaceFirst(
          kCorrectionPromptPreviousPlaceholder,
          _renderPrevious(previous),
        );

    final client = OpenRouterClient();
    final String raw;
    try {
      raw = await client.chat(
        apiKey: key,
        model: model,
        temperature: 0,
        messages: [ChatMessage.user(prompt)],
      );
    } finally {
      client.close();
    }

    if (raw.isEmpty) return const [];

    return parseCorrections(raw);
  }

  static String _renderPrevious(List<Correction> previous) {
    if (previous.isEmpty) return 'None';
    final buf = StringBuffer();
    for (final c in previous) {
      buf
        ..write('- ')
        ..write(c.status.name)
        ..write(': <text>')
        ..write(c.originalText)
        ..write('</text> -> <correction>')
        ..write(c.suggestedText)
        ..writeln('</correction>');
    }
    return buf.toString().trimRight();
  }
}
