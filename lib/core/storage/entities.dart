import 'dart:convert';
import 'package:objectbox/objectbox.dart';
import '../models/enums.dart';
import '../../features/chat/data/models/message.dart';
import '../../features/chat/data/tools/tool_event.dart';
import '../../features/conversations/data/models/conversation.dart';
import '../../features/personas/data/models/persona.dart';
import '../../features/servers/data/models/server.dart';

@Entity()
class ServerEntity {
  @Id()
  int internalId = 0;

  @Index()
  String id;
  String name;

  @Property(type: PropertyType.int)
  int typeIndex;

  String host;
  int port;
  String? apiKey;
  bool isDefault;

  @Property(type: PropertyType.date)
  DateTime createdAt;

  @Property(type: PropertyType.date)
  DateTime lastConnectedAt;

  @Property(type: PropertyType.int)
  int statusIndex;

  String? iconName;
  String? pathPrefix;
  int? availableRamGb;
  int? availableVramGb;

  ServerEntity({
    this.internalId = 0,
    required this.id,
    required this.name,
    required this.typeIndex,
    required this.host,
    required this.port,
    this.apiKey,
    this.isDefault = false,
    required this.createdAt,
    required this.lastConnectedAt,
    required this.statusIndex,
    this.iconName,
    this.pathPrefix,
    this.availableRamGb,
    this.availableVramGb,
  });

  factory ServerEntity.fromDomain(Server server) {
    return ServerEntity(
      id: server.id,
      name: server.name,
      typeIndex: server.type.index,
      host: server.host,
      port: server.port,
      apiKey: server.apiKey,
      isDefault: server.isDefault,
      createdAt: server.createdAt,
      lastConnectedAt: server.lastConnectedAt,
      statusIndex: server.status.index,
      iconName: server.iconName,
      pathPrefix: server.pathPrefix,
      availableRamGb: server.availableRamGb,
      availableVramGb: server.availableVramGb,
    );
  }

  static ServerType resolveServerType({
    required int typeIndex,
    required String id,
    required String name,
    required String host,
    required int port,
    String? apiKey,
  }) {
    // Types added after the Ollama Cloud enum shift were never stored under a
    // drifted index, so the saved type wins over the host and name guesses
    // below. A leftover host must not turn them into another provider.
    if (typeIndex == ServerType.requesty.index ||
        typeIndex == ServerType.standardCompute.index ||
        typeIndex == ServerType.stableDiffusion.index) {
      return ServerType.values[typeIndex];
    }

    final trimmedHost = host.trim();
    final lowerId = id.trim().toLowerCase();
    final lowerName = name.trim().toLowerCase();

    // 1. On-Device server detection:
    // On-device servers always have id == 'on-device' or name == 'On-Device',
    // or host is empty with port 0 without API key.
    // Prior to Ollama Cloud being added (commit 51996bb), onDevice had typeIndex 4.
    // In the updated enum, index 4 is openRouter and index 5 is onDevice.
    if (lowerId == 'on-device' ||
        (lowerName == 'on-device' && trimmedHost.isEmpty && port <= 0) ||
        (trimmedHost.isEmpty &&
            port <= 0 &&
            (apiKey == null || apiKey.trim().isEmpty))) {
      return ServerType.onDevice;
    }

    // 2. OpenRouter server detection / drift resolution:
    // Prior to Ollama Cloud being added, openRouter had typeIndex 3.
    // In the updated enum, index 3 is ollamaCloud and index 4 is openRouter.
    final isProbablyOpenRouter =
        trimmedHost.contains('openrouter.ai') ||
        lowerName.contains('openrouter') ||
        (apiKey != null && apiKey.trim().startsWith('sk-or'));
    if (isProbablyOpenRouter) {
      return ServerType.openRouter;
    }

    // 3. MartLLM detection: its profiles always store the MartLLM base URL as
    // host, so a shifted or stale type index still resolves to MartLLM.
    if (trimmedHost.contains('api.martllm.com')) {
      return ServerType.martllm;
    }

    // 4. Ollama Cloud detection:
    final isProbablyOllamaCloud =
        trimmedHost.contains('ollama.com') ||
        lowerName.contains('ollama cloud');
    if (isProbablyOllamaCloud) {
      return ServerType.ollamaCloud;
    }

    // 5. Default bounds-checked enum resolution:
    if (typeIndex >= 0 && typeIndex < ServerType.values.length) {
      return ServerType.values[typeIndex];
    }

    return ServerType.values.first;
  }

