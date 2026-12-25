import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/models/enums.dart';
import 'package:localmind/features/chat/data/chat_api_error.dart';
import 'package:localmind/features/chat/data/chat_service.dart';
import 'package:localmind/features/chat/data/models/message.dart';
import 'package:localmind/features/chat/data/models/chat_parameters.dart';
import 'package:localmind/features/chat/providers/chat_reasoning_providers.dart';
import 'package:localmind/features/chat/data/tools/tool_definition.dart';
import 'package:localmind/features/chat/data/tools/adapters/ollama_tool_adapter.dart';
import 'package:localmind/features/chat/data/tools/adapters/openai_tool_adapter.dart';
import 'package:localmind/features/chat/data/tools/adapters/openrouter_tool_adapter.dart';
import 'package:localmind/features/servers/data/models/server.dart';

class StreamInterceptor extends Interceptor {
  final List<String> lines;
  final int statusCode;
  StreamInterceptor(this.lines, {this.statusCode = 200});

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    final controller = StreamController<Uint8List>();
    handler.resolve(
      Response(
        requestOptions: options,
        data: ResponseBody(
          controller.stream,
          statusCode,
          headers: {
            Headers.contentTypeHeader: ['application/json'],
          },
        ),
        statusCode: statusCode,
      ),
    );

    // Emit lines asynchronously
    Future.microtask(() async {
      for (final line in lines) {
        controller.add(Uint8List.fromList(utf8.encode('$line\n')));
        await Future.delayed(const Duration(milliseconds: 1));
      }
      await controller.close();
    });
  }
}

class CapturingStreamInterceptor extends StreamInterceptor {
  RequestOptions? capturedRequest;

  CapturingStreamInterceptor(super.lines);

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    capturedRequest = options;
    super.onRequest(options, handler);
  }
}

class ByteStreamInterceptor extends Interceptor {
  ByteStreamInterceptor(this.raw);
  final String raw;

  @override
  void onRequest(RequestOptions options, RequestInterceptorHandler handler) {
    handler.resolve(
      Response(
        requestOptions: options,
        statusCode: 200,
        data: ResponseBody(
          Stream.fromIterable(
            utf8.encode(raw).map((byte) => Uint8List.fromList([byte])),
          ),
          200,
        ),
      ),
    );
  }
}

