import 'package:flutter/services.dart';

class PromptRepository {
  static bool _isInitialized = false;

  static late final String correctionPrompt;
  static late final String translatePrompt;
  static late final String explainPrompt;
  static late final String checkPrompt;
  static late final String sentencesPrompt;

  static Future<void> initAsync() async {
    if (_isInitialized) return;

    correctionPrompt =
        await rootBundle.loadString('assets/prompts/correction.md');
    translatePrompt =
        await rootBundle.loadString('assets/prompts/translate.md');
    explainPrompt = await rootBundle.loadString('assets/prompts/explain.md');
    checkPrompt = await rootBundle.loadString('assets/prompts/check.md');
    sentencesPrompt =
        await rootBundle.loadString('assets/prompts/sentences.md');

    _isInitialized = true;
  }
}