  Server toDomain() {
    final resolvedType = resolveServerType(
      typeIndex: typeIndex,
      id: id,
      name: name,
      host: host,
      port: port,
      apiKey: apiKey,
    );

    return Server(
      id: id,
      name: name,
      type: resolvedType,
      host: host,
      port: port,
      apiKey: apiKey,
      isDefault: isDefault,
      createdAt: createdAt,
      lastConnectedAt: lastConnectedAt,
      status: statusIndex >= 0 && statusIndex < ConnectionStatus.values.length
          ? ConnectionStatus.values[statusIndex]
          : ConnectionStatus.values.first,
      iconName: iconName,
      pathPrefix: pathPrefix,
      availableRamGb: availableRamGb,
      availableVramGb: availableVramGb,
    );
  }
}

@Entity()
class PersonaEntity {
  @Id()
  int internalId = 0;

  @Index()
  String id;
  String name;
  String emoji;
  String systemPrompt;
  String? description;
  bool isBuiltIn;

  @Property(type: PropertyType.date)
  DateTime createdAt;

  @Property(type: PropertyType.date)
  DateTime updatedAt;

  String? category;
  String? preferredParamsJson;

  PersonaEntity({
    this.internalId = 0,
    required this.id,
    required this.name,
    required this.emoji,
    required this.systemPrompt,
    this.description,
    this.isBuiltIn = false,
    required this.createdAt,
    required this.updatedAt,
    this.category,
    this.preferredParamsJson,
  });

  factory PersonaEntity.fromDomain(Persona persona) {
    return PersonaEntity(
      id: persona.id,
      name: persona.name,
      emoji: persona.emoji,
      systemPrompt: persona.systemPrompt,
      description: persona.description,
      isBuiltIn: persona.isBuiltIn,
      createdAt: persona.createdAt,
      updatedAt: persona.updatedAt,
      category: persona.category,
      preferredParamsJson: persona.preferredParams != null
          ? jsonEncode(persona.preferredParams)
          : null,
    );
  }

  Persona toDomain() {
    return Persona(
      id: id,
      name: name,
      emoji: emoji,
      systemPrompt: systemPrompt,
      description: description,
      isBuiltIn: isBuiltIn,
      createdAt: createdAt,
      updatedAt: updatedAt,
      category: category,
      preferredParams: preferredParamsJson != null
          ? () {
              try {
                final decoded = jsonDecode(preferredParamsJson!);
                if (decoded is Map) {
                  return Map<String, dynamic>.from(decoded);
                }
                return null;
              } catch (_) {
                return null;
              }
            }()
          : null,
    );
  }
}

@Entity()
class ConversationEntity {
  @Id()
  int internalId = 0;

  @Index()
  String id;
  String title;

  @Property(type: PropertyType.date)
  DateTime createdAt;

  @Property(type: PropertyType.date)
  DateTime updatedAt;

  bool isPinned;
  String? personaId;
  String? serverId;
  String? modelId;
  int messageCount;
  String? lastMessagePreview;
  String? systemPrompt;
  double? temperature;
  double? topP;
  int? maxTokens;
  int? contextLength;
  bool? mcpEnabled;
  String? smartRepliesJson;
  String? smartRepliesLastMessageId;
  String? folderId;
  String? tagsJson;
  bool isTemporary;
  bool isArchived;
  int characterCount;
  int? totalTokenCount;
  int promptsProcessed;

