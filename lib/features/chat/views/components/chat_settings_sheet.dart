import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shadcn_ui/shadcn_ui.dart';
import 'package:hugeicons/hugeicons.dart';
import 'package:localmind/l10n/app_localizations.dart';
import 'package:localmind/core/theme/colors.dart';
import '../../../../core/providers/app_providers.dart';
import '../../../conversations/providers/conversation_providers.dart' as conv;
import '../../data/tools/tool_grant.dart';
import '../../providers/chat_mcp_providers.dart';
import '../../providers/chat_notifier.dart';
import '../../providers/tool_grant_providers.dart';
import '../../providers/chat_service_providers.dart';
import 'auto_approved_tools_list.dart';
import 'context_sliding_section.dart';
import '../../providers/chat_params_providers.dart';
import '../../providers/model_selection_providers.dart';
import '../../../models/data/models/model_info.dart';
import '../../../servers/providers/server_providers.dart';
import '../../../settings/data/models/app_settings.dart';
import 'mcp_warning_notice.dart';

class ChatSettingsSheet extends ConsumerStatefulWidget {
  const ChatSettingsSheet({super.key, this.initialTab = 'parameters'});

  final String initialTab;

  @override
  ConsumerState<ChatSettingsSheet> createState() => _ChatSettingsSheetState();
}

class _ChatSettingsSheetState extends ConsumerState<ChatSettingsSheet> {
  final _serverLabelController = TextEditingController();
  final _serverUrlController = TextEditingController();
  late String _currentTab;

  @override
  void initState() {
    super.initState();
    _currentTab = widget.initialTab;
  }

