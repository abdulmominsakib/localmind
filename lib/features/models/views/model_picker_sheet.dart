import 'package:cue/cue.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:localmind/core/models/enums.dart';
import 'package:localmind/core/providers/service_providers.dart';
import 'package:localmind/core/routes/app_routes.dart';
import 'package:localmind/core/theme/colors.dart';
import 'package:localmind/features/chat/providers/chat_providers.dart';
import 'package:localmind/features/on_device/components/on_device_picker_section.dart';
import 'package:localmind/features/on_device/providers/on_device_providers.dart';
import 'package:localmind/features/servers/providers/server_providers.dart';
import 'package:localmind/features/lm_studio_catalog/views/lm_studio_download_widgets.dart';
import 'package:localmind/core/providers/app_providers.dart';
import 'package:localmind/features/conversations/providers/conversation_providers.dart'
    as conv;
import 'package:localmind/l10n/app_localizations.dart';
import '../components/model_list.dart';
import '../components/model_search_field.dart';
import '../components/model_sort_control.dart';
import '../components/model_tile.dart';
import '../components/no_server_state.dart';
import '../components/thinking_indicator.dart';
import '../providers/model_picker_providers.dart';

class ModelPickerSheet extends ConsumerStatefulWidget {
  const ModelPickerSheet({super.key});

  @override
  ConsumerState<ModelPickerSheet> createState() => _ModelPickerSheetState();
}