  @Backlink()
  final messages = ToMany<MessageEntity>();

  ConversationEntity({
    this.internalId = 0,
    required this.id,
    required this.title,
    required this.createdAt,
    required this.updatedAt,
    this.isPinned = false,
    this.personaId,
    this.serverId,
    this.modelId,
    this.messageCount = 0,
    this.lastMessagePreview,
    this.systemPrompt,
    this.temperature,
    this.topP,
    this.maxTokens,
    this.contextLength,
    this.mcpEnabled,
    this.smartRepliesJson,
    this.smartRepliesLastMessageId,
    this.folderId,
    this.tagsJson,
    this.isTemporary = false,
    this.isArchived = false,
    this.characterCount = 0,
    this.totalTokenCount,
    this.promptsProcessed = 0,
  });

  factory ConversationEntity.fromDomain(Conversation conversation) {
    return ConversationEntity(
      id: conversation.id,
      title: conversation.title,
      createdAt: conversation.createdAt,
      updatedAt: conversation.updatedAt,
      isPinned: conversation.isPinned,
      personaId: conversation.personaId,
      serverId: conversation.serverId,
      modelId: conversation.modelId,
      messageCount: conversation.messageCount,
      lastMessagePreview: conversation.lastMessagePreview,
      systemPrompt: conversation.systemPrompt,
      temperature: conversation.temperature,
      topP: conversation.topP,
      maxTokens: conversation.maxTokens,
      contextLength: conversation.contextLength,
      mcpEnabled: conversation.mcpEnabled,
      smartRepliesJson: conversation.smartReplies != null
          ? jsonEncode(conversation.smartReplies)
          : null,
      smartRepliesLastMessageId: conversation.smartRepliesLastMessageId,
      folderId: conversation.folderId,
      tagsJson: conversation.tags.isEmpty
          ? null
          : jsonEncode(conversation.tags),
      isTemporary: conversation.isTemporary,
      isArchived: conversation.isArchived,
      characterCount: conversation.characterCount,
      totalTokenCount: conversation.totalTokenCount,
      promptsProcessed: conversation.promptsProcessed,
    );
  }

  Conversation toDomain() {
    return Conversation(
      id: id,
      title: title,
      createdAt: createdAt,
      updatedAt: updatedAt,
      isPinned: isPinned,
      personaId: personaId,
      serverId: serverId,
      modelId: modelId,
      messageCount: messageCount,
      lastMessagePreview: lastMessagePreview,
      systemPrompt: systemPrompt,
      temperature: temperature,
      topP: topP,
      maxTokens: maxTokens,
      contextLength: contextLength,
      mcpEnabled: mcpEnabled,
      smartReplies: smartRepliesJson != null
          ? () {
              try {
                final decoded = jsonDecode(smartRepliesJson!);
                if (decoded is List) {
                  return List<String>.from(decoded);
                }
                return null;
              } catch (_) {
                return null;
              }
            }()
          : null,
      smartRepliesLastMessageId: smartRepliesLastMessageId,
      folderId: folderId,
      tags: _decodeTags(tagsJson),
      isTemporary: isTemporary,
      isArchived: isArchived,
      characterCount: characterCount,
      totalTokenCount: totalTokenCount,
      promptsProcessed: promptsProcessed,
    );
  }

  static List<String> _decodeTags(String? json) {
    if (json == null || json.isEmpty) return const [];
    try {
      final decoded = jsonDecode(json);
      if (decoded is List) {
        return List<String>.unmodifiable(decoded.whereType<String>());
      }
    } catch (_) {}
    return const [];
  }
}

@Entity()
class ConversationFolderEntity {
  @Id()
  int internalId = 0;

  @Index()
  String id;
  String name;
  int sortOrder;

  @Property(type: PropertyType.date)
  DateTime createdAt;

  ConversationFolderEntity({
    this.internalId = 0,
    required this.id,
    required this.name,
    this.sortOrder = 0,
    required this.createdAt,
  });
}

