import 'dart:convert';
import 'dart:typed_data';

import 'package:enfr/constants/ai_models.dart';
import 'package:http/http.dart' as http;

const _kBaseUrl = 'https://openrouter.ai/api/v1';

class OpenRouterException implements Exception {
  OpenRouterException(this.message, {this.statusCode});

  final String message;

  /// The HTTP status, or null for an error reported mid-stream.
  final int? statusCode;

  @override
  String toString() => message;
}

/// One message of a chat request.
class ChatMessage {
  const ChatMessage.system(this.content) : role = 'system';
  const ChatMessage.user(this.content) : role = 'user';

  final String role;
  final String content;

  Map<String, String> toJson() => {'role': role, 'content': content};
}

/// Thin client for the OpenRouter chat and text-to-speech APIs.
class OpenRouterClient {
  OpenRouterClient({http.Client? client}) : _client = client ?? http.Client();

  final http.Client _client;

  /// Asks [model] for a reply to [messages] and returns its text.
  /// [jsonMode] asks for a JSON object reply.
  Future<String> chat({
    required String apiKey,
    required TextModel model,
    required List<ChatMessage> messages,
    double? temperature,
    bool jsonMode = false,
  }) async {
    final response = await _client.post(
      Uri.parse('$_kBaseUrl/chat/completions'),
      headers: _headers(apiKey),
      body: jsonEncode(_chatBody(model, messages, temperature, jsonMode)),
    );
    if (response.statusCode != 200) {
      throw _error(response.statusCode, response.body);
    }
    final json = jsonDecode(utf8.decode(response.bodyBytes)) as Map;
    final choices = json['choices'] as List? ?? const [];
    if (choices.isEmpty) return '';
    final content = (choices.first as Map)['message']?['content'];
    return content is String ? content : '';
  }

  /// Like [chat], but yields the reply's text as it arrives.
  Stream<String> chatStream({
    required String apiKey,
    required TextModel model,
    required List<ChatMessage> messages,
    double? temperature,
  }) async* {
    final request =
        http.Request('POST', Uri.parse('$_kBaseUrl/chat/completions'))
          ..headers.addAll(_headers(apiKey))
          ..body = jsonEncode({
            ..._chatBody(model, messages, temperature, false),
            'stream': true,
          });
    final response = await _client.send(request);
    if (response.statusCode != 200) {
      throw _error(response.statusCode, await response.stream.bytesToString());
    }
    yield* parseChatStream(response.stream);
  }

  /// Speaks [text] with [model] in [voice], returning the MP3 bytes.
  Future<Uint8List> speech({
    required String apiKey,
    required SpeechModel model,
    required Voice voice,
    required String text,
  }) async {
    final response = await _client.post(
      Uri.parse('$_kBaseUrl/audio/speech'),
      headers: _headers(apiKey),
      body: jsonEncode({
        'model': model.id,
        'input': text,
        'voice': voice.id,
        // The API defaults to raw PCM, which the browser can't play.
        'response_format': 'mp3',
      }),
    );
    if (response.statusCode != 200) {
      throw _error(response.statusCode, response.body);
    }
    return response.bodyBytes;
  }

  void close() => _client.close();

  Map<String, String> _headers(String apiKey) => {
    'Authorization': 'Bearer $apiKey',
    'Content-Type': 'application/json',
  };

  Map<String, Object> _chatBody(
    TextModel model,
    List<ChatMessage> messages,
    double? temperature,
    bool jsonMode,
  ) => {
    'model': model.id,
    'messages': [for (final m in messages) m.toJson()],
    if (temperature != null) 'temperature': temperature,
    if (model.reasoningEffort != null)
      'reasoning': {'effort': model.reasoningEffort!},
    if (jsonMode) 'response_format': {'type': 'json_object'},
  };
}

/// Reads the text out of an OpenRouter chat SSE [stream]: each `data:` line
/// holds a JSON chunk, `:` lines are keep-alive comments and `data: [DONE]`
/// ends it. Chunks with no text (e.g. reasoning) are skipped, and an `error`
/// chunk throws [OpenRouterException].
Stream<String> parseChatStream(Stream<List<int>> stream) async* {
  final lines = const LineSplitter().bind(utf8.decoder.bind(stream));
  await for (final line in lines) {
    if (!line.startsWith('data:')) continue;
    final data = line.substring(5).trim();
    if (data == '[DONE]') return;
    final chunk = jsonDecode(data) as Map;
    final error = chunk['error'];
    if (error != null) {
      throw OpenRouterException(_errorMessage(error) ?? 'OpenRouter error');
    }
    final choices = chunk['choices'] as List? ?? const [];
    if (choices.isEmpty) continue;
    final content = (choices.first as Map)['delta']?['content'];
    if (content is String && content.isNotEmpty) yield content;
  }
}

/// Builds an exception from an error response, preferring the API's own
/// message (`{"error": {"message": ...}}`) over the bare status code.
OpenRouterException _error(int statusCode, String body) {
  String? message;
  try {
    message = _errorMessage((jsonDecode(body) as Map)['error']);
  } catch (_) {
    // Not JSON; fall through to the status code.
  }
  return OpenRouterException(
    message ?? 'OpenRouter request failed ($statusCode)',
    statusCode: statusCode,
  );
}

String? _errorMessage(Object? error) {
  final message = error is Map ? error['message'] : error;
  return message is String && message.isNotEmpty ? message : null;
}
