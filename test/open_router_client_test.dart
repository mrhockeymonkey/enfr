import 'dart:convert';
import 'dart:typed_data';

import 'package:enfr/constants/ai_models.dart';
import 'package:enfr/services/open_router_client.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

const _model = TextModel(
  id: 'acme/thinker',
  label: 'T',
  reasoningEffort: 'low',
);
const _plainModel = TextModel(id: 'acme/plain', label: 'P');
const _speechModel = SpeechModel(
  id: 'acme/voice',
  label: 'V',
  voices: [Voice('v1', 'One')],
);

/// An SSE body split into byte chunks at arbitrary points.
Stream<List<int>> _sse(List<String> parts) =>
    Stream.fromIterable(parts.map(utf8.encode));

String _delta(Map<String, Object?> delta) =>
    'data: ${jsonEncode({
      'choices': [
        {'delta': delta},
      ],
    })}\n\n';

void main() {
  group('chat', () {
    test('posts the request and returns the reply text', () async {
      late http.Request sent;
      final client = OpenRouterClient(
        client: MockClient((request) async {
          sent = request;
          return http.Response(
            jsonEncode({
              'choices': [
                {
                  'message': {'role': 'assistant', 'content': 'Bonjour é'},
                },
              ],
            }),
            200,
            headers: {'content-type': 'application/json'},
          );
        }),
      );

      final reply = await client.chat(
        apiKey: 'secret',
        model: _model,
        temperature: 0.3,
        jsonMode: true,
        messages: const [ChatMessage.system('sys'), ChatMessage.user('hi')],
      );

      expect(reply, 'Bonjour é');
      expect(sent.method, 'POST');
      expect(
        sent.url.toString(),
        'https://openrouter.ai/api/v1/chat/completions',
      );
      expect(sent.headers['Authorization'], 'Bearer secret');
      expect(jsonDecode(sent.body), {
        'model': 'acme/thinker',
        'messages': [
          {'role': 'system', 'content': 'sys'},
          {'role': 'user', 'content': 'hi'},
        ],
        'temperature': 0.3,
        'reasoning': {'effort': 'low'},
        'response_format': {'type': 'json_object'},
      });
    });

    test('leaves out options that are not set', () async {
      late http.Request sent;
      final client = OpenRouterClient(
        client: MockClient((request) async {
          sent = request;
          return http.Response('{"choices": []}', 200);
        }),
      );

      final reply = await client.chat(
        apiKey: 'k',
        model: _plainModel,
        messages: const [ChatMessage.user('hi')],
      );

      expect(reply, '');
      expect(jsonDecode(sent.body), {
        'model': 'acme/plain',
        'messages': [
          {'role': 'user', 'content': 'hi'},
        ],
      });
    });

    test('throws with the API message on error', () async {
      final client = OpenRouterClient(
        client: MockClient(
          (_) async => http.Response(
            jsonEncode({
              'error': {'code': 401, 'message': 'No auth credentials found'},
            }),
            401,
          ),
        ),
      );

      expect(
        client.chat(
          apiKey: 'bad',
          model: _model,
          messages: const [ChatMessage.user('hi')],
        ),
        throwsA(
          isA<OpenRouterException>()
              .having((e) => e.message, 'message', 'No auth credentials found')
              .having((e) => e.statusCode, 'statusCode', 401),
        ),
      );
    });

    test('falls back to the status code when the error is not JSON', () async {
      final client = OpenRouterClient(
        client: MockClient((_) async => http.Response('Bad gateway', 502)),
      );

      expect(
        client.chat(
          apiKey: 'k',
          model: _model,
          messages: const [ChatMessage.user('')],
        ),
        throwsA(
          isA<OpenRouterException>().having(
            (e) => e.message,
            'message',
            'OpenRouter request failed (502)',
          ),
        ),
      );
    });
  });

  group('chatStream', () {
    test('sends stream: true and yields the reply text', () async {
      late http.BaseRequest sent;
      late String body;
      final client = OpenRouterClient(
        client: MockClient.streaming((request, bodyStream) async {
          sent = request;
          body = await bodyStream.bytesToString();
          return http.StreamedResponse(
            _sse([
              _delta({'content': 'Bon'}),
              _delta({'content': 'jour'}),
              'data: [DONE]\n\n',
            ]),
            200,
          );
        }),
      );

      final chunks = await client
          .chatStream(
            apiKey: 'secret',
            model: _model,
            temperature: 0,
            messages: const [ChatMessage.user('hi')],
          )
          .toList();

      expect(chunks, ['Bon', 'jour']);
      expect(sent.headers['Authorization'], 'Bearer secret');
      expect(jsonDecode(body), containsPair('stream', true));
      expect(jsonDecode(body), containsPair('temperature', 0));
    });

    test('throws with the API message on an error status', () async {
      final client = OpenRouterClient(
        client: MockClient.streaming(
          (_, __) async => http.StreamedResponse(
            _sse([
              jsonEncode({
                'error': {'code': 402, 'message': 'Insufficient credits'},
              }),
            ]),
            402,
          ),
        ),
      );

      expect(
        client
            .chatStream(
              apiKey: 'k',
              model: _model,
              messages: const [ChatMessage.user('hi')],
            )
            .toList(),
        throwsA(
          isA<OpenRouterException>().having(
            (e) => e.message,
            'message',
            'Insufficient credits',
          ),
        ),
      );
    });
  });

  group('parseChatStream', () {
    test('skips comments, blank lines and reasoning-only chunks', () async {
      final text = await parseChatStream(
        _sse([
          ': OPENROUTER PROCESSING\n\n',
          _delta({'reasoning': 'thinking…'}),
          _delta({'role': 'assistant', 'content': ''}),
          _delta({'content': 'Salut'}),
          'data: [DONE]\n\n',
          _delta({'content': 'after done'}),
        ]),
      ).toList();

      expect(text, ['Salut']);
    });

    test('joins events split across byte chunks', () async {
      final event = _delta({'content': 'éèà'});
      final bytes = utf8.encode(event);
      // Split inside a multi-byte character and inside the JSON.
      final stream = Stream.fromIterable([
        bytes.sublist(0, 40),
        bytes.sublist(40, bytes.length - 8),
        bytes.sublist(bytes.length - 8),
      ]);

      expect(await parseChatStream(stream).toList(), ['éèà']);
    });

    test('throws on a mid-stream error chunk', () async {
      final stream = _sse([
        _delta({'content': 'Bon'}),
        'data: ${jsonEncode({
          'error': {'code': 502, 'message': 'Provider disconnected'},
        })}\n\n',
      ]);

      expect(
        parseChatStream(stream).toList(),
        throwsA(
          isA<OpenRouterException>().having(
            (e) => e.message,
            'message',
            'Provider disconnected',
          ),
        ),
      );
    });
  });

  group('speech', () {
    test('posts the text and returns the audio bytes', () async {
      late http.Request sent;
      final client = OpenRouterClient(
        client: MockClient((request) async {
          sent = request;
          return http.Response.bytes([1, 2, 3], 200);
        }),
      );

      final clip = await client.speech(
        apiKey: 'secret',
        model: _speechModel,
        voice: _speechModel.voices.first,
        text: 'Bonjour',
      );

      expect(clip, Uint8List.fromList([1, 2, 3]));
      expect(sent.url.toString(), 'https://openrouter.ai/api/v1/audio/speech');
      expect(sent.headers['Authorization'], 'Bearer secret');
      expect(jsonDecode(sent.body), {
        'model': 'acme/voice',
        'input': 'Bonjour',
        'voice': 'v1',
        'response_format': 'mp3',
      });
    });

    test('throws with the API message on error', () async {
      final client = OpenRouterClient(
        client: MockClient(
          (_) async => http.Response(
            jsonEncode({
              'error': {'code': 400, 'message': 'Unknown voice'},
            }),
            400,
          ),
        ),
      );

      expect(
        client.speech(
          apiKey: 'k',
          model: _speechModel,
          voice: _speechModel.voices.first,
          text: 'Bonjour',
        ),
        throwsA(
          isA<OpenRouterException>().having(
            (e) => e.message,
            'message',
            'Unknown voice',
          ),
        ),
      );
    });
  });
}