@Entity()
class SavedMessageFolderEntity {
  @Id()
  int internalId = 0;

  @Index()
  String id;
  String name;
  int sortOrder;

  @Property(type: PropertyType.date)
  DateTime createdAt;

  SavedMessageFolderEntity({
    this.internalId = 0,
    required this.id,
    required this.name,
    this.sortOrder = 0,
    required this.createdAt,
  });
}

@Entity()
class SavedMessageEntity {
  @Id()
  int internalId = 0;

  @Index()
  String id;

  @Index()
  String sourceMessageId;

  @Index()
  String conversationId;

  String conversationTitle;

  @Property(type: PropertyType.int)
  int roleIndex;

  String content;
  String? modelId;
  String? folderId;

  @Property(type: PropertyType.date)
  DateTime savedAt;

  bool isArchived;

  SavedMessageEntity({
    this.internalId = 0,
    required this.id,
    required this.sourceMessageId,
    required this.conversationId,
    required this.conversationTitle,
    required this.roleIndex,
    required this.content,
    this.modelId,
    this.folderId,
    required this.savedAt,
    this.isArchived = false,
  });
}

@Entity()
class MessageEntity {
  @Id()
  int internalId = 0;

  @Index()
  String id;

  final conversation = ToOne<ConversationEntity>();

  @Index()
  String conversationUid;

  @Property(type: PropertyType.int)
  int roleIndex;

  String content;

  @Property(type: PropertyType.date)
  DateTime createdAt;

  @Property(type: PropertyType.int)
  int statusIndex;

  String? modelId;
  int? tokenCount;
  int? inputTokenCount;
  double? tokensPerSecond;
  int? ttftMs;
  String? stopReason;
  String? errorMessage;
  String? attachmentPathsJson;
  int? generationTimeMs;
  String? reasoningContent;
  String? toolCallsJson;
  String? toolCallId;
  bool isProcessing;
  String? toolSessionId;
  String? toolEventsJson;
  String? variantGroupId;
  int variantIndex;
  int threadOrder;
  bool isActiveVariant;
  String? parentMessageId;
  int? contentTokenCount;
  double? costUsd;

  MessageEntity({
    this.internalId = 0,
    required this.id,
    required this.conversationUid,
    required this.roleIndex,
    required this.content,
    required this.createdAt,
    required this.statusIndex,
    this.modelId,
    this.tokenCount,
    this.inputTokenCount,
    this.tokensPerSecond,
    this.ttftMs,
    this.stopReason,
    this.errorMessage,
    this.attachmentPathsJson,
    this.generationTimeMs,
    this.reasoningContent,
    this.toolCallsJson,
    this.toolCallId,
    this.isProcessing = false,
    this.toolSessionId,
    this.toolEventsJson,
    this.variantGroupId,
    this.variantIndex = 0,
    this.threadOrder = 0,
    this.isActiveVariant = true,
    this.parentMessageId,
    this.contentTokenCount,
    this.costUsd,
  });

  factory MessageEntity.fromDomain(Message message) {
    return MessageEntity(
      id: message.id,
      conversationUid: message.conversationId,
      roleIndex: message.role.index,
      content: message.content,
      createdAt: message.createdAt,
      statusIndex: message.status.index,
      modelId: message.modelId,
      tokenCount: message.tokenCount,
      inputTokenCount: message.inputTokenCount,
      tokensPerSecond: message.tokensPerSecond,
      ttftMs: message.ttftMs,
      stopReason: message.stopReason,
      errorMessage: message.errorMessage,
      attachmentPathsJson: message.attachmentPaths != null
          ? jsonEncode(message.attachmentPaths)
          : null,
      generationTimeMs: message.generationTimeMs,
      reasoningContent: message.reasoningContent,
      toolCallsJson: message.toolCalls != null
          ? jsonEncode(message.toolCalls!.map((e) => e.toMap()).toList())
          : null,
      toolCallId: message.toolCallId,
      isProcessing: message.isProcessing,
      toolSessionId: message.toolSessionId,
      toolEventsJson: message.toolEvents != null
          ? jsonEncode(message.toolEvents!.map((e) => e.toMap()).toList())
          : null,
      variantGroupId: message.variantGroupId,
      variantIndex: message.variantIndex,
      threadOrder: message.threadOrder,
      isActiveVariant: message.isActiveVariant,
      parentMessageId: message.parentMessageId,
      contentTokenCount: message.contentTokenCount,
      costUsd: message.costUsd,
    );
  }

