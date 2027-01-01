import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:localmind/core/models/enums.dart';
import 'package:localmind/core/providers/app_providers.dart';
import 'package:localmind/core/providers/chat_background_service_provider.dart';
import 'package:localmind/core/providers/storage_providers.dart';
import 'package:localmind/core/services/chat_background_service.dart';
import 'package:localmind/features/chat/data/chat_service.dart';
import 'package:localmind/features/chat/data/models/chat_parameters.dart';
import 'package:localmind/features/chat/data/models/live_generation.dart';
import 'package:localmind/features/chat/data/models/message.dart' show Message;
import 'package:localmind/features/chat/data/tools/tool_definition.dart';
import 'package:localmind/features/chat/data/tools/tool_grant.dart';
import 'package:localmind/features/chat/data/tools/tool_event.dart';
import 'package:localmind/features/chat/data/tools/tool_registry.dart';
import 'package:localmind/features/chat/data/tools/web/web_search_client.dart';
import 'package:localmind/features/chat/data/tools/web/web_search_service.dart';
import 'package:localmind/features/chat/data/tools/web/web_tool_provider.dart';
import 'package:localmind/features/chat/providers/chat_mcp_providers.dart';
import 'package:localmind/features/chat/providers/chat_notifier.dart';
import 'package:localmind/features/chat/providers/chat_params_providers.dart';
import 'package:localmind/features/chat/providers/chat_service_providers.dart';
import 'package:localmind/features/chat/providers/model_selection_providers.dart';

import 'package:localmind/features/chat/providers/tool_grant_providers.dart';
import 'package:localmind/features/chat/providers/tooling_providers.dart';
import 'package:localmind/features/chat/providers/turn_instruction_provider.dart';
import 'package:localmind/features/chat/utils/tool_activity.dart';
import 'package:localmind/features/chat/utils/tool_result_content.dart';
import 'package:localmind/features/conversations/data/models/conversation.dart';
import 'package:localmind/features/conversations/providers/conversation_providers.dart'
    as conv;