  @override
  void dispose() {
    _serverLabelController.dispose();
    _serverUrlController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final settings = ref.watch(settingsProvider);
    final activeConv = ref.watch(conv.activeConversationProvider);
    final mcpConfig = ref.watch(chatMcpConfigProvider);
    final isDark = Theme.of(context).brightness == Brightness.dark;

    // Parameters
    final temperature = activeConv?.temperature ?? settings.temperature;
    final topP = activeConv?.topP ?? settings.topP;
    // The chat's own limit, else the model's, else the app default.
    final maxTokens = ref.watch(chatParamsProvider.select((p) => p.maxTokens));

    final hasOverrides =
        activeConv?.temperature != null ||
        activeConv?.topP != null ||
        activeConv?.maxTokens != null;

    final isGloballyEnabled = settings.mcpEnabled;
    final mediaQuery = MediaQuery.of(context);
    final maxSheetHeight =
        (mediaQuery.size.height - mediaQuery.viewInsets.bottom) * 0.9;

    return Padding(
      padding: EdgeInsets.only(bottom: mediaQuery.viewInsets.bottom),
      child: Container(
        constraints: BoxConstraints(
          maxHeight: maxSheetHeight > 120 ? maxSheetHeight : 120,
        ),
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
        decoration: BoxDecoration(
          color: isDark ? AppColors.darkBackground : AppColors.lightSurface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.2),
              blurRadius: 10,
              offset: const Offset(0, -2),
            ),
          ],
        ),
        child: SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 32,
                  height: 4,
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkSurfaceCard
                        : AppColors.lightBorder,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      l10n.chat_settings_title,
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: isDark ? Colors.white : Colors.black,
                      ),
                    ),
                  ),
                  if (hasOverrides)
                    ShadButton.ghost(
                      onPressed: () => _resetToDefaults(ref, activeConv?.id),
                      leading: const HugeIcon(
                        icon: HugeIcons.strokeRoundedRefresh,
                        size: 16,
                      ),
                      child: Text(l10n.reset_defaults),
                    ),
                ],
              ),
              const SizedBox(height: 20),
              Flexible(
                child: SingleChildScrollView(
                  child: ShadTabs<String>(
                    value: _currentTab,
                    onChanged: (v) => setState(() => _currentTab = v),
                    tabs: [
                      ShadTab(
                        value: 'parameters',
                        content: _buildParametersTab(
                          context,
                          l10n,
                          temperature,
                          topP,
                          maxTokens,
                          activeConv?.id,
                          isDark,
                          sendTemperature: settings.sendTemperature,
                          sendTopP: settings.sendTopP,
                          sendMaxTokens: settings.sendMaxTokens,
                          contextSlidingEnabled: settings.contextSlidingEnabled,
                          contextHistoryLimit: settings.contextHistoryLimit,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const HugeIcon(
                              icon: HugeIcons.strokeRoundedSlidersHorizontal,
                              size: 16,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                l10n.parameters_tab,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                      ShadTab(
                        value: 'mcp',
                        content: _buildMcpTab(
                          context,
                          l10n,
                          mcpConfig,
                          isGloballyEnabled,
                          isDark,
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const HugeIcon(
                              icon: HugeIcons.strokeRoundedPuzzle,
                              size: 16,
                            ),
                            const SizedBox(width: 8),
                            Flexible(
                              child: Text(
                                l10n.mcp_tab,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildParametersTab(
    BuildContext context,
    AppLocalizations l10n,
    double temperature,
    double topP,
    int maxTokens,
    String? conversationId,
    bool isDark, {
    required bool sendTemperature,
    required bool sendTopP,
    required bool sendMaxTokens,
    required bool contextSlidingEnabled,
    required int? contextHistoryLimit,
  }) {
    final settingsNotifier = ref.read(settingsProvider.notifier);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        children: [
          _ParamSlider(
            label: l10n.temperature,
            value: temperature,
            min: 0,
            max: 2,
            divisions: 20,
            description: l10n.temperature_desc,
            onChanged: (v) => _updateParam(ref, conversationId, temperature: v),
            isDark: isDark,
            sendToApi: sendTemperature,
            sendToApiLabel: l10n.send_temperature_to_api,
            onSendToApiChanged: settingsNotifier.setSendTemperature,
          ),
          const SizedBox(height: 24),
          _ParamSlider(
            label: l10n.top_p,
            value: topP,
            min: 0,
            max: 1,
            divisions: 10,
            description: l10n.top_p_desc,
            onChanged: (v) => _updateParam(ref, conversationId, topP: v),
            isDark: isDark,
            sendToApi: sendTopP,
            sendToApiLabel: l10n.send_top_p_to_api,
            onSendToApiChanged: settingsNotifier.setSendTopP,
          ),
          const SizedBox(height: 24),
          _ParamInput(
            label: l10n.max_tokens,
            value: maxTokens,
            // With no chat yet, a model that has its own limit shows that
            // one, and typing here changes it.
            description: conversationId == null && _selectedModelHasMaxTokens()
                ? l10n.max_tokens_model_desc
                : l10n.max_tokens_desc,
            onChanged: (v) => _updateParam(ref, conversationId, maxTokens: v),
            isDark: isDark,
            sendToApi: sendMaxTokens,
            sendToApiLabel: l10n.limit_max_tokens,
            onSendToApiChanged: settingsNotifier.setSendMaxTokens,
          ),
          const SizedBox(height: 24),
          ContextSlidingSection(
            enabled: contextSlidingEnabled,
            historyLimit: contextHistoryLimit,
            isDark: isDark,
            onEnabledChanged: settingsNotifier.setContextSlidingEnabled,
            onHistoryLimitChanged: settingsNotifier.setContextHistoryLimit,
          ),
        ],
      ),
    );
  }

  Widget _buildMcpTab(
    BuildContext context,
    AppLocalizations l10n,
    ChatMcpConfig mcpConfig,
    bool isGloballyEnabled,
    bool isDark,
  ) {
    final theme = ShadTheme.of(context);
    final activeConversationId = ref.watch(conv.activeConversationProvider)?.id;
    // A temporary chat has no saved conversation: its choices are held in
    // memory under the id the chat is running with.
    final temporaryToolGrants = ref.watch(temporaryChatToolGrantsProvider);
    final openConversationId =
        activeConversationId ??
        ref.read(chatProvider.notifier).openConversationId;
    final conversationAutoApprovedTools = <ToolGrant>[
      ...?ref.watch(
        settingsProvider.select(
          (s) => s.conversationAutoApprovedTools[openConversationId],
        ),
      ),
      ...?temporaryToolGrants[openConversationId],
    ];
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isGloballyEnabled)
            McpWarningNotice(message: l10n.mcp_disabled_warning),
          if (isGloballyEnabled &&
              mcpConfig.enabled &&
              !ref.watch(activeModelSupportsToolsProvider))
            McpWarningNotice(message: l10n.mcp_tools_unsupported_runtime),
          ShadSwitch(
            value: mcpConfig.enabled,
            onChanged: isGloballyEnabled
                ? (v) {
                    final convId = ref
                        .read(conv.activeConversationProvider)
                        ?.id;
                    if (convId != null) {
                      ref
                          .read(chatMcpConfigProvider.notifier)
                          .updateEnabled(ref, convId, v);
                    } else {
                      ref.read(chatMcpConfigProvider.notifier).setEnabled(v);
                    }
                  }
                : null,
            label: Wrap(
              spacing: 6,
              runSpacing: 4,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text(l10n.mcp_enable_chat),
                _McpBadge(label: l10n.experimental_label, isDark: isDark),
              ],
            ),
          ),
          const SizedBox(height: 16),
          if (conversationAutoApprovedTools.isNotEmpty) ...[
            AutoApprovedToolsList(
              title: l10n.auto_approved_tools_this_chat,
              tools: conversationAutoApprovedTools,
              onRemove: (tool) {
                ref
                    .read(settingsProvider.notifier)
                    .setToolAutoApprovedInConversation(
                      openConversationId!,
                      tool,
                      false,
                    );
                ref
                    .read(temporaryChatToolGrantsProvider.notifier)
                    .setGranted(openConversationId, tool, false);
              },
            ),
            const SizedBox(height: 16),
          ],
          if (mcpConfig.enabled && isGloballyEnabled) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    l10n.add_ephemeral_mcp,
                    style: theme.textTheme.list,
                  ),
                ),
                ShadButton.outline(
                  size: ShadButtonSize.sm,
                  onPressed: () => _showImportJsonDialog(context),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const HugeIcon(
                        icon: HugeIcons.strokeRoundedFileImport,
                        size: 16,
                      ),
                      const SizedBox(width: 4),
                      Text(l10n.import_mcp_json),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: ShadInput(
                    controller: _serverLabelController,
                    placeholder: Text(l10n.mcp_label_placeholder),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  flex: 2,
                  child: ShadInput(
                    controller: _serverUrlController,
                    placeholder: Text(l10n.mcp_url_placeholder),
                    keyboardType: TextInputType.url,
                  ),
                ),
                const SizedBox(width: 8),
                ShadIconButton(
                  icon: const HugeIcon(icon: HugeIcons.strokeRoundedAdd01),
                  onPressed: _addServer,
                ),
              ],
            ),
            const SizedBox(height: 24),
            if (mcpConfig.integrations.isNotEmpty) ...[
              Text(l10n.active_integrations, style: theme.textTheme.list),
              const SizedBox(height: 12),
              ConstrainedBox(
                constraints: const BoxConstraints(maxHeight: 200),
                child: ListView.builder(
                  shrinkWrap: true,
                  itemCount: mcpConfig.integrations.length,
                  itemBuilder: (context, index) {
                    final integration = mcpConfig.integrations[index];
                    return Container(
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: isDark
                            ? AppColors.darkBackground
                            : AppColors.lightSurface,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                          color: isDark
                              ? AppColors.darkSurfaceCard
                              : AppColors.lightBorder,
                        ),
                      ),
                      child: ListTile(
                        dense: true,
                        leading: HugeIcon(
                          icon: HugeIcons.strokeRoundedPuzzle,
                          size: 18,
                          color: integration.enabled ? null : Colors.grey,
                        ),
                        title: Text(
                          integration.serverLabel ?? integration.pluginId ?? '',
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            decoration: integration.enabled
                                ? TextDecoration.none
                                : TextDecoration.lineThrough,
                            color: integration.enabled
                                ? null
                                : (isDark
                                      ? AppColors.darkMutedText
                                      : AppColors.lightMutedText),
                          ),
                        ),
                        subtitle: Text(
                          integration.type == McpIntegrationType.plugin
                              ? 'Plugin (${integration.pluginId})'
                              : (integration.serverUrl ?? ''),
                          style: const TextStyle(fontSize: 11),
                        ),
                        trailing: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            ShadSwitch(
                              value: integration.enabled,
                              onChanged: (v) => ref
                                  .read(chatMcpConfigProvider.notifier)
                                  .toggleIntegration(index, v),
                            ),
                            const SizedBox(width: 4),
                            ShadIconButton.ghost(
                              icon: const HugeIcon(
                                icon: HugeIcons.strokeRoundedDelete01,
                                size: 18,
                                color: Colors.red,
                              ),
                              onPressed: () => ref
                                  .read(chatMcpConfigProvider.notifier)
                                  .removeIntegration(index),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }

  void _showImportJsonDialog(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final jsonController = TextEditingController();

    showDialog<void>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
          ),
          title: Row(
            children: [
              const HugeIcon(icon: HugeIcons.strokeRoundedFileImport, size: 22),
              const SizedBox(width: 8),
              Expanded(
                child: Text(
                  l10n.import_mcp_json_dialog_title,
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: isDark
                        ? AppColors.darkBackground
                        : AppColors.lightSurface,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: isDark
                          ? AppColors.darkSurfaceCard
                          : AppColors.lightBorder,
                    ),
                  ),
                  child: Text(
                    l10n.import_mcp_json_instructions,
                    style: TextStyle(
                      fontSize: 12,
                      color: isDark
                          ? AppColors.darkMutedText
                          : AppColors.lightMutedText,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                ShadInput(
                  controller: jsonController,
                  maxLines: 8,
                  placeholder: Text(
                    l10n.import_mcp_json_placeholder,
                    style: const TextStyle(fontSize: 11),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            ShadButton.ghost(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(l10n.cancel),
            ),
            ShadButton(
              onPressed: () {
                final jsonStr = jsonController.text.trim();
                if (jsonStr.isNotEmpty) {
                  final importedCount = ref
                      .read(chatMcpConfigProvider.notifier)
                      .importIntegrationsFromJson(jsonStr);
                  Navigator.of(dialogContext).pop();

                  ScaffoldMessenger.maybeOf(context)?.showSnackBar(
                    SnackBar(
                      content: Text(
                        importedCount > 0
                            ? l10n.mcp_import_success(importedCount)
                            : l10n.mcp_import_failed,
                      ),
                      backgroundColor: importedCount > 0
                          ? Colors.green
                          : Colors.red,
                    ),
                  );
                }
              },
              child: Text(l10n.import_mcp_json),
            ),
          ],
        );
      },
    );
  }

  void _addServer() {
    final added = ref
        .read(chatMcpConfigProvider.notifier)
        .addIntegrationFromInput(
          label: _serverLabelController.text,
          url: _serverUrlController.text,
        );
    if (!added) return;

    _serverLabelController.clear();
    _serverUrlController.clear();
    FocusScope.of(context).unfocus();
  }

  ModelInfo? _activeSelectedModel({required bool watch}) {
    final model = watch
        ? ref.watch(selectedModelProvider)
        : ref.read(selectedModelProvider);
    final activeServer = watch
        ? ref.watch(activeServerProvider)
        : ref.read(activeServerProvider);
    if (model == null || model.serverId != activeServer?.id) return null;
    return model;
  }

  bool _selectedModelHasMaxTokens() {
    final model = _activeSelectedModel(watch: true);
    if (model == null) return false;
    return ref.watch(
      settingsProvider.select(
        (s) => s.maxTokensForModel(model.serverId, model.id) != null,
      ),
    );
  }

  void _updateParam(
    WidgetRef ref,
    String? conversationId, {
    double? temperature,
    double? topP,
    int? maxTokens,
    int? contextLength,
  }) {
    if (conversationId == null) {
      final notifier = ref.read(settingsProvider.notifier);
      if (temperature != null) notifier.setTemperature(temperature);
      if (topP != null) notifier.setTopP(topP);
      if (maxTokens != null) {
        // Before a chat exists the field shows the limit a new chat would
        // get, so that is the limit it changes.
        final model = _activeSelectedModel(watch: false);
        notifier.setMaxTokensInEffect(
          maxTokens,
          serverId: model?.serverId,
          modelId: model?.id,
        );
      }
      if (contextLength != null) notifier.setContextLength(contextLength);
      return;
    }

    ref
        .read(conv.conversationsProvider.notifier)
        .updateChatParams(
          conversationId,
          temperature: temperature,
          topP: topP,
          maxTokens: AppSettings.maxTokensFrom(maxTokens),
          contextLength: contextLength,
        );
  }

  void _resetToDefaults(WidgetRef ref, String? conversationId) {
    if (conversationId == null) return;
    FocusScope.of(context).unfocus();
    ref
        .read(conv.conversationsProvider.notifier)
        .updateChatParams(
          conversationId,
          clearTemperature: true,
          clearTopP: true,
          clearMaxTokens: true,
        );
  }
}

class _McpBadge extends StatelessWidget {
  const _McpBadge({required this.label, required this.isDark});

  final String label;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.amber.withValues(alpha: isDark ? 0.18 : 0.14),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: Colors.amber.withValues(alpha: 0.45)),
      ),
      child: Text(
        label.toUpperCase(),
        style: const TextStyle(
          color: Color(0xFFB45309),
          fontSize: 9,
          fontWeight: FontWeight.w700,
          letterSpacing: 0.4,
        ),
      ),
    );
  }
}

class _ParamSlider extends StatelessWidget {
  const _ParamSlider({
    required this.label,
    required this.value,
    required this.min,
    required this.max,
    required this.divisions,
    required this.description,
    required this.onChanged,
    required this.isDark,
    required this.sendToApi,
    required this.sendToApiLabel,
    required this.onSendToApiChanged,
  });

  final String label;
  final double value;
  final double min;
  final double max;
  final int divisions;
  final String description;
  final ValueChanged<double> onChanged;
  final bool isDark;

  /// Global switch: when off the value isn't sent to remote APIs (#81).
  final bool sendToApi;
  final String sendToApiLabel;
  final ValueChanged<bool> onSendToApiChanged;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              label,
              style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
            ),
            Text(
              value.toStringAsFixed(2),
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ShadSlider(
          initialValue: value,
          min: min,
          max: max,
          enabled: sendToApi,
          onChanged: onChanged,
        ),
        const SizedBox(height: 4),
        Text(
          description,
          style: TextStyle(
            fontSize: 12,
            color: isDark ? Colors.white54 : Colors.black54,
          ),
        ),
        Row(
          children: [
            Expanded(
              child: Text(
                sendToApiLabel,
                style: TextStyle(
                  fontSize: 12,
                  color: isDark ? Colors.white70 : Colors.black87,
                ),
              ),
            ),
            Switch.adaptive(value: sendToApi, onChanged: onSendToApiChanged),
          ],
        ),
      ],
    );
  }
}

class _ParamInput extends StatefulWidget {
  const _ParamInput({
    required this.label,
    required this.value,
    required this.description,
    required this.onChanged,
    required this.isDark,
    required this.sendToApi,
    required this.sendToApiLabel,
    required this.onSendToApiChanged,
  });

  final String label;
  final int value;
  final String description;
  final ValueChanged<int> onChanged;
  final bool isDark;
  final bool sendToApi;
  final String sendToApiLabel;
  final ValueChanged<bool> onSendToApiChanged;

  @override
  State<_ParamInput> createState() => _ParamInputState();
}

class _ParamInputState extends State<_ParamInput> {
  late final TextEditingController _controller;
  late final FocusNode _focusNode;
  final List<int> _pendingEmittedValues = [];

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.value.toString());
    _focusNode = FocusNode()..addListener(_handleFocusChange);
  }

  @override
  void dispose() {
    _focusNode.removeListener(_handleFocusChange);
    _focusNode.dispose();
    _controller.dispose();
    super.dispose();
  }

  void _handleFocusChange() {
    if (!_focusNode.hasFocus) {
      _pendingEmittedValues.clear();
      _syncText(widget.value.toString());
    }
  }

  void _syncText(String text) {
    if (_controller.text == text) return;
    _controller.value = TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: text.length),
    );
  }

  @override
  void didUpdateWidget(covariant _ParamInput oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.value == oldWidget.value) return;

    final matchIndex = _pendingEmittedValues.lastIndexOf(widget.value);
    if (matchIndex != -1) {
      _pendingEmittedValues.removeRange(0, matchIndex + 1);
    }

    final parsed = int.tryParse(_controller.text);
    if (parsed == widget.value) return;

    // Sync when unfocused or when the change came from outside (not an echo
    // of the user's in-flight typing).
    if (!_focusNode.hasFocus ||
        (matchIndex == -1 && _pendingEmittedValues.isEmpty)) {
      _syncText(widget.value.toString());
    }
  }

  void _handleChanged(String raw) {
    final parsed = int.tryParse(raw);
    final normalized = AppSettings.maxTokensFrom(parsed);
    if (normalized == null || normalized == widget.value) return;
    _pendingEmittedValues.add(normalized);
    widget.onChanged(normalized);
  }

  void _handleSubmitted(String _) {
    _pendingEmittedValues.clear();
    _syncText(widget.value.toString());
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          widget.label,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
        ),
        const SizedBox(height: 8),
        ShadInput(
          key: const ValueKey('chat_max_tokens'),
          controller: _controller,
          focusNode: _focusNode,
          enabled: widget.sendToApi,
          keyboardType: TextInputType.number,
          inputFormatters: [
            FilteringTextInputFormatter.digitsOnly,
            LengthLimitingTextInputFormatter(AppSettings.maxTokensDigits),
          ],
          onChanged: _handleChanged,
          onSubmitted: _handleSubmitted,
        ),
        const SizedBox(height: 4),
        Text(
          widget.description,
          style: TextStyle(
            fontSize: 11,
            color: widget.isDark ? Colors.white54 : Colors.black54,
          ),
        ),
        Row(
          children: [
            Expanded(
              child: Text(
                widget.sendToApiLabel,
                style: TextStyle(
                  fontSize: 12,
                  color: widget.isDark ? Colors.white70 : Colors.black87,
                ),
              ),
            ),
            Switch.adaptive(
              key: const ValueKey('chat_max_tokens_limit_toggle'),
              value: widget.sendToApi,
              onChanged: widget.onSendToApiChanged,
            ),
          ],
        ),
      ],
    );
  }
}

void showChatSettingsSheet(
  BuildContext context, {
  String initialTab = 'parameters',
}) {
  showModalBottomSheet(
    context: context,
    isScrollControlled: true,
    backgroundColor: Colors.transparent,
    builder: (context) => ChatSettingsSheet(initialTab: initialTab),
  );
}