  Message toDomain() {
    return Message(
      id: id,
      conversationId: conversationUid,
      role: MessageRole.values[roleIndex],
      content: content,
      createdAt: createdAt,
      status: statusIndex >= 0 && statusIndex < MessageStatus.values.length
          ? MessageStatus.values[statusIndex]
          : MessageStatus.values.first,
      modelId: modelId,
      tokenCount: tokenCount,
      inputTokenCount: inputTokenCount,
      tokensPerSecond: tokensPerSecond,
      ttftMs: ttftMs,
      stopReason: stopReason,
      errorMessage: errorMessage,
      attachmentPaths: attachmentPathsJson != null
          ? () {
              try {
                final decoded = jsonDecode(attachmentPathsJson!);
                if (decoded is List) {
                  return List<String>.from(decoded);
                }
                return null;
              } catch (_) {
                return null;
              }
            }()
          : null,
      generationTimeMs: generationTimeMs,
      reasoningContent: reasoningContent,
      toolCalls: toolCallsJson != null
          ? () {
              try {
                final decoded = jsonDecode(toolCallsJson!);
                if (decoded is List) {
                  return decoded
                      .map(
                        (e) => ToolCallData.fromMap(
                          Map<String, dynamic>.from(e as Map),
                        ),
                      )
                      .toList();
                }
                return null;
              } catch (_) {
                return null;
              }
            }()
          : null,
      toolCallId: toolCallId,
      isProcessing: isProcessing,
      toolSessionId: toolSessionId,
      toolEvents: toolEventsJson != null
          ? () {
              try {
                final decoded = jsonDecode(toolEventsJson!);
                if (decoded is List) {
                  return decoded
                      .map(
                        (e) => ToolEvent.fromMap(
                          Map<String, dynamic>.from(e as Map),
                        ),
                      )
                      .toList();
                }
                return null;
              } catch (_) {
                return null;
              }
            }()
          : null,
      variantGroupId: variantGroupId,
      variantIndex: variantIndex,
      threadOrder: threadOrder,
      isActiveVariant: isActiveVariant,
      parentMessageId: parentMessageId,
      contentTokenCount: contentTokenCount,
      costUsd: costUsd,
    );
  }
}

/// A file the user added to their document library.
@Entity()
class LibraryDocumentEntity {
  @Id()
  int internalId = 0;

  @Index()
  String id;
  String name;

  /// Lowercase extension without the dot, e.g. `pdf` or `md`.
  String extension;

  /// The app's own copy of the file, under the documents directory.
  String storedPath;
  int sizeBytes;
  int characterCount;
  int chunkCount;

  @Property(type: PropertyType.date)
  DateTime addedAt;

  LibraryDocumentEntity({
    this.internalId = 0,
    required this.id,
    required this.name,
    required this.extension,
    required this.storedPath,
    required this.sizeBytes,
    required this.characterCount,
    required this.chunkCount,
    required this.addedAt,
  });
}

/// One searchable passage of a [LibraryDocumentEntity].
@Entity()
class LibraryChunkEntity {
  @Id()
  int internalId = 0;

  @Index()
  String documentId;

  /// Position of the passage within its document, from 0.
  int ordinal;
  String text;

  LibraryChunkEntity({
    this.internalId = 0,
    required this.documentId,
    required this.ordinal,
    required this.text,
  });
}
