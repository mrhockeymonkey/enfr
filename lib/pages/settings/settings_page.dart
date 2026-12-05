import 'package:enfr/constants/voices.dart';
import 'package:enfr/services/api_key_service.dart';
import 'package:enfr/services/eleven_labs_settings_service.dart';
import 'package:enfr/services/model_preference_service.dart';
import 'package:flutter/material.dart';
import 'package:mistralai_dart/mistralai_dart.dart';

const List<String> _kFallbackModels = [
  'mistral-small-latest',
  'mistral-medium-latest',
  'mistral-large-latest',
];

class SettingsPage extends StatefulWidget {
  const SettingsPage({super.key});

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  final _controller = TextEditingController();
  bool _obscure = true;

  List<String> _models = _kFallbackModels;
  String? _selectedModel;
  bool _loadingModels = false;

  ReasoningEffort? _selectedEffort; // null = Auto
  bool _effortLoaded = false;

  final _elevenLabsController = TextEditingController();
  bool _elevenLabsObscure = true;

  String? _selectedVoice;

  @override
  void initState() {
    super.initState();
    ApiKeyService.loadKey().then((key) {
      if (key != null && mounted) setState(() => _controller.text = key);
    });
    ElevenLabsSettingsService.loadVoice().then((voice) {
      if (mounted) setState(() => _selectedVoice = voice);
    });
    ElevenLabsSettingsService.loadKey().then((key) {
      if (key != null && mounted) {
        setState(() => _elevenLabsController.text = key);
      }
    });
    ModelPreferenceService.loadModel().then((model) {
      if (mounted) {
        setState(() {
          _selectedModel = model;
          if (!_models.contains(model)) _models = [model, ..._models];
        });
      }
    });
    ModelPreferenceService.loadReasoningEffort().then((effort) {
      if (mounted) {
        setState(() {
          _selectedEffort = effort;
          _effortLoaded = true;
        });
      }
    });
    _refreshModels();
  }

  @override
  void dispose() {
    _controller.dispose();
    _elevenLabsController.dispose();
    super.dispose();
  }

  Future<void> _refreshModels() async {
    final key = _controller.text.trim();
    if (key.isEmpty) return;

    setState(() => _loadingModels = true);
    try {
      final client = MistralClient.withApiKey(key);
      final ModelList response;
      try {
        response = await client.models.list();
      } finally {
        client.close();
      }
      final models = response.data
          .where((m) => m.capabilities.completionChat == true)
          .map((m) => m.id)
          .toList();
      if (mounted && models.isNotEmpty) {
        setState(() {
          _models = models;
          if (_selectedModel == null || !_models.contains(_selectedModel)) {
            _selectedModel = _models.first;
          }
        });
      }
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
            content: Text('Could not fetch models, showing defaults')));
      }
    } finally {
      if (mounted) setState(() => _loadingModels = false);
    }
  }

  Future<void> _save() async {
    await ApiKeyService.saveKey(_controller.text.trim());
    if (_selectedModel != null) {
      await ModelPreferenceService.saveModel(_selectedModel!);
    }
    await ModelPreferenceService.saveReasoningEffort(_selectedEffort);
    await ElevenLabsSettingsService.saveKey(_elevenLabsController.text.trim());
    if (_selectedVoice != null) {
      await ElevenLabsSettingsService.saveVoice(_selectedVoice!);
    }
    if (mounted) {
      // The root ScaffoldMessenger keeps showing this on the page below.
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Settings saved')));
      Navigator.of(context).pop();
    }
  }

  Future<void> _clear() async {
    await ApiKeyService.clearKey();
    await ElevenLabsSettingsService.clearKey();
    if (mounted) {
      setState(() {
        _controller.clear();
        _elevenLabsController.clear();
      });
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('API keys cleared')));
    }
  }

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
            const Text('Mistral API Key',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(
              controller: _controller,
              obscureText: _obscure,
              decoration: InputDecoration(
                hintText: 'Enter your Mistral API key',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon:
                      Icon(_obscure ? Icons.visibility : Icons.visibility_off),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text('Model', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: _selectedModel,
                    decoration: const InputDecoration(
                      border: OutlineInputBorder(),
                    ),
                    items: _models
                        .map((m) => DropdownMenuItem(value: m, child: Text(m)))
                        .toList(),
                    onChanged: (value) =>
                        setState(() => _selectedModel = value),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  icon: _loadingModels
                      ? const SizedBox(
                          width: 16,
                          height: 16,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Icon(Icons.refresh),
                  onPressed: _loadingModels ? null : _refreshModels,
                  tooltip: 'Refresh models',
                ),
              ],
            ),
            const SizedBox(height: 24),
            const Text('Reasoning',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            DropdownButtonFormField<ReasoningEffort?>(
              // Rebuilt once the saved value has loaded, so it shows that
              // value rather than the initial one.
              key: ValueKey(_effortLoaded),
              initialValue: _selectedEffort,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                helperText: 'Auto uses low for Mistral Large 4 and the '
                    'model default otherwise. Not every model accepts every '
                    'level (Small 4: none or high).',
                helperMaxLines: 3,
              ),
              items: [
                const DropdownMenuItem(value: null, child: Text('Auto')),
                ...ModelPreferenceService.selectableEfforts.map((e) =>
                    DropdownMenuItem(
                        value: e,
                        child: Text(e.value[0].toUpperCase() +
                            e.value.substring(1)))),
              ],
              onChanged: (value) => setState(() => _selectedEffort = value),
            ),
            const SizedBox(height: 24),
            const Text('ElevenLabs API Key',
                style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            TextField(
              controller: _elevenLabsController,
              obscureText: _elevenLabsObscure,
              decoration: InputDecoration(
                hintText: 'Enter your ElevenLabs API key',
                border: const OutlineInputBorder(),
                suffixIcon: IconButton(
                  icon: Icon(_elevenLabsObscure
                      ? Icons.visibility
                      : Icons.visibility_off),
                  onPressed: () =>
                      setState(() => _elevenLabsObscure = !_elevenLabsObscure),
                ),
              ),
            ),
            const SizedBox(height: 24),
            const Text('Voice', style: TextStyle(fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            DropdownButtonFormField<String>(
              // Rebuilt once the saved voice has loaded, so it shows that
              // voice rather than the empty initial value.
              key: ValueKey(_selectedVoice != null),
              initialValue: _selectedVoice,
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
              ),
              items: kVoices
                  .map(
                      (v) => DropdownMenuItem(value: v.id, child: Text(v.name)))
                  .toList(),
              onChanged: (value) => setState(() => _selectedVoice = value),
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
              'Your keys are stored in browser localStorage.',
              style: TextStyle(fontSize: 12, color: Colors.grey),
            ),
          ],
        ),
      ),
    );
  }
}