void main() {
  group('Ollama stream boundaries', () {
    Future<List<ChatResponse>> run(List<Map<String, dynamic>> chunks) {
      final raw = chunks.map(jsonEncode).join('\n');
      final service = OllamaChatService(
        Dio()..interceptors.add(ByteStreamInterceptor(raw)),
      );
      return service
          .sendMessage(
            server: _ollamaTestServer(),
            modelId: 'qwen3.5:9b',
            messages: [],
            params: ChatParameters.defaults(),
          )
          .toList();
    }

    test(
      'retains final native answer without newline and across UTF-8 boundaries',
      () async {
        final responses = await run([
          {
            'message': {'thinking': 'Reason'},
            'done': false,
          },
          {
            'message': {'content': 'উত্তর 🌍'},
            'done': true,
          },
        ]);
        expect(responses.map((r) => r.type), [
          ChatResponseType.reasoning,
          ChatResponseType.message,
          ChatResponseType.done,
        ]);
        expect(responses[1].content, 'উত্তর 🌍');
      },
    );

    test('separates legacy think tags split across message chunks', () async {
      final responses = await run([
        for (final text in ['<thi', 'nk>Reason', '</thi', 'nk>Answer'])
          {
            'message': {'content': text},
            'done': false,
          },
        {'done': true},
      ]);
      expect(
        responses
            .where((r) => r.type == ChatResponseType.reasoning)
            .map((r) => r.reasoningContent)
            .join(),
        'Reason',
      );
      expect(
        responses
            .where((r) => r.type == ChatResponseType.message)
            .map((r) => r.content)
            .join(),
        'Answer',
      );
    });

    test(
      'native thinking makes content authoritative even when it contains tags',
      () async {
        final responses = await run([
          {
            'message': {
              'thinking': 'Reason',
              'content': '<think>example</think>',
            },
            'done': true,
          },
        ]);
        expect(responses[0].reasoningContent, 'Reason');
        expect(responses[1].content, '<think>example</think>');
      },
    );

    test(
      'an empty native thinking field still keeps content authoritative',
      () async {
        final responses = await run([
          {
            'message': {'thinking': '', 'content': '<think>example</think>'},
            'done': true,
          },
        ]);
        expect(responses.first.type, ChatResponseType.message);
        expect(responses.first.content, '<think>example</think>');
        expect(
          responses.where((r) => r.type == ChatResponseType.reasoning),
          isEmpty,
        );
      },
    );

    test(
      'flushes an incomplete tag at clean EOF without a done event',
      () async {
        final responses = await run([
          {
            'message': {'content': '<thi'},
          },
        ]);
        expect(responses.first.content, '<thi');
        expect(responses.last.type, ChatResponseType.done);
      },
    );
  });

  group('TrustedRouter app headers', () {
    Future<Map<String, dynamic>> headersFor(ServerType type) async {
      late Map<String, dynamic> headers;
      final dio = Dio()
        ..interceptors.add(
          InterceptorsWrapper(
            onRequest: (options, handler) {
              headers = options.headers;
              handler.next(options);
            },
          ),
        )
        ..interceptors.add(
          StreamInterceptor([
            'data: {"choices": [{"delta": {"content": "ok"}}]}',
            'data: [DONE]',
          ]),
        );
      await OpenAICompatibleChatService(dio)
          .sendMessage(
            server: _openAiTestServer().copyWith(type: type),
            modelId: 'deepseek/deepseek-v4-flash',
            messages: [],
            params: ChatParameters.defaults(),
          )
          .toList();
      return headers;
    }

    test('are sent to TrustedRouter only', () async {
      final trustedRouter = await headersFor(ServerType.trustedRouter);
      expect(trustedRouter['X-Title'], 'LocalMind');
      expect(trustedRouter['HTTP-Referer'], 'https://localmind.app');

      final other = await headersFor(ServerType.openAICompatible);
      expect(other.containsKey('X-Title'), isFalse);
      expect(other.containsKey('HTTP-Referer'), isFalse);
    });
  });

  group('inline <think> blocks', () {
    Future<List<ChatResponse>> streamOpenAi(List<String> lines) {
      return OpenAICompatibleChatService(
            Dio()..interceptors.add(StreamInterceptor(lines)),
          )
          .sendMessage(
            server: _openAiTestServer(),
            modelId: 'qwen3',
            messages: [],
            params: ChatParameters.defaults(),
          )
          .toList();
    }

    String delta(String field, String text) =>
        'data: ${jsonEncode({
          'choices': [
            {
              'delta': {field: text},
            },
          ],
        })}';

    String joined(List<ChatResponse> responses, ChatResponseType type) =>
        responses
            .where((r) => r.type == type)
            .map(
              (r) => type == ChatResponseType.reasoning
                  ? r.reasoningContent
                  : r.content,
            )
            .join();

    test('splits a leading <think> block in content into reasoning', () async {
      final responses = await streamOpenAi([
        delta('content', '<thi'),
        delta('content', 'nk>Weigh the options'),
        delta('content', '.</think>\n\nPick B.'),
        'data: [DONE]',
      ]);

      expect(
        joined(responses, ChatResponseType.reasoning),
        'Weigh the options.',
      );
      expect(joined(responses, ChatResponseType.message), '\n\nPick B.');
    });

    test('native reasoning_content wins over tags in content', () async {
      final responses = await streamOpenAi([
        delta('reasoning_content', 'Native reasoning'),
        delta('content', '<think>quoted</think> answer'),
        'data: [DONE]',
      ]);

      expect(joined(responses, ChatResponseType.reasoning), 'Native reasoning');
      expect(
        joined(responses, ChatResponseType.message),
        '<think>quoted</think> answer',
      );
    });

    test(
      'flushes held-back text when the stream ends without [DONE]',
      () async {
        final responses = await streamOpenAi([
          delta('content', '<think>Unfinished'),
        ]);

        expect(joined(responses, ChatResponseType.reasoning), 'Unfinished');
      },
    );

    test(
      'OpenAI-compatible handles CRLF, data: without space, list content, and finish_reason length',
      () async {
        const raw =
            'data:{"choices":[{"delta":{"thinking":"Plan"}}]}\r\n'
            'data:{"choices":[{"delta":{"content":[{"type":"text","text":"Result"}]}}]}\r\n'
            'data:{"choices":[{"delta":{},"finish_reason":"length"}]}\r\n'
            'data:[DONE]\r\n';
        final responses =
            await OpenAICompatibleChatService(
                  Dio()..interceptors.add(ByteStreamInterceptor(raw)),
                )
                .sendMessage(
                  server: _openAiTestServer(),
                  modelId: 'qwen3',
                  messages: [],
                  params: ChatParameters.defaults(),
                )
                .toList();

        expect(joined(responses, ChatResponseType.reasoning), 'Plan');
        expect(joined(responses, ChatResponseType.message), 'Result');
        expect(responses.last.type, ChatResponseType.done);
        expect(responses.last.stopReason, 'length');
      },
    );

    test(
      'LM Studio resets event name across CRLF boundaries and extracts chat.end fallback message',
      () async {
        final lmServer = Server(
          id: 'lm',
          name: 'LM Studio',
          type: ServerType.lmStudio,
          host: 'localhost',
          port: 1234,
          createdAt: DateTime.utc(2026),
          lastConnectedAt: DateTime.utc(2026),
          status: ConnectionStatus.connected,
        );
        const crlfRaw =
            'event: reasoning.delta\r\n'
            'data: {"type":"reasoning.delta","content":"Thinking..."}\r\n'
            '\r\n'
            'data: {"type":"message.delta","content":"Actual answer"}\r\n'
            '\r\n'
            'event: chat.end\r\n'
            'data: {"type":"chat.end","result":{"stop_reason":"max_output_tokens","output":[]}}\r\n'
            '\r\n';
        final crlfResponses =
            await LMStudioChatService(
                  Dio()..interceptors.add(ByteStreamInterceptor(crlfRaw)),
                )
                .sendMessage(
                  server: lmServer,
                  modelId: 'qwen3',
                  messages: [],
                  params: ChatParameters.defaults(),
                )
                .toList();

        expect(
          joined(crlfResponses, ChatResponseType.reasoning),
          'Thinking...',
        );
        expect(
          joined(crlfResponses, ChatResponseType.message),
          'Actual answer',
        );
        expect(crlfResponses.last.stopReason, 'length');

        const fallbackRaw =
            'event: reasoning.delta\r\n'
            'data: {"type":"reasoning.delta","content":"Thought"}\r\n'
            '\r\n'
            'event: chat.end\r\n'
            'data: {"type":"chat.end","result":{"stop_reason":"max_output_tokens","output":[{"type":"message","content":"Recovered final answer"}]}}\r\n'
            '\r\n';
        final fallbackResponses =
            await LMStudioChatService(
                  Dio()..interceptors.add(ByteStreamInterceptor(fallbackRaw)),
                )
                .sendMessage(
                  server: lmServer,
                  modelId: 'qwen3',
                  messages: [],
                  params: ChatParameters.defaults(),
                )
                .toList();

        expect(
          joined(fallbackResponses, ChatResponseType.message),
          'Recovered final answer',
        );
        expect(fallbackResponses.last.stopReason, 'length');
      },
    );

    test('Ollama propagates done_reason length as stopReason', () async {
      final raw = jsonEncode({
        'message': {'thinking': 'Still thinking...'},
        'done': true,
        'done_reason': 'length',
      });
      final responses =
          await OllamaChatService(
                Dio()..interceptors.add(ByteStreamInterceptor(raw)),
              )
              .sendMessage(
                server: _ollamaTestServer(),
                modelId: 'qwen3.5:9b',
                messages: [],
                params: ChatParameters.defaults(),
              )
              .toList();

      expect(responses.last.type, ChatResponseType.done);
      expect(responses.last.stopReason, 'length');
    });
  });

  group('createAdapterForServerType', () {
    test('uses OpenAI adapter for OpenAI-compatible servers', () {
      final adapter = createAdapterForServerType(ServerType.openAICompatible);
      expect(adapter, isA<OpenAiToolAdapter>());
    });

    test('uses OpenRouter adapter for OpenRouter servers', () {
      final adapter = createAdapterForServerType(ServerType.openRouter);
      expect(adapter, isA<OpenRouterToolAdapter>());
    });

    test('uses OpenAI adapter for Requesty servers', () {
      final adapter = createAdapterForServerType(ServerType.requesty);
      expect(adapter, isA<OpenAiToolAdapter>());
    });

    test('uses OpenAI adapter for Standard Compute servers', () {
      final adapter = createAdapterForServerType(ServerType.standardCompute);
      expect(adapter, isA<OpenAiToolAdapter>());
    });

    test('uses OpenAI adapter for TrustedRouter servers', () {
      final adapter = createAdapterForServerType(ServerType.trustedRouter);
      expect(adapter, isA<OpenAiToolAdapter>());
    });

    test('uses Ollama adapter for Ollama servers', () {
      final adapter = createAdapterForServerType(ServerType.ollama);
      expect(adapter, isA<OllamaToolAdapter>());
    });

    test('uses Ollama adapter for Ollama Cloud servers', () {
      final adapter = createAdapterForServerType(ServerType.ollamaCloud);
      expect(adapter, isA<OllamaToolAdapter>());
    });
  });

  group('ChatService implementation tool call adapter integration', () {
    test(
      'OpenAICompatibleChatService uses OpenAiToolAdapter and parses OpenAI stream tool calls',
      () async {
        final lines = [
          'data: {"choices": [{"delta": {"tool_calls": [{"index": 0, "id": "call_openai_1", "type": "function", "function": {"name": "calc.add", "arguments": ""}}]}}]}',
          'data: {"choices": [{"delta": {"tool_calls": [{"index": 0, "function": {"arguments": "{\\"a\\":1,\\"b\\":2}"}}]}}]}',
          'data: [DONE]',
        ];

        final dio = Dio()..interceptors.add(StreamInterceptor(lines));
        final service = OpenAICompatibleChatService(dio);

        final server = Server(
          id: 'test-openai',
          name: 'Test OpenAI',
          type: ServerType.openAICompatible,
          host: 'localhost',
          port: 8080,
          createdAt: DateTime.now(),
          lastConnectedAt: DateTime.now(),
        );

        final responseStream = service.sendMessage(
          server: server,
          modelId: 'test-model',
          messages: [
            Message(
              id: 'msg_1',
              conversationId: 'conv_1',
              role: MessageRole.user,
              content: 'hello',
              createdAt: DateTime.now(),
            ),
          ],
          params: ChatParameters.defaults(),
          tools: [
            const ToolDefinition(
              name: 'calc.add',
              description: 'Add two numbers',
              inputSchema: {'type': 'object'},
              providerType: ToolProviderType.builtIn,
            ),
          ],
        );

        final responses = await responseStream.toList();
        final toolCalls = responses
            .where((r) => r.type == ChatResponseType.toolCall)
            .map((r) => r.toolCall)
            .toList();

        expect(toolCalls, isNotEmpty);
        expect(toolCalls.first!.tool, 'calc.add');
        expect(toolCalls.first!.arguments['a'], 1);
        expect(toolCalls.first!.arguments['b'], 2);
      },
    );

    test(
      'OllamaChatService uses OllamaToolAdapter and parses Ollama stream tool calls',
      () async {
        final lines = [
          '{"message": {"tool_calls": [{"id": "call_ollama_1", "function": {"name": "calc.multiply", "arguments": "{\\"a\\":5,\\"b\\":6}"}}]}}',
          '{"done": true}',
        ];

        final dio = Dio()..interceptors.add(StreamInterceptor(lines));
        final service = OllamaChatService(dio);

        final server = Server(
          id: 'test-ollama',
          name: 'Test Ollama',
          type: ServerType.ollama,
          host: 'localhost',
          port: 11434,
          createdAt: DateTime.now(),
          lastConnectedAt: DateTime.now(),
        );

        final responseStream = service.sendMessage(
          server: server,
          modelId: 'test-model',
          messages: [
            Message(
              id: 'msg_2',
              conversationId: 'conv_2',
              role: MessageRole.user,
              content: 'hello',
              createdAt: DateTime.now(),
            ),
          ],
          params: ChatParameters.defaults(),
          tools: [
            const ToolDefinition(
              name: 'calc.multiply',
              description: 'Multiply two numbers',
              inputSchema: {'type': 'object'},
              providerType: ToolProviderType.builtIn,
            ),
          ],
        );

        final responses = await responseStream.toList();
        final toolCalls = responses
            .where((r) => r.type == ChatResponseType.toolCall)
            .map((r) => r.toolCall)
            .toList();

        expect(toolCalls, isNotEmpty);
        expect(toolCalls.first!.tool, 'calc.multiply');
        expect(toolCalls.first!.arguments['a'], 5);
        expect(toolCalls.first!.arguments['b'], 6);
      },
    );
  });

  group('Ollama vision message formatting', () {
    late Directory tempDirectory;

    setUp(() async {
      tempDirectory = await Directory.systemTemp.createTemp(
        'localmind_ollama_vision_test_',
      );
    });

    tearDown(() async {
      if (await tempDirectory.exists()) {
        await tempDirectory.delete(recursive: true);
      }
    });

    test('sends multiple images as ordered raw base64 values', () async {
      final firstBytes = [1, 2, 3];
      final secondBytes = [4, 5, 6];
      final firstImage = await File(
        '${tempDirectory.path}/first.png',
      ).writeAsBytes(firstBytes);
      final secondImage = await File(
        '${tempDirectory.path}/second.jpg',
      ).writeAsBytes(secondBytes);
      final interceptor = CapturingStreamInterceptor(['{"done":true}']);
      final service = OllamaChatService(
        Dio()..interceptors.add(interceptor),
        imageCompressionEnabled: false,
      );

      final responses = await service
          .sendMessage(
            server: _ollamaTestServer(),
            modelId: 'vision-model',
            messages: [
              Message(
                id: 'vision-message',
                conversationId: 'conversation',
                role: MessageRole.user,
                content: 'What is shown?',
                attachmentPaths: [firstImage.path, secondImage.path],
                createdAt: DateTime.now(),
              ),
            ],
            params: ChatParameters.defaults(),
          )
          .toList();

      final body = interceptor.capturedRequest!.data as Map<String, dynamic>;
      final message = (body['messages'] as List).single as Map<String, dynamic>;
      expect(message['content'], 'What is shown?');
      expect(message['images'], [
        base64Encode(firstBytes),
        base64Encode(secondBytes),
      ]);
      expect(responses.last.type, ChatResponseType.done);
    });

    test(
      'keeps text-only messages unchanged and appends text attachments',
      () async {
        final textFile = await File(
          '${tempDirectory.path}/notes.txt',
        ).writeAsString('attachment text');
        final interceptor = CapturingStreamInterceptor(['{"done":true}']);
        final service = OllamaChatService(Dio()..interceptors.add(interceptor));

        await service
            .sendMessage(
              server: _ollamaTestServer(),
              modelId: 'text-model',
              messages: [
                Message(
                  id: 'text-message',
                  conversationId: 'conversation',
                  role: MessageRole.user,
                  content: 'Summarize this',
                  attachmentPaths: [textFile.path],
                  createdAt: DateTime.now(),
                ),
              ],
              params: ChatParameters.defaults(),
            )
            .toList();

        final body = interceptor.capturedRequest!.data as Map<String, dynamic>;
        final message =
            (body['messages'] as List).single as Map<String, dynamic>;
        expect(
          message['content'],
          'Summarize this\n\n--- notes.txt ---\nattachment text',
        );
        expect(message.containsKey('images'), isFalse);
      },
    );

    test('skips missing images without aborting the request', () async {
      final interceptor = CapturingStreamInterceptor(['{"done":true}']);
      final service = OllamaChatService(Dio()..interceptors.add(interceptor));

      final responses = await service
          .sendMessage(
            server: _ollamaTestServer(),
            modelId: 'vision-model',
            messages: [
              Message(
                id: 'missing-image-message',
                conversationId: 'conversation',
                role: MessageRole.user,
                content: 'Continue without the missing image',
                attachmentPaths: ['${tempDirectory.path}/missing.png'],
                createdAt: DateTime.now(),
              ),
            ],
            params: ChatParameters.defaults(),
          )
          .toList();

      final body = interceptor.capturedRequest!.data as Map<String, dynamic>;
      final message = (body['messages'] as List).single as Map<String, dynamic>;
      expect(message['content'], 'Continue without the missing image');
      expect(message.containsKey('images'), isFalse);
      expect(responses.last.type, ChatResponseType.done);
    });

    test('surfaces Ollama native stream errors', () async {
      final interceptor = CapturingStreamInterceptor([
        '{"error":"this model does not support images"}',
      ]);
      final service = OllamaChatService(Dio()..interceptors.add(interceptor));

      final responses = await service
          .sendMessage(
            server: _ollamaTestServer(),
            modelId: 'vision-model',
            messages: [
              Message(
                id: 'failed-vision-message',
                conversationId: 'conversation',
                role: MessageRole.user,
                content: 'What is shown?',
                createdAt: DateTime.now(),
              ),
            ],
            params: ChatParameters.defaults(),
          )
          .toList();

      expect(responses, hasLength(1));
      expect(responses.single.type, ChatResponseType.error);
      final parsed = ChatApiError.tryParse(responses.single.content);
      expect(parsed, isNotNull);
      expect(
        parsed!.message,
        'The selected model does not support images. Choose a vision '
        'model such as llava, qwen2.5vl, gemma3, or llama3.2-vision.',
      );
    });

    test('decodes Ollama HTTP 400 error bodies', () async {
      final interceptor = StreamInterceptor([
        '{"error":"unable to decode image"}',
      ], statusCode: 400);
      final service = OllamaChatService(Dio()..interceptors.add(interceptor));

      final responses = await service
          .sendMessage(
            server: _ollamaTestServer(),
            modelId: 'qwen3-vl:2b',
            messages: [
              Message(
                id: 'http-error-message',
                conversationId: 'conversation',
                role: MessageRole.user,
                content: 'Describe the image',
                createdAt: DateTime.now(),
              ),
            ],
            params: ChatParameters.defaults(),
          )
          .toList();

      expect(responses, hasLength(1));
      expect(responses.single.type, ChatResponseType.error);
      final parsed = ChatApiError.tryParse(responses.single.content);
      expect(parsed, isNotNull);
      expect(
        parsed!.message,
        'The server could not decode the attached image. Try a smaller '
        'or different-format image, or enable image compression in Settings.',
      );
    });

    test(
      'decodes structured Ollama HTTP 400 error envelope with type tag',
      () async {
        final interceptor = StreamInterceptor([
          '{"error":{"code":400,"message":"request (4286 tokens) exceeds the available context size (4096 tokens), try increasing it","type":"exceed_context_size_error","n_prompt_tokens":4286,"n_ctx":4096}}',
        ], statusCode: 400);
        final service = OllamaChatService(Dio()..interceptors.add(interceptor));

        final responses = await service
            .sendMessage(
              server: _ollamaTestServer(),
              modelId: 'qwen3-vl:2b',
              messages: [
                Message(
                  id: 'context-error-message',
                  conversationId: 'conversation',
                  role: MessageRole.user,
                  content: 'Tell me a story',
                  createdAt: DateTime.now(),
                ),
              ],
              params: ChatParameters.defaults(),
            )
            .toList();

        expect(responses, hasLength(1));
        expect(responses.single.type, ChatResponseType.error);
        final parsed = ChatApiError.tryParse(responses.single.content);
        expect(parsed, isNotNull);
        expect(
          parsed!.message,
          'The conversation is longer than the model\'s context window. '
          'Increase `num_ctx` for the model or start a new chat.',
        );
        expect(parsed.type, 'exceed_context_size_error');
        expect(parsed.code, '400');
      },
    );
  });

  group('OpenAI-compatible attachment formatting', () {
    late Directory tempDirectory;

    setUp(() async {
      tempDirectory = await Directory.systemTemp.createTemp(
        'localmind_openai_attachment_test_',
      );
    });

    tearDown(() async {
      if (await tempDirectory.exists()) {
        await tempDirectory.delete(recursive: true);
      }
    });

    test('sends image attachments as base64 data-URL content parts', () async {
      // Minimal PNG and JPEG headers so mime-type detection is exercised.
      final pngBytes = [
        0x89,
        0x50,
        0x4e,
        0x47,
        0x0d,
        0x0a,
        0x1a,
        0x0a,
        0x01,
        0x02,
      ];
      final jpegBytes = [0xff, 0xd8, 0xff, 0xe0, 0x03, 0x04, 0x05];
      final png = await File(
        '${tempDirectory.path}/photo.png',
      ).writeAsBytes(pngBytes);
      final jpeg = await File(
        '${tempDirectory.path}/photo.jpg',
      ).writeAsBytes(jpegBytes);
      final interceptor = Capturing
          StreamInterceptor([
            'data: {"choices": [{"delta": {"content": "ok"}}]}',
            'data: [DONE]',
          ]),
        ;
      final service = OpenAICompatibleChatService(
        Dio()..interceptors.add(interceptor),
        imageCompressionEnabled: false,
      );

      final responses = await service
          .sendMessage(
            server: _openAiTestServer(),
            modelId: 'vision-model',
            messages: [
              Message(
                id: 'vision-message',
                conversationId: 'conversation',
                role: MessageRole.user,
                content: 'What is shown?',
                attachmentPaths: [png.path, jpeg.path],
                createdAt: DateTime.now(),
              ),
            ],
            params: ChatParameters.defaults(),
          )
          .toList();

      final body = interceptor.capturedRequest!.data as Map<String, dynamic>;
      final content = (body['messages'] as List).single['content'] as List;
      expect(content, hasLength(3));
      expect(content[0], {'type': 'text', 'text': 'What is shown?'});
      expect(content[1], {
        'type': 'image_url',
        'image_url': {'url': 'data:image/png;base64,${base64Encode(pngBytes)}'},
      });
      expect(content[2], {
        'type': 'image_url',
        'image_url': {
          'url': 'data:image/jpeg;base64,${base64Encode(jpegBytes)}',
        },
      });
      expect(responses.last.type, ChatResponseType.done);
    });

    test(
      'keeps messages without attachments as plain string content',
      () async {
        final interceptor = Capturing
          StreamInterceptor([
            'data: {"choices": [{"delta": {"content": "ok"}}]}',
            'data: [DONE]',
          ]),
        ;
        final service = OpenAICompatibleChatService(
          Dio()..interceptors.add(interceptor),
        );

        await service
            .sendMessage(
              server: _openAiTestServer(),
              modelId: 'text-model',
              messages: [
                Message(
                  id: 'text-message',
                  conversationId: 'conversation',
                  role: MessageRole.user,
                  content: 'hello',
                  createdAt: DateTime.now(),
                ),
              ],
              params: ChatParameters.defaults(),
            )
            .toList();

        final body = interceptor.capturedRequest!.data as Map<String, dynamic>;
        final message =
            (body['messages'] as List).single as Map<String, dynamic>;
        expect(message['content'], 'hello');
      },
    );

    test('inlines text attachment contents into the user message', () async {
      final textFile = await File(
        '${tempDirectory.path}/notes.md',
      ).writeAsString('Attachment text');
      final interceptor = Capturing
          StreamInterceptor([
            'data: {"choices": [{"delta": {"content": "ok"}}]}',
            'data: [DONE]',
          ]),
        ;
      final service = OpenAICompatibleChatService(
        Dio()..interceptors.add(interceptor),
      );

      await service
          .sendMessage(
            server: _openAiTestServer(),
            modelId: 'text-model',
            messages: [
              Message(
                id: 'text-message',
                conversationId: 'conversation',
                role: MessageRole.user,
                content: 'Summarize this',
                attachmentPaths: [textFile.path],
                createdAt: DateTime.now(),
              ),
            ],
            params: ChatParameters.defaults(),
          )
          .toList();

      final body = interceptor.capturedRequest!.data as Map<String, dynamic>;
      final message = (body['messages'] as List).single as Map<String, dynamic>;
      expect(
        message['content'],
        'Summarize this\n\n--- notes.md ---\nAttachment text',
      );
    });

    test(
      'skips missing image attachments without aborting the request',
      () async {
        final interceptor = Capturing
          StreamInterceptor([
            'data: {"choices": [{"delta": {"content": "ok"}}]}',
            'data: [DONE]',
          ]),
        ;
        final service = OpenAICompatibleChatService(
          Dio()..interceptors.add(interceptor),
        );

        final responses = await service
            .sendMessage(
              server: _openAiTestServer(),
              modelId: 'vision-model',
              messages: [
                Message(
                  id: 'missing-image-message',
                  conversationId: 'conversation',
                  role: MessageRole.user,
                  content: 'Continue without the missing image',
                  attachmentPaths: ['${tempDirectory.path}/missing.png'],
                  createdAt: DateTime.now(),
                ),
              ],
              params: ChatParameters.defaults(),
            )
            .toList();

        final body = interceptor.capturedRequest!.data as Map<String, dynamic>;
        final message =
            (body['messages'] as List).single as Map<String, dynamic>;
        expect(message['content'], 'Continue without the missing image');
        expect(responses.last.type, ChatResponseType.done);
      },
    );

    test(
      'sends only standard reasoning_effort when reasoning is enabled',
      () async {
        final interceptor = Capturing
          StreamInterceptor([
            'data: {"choices": [{"delta": {"content": "ok"}}]}',
            'data: [DONE]',
          ]),
        ;
        final service = OpenAICompatibleChatService(
          Dio()..interceptors.add(interceptor),
        );

        await service
            .sendMessage(
              server: _openAiTestServer(),
              modelId: 'o3-mini',
              messages: [
                Message(
                  id: 'u1',
                  conversationId: 'conversation',
                  role: MessageRole.user,
                  content: 'Hello',
                  createdAt: DateTime.now(),
                ),
              ],
              params: ChatParameters.defaults().copyWith(
                reasoningEnabled: true,
                reasoningEffort: ReasoningEffort.low,
              ),
            )
            .toList();

        final body = interceptor.capturedRequest!.data as Map<String, dynamic>;
        expect(body['reasoning_effort'], 'low');
        expect(body.containsKey('reasoning'), isFalse);
        expect(body.containsKey('thinking'), isFalse);
        expect(body.containsKey('think'), isFalse);
        expect(body.containsKey('enable_thinking'), isFalse);
      },
    );

    test(
      'sends only reasoning_effort:none when reasoning is disabled',
      () async {
        final interceptor = Capturing
          StreamInterceptor([
            'data: {"choices": [{"delta": {"content": "ok"}}]}',
            'data: [DONE]',
          ]),
        ;
        final service = OpenAICompatibleChatService(
          Dio()..interceptors.add(interceptor),
        );

        await service
            .sendMessage(
              server: _openAiTestServer(),
              modelId: 'deepseek-reasoner',
              messages: [
                Message(
                  id: 'u1',
                  conversationId: 'conversation',
                  role: MessageRole.user,
                  content: 'Hello',
                  createdAt: DateTime.now(),
                ),
              ],
              params: ChatParameters.defaults().copyWith(
                reasoningEnabled: false,
              ),
            )
            .toList();

        final body = interceptor.capturedRequest!.data as Map<String, dynamic>;
        expect(body['reasoning_effort'], 'none');
        expect(body.containsKey('reasoning'), isFalse);
        expect(body.containsKey('thinking'), isFalse);
        expect(body.containsKey('think'), isFalse);
        expect(body.containsKey('enable_thinking'), isFalse);
      },
    );

    test('omits reasoning keys when reasoning is unsupported (null)', () async {
      final interceptor = Capturing
          StreamInterceptor([
            'data: {"choices": [{"delta": {"content": "ok"}}]}',
            'data: [DONE]',
          ]),
        ;
      final service = OpenAICompatibleChatService(
        Dio()..interceptors.add(interceptor),
      );

      await service
          .sendMessage(
            server: _openAiTestServer(),
            modelId: 'meta-llama/Llama-3.1-8B-Instruct',
            messages: [
              Message(
                id: 'u1',
                conversationId: 'conversation',
                role: MessageRole.user,
                content: 'Hello',
                createdAt: DateTime.now(),
              ),
            ],
            params: ChatParameters.defaults(),
          )
          .toList();

      final body = interceptor.capturedRequest!.data as Map<String, dynamic>;
      expect(body.containsKey('reasoning_effort'), isFalse);
      expect(body.containsKey('reasoning'), isFalse);
      expect(body.containsKey('thinking'), isFalse);
      expect(body.containsKey('think'), isFalse);
      expect(body.containsKey('enable_thinking'), isFalse);
    });
  });

  group('OpenRouter attachment formatting', () {
    late Directory tempDirectory;

    setUp(() async {
      tempDirectory = await Directory.systemTemp.createTemp(
        'localmind_openrouter_attachment_test_',
      );
    });

    tearDown(() async {
      if (await tempDirectory.exists()) {
        await tempDirectory.delete(recursive: true);
      }
    });

    test('sends image attachments as base64 data-URL content parts', () async {
      final pngBytes = [
        0x89,
        0x50,
        0x4e,
        0x47,
        0x0d,
        0x0a,
        0x1a,
        0x0a,
        0x01,
        0x02,
      ];
      final png = await File(
        '${tempDirectory.path}/photo.png',
      ).writeAsBytes(pngBytes);
      final interceptor = Capturing
          StreamInterceptor([
            'data: {"choices": [{"delta": {"content": "ok"}}]}',
            'data: [DONE]',
          ]),
        ;
      final service = OpenRouterChatService(
        Dio()..interceptors.add(interceptor),
        imageCompressionEnabled: false,
      );

      final responses = await service
          .sendMessage(
            server: _openRouterTestServer(),
            modelId: 'vision-model',
            messages: [
              Message(
                id: 'vision-message',
                conversationId: 'conversation',
                role: MessageRole.user,
                content: 'What is shown?',
                attachmentPaths: [png.path],
                createdAt: DateTime.now(),
              ),
            ],
            params: ChatParameters.defaults(),
          )
          .toList();

      final body = interceptor.capturedRequest!.data as Map<String, dynamic>;
      final content = (body['messages'] as List).single['content'] as List;
      expect(content, hasLength(2));
      expect(content[0], {'type': 'text', 'text': 'What is shown?'});
      expect(content[1], {
        'type': 'image_url',
        'image_url': {'url': 'data:image/png;base64,${base64Encode(pngBytes)}'},
      });
      expect(responses.last.type, ChatResponseType.done);
    });

    test('inlines text attachment contents into the user message', () async {
      final textFile = await File(
        '${tempDirectory.path}/notes.txt',
      ).writeAsString('attachment text');
      final interceptor = Capturing
          StreamInterceptor([
            'data: {"choices": [{"delta": {"content": "ok"}}]}',
            'data: [DONE]',
          ]),
        ;
      final service = OpenRouterChatService(
        Dio()..interceptors.add(interceptor),
      );

      await service
          .sendMessage(
            server: _openRouterTestServer(),
            modelId: 'text-model',
            messages: [
              Message(
                id: 'text-message',
                conversationId: 'conversation',
                role: MessageRole.user,
                content: 'Summarize this',
                attachmentPaths: [textFile.path],
                createdAt: DateTime.now(),
              ),
            ],
            params: ChatParameters.defaults(),
          )
          .toList();

      final body = interceptor.capturedRequest!.data as Map<String, dynamic>;
      final message = (body['messages'] as List).single as Map<String, dynamic>;
      expect(
        message['content'],
        'Summarize this\n\n--- notes.txt ---\nattachment text',
      );
    });

    test('uses only OpenRouter reasoning configuration when enabled', () async {
      final interceptor = Capturing
          StreamInterceptor([
            'data: {"choices": [{"delta": {"content": "ok"}}]}',
            'data: [DONE]',
          ]),
        ;
      final service = OpenRouterChatService(
        Dio()..interceptors.add(interceptor),
      );

      await service
          .sendMessage(
            server: _openRouterTestServer(),
            modelId: 'openai/o3',
            messages: [
              Message(
                id: 'reasoning-message',
                conversationId: 'conversation',
                role: MessageRole.user,
                content: 'Think carefully',
                createdAt: DateTime.now(),
              ),
            ],
            params: ChatParameters.defaults().copyWith(
              reasoningEnabled: true,
              reasoningEffort: ReasoningEffort.high,
            ),
          )
          .toList();

      final body = interceptor.capturedRequest!.data as Map<String, dynamic>;
      expect(body['reasoning'], {'effort': 'high'});
      expect(body.containsKey('reasoning_effort'), isFalse);
      expect(body.containsKey('thinking'), isFalse);
      expect(body.containsKey('think'), isFalse);
      expect(body.containsKey('enable_thinking'), isFalse);
    });

    test('uses OpenRouter reasoning disable shape without aliases', () async {
      final interceptor = Capturing
          StreamInterceptor([
            'data: {"choices": [{"delta": {"content": "ok"}}]}',
            'data: [DONE]',
          ]),
        ;
      final service = OpenRouterChatService(
        Dio()..interceptors.add(interceptor),
      );

      await service
          .sendMessage(
            server: _openRouterTestServer(),
            modelId: 'deepseek/deepseek-reasoner',
            messages: [
              Message(
                id: 'reasoning-message',
                conversationId: 'conversation',
                role: MessageRole.user,
                content: 'Answer directly',
                createdAt: DateTime.now(),
              ),
            ],
            params: ChatParameters.defaults().copyWith(reasoningEnabled: false),
          )
          .toList();

      final body = interceptor.capturedRequest!.data as Map<String, dynamic>;
      expect(body['reasoning'], {'enabled': false});
      expect(body.containsKey('reasoning_effort'), isFalse);
      expect(body.containsKey('thinking'), isFalse);
      expect(body.containsKey('think'), isFalse);
      expect(body.containsKey('enable_thinking'), isFalse);
    });
  });

  group('OpenAI-compatible & OpenRouter assistant prefill handling', () {
    test(
      'strips trailing empty assistant when not continuing generation',
      () async {
        final interceptor = Capturing
          StreamInterceptor([
            'data: {"choices": [{"delta": {"content": "ok"}}]}',
            'data: [DONE]',
          ]),
        ;
        final service = OpenAICompatibleChatService(
          Dio()..interceptors.add(interceptor),
        );

        await service
            .sendMessage(
              server: _openAiTestServer(),
              modelId: 'text-model',
              messages: [
                Message(
                  id: 'u1',
                  conversationId: 'c',
                  role: MessageRole.user,
                  content: 'hi',
                  createdAt: DateTime.now(),
                ),
                Message(
                  id: 'a1',
                  conversationId: 'c',
                  role: MessageRole.assistant,
                  content: '',
                  createdAt: DateTime.now(),
                ),
              ],
              params: ChatParameters.defaults(),
            )
            .toList();

        final body = interceptor.capturedRequest!.data as Map<String, dynamic>;
        final msgs = (body['messages'] as List).cast<Map<String, dynamic>>();
        expect(msgs, hasLength(1));
        expect(msgs.last['role'], 'user');
      },
    );

    test(
      'keeps trailing assistant prefill when continuing generation (OpenRouter)',
      () async {
        final interceptor = Capturing
          StreamInterceptor([
            'data: {"choices": [{"delta": {"content": "ok"}}]}',
            'data: [DONE]',
          ]),
        ;
        final service = OpenRouterChatService(
          Dio()..interceptors.add(interceptor),
        );

        await service
            .sendMessage(
              server: _openRouterTestServer(),
              modelId: 'text-model',
              messages: [
                Message(
                  id: 'u1',
                  conversationId: 'c',
                  role: MessageRole.user,
                  content: 'hi',
                  createdAt: DateTime.now(),
                ),
                Message(
                  id: 'a1',
                  conversationId: 'c',
                  role: MessageRole.assistant,
                  content: 'Sure, ',
                  createdAt: DateTime.now(),
                ),
              ],
              params: ChatParameters.defaults(),
              continueGeneration: true,
            )
            .toList();

        final body = interceptor.capturedRequest!.data as Map<String, dynamic>;
        final msgs = (body['messages'] as List).cast<Map<String, dynamic>>();
        expect(msgs, hasLength(2));
        expect(msgs.last['role'], 'assistant');
        expect(msgs.last['content'], 'Sure, ');
      },
    );

    test('strips trailing empty assistant on OpenRouter too', () async {
      final interceptor = Capturing
          StreamInterceptor([
            'data: {"choices": [{"delta": {"content": "ok"}}]}',
            'data: [DONE]',
          ]),
        ;
      final service = OpenRouterChatService(
        Dio()..interceptors.add(interceptor),
      );

      await service
          .sendMessage(
            server: _openRouterTestServer(),
            modelId: 'text-model',
            messages: [
              Message(
                id: 'u1',
                conversationId: 'c',
                role: MessageRole.user,
                content: 'hi',
                createdAt: DateTime.now(),
              ),
              Message(
                id: 'a1',
                conversationId: 'c',
                role: MessageRole.assistant,
                content: '',
                createdAt: DateTime.now(),
              ),
            ],
            params: ChatParameters.defaults(),
          )
          .toList();

      final body = interceptor.capturedRequest!.data as Map<String, dynamic>;
      final msgs = (body['messages'] as List).cast<Map<String, dynamic>>();
      expect(msgs, hasLength(1));
      expect(msgs.last['role'], 'user');
    });
  });

  group('Ollama thinking control and prefill handling', () {
    test(
      'strips trailing empty assistant placeholder on normal generation',
      () async {
        final interceptor = CapturingStreamInterceptor(['{"done":true}']);
        final service = OllamaChatService(Dio()..interceptors.add(interceptor));

        await service
            .sendMessage(
              server: _ollamaTestServer(),
              modelId: 'qwen3.5:9b',
              messages: [
                Message(
                  id: 'u1',
                  conversationId: 'c',
                  role: MessageRole.user,
                  content: 'hi',
                  createdAt: DateTime.now(),
                ),
                Message(
                  id: 'a1',
                  conversationId: 'c',
                  role: MessageRole.assistant,
                  content: '',
                  createdAt: DateTime.now(),
                ),
              ],
              params: ChatParameters.defaults(),
            )
            .toList();

        final body = interceptor.capturedRequest!.data as Map<String, dynamic>;
        final msgs = (body['messages'] as List).cast<Map<String, dynamic>>();
        expect(msgs, hasLength(1));
        expect(msgs.single['role'], 'user');
      },
    );

    test('keeps non-empty assistant prefill when continuing', () async {
      final interceptor = CapturingStreamInterceptor(['{"done":true}']);
      final service = OllamaChatService(Dio()..interceptors.add(interceptor));

      await service
          .sendMessage(
            server: _ollamaTestServer(),
            modelId: 'qwen3.5:9b',
            messages: [
              Message(
                id: 'u1',
                conversationId: 'c',
                role: MessageRole.user,
                content: 'hi',
                createdAt: DateTime.now(),
              ),
              Message(
                id: 'a1',
                conversationId: 'c',
                role: MessageRole.assistant,
                content: 'Sure, ',
                createdAt: DateTime.now(),
              ),
            ],
            params: ChatParameters.defaults(),
            continueGeneration: true,
          )
          .toList();

      final body = interceptor.capturedRequest!.data as Map<String, dynamic>;
      final msgs = (body['messages'] as List).cast<Map<String, dynamic>>();
      expect(msgs, hasLength(2));
      expect(msgs.last['role'], 'assistant');
      expect(msgs.last['content'], 'Sure, ');
    });

    test('sends think:false for binary model when disabled', () async {
      final interceptor = CapturingStreamInterceptor(['{"done":true}']);
      final service = OllamaChatService(Dio()..interceptors.add(interceptor));

      await service
          .sendMessage(
            server: _ollamaTestServer(),
            modelId: 'qwen3.5:9b',
            messages: [
              Message(
                id: 'u1',
                conversationId: 'c',
                role: MessageRole.user,
                content: 'hi',
                createdAt: DateTime.now(),
              ),
            ],
            params: ChatParameters.defaults().copyWith(
              reasoningEnabled: false,
              reasoningAllowedOptions: const ['off', 'on'],
            ),
          )
          .toList();

      final body = interceptor.capturedRequest!.data as Map<String, dynamic>;
      expect(body['think'], isFalse);
      expect(body.containsKey('reasoning'), isFalse);
      expect(body.containsKey('reasoning_effort'), isFalse);
      expect(body.containsKey('enable_thinking'), isFalse);
    });

    test('sends think:true for binary model when enabled', () async {
      final interceptor = CapturingStreamInterceptor(['{"done":true}']);
      final service = OllamaChatService(Dio()..interceptors.add(interceptor));

      await service
          .sendMessage(
            server: _ollamaTestServer(),
            modelId: 'qwen3.5:9b',
            messages: [
              Message(
                id: 'u1',
                conversationId: 'c',
                role: MessageRole.user,
                content: 'hi',
                createdAt: DateTime.now(),
              ),
            ],
            params: ChatParameters.defaults().copyWith(
              reasoningEnabled: true,
              reasoningEffort: ReasoningEffort.low,
              reasoningAllowedOptions: const ['off', 'on'],
            ),
          )
          .toList();

      final body = interceptor.capturedRequest!.data as Map<String, dynamic>;
      expect(body['think'], isTrue);
      expect(body.containsKey('reasoning'), isFalse);
      expect(body.containsKey('reasoning_effort'), isFalse);
      expect(body.containsKey('enable_thinking'), isFalse);
    });

    test('omits think when reasoning is unsupported', () async {
      final interceptor = CapturingStreamInterceptor(['{"done":true}']);
      final service = OllamaChatService(Dio()..interceptors.add(interceptor));

      await service
          .sendMessage(
            server: _ollamaTestServer(),
            modelId: 'llama3.2:3b',
            messages: [
              Message(
                id: 'u1',
                conversationId: 'c',
                role: MessageRole.user,
                content: 'hi',
                createdAt: DateTime.now(),
              ),
            ],
            params: ChatParameters.defaults(),
          )
          .toList();

      final body = interceptor.capturedRequest!.data as Map<String, dynamic>;
      expect(body.containsKey('think'), isFalse);
      expect(body.containsKey('reasoning'), isFalse);
      expect(body.containsKey('reasoning_effort'), isFalse);
      expect(body.containsKey('enable_thinking'), isFalse);
    });

    test('sends granular level for GPT-OSS when enabled', () async {
      final interceptor = CapturingStreamInterceptor(['{"done":true}']);
      final service = OllamaChatService(Dio()..interceptors.add(interceptor));

      await service
          .sendMessage(
            server: _ollamaTestServer(),
            modelId: 'gpt-oss:20b',
            messages: [
              Message(
                id: 'u1',
                conversationId: 'c',
                role: MessageRole.user,
                content: 'hi',
                createdAt: DateTime.now(),
              ),
            ],
            params: ChatParameters.defaults().copyWith(
              reasoningEnabled: true,
              reasoningEffort: ReasoningEffort.medium,
              reasoningAllowedOptions: const ['low', 'medium', 'high'],
            ),
          )
          .toList();

      final body = interceptor.capturedRequest!.data as Map<String, dynamic>;
      expect(body['think'], 'medium');
      expect(body.containsKey('reasoning'), isFalse);
      expect(body.containsKey('reasoning_effort'), isFalse);
      expect(body.containsKey('enable_thinking'), isFalse);
    });

    test('streams separate reasoning and content from one chunk', () async {
      final interceptor = CapturingStreamInterceptor([
        '{"message":{"thinking":"Let me think","content":"Final answer"},"done":false}',
        '{"done":true}',
      ]);
      final service = OllamaChatService(Dio()..interceptors.add(interceptor));

      final responses = await service
          .sendMessage(
            server: _ollamaTestServer(),
            modelId: 'qwen3.5:9b',
            messages: [
              Message(
                id: 'u1',
                conversationId: 'c',
                role: MessageRole.user,
                content: 'hi',
                createdAt: DateTime.now(),
              ),
            ],
            params: ChatParameters.defaults(),
          )
          .toList();

      expect(responses, hasLength(3));
      expect(responses[0].type, ChatResponseType.reasoning);
      expect(responses[0].reasoningContent, 'Let me think');
      expect(responses[1].type, ChatResponseType.message);
      expect(responses[1].content, 'Final answer');
      expect(responses[2].type, ChatResponseType.done);
    });
  });
}

Server _openAiTestServer() {
  return Server(
    id: 'test-openai',
    name: 'Test OpenAI',
    type: ServerType.openAICompatible,
    host: 'localhost',
    port: 8080,
    createdAt: DateTime.now(),
    lastConnectedAt: DateTime.now(),
  );
}

Server _openRouterTestServer() {
  return Server(
    id: 'test-openrouter',
    name: 'Test OpenRouter',
    type: ServerType.openRouter,
    host: 'localhost',
    port: 8080,
    createdAt: DateTime.now(),
    lastConnectedAt: DateTime.now(),
  );
}

Server _ollamaTestServer() {
  return Server(
    id: 'test-ollama',
    name: 'Test Ollama',
    type: ServerType.ollama,
    host: 'localhost',
    port: 11434,
    createdAt: DateTime.now(),
    lastConnectedAt: DateTime.now(),
  );
}