class _ModelPickerSheetState extends ConsumerState<ModelPickerSheet> {
  @override
  void deactivate() {
    // Reset search when the sheet closes so the next open starts from a
    // clean, matching state instead of an empty box that's still filtering.
    try {
      final searchNotifier = ref.read(modelSearchQueryProvider.notifier);
      Future.microtask(() => searchNotifier.clear());
    } catch (_) {}
    super.deactivate();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final activeServer = ref.watch(activeServerProvider);
    final selectedModel = ref.watch(selectedModelProvider);
    final isThinking = ref.watch(modelThinkingProvider);

    ref.listen(onDeviceEngineProvider, (prev, next) {
      if (next.status == OnDeviceEngineStatus.loaded &&
          prev?.status == OnDeviceEngineStatus.loading) {
        final loadedId = next.loadedModelId;
        final models = ref.read(onDeviceModelsProvider);
        final loadedName = loadedId == null
            ? 'Unknown'
            : models
                  .where((m) => m.id == loadedId)
                  .map((m) => m.name)
                  .followedBy([loadedId])
                  .first;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (!context.mounted) return;
          ScaffoldMessenger.maybeOf(context)?.showSnackBar(
            SnackBar(
              content: Text(
                l10n.model_loaded(loadedName, next.backend?.name ?? 'CPU'),
              ),
            ),
          );
        });
      }
    });

    final serversAsync = ref.watch(serversProvider);
    final servers = serversAsync.value ?? [];
    final currentServer = servers
        .where((s) => s.id == activeServer?.id)
        .firstOrNull;
    final isOnDevice =
        (activeServer != null &&
            (activeServer.type == ServerType.onDevice ||
                activeServer.id == 'on-device' ||
                activeServer.name.trim().toLowerCase() == 'on-device')) ||
        (currentServer != null &&
            (currentServer.type == ServerType.onDevice ||
                currentServer.id == 'on-device' ||
                currentServer.name.trim().toLowerCase() == 'on-device'));
    final isLmStudio =
        currentServer != null && currentServer.type == ServerType.lmStudio;

    final loadedModelsAsync = activeServer != null
        ? ref.watch(loadedModelsProvider(activeServer))
        : const AsyncValue<Set<String>>.data(<String>{});
    final loadedCount = loadedModelsAsync.maybeWhen(
      data: (models) => models.length,
      orElse: () => 0,
    );

    return DraggableScrollableSheet(
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 1.0,
      expand: false,
      builder: (context, scrollController) {
        return Cue.onMount(
          motion: .smooth(),
          child: Container(
            padding: EdgeInsets.fromLTRB(
              16,
              16,
              16,
              16 + MediaQuery.paddingOf(context).bottom,
            ),
            decoration: BoxDecoration(
              color: isDark ? AppColors.darkBackground : AppColors.lightSurface,
              borderRadius: const BorderRadius.vertical(
                top: Radius.circular(20),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 40,
                    height: 4,
                    decoration: BoxDecoration(
                      color: isDark ? Colors.grey[600] : Colors.grey[300],
                      borderRadius: BorderRadius.circular(2),
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                _ModelPickerHeader(
                  isDark: isDark,
                  isThinking: isThinking,
                  loadedCount: loadedCount,
                  serverName: activeServer?.name,
                  showBrowseButton: isLmStudio,
                  onBrowseModels: isLmStudio
                      ? () {
                          Navigator.of(context).pop();
                          context.push(
                            AppRoutes.lmStudioModelBrowser,
                            extra: currentServer,
                          );
                        }
                      : null,
                  onRefresh: activeServer != null
                      ? () {
                          ref.invalidate(
                            availableModelsProvider(activeServer.id),
                          );
                          ref.invalidate(
                            additionalImageModelsProvider(activeServer.id),
                          );
                          ref.invalidate(loadedModelsProvider(activeServer));
                        }
                      : null,
                  onUnloadAll: activeServer != null && loadedCount > 0
                      ? () => _unloadAllModels(context, ref, activeServer)
                      : null,
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Expanded(child: ModelSearchField()),
                    const SizedBox(width: 8),
                    const ModelSortControl(),
                  ],
                ),
                const SizedBox(height: 12),
                Expanded(
                  child: activeServer == null
                      ? NoServerState(isDark: isDark)
                      : isOnDevice
                      ? OnDevicePickerSection(
                          selectedModelId: selectedModel?.id,
                          isDark: isDark,
                          scrollController: scrollController,
                        )
                      : ModelList(
                          serverId: activeServer.id,
                          includeImageModels: true,
                          selectedImageModel:
                              selectedModel?.isImageGeneration ?? false,
                          selectedModelId:
                              selectedModel?.serverId == activeServer.id
                              ? selectedModel?.id
                              : null,
                          isDark: isDark,
                          scrollController: scrollController,
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Future<void> _unloadAllModels(
    BuildContext context,
    WidgetRef ref,
    dynamic activeServer,
  ) async {
    final l10n = AppLocalizations.of(context)!;

    try {
      if (activeServer.type == ServerType.onDevice ||
          activeServer.id == 'on-device') {
        await ref.read(onDeviceEngineProvider.notifier).unloadModel();
      } else {
        final loadedInstances = await ref.read(
          loadedModelsProvider(activeServer).future,
        );
        final apiService = ref.read(serverApiServiceProvider);
        await apiService.unloadAllInstances(activeServer, loadedInstances);
      }

      if (context.mounted) {
        ref.invalidate(loadedModelsProvider(activeServer));
        ref.read(selectedModelProvider.notifier).clear();
        ScaffoldMessenger.maybeOf(
          context,
        )?.showSnackBar(SnackBar(content: Text(l10n.all_models_unloaded)));
      }
    } catch (e) {
      if (context.mounted) {
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(
          SnackBar(
            content: Text(l10n.model_unload_failed(e.toString())),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }
}

class _ModelPickerHeader extends ConsumerWidget {
  const _ModelPickerHeader({
    required this.isDark,
    required this.isThinking,
    required this.loadedCount,
    this.serverName,
    this.showBrowseButton = false,
    this.onBrowseModels,
    this.onRefresh,
    this.onUnloadAll,
  });

  final bool isDark;
  final bool isThinking;
  final int loadedCount;
  final String? serverName;
  final bool showBrowseButton;
  final VoidCallback? onBrowseModels;
  final VoidCallback? onRefresh;
  final VoidCallback? onUnloadAll;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.watch(settingsProvider);
    final activeConv = ref.watch(conv.activeConversationProvider);
    final selectedModel = ref.watch(selectedModelProvider);
    // In server-default mode this is the context LM Studio reports for the
    // loaded model, not the app's 4096 fallback.
    final contextLength = ref.watch(
      chatParamsProvider.select((p) => p.contextLength),
    );
    final contextLengthExplicit =
        activeConv?.contextLength != null || settings.contextLengthOverridden;
    final muted = isDark ? AppColors.darkMutedText : AppColors.lightMutedText;

    final status = [
      ?serverName,
      if (loadedCount > 0) l10n.loaded_models_count(loadedCount),
    ];

    // Title and refresh on top, status underneath, then the sheet-wide
    // actions as labelled pills — one row of seven unlabelled controls
    // squeezed the title down to "Select …".
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                l10n.select_model_title,
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.w600,
                  color: isDark
                      ? AppColors.darkPrimaryText
                      : AppColors.lightPrimaryText,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            const LmDownloadIndicatorButton(compact: true),
            if (onRefresh != null)
              IconButton(
                key: const ValueKey('model_picker_refresh'),
                visualDensity: VisualDensity.compact,
                icon: HugeIcon(
                  icon: HugeIcons.strokeRoundedRefresh,
                  size: 20,
                  color: muted,
                ),
                onPressed: onRefresh,
                tooltip: l10n.refresh_models,
              ),
          ],
        ),
        if (status.isNotEmpty || isThinking)
          Row(
            children: [
              if (status.isNotEmpty)
                Flexible(
                  child: Text(
                    status.join(' · '),
                    style: TextStyle(fontSize: 13, color: muted),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              if (isThinking) ...[
                const SizedBox(width: 8),
                ThinkingIndicator(isDark: isDark),
              ],
            ],
          ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          clipBehavior: Clip.none,
          child: Row(
            spacing: 8,
            children: [
              ModelPickerPill(
                key: const ValueKey('model_picker_context'),
                icon: HugeIcons.strokeRoundedLayers01,
                // The exact number, until it is too long to read at a glance.
                label: contextLength >= 1000000
                    ? '${ModelTile.compactContext(contextLength)} ctx'
                    : '$contextLength ctx',
                tooltip: l10n.context_length,
                isDark: isDark,
                onTap: () => _showContextLengthDialog(
                  context,
                  ref,
                  contextLength,
                  activeConv?.id,
                  isExplicit: contextLengthExplicit,
                  hasChatOverride: activeConv?.contextLength != null,
                  maxContextLength:
                      selectedModel?.serverType == ServerType.onDevice
                      ? selectedModel?.contextLength
                      : null,
                ),
              ),
              if (showBrowseButton && onBrowseModels != null)
                ModelPickerPill(
                  key: const ValueKey('model_picker_browse'),
                  icon: HugeIcons.strokeRoundedCompass01,
                  label: l10n.lm_studio_browse_models,
                  isDark: isDark,
                  onTap: onBrowseModels!,
                ),
              if (onUnloadAll != null)
                ModelPickerPill(
                  key: const ValueKey('model_picker_unload_all'),
                  icon: HugeIcons.strokeRoundedPower,
                  label: l10n.unload_all_models,
                  isDark: isDark,
                  isDestructive: true,
                  onTap: onUnloadAll!,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// A compact labelled action in the model picker header.
class ModelPickerPill extends StatelessWidget {
  const ModelPickerPill({
    super.key,
    required this.icon,
    required this.label,
    required this.isDark,
    required this.onTap,
    this.tooltip,
    this.isDestructive = false,
  });

  final List<List<dynamic>> icon;
  final String label;
  final String? tooltip;
  final bool isDark;
  final bool isDestructive;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final foreground = isDestructive
        ? (isDark ? Colors.red[300]! : const Color(0xFFB91C1C))
        : (isDark ? AppColors.darkPrimaryText : AppColors.lightPrimaryText);
    final border = isDestructive
        ? foreground.withValues(alpha: 0.35)
        : (isDark ? AppColors.darkBorder : AppColors.lightBorder);

    final pill = Material(
      color: Colors.transparent,
      shape: StadiumBorder(side: BorderSide(color: border)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              HugeIcon(icon: icon, size: 14, color: foreground),
              const SizedBox(width: 5),
              Text(
                label,
                style: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w500,
                  color: foreground,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    return tooltip == null ? pill : Tooltip(message: tooltip!, child: pill);
  }
}

void _showContextLengthDialog(
  BuildContext context,
  WidgetRef ref,
  int currentLength,
  String? activeConversationId, {
  required bool isExplicit,
  required bool hasChatOverride,
  int? maxContextLength,
}) {
  showDialog(
    context: context,
    builder: (context) => _ContextLengthEditDialog(
      initialValue: currentLength,
      activeConversationId: activeConversationId,
      isExplicit: isExplicit,
      hasChatOverride: hasChatOverride,
      maxContextLength: maxContextLength,
    ),
  );
}

class _ContextLengthEditDialog extends ConsumerStatefulWidget {
  const _ContextLengthEditDialog({
    required this.initialValue,
    required this.activeConversationId,
    required this.isExplicit,
    required this.hasChatOverride,
    this.maxContextLength,
  });

  final int initialValue;
  final String? activeConversationId;

  /// Whether a context length is currently being sent to the server.
  final bool isExplicit;

  /// Whether the active chat overrides the global context length.
  final bool hasChatOverride;

  /// Upper context length bound reported for an on-device model, if any.
  final int? maxContextLength;

  @override
  ConsumerState<_ContextLengthEditDialog> createState() =>
      __ContextLengthEditDialogState();
}

class __ContextLengthEditDialogState
    extends ConsumerState<_ContextLengthEditDialog> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialValue.toString());
    _focusNode = FocusNode();
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _save(String value) {
    final parsed = int.tryParse(value.trim());
    if (parsed != null && parsed > 0) {
      final maxCtx = widget.maxContextLength;
      final clamped = (maxCtx != null && maxCtx > 0 && parsed > maxCtx)
          ? maxCtx
          : parsed;
      if (widget.activeConversationId == null) {
        ref.read(settingsProvider.notifier).setContextLength(clamped);
      } else {
        ref
            .read(conv.conversationsProvider.notifier)
            .updateChatParams(
              widget.activeConversationId!,
              contextLength: clamped,
            );
      }
    }
    Navigator.of(context).pop();
  }

  /// Stops sending a context length: clears the chat override when there is
  /// one, otherwise the global choice, so LM Studio keeps its loaded context.
  void _useServerDefault() {
    if (widget.activeConversationId != null && widget.hasChatOverride) {
      ref
          .read(conv.conversationsProvider.notifier)
          .updateChatParams(
            widget.activeConversationId!,
            clearContextLength: true,
          );
    } else {
      ref.read(settingsProvider.notifier).useServerDefaultContextLength();
    }
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final l10n = AppLocalizations.of(context)!;

    final maxCtx = widget.maxContextLength;
    const baseSuggestions = [2048, 4096, 8192, 16384, 32768, 65536, 131072];
    final suggestions = maxCtx != null && maxCtx > 0
        ? ([
            ...baseSuggestions.where((val) => val <= maxCtx),
            if (!baseSuggestions.contains(maxCtx)) maxCtx,
          ]..sort())
        : baseSuggestions;

    return Dialog(
      backgroundColor: isDark
          ? AppColors.darkBackground
          : AppColors.lightSurface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                l10n.context_length,
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: isDark ? Colors.white : Colors.black,
                ),
              ),
              const SizedBox(height: 16),
              TextField(
                controller: _controller,
                focusNode: _focusNode,
                autofocus: true,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: l10n.tokens_label,
                  hintText: l10n.enter_context_length,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  suffixIcon: IconButton(
                    icon: const HugeIcon(
                      icon: HugeIcons.strokeRoundedCancel01,
                      size: 18,
                    ),
                    onPressed: () => _controller.clear(),
                  ),
                ),
                onSubmitted: _save,
              ),
              const SizedBox(height: 12),
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: suggestions.map((val) {
                    final label = val >= 1024 && val % 1024 == 0
                        ? '${val ~/ 1024}K'
                        : '$val';
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: ActionChip(
                        label: Text(label),
                        labelStyle: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: isDark ? Colors.white70 : Colors.black87,
                        ),
                        backgroundColor: isDark
                            ? Colors.grey[850]
                            : Colors.grey[200],
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                          side: BorderSide.none,
                        ),
                        onPressed: () {
                          _controller.text = val.toString();
                          _controller.selection = TextSelection.fromPosition(
                            TextPosition(offset: _controller.text.length),
                          );
                        },
                      ),
                    );
                  }).toList(),
                ),
              ),
              if (maxCtx != null && maxCtx > 0) ...[
                const SizedBox(height: 8),
                Text(
                  l10n.on_device_context_length_limit(maxCtx),
                  style: TextStyle(
                    fontSize: 12,
                    color: isDark
                        ? AppColors.darkMutedText
                        : AppColors.lightMutedText,
                  ),
                ),
              ],
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (widget.isExplicit)
                    Flexible(
                      child: TextButton(
                        key: const ValueKey('context_length_server_default'),
                        onPressed: _useServerDefault,
                        child: Text(
                          l10n.context_length_use_server_default,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                    ),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: Text(l10n.cancel),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () => _save(_controller.text),
                    style: FilledButton.styleFrom(
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                    child: Text(l10n.save),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