import 'package:localmind/features/servers/data/models/server.dart';
import 'package:localmind/features/servers/providers/server_providers.dart';
import 'package:localmind/features/settings/data/models/app_settings.dart';
import 'package:localmind/features/voice_mode/providers/voice_mode_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late _ControllableChatService chatService;
  late _TestChatBackgroundService bgService;
  late _TestMcpToolProvider mcpTools;
  late _OptionalToolProvider extraTools;
  late ProviderContainer container;
  late _BackgroundTestChatNotifier notifier;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    chatService = _ControllableChatService();
    bgService = _TestChatBackgroundService();
    mcpTools = _TestMcpToolProvider();
    extraTools = _OptionalToolProvider();
    container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(prefs),
        activeServerProvider.overrideWith(_RemoteServerNotifier.new),
        activeChatTargetProvider.overrideWithValue(
          ActiveChatTarget(
            server: _remoteServer,
            selectedModel: null,
            effectiveModelId: 'model',
            modelLabel: 'Model',
          ),
        ),
        chatProvider.overrideWith(_BackgroundTestChatNotifier.new),
        chatServiceProvider.overrideWithValue(chatService),
        chatServiceFactoryProvider.overrideWithValue((_) => chatService),
        chatParamsProvider.overrideWithValue(ChatParameters.defaults()),
        chatMcpConfigProvider.overrideWith(_DisabledMcpNotifier.new),
        toolRegistryProvider.overrideWithValue(
          ToolRegistry(providers: [mcpTools, extraTools]),
        ),
        chatBackgroundServiceProvider.overrideWithValue(bgService),
        settingsProvider.overrideWith(_TestSettingsNotifier.new),
        voiceModeProvider.overrideWith(_IdleVoiceModeNotifier.new),
        conv.conversationsProvider.overrideWith(_FakeConversationsNotifier.new),
      ],
    );
    await container.read(conv.conversationsProvider.future);
    notifier =
        container.read(chatProvider.notifier) as _BackgroundTestChatNotifier;
  });

  tearDown(() => container.dispose());

  Future<void> startReplyInA() async {
    await notifier.loadConversation(_conversationA);
    await notifier.continueFromMessage('a-assistant');
    await _pump();
    expect(chatService.controllers, hasLength(1));
    chatService.emit('Hello');
    await _pump();
  }

  PendingToolApproval pendingApproval() =>
      container.read(chatProvider).pendingToolApproval!;

  /// Ends the current reply with a call to [tool] and approves it.
  Future<void> callAndApprove(String tool) async {
    chatService.emitToolResult(tool, null);
    await chatService.finish();
    await _pump();
    expect(
      container.read(chatProvider).pendingToolApproval?.toolCall.name,
      tool,
    );
    notifier.approveTool(pendingApproval(), true);
    await _pump();
  }

  test('a one-reply instruction reaches only the next request', () async {
    String systemOf(List<Message> request) => request
        .where((m) => m.role == MessageRole.system)
        .map((m) => m.content)
        .join('\n');

    await notifier.loadConversation(_conversationA);
    container.read(turnInstructionProvider.notifier).set('Answer in French');

    await notifier.sendMessage('First');
    await _pump();
    expect(chatService.requests, hasLength(1));
    expect(
      systemOf(chatService.requests.single),
      contains('For this reply only: Answer in French'),
    );
    expect(container.read(turnInstructionProvider), isNull);
    chatService.emit('Bonjour');
    await chatService.finish();
    await _pump();

    await notifier.sendMessage('Second');
    await _pump();
    expect(chatService.requests, hasLength(2));
    expect(systemOf(chatService.requests.last), isNot(contains('French')));
    await chatService.finish();
    await _pump();
  });

  for (final retry in [false, true]) {
    test('an image processing event is shown until the first token on '
        '${retry ? 'retry' : 'send'}', () async {
      await notifier.loadConversation(_conversationA);
      if (retry) {
        await notifier.retryMessage('a-assistant');
      } else {
        await notifier.sendMessage('What is in this picture?');
      }
      await _pump();
      chatService.controllers.last.add(
        const ChatResponse(type: ChatResponseType.processingImage),
      );
      await _pump();

      var state = container.read(chatProvider);
      expect(state.liveGeneration?.isProcessingImage, isTrue);
      expect(state.liveGeneration?.phase, LiveGenerationPhase.processingPrompt);
      expect(state.liveGeneration?.firstTokenAt, isNull);
      expect(state.streamingMessage?.isProcessing, isFalse);

      chatService.emit('A kite.');
      await _pump();

      expect(
        container.read(chatProvider).liveGeneration?.phase,
        LiveGenerationPhase.generating,
      );
      await chatService.finish();
      await _pump();
      state = container.read(chatProvider);
      expect(state.messages.last.content, 'A kite.');
      expect(state.messages.last.isProcessing, isFalse);
    });
  }

  for (final retry in [false, true]) {
    test(
      'MCP tool results and final reply survive ${retry ? 'retry' : 'send'}',
      () async {
        await notifier.loadConversation(_conversationA);
        container.read(chatMcpConfigProvider.notifier).setEnabled(true);
        if (retry) {
          await notifier.retryMessage('a-assistant');
        } else {
          await notifier.sendMessage('Check my tools.');
        }
        chatService.emitToolResult('first_tool', 'First result');
        chatService.emitToolResult('second_tool', 'Second result');
        await chatService.finish();
        await _pump();

        final conversations =
            container.read(conv.conversationsProvider.notifier)
                as _FakeConversationsNotifier;
        expect(conversations.countedPrompts, isEmpty);
        expect(chatService.controllers, hasLength(2));
        final followUp = chatService.requests.last;
        final callTurn = followUp.singleWhere(
          (message) => message.toolCalls != null,
        );
        final results = followUp.where(
          (message) => message.role == MessageRole.tool,
        );
        expect(results.map((message) => message.content), [
          'First result',
          'Second result',
        ]);
        expect(
          results.map((message) => message.toolCallId),
          callTurn.toolCalls!.map((call) => call.id),
        );

        chatService.emit('Here is the answer.');
        await chatService.finish();
        await _pump();

        final state = container.read(chatProvider);
        expect(state.isStreaming, isFalse);
        expect(state.messages.last.content, 'Here is the answer.');
        expect(conversations.countedPrompts, [_conversationA.id]);
        expect(
          notifier.saved
              .lastWhere((message) => message.id == callTurn.id)
              .toolCalls,
          hasLength(2),
        );
        await notifier.sendMessage('Follow-up question.');
        expect(
          chatService.requests.last.map((message) => message.content),
          contains('Here is the answer.'),
        );
        await chatService.finish();
        await _pump();
      },
    );
  }

  test(
    'MCP with zero tools keeps normal chat history and flags an empty retry',
    () async {
      await notifier.loadConversation(_conversationA);
      container.read(chatMcpConfigProvider.notifier).setEnabled(true);
      await notifier.sendMessage('Follow-up question.');

      expect(chatService.offeredTools.single, isEmpty);
      expect(
        chatService.requests.single.map((message) => message.content),
        containsAllInOrder(['Hi A', 'Hey', 'Follow-up question.']),
      );
      chatService.emit('An answer');
      await chatService.finish();
      await _pump();

      final reply = container.read(chatProvider).messages.last;
      await notifier.retryMessage(reply.id);
      await chatService.finish();
      await _pump();

      final retry = container.read(chatProvider).messages.last;
      expect(retry.status, MessageStatus.error);
      expect(retry.errorMessage, contains('empty reply'));
    },
  );

  test(
    'retry executes an approved MCP tool and offers the tools again',
    () async {
      mcpTools.enabled = true;
      await notifier.loadConversation(_conversationA);
      container.read(chatMcpConfigProvider.notifier).setEnabled(true);
      await notifier.retryMessage('a-assistant');
      expect(chatService.offeredTools.single?.single.name, 'lookup');

      chatService.emitToolResult('lookup', null);
      await chatService.finish();
      await _pump();
      expect(container.read(chatProvider).pendingToolApproval, isNotNull);
      notifier.approveTool(pendingApproval(), true);
      await _pump();

      expect(mcpTools.executed, ['lookup']);
      expect(chatService.offeredTools.last?.single.name, 'lookup');
      expect(
        chatService.requests.last
            .singleWhere((message) => message.role == MessageRole.tool)
            .content,
        'Lookup result',
      );
      chatService.emit('Answer based on the lookup.');
      await chatService.finish();
      await _pump();
      expect(
        container.read(chatProvider).messages.last.content,
        'Answer based on the lookup.',
      );
    },
  );

  test('a tool follow-up can call another tool (#177)', () async {
    mcpTools
      ..enabled = true
      ..toolNames = ['lookup', 'fetch'];
    await notifier.loadConversation(_conversationA);
    container.read(chatMcpConfigProvider.notifier).setEnabled(true);
    await notifier.sendMessage('Look it up, then fetch it.');

    await callAndApprove('lookup');
    expect(chatService.requests, hasLength(2));
    await callAndApprove('fetch');

    expect(mcpTools.executed, ['lookup', 'fetch']);
    expect(chatService.requests, hasLength(3));
    final request = chatService.requests.last;
    final callTurns = request
        .where((message) => message.toolCalls != null)
        .toList();
    final results = request
        .where((message) => message.role == MessageRole.tool)
        .toList();
    expect(callTurns.map((message) => message.toolCalls!.single.toolName), [
      'lookup',
      'fetch',
    ]);
    expect(results.map((message) => message.content), [
      'Lookup result',
      'Fetch result',
    ]);
    expect(
      results.map((message) => message.toolCallId),
      callTurns.map((message) => message.toolCalls!.single.id),
    );
    // Each result follows the turn that asked for it.
    expect(
      results.map(request.indexOf),
      callTurns.map((message) => request.indexOf(message) + 1),
    );

    chatService.emit('Answer from the fetched page.');
    await chatService.finish();
    await _pump();

    final state = container.read(chatProvider);
    expect(state.isStreaming, isFalse);
    expect(state.messages.last.content, 'Answer from the fetched page.');
    final conversations =
        container.read(conv.conversationsProvider.notifier)
            as _FakeConversationsNotifier;
    expect(conversations.countedPrompts, [_conversationA.id]);
  });

  /// Ends the current reply with a call to [tool], which must run without
  /// an approval prompt.
  Future<void> callWithoutPrompt(String tool) async {
    final ranBefore = mcpTools.executed.length;
    chatService.emitToolResult(tool, null);
    await chatService.finish();
    await _pump();
    expect(container.read(chatProvider).pendingToolApproval, isNull);
    expect(mcpTools.executed, hasLength(ranBefore + 1));
    expect(mcpTools.executed.last, tool);
  }

  Future<void> answerAndFinish() async {
    chatService.emit('Done.');
    await chatService.finish();
    await _pump();
  }

  test('a tool call shows on the reply while it waits and runs', () async {
    mcpTools.enabled = true;
    await notifier.loadConversation(_conversationA);
    container.read(chatMcpConfigProvider.notifier).setEnabled(true);
    await notifier.sendMessage('Look it up.');

    chatService.emit('Let me look.');
    chatService.emitToolResult('lookup', null);
    await chatService.finish();
    await _pump();

    // Waiting for approval: the reply already carries the call.
    final waiting = container.read(chatProvider).streamingMessage!;
    expect(waiting.content, 'Let me look.');
    expect(waiting.toolEvents!.map((e) => e.toolName).toSet(), {'lookup'});
    expect(waiting.toolEvents!.last.status, ToolEventStatus.requested);

    notifier.approveTool(pendingApproval(), true);
    await _pump();
    await answerAndFinish();

    final turns = container.read(chatProvider).messages;
    final callTurn = turns.firstWhere((m) => m.toolCalls != null);
    expect(callTurn.toolEvents!.last.status, ToolEventStatus.completed);
    expect(turns.last.content, 'Done.');
  });

  test('always accept in one conversation stops asking there only', () async {
    mcpTools
      ..enabled = true
      ..toolNames = ['lookup', 'fetch'];
    await notifier.loadConversation(_conversationA);
    container.read(chatMcpConfigProvider.notifier).setEnabled(true);
    await notifier.sendMessage('Look it up twice, then fetch.');

    chatService.emitToolResult('lookup', null);
    await chatService.finish();
    await _pump();
    expect(container.read(chatProvider).pendingToolApproval, isNotNull);
    notifier.approveToolAlways(pendingApproval(), everywhere: false);
    await _pump();
    expect(mcpTools.executed, ['lookup']);
    expect(container.read(settingsProvider).conversationAutoApprovedTools, {
      _conversationA.id: [mcpTools.grantFor('lookup')],
    });
    expect(container.read(settingsProvider).autoApprovedTools, isEmpty);

    // The same tool runs without a prompt; another tool still asks.
    await callWithoutPrompt('lookup');
    await callAndApprove('fetch');
    await answerAndFinish();

    // Another conversation still asks for it.
    await notifier.loadConversation(_conversationB);
    container.read(chatMcpConfigProvider.notifier).setEnabled(true);
    await notifier.sendMessage('Look it up.');
    await callAndApprove('lookup');
    await answerAndFinish();
  });

  test('always accept everywhere stops asking in every conversation', () async {
    mcpTools.enabled = true;
    await notifier.loadConversation(_conversationA);
    container.read(chatMcpConfigProvider.notifier).setEnabled(true);
    await notifier.sendMessage('Look it up.');

    chatService.emitToolResult('lookup', null);
    await chatService.finish();
    await _pump();
    notifier.approveToolAlways(pendingApproval(), everywhere: true);
    await _pump();
    expect(mcpTools.executed, ['lookup']);
    expect(container.read(settingsProvider).autoApprovedTools, [
      mcpTools.grantFor('lookup'),
    ]);
    await callWithoutPrompt('lookup');
    await answerAndFinish();

    await notifier.loadConversation(_conversationB);
    container.read(chatMcpConfigProvider.notifier).setEnabled(true);
    await notifier.sendMessage('Look it up.');
    await callWithoutPrompt('lookup');
    await answerAndFinish();

    // Asking again is one setting away.
    container
        .read(settingsProvider.notifier)
        .setToolAutoApproved(mcpTools.grantFor('lookup'), false);
    await notifier.sendMessage('Once more.');
    await callAndApprove('lookup');
    await answerAndFinish();
  });

  test('always accept covers one server\'s tool, not its namesakes', () async {
    mcpTools.enabled = true;
    await notifier.loadConversation(_conversationA);
    container.read(chatMcpConfigProvider.notifier).setEnabled(true);
    await notifier.sendMessage('Look it up.');

    chatService.emitToolResult('lookup', null);
    await chatService.finish();
    await _pump();
    expect(pendingApproval().grant, mcpTools.grantFor('lookup'));
    notifier.approveToolAlways(pendingApproval(), everywhere: true);
    await _pump();
    await callWithoutPrompt('lookup');

    // Another server with a tool of that name is asked about.
    mcpTools.serverLabel = 'Other server';
    await callAndApprove('lookup');

    // So is the same label once it points somewhere else.
    mcpTools
      ..serverLabel = 'Test server'
      ..serverUrl = 'http://elsewhere.test/mcp';
    await callAndApprove('lookup');

    // And a tool of that name from another kind of provider.
    mcpTools
      ..serverUrl = 'http://tools.test/mcp'
      ..providerType = ToolProviderType.builtIn;
    await callAndApprove('lookup');

    mcpTools.providerType = ToolProviderType.mcp;
    await callWithoutPrompt('lookup');
    await answerAndFinish();
    expect(container.read(settingsProvider).autoApprovedTools, hasLength(1));
  });

  test('a call to a tool no provider has cannot be always accepted', () async {
    mcpTools.enabled = true;
    await notifier.loadConversation(_conversationA);
    container.read(chatMcpConfigProvider.notifier).setEnabled(true);
    await notifier.sendMessage('Look it up.');

    chatService.emitToolResult('missing', null);
    await chatService.finish();
    await _pump();
    expect(pendingApproval().grant, isNull);
    notifier.approveToolAlways(pendingApproval(), everywhere: true);
    await _pump();

    expect(container.read(settingsProvider).autoApprovedTools, isEmpty);
    expect(
      container.read(settingsProvider).conversationAutoApprovedTools,
      isEmpty,
    );
    // The call found no tool to run, and the model is told so.
    expect(mcpTools.executed, isEmpty);
    expect(
      chatService.requests.last
          .singleWhere((message) => message.role == MessageRole.tool)
          .content,
      'Error: Tool not found',
    );
    await answerAndFinish();
    expect(container.read(chatProvider).isStreaming, isFalse);
  });

  test('an answer to a request that timed out reaches no other request and '
      'grants nothing', () async {
    notifier.toolApprovalTimeout = const Duration(milliseconds: 40);
    mcpTools
      ..enabled = true
      ..toolNames = ['lookup', 'fetch'];
    await notifier.loadConversation(_conversationA);
    container.read(chatMcpConfigProvider.notifier).setEnabled(true);
    await notifier.sendMessage('Look it up, and fetch.');

    chatService.emitToolResult('lookup', null);
    chatService.emitToolResult('fetch', null);
    await chatService.finish();
    await _pump();
    final first = pendingApproval();
    expect(first.toolCall.name, 'lookup');
    expect(first.isOpen, isTrue);
    var firstClosed = false;
    unawaited(first.closed.then((_) => firstClosed = true));

    // Nobody answers. The first request times out and the reply moves on to
    // the second call while the first dialog could still be on screen.
    await Future<void>.delayed(const Duration(milliseconds: 60));
    await _pump();
    expect(first.isOpen, isFalse);
    expect(firstClosed, isTrue);
    final second = pendingApproval();
    expect(second.toolCall.name, 'fetch');

    // Every answer the stale dialog can give is dropped.
    notifier.approveToolAlways(first, everywhere: true);
    notifier.approveToolAlways(first, everywhere: false);
    notifier.approveTool(first, true);
    await _pump();
    final settings = container.read(settingsProvider);
    expect(settings.autoApprovedTools, isEmpty);
    expect(settings.conversationAutoApprovedTools, isEmpty);
    expect(mcpTools.executed, isEmpty);
    expect(second.isOpen, isTrue);
    expect(identical(pendingApproval(), second), isTrue);

    notifier.approveTool(second, true);
    await _pump();
    expect(mcpTools.executed, ['fetch']);
    await answerAndFinish();
  });

  test('always accept in a temporary chat is kept in memory and can be '
      'undone', () async {
    mcpTools.enabled = true;
    notifier.setTemporaryMode(true);
    container.read(chatMcpConfigProvider.notifier).setEnabled(true);
    await notifier.sendMessage('Look it up.');

    chatService.emitToolResult('lookup', null);
    await chatService.finish();
    await _pump();
    expect(pendingApproval().persisted, isFalse);
    notifier.approveToolAlways(pendingApproval(), everywhere: false);
    await _pump();

    final chatId = notifier.openConversationId!;
    final grant = mcpTools.grantFor('lookup');
    expect(container.read(temporaryChatToolGrantsProvider), {
      chatId: {grant},
    });
    expect(
      container.read(settingsProvider).conversationAutoApprovedTools,
      isEmpty,
    );
    await callWithoutPrompt('lookup');

    container
        .read(temporaryChatToolGrantsProvider.notifier)
        .setGranted(chatId, grant, false);
    expect(container.read(temporaryChatToolGrantsProvider), isEmpty);
    await callAndApprove('lookup');
    await answerAndFinish();
  });

  // The default limit, then limits the user set on the MCP page.
  for (final limit in [null, 2, 9]) {
    final rounds = limit ?? AppSettings.defaultMaxToolRounds;
    test('the request after tool round $rounds offers no tools', () async {
      if (limit != null) {
        container.read(settingsProvider.notifier).setMaxToolRounds(limit);
      }
      mcpTools.enabled = true;
      await notifier.loadConversation(_conversationA);
      container.read(chatMcpConfigProvider.notifier).setEnabled(true);
      await notifier.sendMessage('Keep looking.');

      bool toldOfLimit(List<Message> request) => request.any(
        (message) => message.content.contains(ChatNotifier.toolLimitNote),
      );

      for (var round = 0; round < rounds; round++) {
        expect(chatService.offeredTools.last?.single.name, 'lookup');
        expect(toldOfLimit(chatService.requests.last), isFalse);
        await callAndApprove('lookup');
      }
      expect(mcpTools.executed, hasLength(rounds));
      expect(chatService.requests, hasLength(rounds + 1));
      expect(chatService.offeredTools.last, isEmpty);
      // The model is told why, with the last result, in the request only.
      final lastResult = chatService.requests.last.lastWhere(
        (message) => message.role == MessageRole.tool,
      );
      expect(lastResult.content, endsWith(ChatNotifier.toolLimitNote));
      expect(
        chatService.requests.last.where(
          (message) => message.content.contains(ChatNotifier.toolLimitNote),
        ),
        hasLength(1),
      );
      expect(
        notifier.saved.any(
          (message) => message.content.contains(ChatNotifier.toolLimitNote),
        ),
        isFalse,
      );

      // A call the model still makes is not run; its text ends the reply.
      chatService.emit('Final answer.');
      chatService.emitToolResult('lookup', null);
      await chatService.finish();
      await _pump();

      final state = container.read(chatProvider);
      expect(state.pendingToolApproval, isNull);
      expect(state.isStreaming, isFalse);
      expect(state.messages.last.content, 'Final answer.');
      expect(mcpTools.executed, hasLength(rounds));
      expect(chatService.requests, hasLength(rounds + 1));
    });
  }

  test('a finished reply is the last thing saved for it, after any checkpoint '
      'still queued', () async {
    await notifier.loadConversation(_conversationA);
    await notifier.retryMessage('a-assistant');
    await _pump();

    // Enough of the reply to queue a checkpoint, then a little more that
    // only the final save has.
    for (var chunk = 0; chunk < 24; chunk++) {
      chatService.emit('word$chunk ');
    }
    await _pump();
    final replyId = container.read(chatProvider).streamingMessage!.id;
    expect(
      notifier.queuedCheckpoints.where((message) => message.id == replyId),
      hasLength(1),
    );
    chatService.emit('the end.');
    await chatService.finish();
    await _pump();

    // The save service's timer writes whatever is still queued a moment
    // later. That must not put an older copy over the finished reply.
    await notifier.flushCheckpoints();

    final lastWrite = notifier.writes.lastWhere((m) => m.id == replyId);
    expect(lastWrite.status, MessageStatus.complete);
    expect(lastWrite.content, endsWith('the end.'));
  });

  test('two calls to one tool in a turn both run', () async {
    mcpTools.enabled = true;
    await notifier.loadConversation(_conversationA);
    container.read(chatMcpConfigProvider.notifier).setEnabled(true);
    await notifier.retryMessage('a-assistant');

    chatService.emitToolResult('lookup', null, arguments: {'key': 'a'});
    chatService.emitToolResult('lookup', null, arguments: {'key': 'b'});
    await chatService.finish();
    await _pump();
    for (final key in ['a', 'b']) {
      final pending = container.read(chatProvider).pendingToolApproval;
      expect(pending?.toolCall.arguments, {'key': key});
      notifier.approveTool(pendingApproval(), true);
      await _pump();
    }

    expect(mcpTools.executedArguments, [
      {'key': 'a'},
      {'key': 'b'},
    ]);
    // Each result goes back to the model under its own call id.
    final followUp = chatService.requests.last;
    final results = followUp
        .where((message) => message.role == MessageRole.tool)
        .toList();
    expect(results.map((message) => message.content), [
      'Lookup result for a',
      'Lookup result for b',
    ]);
    expect(results.map((message) => message.toolCallId).toSet(), hasLength(2));
    final calls = followUp
        .lastWhere((message) => message.toolCalls?.isNotEmpty ?? false)
        .toolCalls!;
    expect(calls.map((call) => call.id), [
      for (final result in results) result.toolCallId,
    ]);
    expect(calls.map((call) => call.arguments), [
      {'key': 'a'},
      {'key': 'b'},
    ]);
  });

  test('a call reported twice still runs once', () async {
    mcpTools.enabled = true;
    await notifier.loadConversation(_conversationA);
    container.read(chatMcpConfigProvider.notifier).setEnabled(true);
    await notifier.retryMessage('a-assistant');

    // The same call again, with its arguments in another order.
    chatService.emitToolResult(
      'lookup',
      null,
      arguments: {'key': 'a', 'limit': 5},
    );
    chatService.emitToolResult(
      'lookup',
      null,
      arguments: {'limit': 5, 'key': 'a'},
    );
    await chatService.finish();
    await _pump();
    notifier.approveTool(pendingApproval(), true);
    await _pump();

    expect(container.read(chatProvider).pendingToolApproval, isNull);
    expect(mcpTools.executed, ['lookup']);
  });

  /// The results in the last request, after checking that every call in it
  /// has exactly one, under its own id.
  List<String> sentResults() {
    final request = chatService.requests.last;
    final callIds = [
      for (final message in request)
        for (final call in message.toolCalls ?? const []) call.id,
    ];
    final results = request
        .where((message) => message.role == MessageRole.tool)
        .toList();
    expect(results.map((message) => message.toolCallId), callIds);
    expect(callIds.toSet(), hasLength(callIds.length));
    return [for (final result in results) result.content];
  }

  Future<void> sendWithTools() async {
    mcpTools
      ..enabled = true
      ..toolNames = ['lookup', 'fetch'];
    await notifier.loadConversation(_conversationA);
    container.read(chatMcpConfigProvider.notifier).setEnabled(true);
    await notifier.sendMessage('Look it up.');
  }

  test('a failed MCP call is reported to the model (#200)', () async {
    mcpTools.failures['lookup'] =
        'McpException: Timeout waiting for an MCP HTTP response';
    await sendWithTools();
    await callAndApprove('lookup');

    expect(chatService.requests, hasLength(2));
    expect(sentResults(), [
      'Error: McpException: Timeout waiting for an MCP HTTP response',
    ]);
    // The step still shows as failed, though the call now has a result.
    final callTurn = container
        .read(chatProvider)
        .messages
        .firstWhere((m) => m.toolCalls != null);
    final step = toolActivitySteps([callTurn]).whereType<ToolCallStep>().single;
    expect(step.call.status, ToolEventStatus.failed);

    await answerAndFinish();
    expect(container.read(chatProvider).messages.last.content, 'Done.');
  });

  test('a turn with a failed and a successful call sends both', () async {
    mcpTools.failures['lookup'] = 'Server is down';
    await sendWithTools();
    chatService.emitToolResult('lookup', null);
    chatService.emitToolResult('fetch', null);
    await chatService.finish();
    await _pump();
    notifier.approveTool(pendingApproval(), true);
    await _pump();
    notifier.approveTool(pendingApproval(), true);
    await _pump();

    expect(sentResults(), ['Error: Server is down', 'Fetch result']);
    await answerAndFinish();
  });

  test(
    'a denied call and a timed out approval are reported as not run',
    () async {
      notifier.toolApprovalTimeout = const Duration(milliseconds: 40);
      await sendWithTools();
      chatService.emitToolResult('lookup', null);
      chatService.emitToolResult('fetch', null);
      await chatService.finish();
      await _pump();
      notifier.approveTool(pendingApproval(), false);
      await Future<void>.delayed(const Duration(milliseconds: 70));
      await _pump();

      expect(mcpTools.executed, isEmpty);
      expect(sentResults(), [rejectedToolCallResult, rejectedToolCallResult]);
      final callTurn = container
          .read(chatProvider)
          .messages
          .firstWhere((m) => m.toolCalls != null);
      expect(
        toolActivitySteps([
          callTurn,
        ]).whereType<ToolCallStep>().map((step) => step.call.status),
        everyElement(ToolEventStatus.rejected),
      );
      await answerAndFinish();
    },
  );

  test('a failed web search is reported to the model', () async {
    extraTools.delegate = WebToolProvider(
      service: WebSearchService(
        kind: WebSearchProviderKind.searxng,
        searxngUrl: 'http://search.test',
        keyStore: WebSearchKeyStore(),
        client: _FailingSearchClient(),
      ),
    );
    await notifier.loadConversation(_conversationA);
    container.read(chatMcpConfigProvider.notifier).setEnabled(true);
    await notifier.sendMessage('Search for it.');
    chatService.emitToolResult(
      WebToolProvider.searchTool,
      null,
      arguments: {'query': 'it'},
    );
    await chatService.finish();
    await _pump();
    notifier.approveTool(pendingApproval(), true);
    await _pump();

    expect(sentResults(), ['Error: SearXNG answered HTTP 404.']);
    await answerAndFinish();
  });

  test('calls that keep failing stop at the round limit', () async {
    container.read(settingsProvider.notifier).setMaxToolRounds(2);
    mcpTools.failures['lookup'] = 'Server is down';
    await sendWithTools();
    await callAndApprove('lookup');
    await callAndApprove('lookup');
    expect(chatService.requests, hasLength(3));
    expect(chatService.offeredTools.last, isEmpty);

    chatService.emit('I could not look it up.');
    chatService.emitToolResult('lookup', null);
    await chatService.finish();
    await _pump();

    expect(chatService.requests, hasLength(3));
    expect(mcpTools.executed, hasLength(2));
    expect(container.read(chatProvider).isStreaming, isFalse);
  });

  for (final followUp in [false, true]) {
    test('a call from a stream that then fails is not run'
        '${followUp ? ' in a follow-up' : ''}', () async {
      await sendWithTools();
      if (followUp) await callAndApprove('lookup');
      final ranBefore = mcpTools.executed.length;
      final requestsBefore = chatService.requests.length;

      chatService.emitToolResult('fetch', null);
      chatService.controllers.last.add(
        const ChatResponse(
          type: ChatResponseType.error,
          content: 'Connection lost',
        ),
      );
      await chatService.controllers.last.close();
      await _pump();

      expect(container.read(chatProvider).pendingToolApproval, isNull);
      expect(mcpTools.executed, hasLength(ranBefore));
      expect(chatService.requests, hasLength(requestsBefore));
    });
  }

  test('switching chats keeps the reply generating (#94)', () async {
    await startReplyInA();

    await notifier.loadConversation(_conversationB);
    await _pump();

    expect(chatService.cancelCount, 0);
    expect(container.read(chatProvider).isStreaming, isFalse);
    expect(container.read(chatProvider).messages.first.id, 'b-user');
    // The generation for conversation-a should still be tracked.
    final generations = container.read(activeGenerationsProvider);
    expect(generations, contains('conversation-a'));
    // isStreamingProvider is about the *open* chat (B), which is not streaming.
    expect(container.read(isStreamingProvider), isFalse);

    chatService.emit(' world');
    await chatService.finish();
    await _pump();

    final saved = notifier.saved.lastWhere((m) => m.id == 'a-assistant');
    expect(saved.content, contains('world'));
    expect(saved.conversationId, 'conversation-a');
    expect(saved.status, MessageStatus.complete);
    // Chat B's view is untouched by the background completion.
    expect(container.read(chatProvider).messages.first.id, 'b-user');
    expect(container.read(activeGenerationsProvider), isEmpty);
    expect(container.read(isStreamingProvider), isFalse);
  });

  test(
    'returning to the generating chat reattaches to the live reply',
    () async {
      await startReplyInA();
      await notifier.loadConversation(_conversationB);
      await notifier.loadConversation(_conversationA);
      await _pump();

      expect(chatService.cancelCount, 0);
      final state = container.read(chatProvider);
      expect(state.isStreaming, isTrue);
      expect(state.streamingMessage?.id, 'a-assistant');

      chatService.emit(' again');
      await Future<void>.delayed(const Duration(milliseconds: 120));
      expect(
        container.read(chatProvider).streamingMessage?.content,
        contains('again'),
      );

      await chatService.finish();
      await _pump();
      expect(container.read(chatProvider).isStreaming, isFalse);
    },
  );

  test('remote: sending in another chat is allowed (not blocked)', () async {
    await startReplyInA();
    await notifier.loadConversation(_conversationB);

    // With a remote server, sending in chat B should NOT be blocked.
    await notifier.sendMessage('new question');

    // Should not set the on-device busy error.
    expect(
      container.read(chatProvider).errorMessage,
      isNot(onDeviceBusyMessage),
    );
    // Both streams run concurrently.
    expect(chatService.controllers, hasLength(2));
  });

  test('a second switch does not cancel the background reply', () async {
    await startReplyInA();
    await notifier.loadConversation(_conversationB);
    await notifier.startNewConversation();
    await _pump();

    expect(chatService.cancelCount, 0);
    final generations = container.read(activeGenerationsProvider);
    expect(generations, contains('conversation-a'));
  });

  test('cancelGenerationFor stops a background reply', () async {
    await startReplyInA();
    await notifier.loadConversation(_conversationB);

    await notifier.cancelGenerationFor('conversation-a');

    expect(chatService.cancelCount, 1);
    expect(container.read(activeGenerationsProvider), isEmpty);
    expect(container.read(isStreamingProvider), isFalse);
  });

  test('stopping one reply cancels only that service, not the other', () async {
    // Create two controllable services for two concurrent streams.
    final serviceA = _ControllableChatService();
    final serviceB = _ControllableChatService();
    var factoryCallCount = 0;
    container = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(
          await SharedPreferences.getInstance(),
        ),
        activeServerProvider.overrideWith(_RemoteServerNotifier.new),
        activeChatTargetProvider.overrideWithValue(
          ActiveChatTarget(
            server: _remoteServer,
            selectedModel: null,
            effectiveModelId: 'model',
            modelLabel: 'Model',
          ),
        ),
        chatProvider.overrideWith(_BackgroundTestChatNotifier.new),
        chatServiceProvider.overrideWithValue(serviceA),
        chatServiceFactoryProvider.overrideWithValue((_) {
          factoryCallCount++;
          return factoryCallCount == 1 ? serviceA : serviceB;
        }),
        chatParamsProvider.overrideWithValue(ChatParameters.defaults()),
        chatMcpConfigProvider.overrideWith(_DisabledMcpNotifier.new),
        toolRegistryProvider.overrideWithValue(
          ToolRegistry(providers: const []),
        ),
        chatBackgroundServiceProvider.overrideWithValue(bgService),
        settingsProvider.overrideWith(_TestSettingsNotifier.new),
        voiceModeProvider.overrideWith(_IdleVoiceModeNotifier.new),
        conv.conversationsProvider.overrideWith(_FakeConversationsNotifier.new),
      ],
    );
    await container.read(conv.conversationsProvider.future);
    final n =
        container.read(chatProvider.notifier) as _BackgroundTestChatNotifier;

    // Start reply in A, switch to B, send.
    await n.loadConversation(_conversationA);
    await n.continueFromMessage('a-assistant');
    await _pump();
    serviceA.emit('Hello from A');
    await _pump();

    await n.loadConversation(_conversationB);
    await n.continueFromMessage('b-assistant');
    await _pump();
    serviceB.emit('Hello from B');
    await _pump();

    expect(container.read(activeGenerationsProvider).length, 2);

    // Cancel only B (the open chat).
    expect(container.read(chatProvider).liveGeneration, isNotNull);
    await n.cancelStream();
    await _pump();

    expect(serviceB.cancelCount, 1, reason: 'B should be cancelled');
    expect(serviceA.cancelCount, 0, reason: 'A should still run');
    expect(container.read(chatProvider).liveGeneration, isNull);
    expect(container.read(activeGenerationsProvider).length, 1);
    expect(
      container.read(activeGenerationsProvider),
      contains('conversation-a'),
    );
  });

  ProviderContainer buildContainer({
    required Server server,
    required ChatService Function(Server) factory,
  }) {
    final c = ProviderContainer(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(
          container.read(sharedPreferencesProvider),
        ),
        activeServerProvider.overrideWith(_RemoteServerNotifier.new),
        activeChatTargetProvider.overrideWithValue(
          ActiveChatTarget(
            server: server,
            selectedModel: null,
            effectiveModelId: 'model',
            modelLabel: 'Model',
          ),
        ),
        chatProvider.overrideWith(_BackgroundTestChatNotifier.new),
        chatServiceProvider.overrideWithValue(chatService),
        chatServiceFactoryProvider.overrideWithValue(factory),
        chatParamsProvider.overrideWithValue(ChatParameters.defaults()),
        chatMcpConfigProvider.overrideWith(_DisabledMcpNotifier.new),
        toolRegistryProvider.overrideWithValue(
          ToolRegistry(providers: const []),
        ),
        chatBackgroundServiceProvider.overrideWithValue(bgService),
        settingsProvider.overrideWith(_TestSettingsNotifier.new),
        voiceModeProvider.overrideWith(_IdleVoiceModeNotifier.new),
        conv.conversationsProvider.overrideWith(_FakeConversationsNotifier.new),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  test('concurrent remote replies stream into their own chats', () async {
    final serviceA = _ControllableChatService();
    final serviceB = _ControllableChatService();
    var built = 0;
    final c = buildContainer(
      server: _remoteServer,
      factory: (_) => ++built == 1 ? serviceA : serviceB,
    );
    await c.read(conv.conversationsProvider.future);
    final n = c.read(chatProvider.notifier) as _BackgroundTestChatNotifier;

    await n.loadConversation(_conversationA);
    await n.continueFromMessage('a-assistant');
    await _pump();
    serviceA.emit(' one');

    await n.loadConversation(_conversationB);
    await n.continueFromMessage('b-assistant');
    await _pump();
    serviceB.emit(' two');
    await _pump();

    expect(c.read(activeGenerationsProvider).keys, [
      'conversation-a',
      'conversation-b',
    ]);
    expect(bgService.startCount, 1);

    // A finishes while B is the open chat; B keeps streaming.
    await serviceA.finish();
    await _pump();
    expect(c.read(activeGenerationsProvider).keys, ['conversation-b']);
    expect(c.read(chatProvider).isStreaming, isTrue);
    expect(bgService.stopCount, 0);

    await serviceB.finish();
    await _pump();

    final a = n.saved.lastWhere((m) => m.id == 'a-assistant');
    final b = n.saved.lastWhere((m) => m.id == 'b-assistant');
    expect(a.conversationId, 'conversation-a');
    expect(a.content, contains('one'));
    expect(a.content, isNot(contains('two')));
    expect(b.conversationId, 'conversation-b');
    expect(b.content, contains('two'));
    expect(b.content, isNot(contains('one')));
    expect(c.read(activeGenerationsProvider), isEmpty);
    expect(bgService.stopCount, 1);
  });

  test('on-device: a second chat cannot send while one is replying', () async {
    final onDeviceService = _ControllableChatService();
    final c = buildContainer(
      server: _onDeviceServer,
      factory: (_) => onDeviceService,
    );
    await c.read(conv.conversationsProvider.future);
    final n = c.read(chatProvider.notifier) as _BackgroundTestChatNotifier;

    await n.loadConversation(_conversationA);
    await n.continueFromMessage('a-assistant');
    await _pump();
    onDeviceService.emit(' hi');
    await n.loadConversation(_conversationB);
    await _pump();

    await n.sendMessage('blocked question');

    expect(c.read(chatProvider).errorMessage, onDeviceBusyMessage);
    expect(onDeviceService.controllers, hasLength(1));
    expect(
      c.read(activeGenerationsProvider).keys,
      ['conversation-a'],
      reason: 'the on-device reply in A keeps running',
    );
    expect(onDeviceService.cancelCount, 0);

    // Once it finishes, the other chat may send.
    await onDeviceService.finish();
    await _pump();
    await n.sendMessage('now allowed');
    expect(c.read(chatProvider).errorMessage, isNot(onDeviceBusyMessage));
    expect(onDeviceService.controllers, hasLength(2));
  });

  test('cancelAllGenerations clears every session', () async {
    await startReplyInA();

    await notifier.cancelAllGenerations();

    expect(chatService.cancelCount, 1);
    expect(container.read(activeGenerationsProvider), isEmpty);
  });

  test(
    'background service starts once and stops after the last session ends',
    () async {
      await startReplyInA();
      expect(bgService.startCount, 1);
      expect(bgService.stopCount, 0);

      await chatService.finish();
      await _pump();

      expect(bgService.startCount, 1);
      expect(bgService.stopCount, 1);
    },
  );

  test(
    'cancelGenerationFor closes pending approval for that chat and ignores late grants',
    () async {
      mcpTools.enabled = true;
      await notifier.loadConversation(_conversationA);
      container.read(chatMcpConfigProvider.notifier).setEnabled(true);
      await notifier.sendMessage('Look it up.');

      chatService.emitToolResult('lookup', null);
      await chatService.finish();
      await _pump();
      final pending = pendingApproval();
      expect(pending.isOpen, isTrue);

      // Cancelling another chat leaves A's approval open.
      await notifier.cancelGenerationFor(_conversationB.id);
      expect(pending.isOpen, isTrue);

      await notifier.cancelGenerationFor(_conversationA.id);
      await _pump();

      expect(pending.isOpen, isFalse);
      expect(container.read(chatProvider).pendingToolApproval, isNull);
      notifier.approveToolAlways(pending, everywhere: true);
      expect(container.read(settingsProvider).autoApprovedTools, isEmpty);
      expect(mcpTools.executed, isEmpty);
    },
  );

  test(
    'cancelAllGenerations closes pending approval and ignores late grants',
    () async {
      mcpTools.enabled = true;
      await notifier.loadConversation(_conversationA);
      container.read(chatMcpConfigProvider.notifier).setEnabled(true);
      await notifier.sendMessage('Look it up.');

      chatService.emitToolResult('lookup', null);
      await chatService.finish();
      await _pump();
      final pending = pendingApproval();

      await notifier.cancelAllGenerations();
      await _pump();

      expect(pending.isOpen, isFalse);
      expect(container.read(chatProvider).pendingToolApproval, isNull);
      notifier.approveToolAlways(pending, everywhere: true);
      expect(container.read(settingsProvider).autoApprovedTools, isEmpty);
      expect(mcpTools.executed, isEmpty);
    },
  );

  test(
    'clearConversation closes pending approval and ignores late grants',
    () async {
      mcpTools.enabled = true;
      notifier.setTemporaryMode(true);
      container.read(chatMcpConfigProvider.notifier).setEnabled(true);
      await notifier.sendMessage('Look it up.');

      chatService.emitToolResult('lookup', null);
      await chatService.finish();
      await _pump();
      final pending = pendingApproval();

      await notifier.clearConversation();
      await _pump();

      expect(pending.isOpen, isFalse);
      expect(container.read(chatProvider).pendingToolApproval, isNull);
      notifier.approveToolAlways(pending, everywhere: true);
      expect(container.read(settingsProvider).autoApprovedTools, isEmpty);
      expect(mcpTools.executed, isEmpty);
    },
  );

  test(
    'background reply does not pop approval dialog over another chat unless always accepted',
    () async {
      mcpTools
        ..enabled = true
        ..toolNames = ['lookup', 'fetch'];
      container
          .read(settingsProvider.notifier)
          .setToolAutoApprovedInConversation(
            _conversationA.id,
            mcpTools.grantFor('fetch'),
            true,
          );

      await notifier.loadConversation(_conversationA);
      container.read(chatMcpConfigProvider.notifier).setEnabled(true);
      await notifier.sendMessage('Run both.');

      // Disable MCP flag before switching so A stays alive in background while
      // its already-captured turn still finishes with tool calls.
      container.read(chatMcpConfigProvider.notifier).setEnabled(false);
      await notifier.loadConversation(_conversationB);
      await _pump();

      chatService.emitToolResult('lookup', null);
      chatService.emitToolResult('fetch', null);
      await chatService.finish();
      await _pump();

      // Unapproved `lookup` is rejected silently; pre-granted `fetch` runs.
      expect(container.read(chatProvider).pendingToolApproval, isNull);
      expect(mcpTools.executed, ['fetch']);
    },
  );

  test(
    'single approval timeout completes completer, clears state, and blocks late grants',
    () async {
      notifier.toolApprovalTimeout = const Duration(milliseconds: 40);
      mcpTools.enabled = true;
      await notifier.loadConversation(_conversationA);
      container.read(chatMcpConfigProvider.notifier).setEnabled(true);
      await notifier.sendMessage('Look it up.');

      chatService.emitToolResult('lookup', null);
      await chatService.finish();
      await _pump();
      final pending = pendingApproval();
      var closed = false;
      unawaited(pending.closed.then((_) => closed = true));

      await Future<void>.delayed(const Duration(milliseconds: 70));
      await _pump();

      expect(pending.isOpen, isFalse);
      expect(closed, isTrue);
      expect(container.read(chatProvider).pendingToolApproval, isNull);
      notifier.approveToolAlways(pending, everywhere: true);
      expect(container.read(settingsProvider).autoApprovedTools, isEmpty);
      expect(mcpTools.executed, isEmpty);
    },
  );

  test(
    'loadConversation forgets temporary chat grants without breaking background chats',
    () async {
      // Keep a persisted chat generating in the background.
      await startReplyInA();

      // Open a temporary chat? Note startNewConversation keeps A in background;
      // verify temporary grants created before loadConversation are forgotten.
      await notifier.startNewConversation();
      mcpTools.enabled = true;
      notifier.setTemporaryMode(true);
      container.read(chatMcpConfigProvider.notifier).setEnabled(true);
      await notifier.sendMessage('Look it up.');

      chatService.emitToolResult('lookup', null);
      await chatService.finish();
      await _pump();
      notifier.approveToolAlways(pendingApproval(), everywhere: false);
      await _pump();
      expect(container.read(temporaryChatToolGrantsProvider), isNotEmpty);

      chatService.emit('Temp answer.');
      await chatService.finish();
      await _pump();

      // Turn MCP off (or switch to B) and load B; temporary grants must clear
      // while conversation A's background generation remains alive.
      await notifier.loadConversation(_conversationB);
      await _pump();

      expect(container.read(temporaryChatToolGrantsProvider), isEmpty);
      expect(
        container.read(activeGenerationsProvider),
        contains('conversation-a'),
      );
    },
  );
}

Future<void> _pump() async {
  for (var i = 0; i < 5; i++) {
    await Future<void>.delayed(Duration.zero);
  }
}

final _remoteServer = Server(
  id: 'remote',
  name: 'Remote',
  type: ServerType.ollama,
  host: '127.0.0.1',
  port: 11434,
  createdAt: DateTime.utc(2026, 9, 28),
  lastConnectedAt: DateTime.utc(2026, 9, 28),
  status: ConnectionStatus.connected,
);

final _onDeviceServer = Server(
  id: 'on-device',
  name: 'On-device',
  type: ServerType.onDevice,
  host: 'localhost',
  port: 0,
  createdAt: DateTime.utc(2026, 9, 28),
  lastConnectedAt: DateTime.utc(2026, 9, 28),
  status: ConnectionStatus.connected,
);

final _conversationA = Conversation(
  id: 'conversation-a',
  title: 'Chat A',
  createdAt: DateTime.utc(2026, 9, 28),
  updatedAt: DateTime.utc(2026, 9, 28),
);

final _conversationB = Conversation(
  id: 'conversation-b',
  title: 'Chat B',
  createdAt: DateTime.utc(2026, 9, 28),
  updatedAt: DateTime.utc(2026, 9, 28),
);

Message _message(
  String id,
  String conversationId,
  MessageRole role,
  String content, {
  String? parentId,
  int threadOrder = 0,
}) => Message(
  id: id,
  conversationId: conversationId,
  role: role,
  content: content,
  createdAt: DateTime.utc(2026, 9, 28),
  variantGroupId: id,
  threadOrder: threadOrder,
  isActiveVariant: true,
  parentMessageId: parentId,
);

final _messagesByConversation = {
  'conversation-a': [
    _message('a-user', 'conversation-a', MessageRole.user, 'Hi A'),
    _message(
      'a-assistant',
      'conversation-a',
      MessageRole.assistant,
      'Hey',
      parentId: 'a-user',
      threadOrder: 1,
    ),
  ],
  'conversation-b': [
    _message('b-user', 'conversation-b', MessageRole.user, 'Hi B'),
    _message(
      'b-assistant',
      'conversation-b',
      MessageRole.assistant,
      'Yo',
      parentId: 'b-user',
      threadOrder: 1,
    ),
  ],
};

class _BackgroundTestChatNotifier extends ChatNotifier {
  final List<Message> saved = [];

  /// Checkpoints waiting to be written, like the save service's queue.
  final List<Message> queuedCheckpoints = [];

  /// Every write in the order the database would get it: checkpoints when
  /// they are flushed, direct saves when they are made.
  final List<Message> writes = [];

  @override
  void enqueueCheckpoint(Message message) {
    queuedCheckpoints
      ..removeWhere((queued) => queued.id == message.id)
      ..add(message);
  }

  @override
  Future<void> flushCheckpoints() async {
    writes.addAll(queuedCheckpoints);
    queuedCheckpoints.clear();
  }

  @override
  ChatState build() => const ChatState();

  @override
  Future<List<Message>> loadConversationMessages(String conversationId) async {
    final base = _messagesByConversation[conversationId] ?? const [];
    // Later saves replace the seeded copy, like the database would.
    return base.map((message) {
      return saved.lastWhere((s) => s.id == message.id, orElse: () => message);
    }).toList();
  }

  @override
  Future<void> persistMessage(Message message) async {
    saved.add(message);
    writes.add(message);
  }
}

class _ControllableChatService implements ChatService {
  final List<StreamController<ChatResponse>> controllers = [];
  final List<List<Message>> requests = [];
  final List<List<ToolDefinition>?> offeredTools = [];
  int cancelCount = 0;

  void emit(String content) {
    controllers.last.add(
      ChatResponse(type: ChatResponseType.message, content: content),
    );
  }

  void emitToolResult(
    String name,
    String? output, {
    Map<String, dynamic> arguments = const {},
  }) {
    controllers.last.add(
      ChatResponse(
        type: ChatResponseType.toolCall,
        toolCall: ToolCallData(
          tool: name,
          arguments: arguments,
          output: output,
        ),
      ),
    );
  }

  Future<void> finish() async {
    controllers.last.add(const ChatResponse(type: ChatResponseType.done));
    await controllers.last.close();
  }

  @override
  Stream<ChatResponse> sendMessage({
    required Server server,
    required String modelId,
    required List<Message> messages,
    required ChatParameters params,
    List<McpIntegration>? integrations,
    List<ToolDefinition>? tools,
    bool continueGeneration = false,
  }) {
    final controller = StreamController<ChatResponse>();
    controllers.add(controller);
    requests.add(messages);
    offeredTools.add(tools);
    return controller.stream;
  }

  @override
  void cancelStream() {
    cancelCount++;
  }
}

class _TestMcpToolProvider implements ToolProvider {
  bool enabled = false;
  List<String> toolNames = ['lookup'];
  ToolProviderType providerType = ToolProviderType.mcp;
  String serverLabel = 'Test server';
  String serverUrl = 'http://tools.test/mcp';
  final executed = <String>[];

  /// The error a tool fails with, by tool name.
  final failures = <String, String>{};
  final executedArguments = <Map<String, dynamic>>[];

  /// What "Always accept" grants for [tool] as the provider is set up now.
  ToolGrant grantFor(String tool) => ToolGrant(
    providerType: providerType,
    toolName: tool,
    serverLabel: serverLabel,
    serverUrl: serverUrl,
  );

  @override
  Future<List<ToolDefinition>> listTools() async => [
    if (enabled)
      for (final name in toolNames)
        ToolDefinition(
          name: name,
          description: 'Look up a value.',
          inputSchema: const {'type': 'object'},
          providerType: providerType,
          providerRef: serverLabel,
          providerUrl: serverUrl,
        ),
  ];

  @override
  Future<ToolExecutionResult> execute(
    String name,
    Map<String, dynamic> args,
  ) async {
    executed.add(name);
    executedArguments.add(args);
    if (failures[name] case final error?) {
      return ToolExecutionResult.failure(error);
    }
    final key = args['key'];
    return ToolExecutionResult.success(
      name == 'fetch'
          ? 'Fetch result'
          : key == null
          ? 'Lookup result'
          : 'Lookup result for $key',
    );
  }
}

class _OptionalToolProvider implements ToolProvider {
  ToolProvider? delegate;

  @override
  Future<List<ToolDefinition>> listTools() async =>
      await delegate?.listTools() ?? const [];

  @override
  Future<ToolExecutionResult> execute(
    String name,
    Map<String, dynamic> args,
  ) async => delegate!.execute(name, args);
}

class _FailingSearchClient implements WebSearchClient {
  @override
  Future<List<WebSearchResult>> search(String query, {int count = 5}) =>
      throw const WebSearchException('SearXNG answered HTTP 404.');
}

class _FakeConversationsNotifier extends conv.ConversationsNotifier {
  final countedPrompts = <String>[];

  @override
  Future<List<Conversation>> build() async => [_conversationA, _conversationB];

  @override
  Future<void> syncConversationStats(
    String id, {
    required int messageCount,
    required int characterCount,
    String? preview,
  }) async {}

  @override
  Future<void> updateTokenCount(String id, int totalTokenCount) async {}

  @override
  Future<void> incrementPromptsProcessed(String id) async {
    countedPrompts.add(id);
  }
}

class _RemoteServerNotifier extends ActiveServerNotifier {
  @override
  Server? build() => _remoteServer;
}

class _DisabledMcpNotifier extends ChatMcpConfigNotifier {
  @override
  ChatMcpConfig build() => const ChatMcpConfig(enabled: false);
}

class _TestChatBackgroundService extends ChatBackgroundService {
  int startCount = 0;
  int stopCount = 0;

  @override
  Future<void> start() async {
    startCount++;
  }

  @override
  Future<void> stop() async {
    stopCount++;
  }
}

class _TestSettingsNotifier extends SettingsNotifier {
  @override
  AppSettings build() => AppSettings(
    mcpEnabled: false,
    newChatMcpEnabled: false,
    resumeLastChat: false,
    autoGenerateTitle: false,
  );
}

class _IdleVoiceModeNotifier extends VoiceModeNotifier {
  @override
  VoiceModeState build() => const VoiceModeState();
}
