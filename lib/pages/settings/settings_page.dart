import 'package:enfr/constants/ai_models.dart';
import 'package:enfr/services/ai_settings_service.dart';
import 'package:flutter/material.dart';

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _controller = TextEditingController();
  bool _obscure = true;

  TextModel _textModel = AiModels.textModels.first;
  SpeechModel _speechModel = AiModels.speechModels.first;
  Voice _voice = AiModels.speechModels.first.voices.first;

  /// Whether the saved choices have loaded. The dropdowns are rebuilt then,
  /// so they show the saved values rather than the defaults.
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final key = await AiSettingsService.loadKey();
    final textModel = await AiSettingsService.loadTextModel();
    final speechModel = await AiSettingsService.loadSpeechModel();
    final voice = await AiSettingsService.loadVoice(speechModel);
    if (!mounted) return;
    setState(() {
      if (key != null) _controller.text = key;
      _textModel = textModel;
      _speechModel = speechModel;
      _voice = voice;
      _loaded = true;
    });
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _selectSpeechModel(SpeechModel model) {
    setState(() {
      _speechModel = model;
      // Voices are per model, so keep the voice only if the new one has it.
      _voice = model.voices.firstWhere(
        (v) => v.id == _voice.id,
        orElse: () => model.voices.first,
      );
    });
  }

  Future<void> _save() async {
    await AiSettingsService.saveKey(_controller.text.trim());
    await AiSettingsService.saveTextModel(_textModel);
    await AiSettingsService.saveSpeechModel(_speechModel);
    await AiSettingsService.saveVoice(_voice);
    if (mounted) {
      // The root ScaffoldMessenger keeps showing this on the page below.
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Settings saved')));
      Navigator.of(context).pop();
    }
  }

  Future<void> _clear() async {
    await AiSettingsService.clearKey();
    if (mounted) {
      setState(() => _controller.clear());
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('API key cleared')));
    }
  }

  Widget _heading(String text) => Padding(
    padding: const EdgeInsets.only(top: 24, bottom: 8),
    child: Text(text, style: const TextStyle(fontWeight: FontWeight.bold)),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: const Text('Settings'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(24.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'OpenRouter API Key',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _controller,
              obscureText: _obscure,
              decoration: InputDecoration(
                hintText: 'Enter your OpenRouter API key',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscure ? Icons.visibility : Icons.visibility_off,
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
            ),
            _heading('Text model'),
            DropdownButtonFormField<TextModel>(
              key: ValueKey(('text', _loaded)),
              initialValue: _textModel,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              items: [
                for (final m in AiModels.textModels)
                  DropdownMenuItem(value: m, child: Text(m.label)),
              ],
              onChanged: (value) => setState(() => _textModel = value!),
            ),
            _heading('Speech model'),
            DropdownButtonFormField<SpeechModel>(
              key: ValueKey(('speech', _loaded)),
              initialValue: _speechModel,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              items: [
                for (final m in AiModels.speechModels)
                  DropdownMenuItem(value: m, child: Text(m.label)),
              ],
              onChanged: (value) => _selectSpeechModel(value!),
            ),
            _heading('Voice'),
            DropdownButtonFormField<Voice>(
              // Also rebuilt when the speech model changes, as its voices do.
              key: ValueKey(('voice', _loaded, _speechModel.id)),
              initialValue: _voice,
              decoration: const InputDecoration(border: OutlineInputBorder()),
              items: [
                for (final v in _speechModel.voices)
                  DropdownMenuItem(value: v, child: Text(v.name)),
              ],
              onChanged: (value) => setState(() => _voice = value!),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                FilledButton(onPressed: _save, child: const Text('Save')),
                const SizedBox(width: 12),
                OutlinedButton(onPressed: _clear, child: const Text('Clear')),
              ],
            ),
            const SizedBox(height: 24),
            const Text(
              'Your key is stored in browser localStorage.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
