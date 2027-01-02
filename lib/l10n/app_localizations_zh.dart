// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Chinese (`zh`).
class AppLocalizationsZh extends AppLocalizations {
  AppLocalizationsZh([String locale = 'zh']) : super(locale);

  @override
  String get setup_question => '你想在哪里运行 AI？';

  @override
  String get setup_phone => '在此设备上';

  @override
  String get setup_phone_detail => '下载一次即可离线聊天，无需账号。';

  @override
  String get setup_computer => '在我的电脑上';

  @override
  String get setup_cloud => '使用云服务';

  @override
  String get setup_later => '先探索一下';

  @override
  String get setup_start => '设置 AI';

  @override
  String get setup_browse => '浏览所有模型';

  @override
  String get setup_download => '下载并聊天';

  @override
  String get setup_chat => '开始聊天';

  @override
  String get setup_connect => '连接服务器';

  @override
  String get setup_highlight_offline_title => '私密离线运行';

  @override
  String get setup_highlight_offline_desc => '无需账号，直接在设备本地运行，飞行模式下也能正常聊天。';

  @override
  String get setup_highlight_servers_title => '随时连接电脑或云端';

  @override
  String get setup_highlight_servers_desc =>
      '支持连接 Ollama、LM Studio、OpenRouter、Requesty 或任意 OpenAI 兼容服务。';

  @override
  String get setup_highlight_multimodal_title => '语音、图片与文档';

  @override
  String get setup_highlight_multimodal_desc =>
      '支持本地语音免提对话，也可在聊天中直接发送照片和 PDF 文档。';

  @override
  String get setup_highlight_tools_title => '角色、记忆与工具';

  @override
  String get setup_highlight_tools_desc => '自定义专属助手、跨对话记住偏好，并接入各类 MCP 工具。';

  @override
  String get setup_highlight_background_title => '后台持续下载';

  @override
  String get setup_highlight_background_desc => '下载期间可随时切换其他应用，进度会在通知栏持续显示。';

  @override
  String get setup_notification_title => '保持后台下载';

  @override
  String get setup_notification_desc =>
      'LocalMind 使用通知来显示下载进度，并在您切换应用时保持模型在后台继续下载。';

  @override
  String get app_name => 'LocalMind';

  @override
  String get app_tagline => '您的 AI。您的设备。您的规则。';

  @override
  String get app_version => '1.0.0';

  @override
  String get cancel => '取消';

  @override
  String get confirm => '确认';

  @override
  String get delete => '删除';

  @override
  String get save => '保存';

  @override
  String get retry => '重试';

  @override
  String get close => '关闭';

  @override
  String get done => '完成';

  @override
  String get continue_action => '继续';

  @override
  String get skip => '跳过';

  @override
  String get install => '安装';

  @override
  String get download => '下载';

  @override
  String get resume => '继续';

  @override
  String get pause => '暂停';

  @override
  String get stop => '停止';

  @override
  String get edit => '编辑';

  @override
  String get preview => '预览';

  @override
  String get unload => '卸载';

  @override
  String get load => '加载';

  @override
  String get rename => '重命名';

  @override
  String get pin => 'Pin';

  @override
  String get unpin => '取消 Pin';

  @override
  String get share => '分享';

  @override
  String get copy => '复制';

  @override
  String get copied => '已复制！';

  @override
  String get copied_to_clipboard => '已复制到剪贴板';

  @override
  String get select => '选择';

  @override
  String get active => '已启用';

  @override
  String get all => '全部';

  @override
  String get none => '无';

  @override
  String get none_selected => '未选择';

  @override
  String get online => '在线';

  @override
  String get connected => '已连接';

  @override
  String get checking => '正在检查';

  @override
  String get offline => '离线';

  @override
  String get error => '错误';

  @override
  String get unknown_error => '未知错误';

  @override
  String get not_now => '暂不';

  @override
  String get enable => '启用';

  @override
  String get proceed_anyway => '仍然继续';

  @override
  String get test_connection => '测试连接';

  @override
  String get testing => '正在测试...';

  @override
  String get connection_successful => '连接成功！';

  @override
  String get connection_failed => '连接失败。请检查您的设置。';

  @override
  String get connection_failed_unreachable =>
      '无法连接到服务器。请检查地址和端口、服务器是否在网络上监听（而不只是 localhost），以及 LocalMind 是否已获准访问本地网络。';

  @override
  String get connection_failed_timeout => '服务器未能及时响应。请检查设备和服务器是否连接到同一网络或 VPN。';

  @override
  String get connection_failed_tls =>
      '安全连接失败。请检查服务器证书；如果服务器未使用 HTTPS，请改用 http://。';

  @override
  String connection_failed_unauthorized(int status) {
    return '服务器拒绝了请求（HTTP $status）。请检查 API 密钥。';
  }

  @override
  String get connection_failed_not_found =>
      '服务器已响应，但未找到预期的 API 路由。请检查服务器类型、端口和路径前缀。';

  @override
  String connection_failed_status(int status) {
    return '服务器返回了 HTTP $status。';
  }

  @override
  String get connection_failed_missing_key => '此服务提供方需要 API 密钥。';

  @override
  String get connection_warning_lmstudio_native =>
      '已连接，但只能通过兼容 OpenAI 的 /v1 路由访问。聊天使用 LM Studio 原生的 /api/v1 路由，请确认代理会转发这些路由。';

  @override
  String get context_length_server_default => '服务器默认值';

  @override
  String get context_length_use_server_default => '使用服务器默认值';

  @override
  String get save_continue => '保存并继续';

  @override
  String get save_changes => '保存更改';

  @override
  String get finish_setup => '完成设置';

  @override
  String get start_new_chat => '开始新聊天';

  @override
  String get cannot_undo => '此操作无法撤销。';

  @override
  String get ram_warning => '内存警告';

  @override
  String get recommended => '推荐';

  @override
  String get may_be_large => '可能对于此设备来说过大';

  @override
  String get calculating => '正在计算...';

  @override
  String get download_failed => '下载失败';

  @override
  String get downloaded => '已下载';

  @override
  String get not_downloaded => '未下载';

  @override
  String get installed => '已安装';

  @override
  String get not_installed => '未安装';

  @override
  String get loading => '正在加载...';

  @override
  String get thinking => '正在思考';

  @override
  String get processing => '正在处理...';

  @override
  String get initializing => '正在初始化...';

  @override
  String get ready => '就绪';

  @override
  String get preparing_app => '正在准备应用...';

  @override
  String get initializing_services => '正在初始化服务...';

  @override
  String get configuring_server => '正在配置服务器...';

  @override
  String get startup_failed => '启动失败';

  @override
  String get something_went_wrong => '出了点问题';

  @override
  String get delete_model_title => '删除模型';

  @override
  String delete_model_body(String name) {
    return '您确定要删除 $name 吗？';
  }

  @override
  String delete_model_body_with_size(String name, String size) {
    return '您确定要删除 $name 吗？这释放大约 $size 的空间。\n\n如有需要，您稍后可以重新下载此模型。';
  }

  @override
  String get delete_voice_title => '删除语音';

  @override
  String delete_voice_body(String name, String size) {
    return '您确定要删除 $name 吗？这释放大约 $size 的空间。\n\n如有需要，您稍后可以重新下载此语音。';
  }

  @override
  String get delete_server_title => '删除服务器';

  @override
  String delete_server_body(String name) {
    return '您确定要删除 \"$name\" 吗？此操作无法撤销。';
  }

  @override
  String get delete_conversation_title => '删除对话吗？';

  @override
  String delete_conversation_body(String title) {
    return '您确定要删除 \"$title\" 吗？此操作无法撤销。';
  }

  @override
  String get delete_message_title => '删除消息吗？';

  @override
  String delete_persona_title(String name) {
    return '删除 \"$name\" 吗？';
  }

  @override
  String get delete_persona_body => '此操作无法撤销。';

  @override
  String get delete_builtin_persona_body => '这是一个内置角色。您稍后可以在“设置”中将其恢复。';

  @override
  String get restore_builtin_personas => '恢复默认角色';

  @override
  String get restore_builtin_personas_desc => '重新添加您已删除的任何内置角色';

  @override
  String get restore_builtin_personas_success => '已恢复默认角色';

  @override
  String get clear_personas => '清除角色';

  @override
  String get enable_image_compression => '发送前压缩图片';

  @override
  String get enable_image_compression_desc => '调整并压缩附加图片的大小，以使上传大小保持在服务器限制内';

  @override
  String get image_compression_level => '压缩强度';

  @override
  String get image_compression_level_desc => '较高的压缩强度会生成质量较低但上传更小的图片';

  @override
  String get image_compression_level_low => '低';

  @override
  String get image_compression_level_medium => '中';

  @override
  String get image_compression_level_high => '高';

  @override
  String get sort_models_tooltip => '排序模型';

  @override
  String get sort_by_favorites => '收藏优先';

  @override
  String get sort_by_name => '名称 (A-Z)';

  @override
  String get sort_by_size_smallest => '大小 (从小到大)';

  @override
  String get sort_by_size_largest => '大小 (从大到小)';

  @override
  String get sort_by_context_length => '上下文长度';

  @override
  String bulk_ai_rename_progress(int done, int total) {
    return '正在重命名 $done/$total...';
  }

  @override
  String selected_count(int count) {
    return '已选择 $count 个';
  }

  @override
  String get ai_rename_tooltip => '使用 AI 重命名所选内容';

  @override
  String get new_chat_in_folder_tooltip => '在此文件夹中新建聊天';

  @override
  String total_tokens_count(int count) {
    return '$count 个 Token';
  }

  @override
  String get smart_replies_use_persona => '在智能回复中应用角色';

  @override
  String get smart_replies_use_persona_desc => '建议的回复将符合当前启用角色的语气，而不是通用的助手语气';

  @override
  String get keep_persona_on_new_chat => '新聊天保留角色';

  @override
  String get keep_persona_on_new_chat_desc => '开始新聊天时不要清除选定的角色';

  @override
  String get role_swap_button_enabled => '显示角色切换按钮';

  @override
  String get role_swap_button_enabled_desc =>
      '在聊天输入框中显示一个按钮，允许您以助手而非用户的身份发送消息，而不生成任何回复';

  @override
  String get processing_prompt_label => '正在处理提示词…';

  @override
  String get processing_image_label => '正在处理图片…';

  @override
  String get generating_label => '正在生成…';

  @override
  String get prompts_processed_label => '已处理提示词';

  @override
  String get prompt_processing_indicator_enabled => '显示提示词处理状态';

  @override
  String get prompt_processing_indicator_enabled_desc =>
      '在聊天输入框上方显示实时提示词处理进度和每个聊天已处理的提示词数量。';

  @override
  String get always_show_context_usage => 'Always show context usage';

  @override
  String get always_show_context_usage_desc =>
      'Show how much of the model\'s context a chat has used from the first message. When off, the ring appears once half the context is used.';

  @override
  String get send_as_user_tooltip => '以用户身份发送';

  @override
  String get send_as_assistant_tooltip => '以助手身份发送 (无回复)';

  @override
  String get insert_without_generating_tooltip => '仅插入不生成回复';

  @override
  String get token_usage_title => 'Token 使用情况';

  @override
  String get total_tokens_label => '已用 Token';

  @override
  String get usage_percent_label => '已用上下文';

  @override
  String get export_choice_title => '导出';

  @override
  String get export_choice_body => '您希望如何导出此内容？';

  @override
  String get copy_to_clipboard => '复制到剪贴板';

  @override
  String bulk_export_conversations_success(int count) {
    return '已成功导出 $count 个对话';
  }

  @override
  String get bulk_ai_rename_confirm_title => '使用 AI 重命名？';

  @override
  String bulk_ai_rename_confirm_body(int count) {
    return '这将请求 AI 为每个选定的 $count 个对话生成新标题，替换其当前的标题。此操作可能需要一些时间，且无法撤销。';
  }

  @override
  String get sort_by_modified_date => '最近修改';

  @override
  String get sort_by_created_date => '创建日期';

  @override
  String get sort_title => '排序';

  @override
  String get clear_conversation_title => '清除对话吗？';

  @override
  String get clear_conversation_body => '这会删除此对话中的所有消息。';

  @override
  String get clear => '清除';

  @override
  String label_completed(String label) {
    return '$label 已完成';
  }

  @override
  String error_with_message(String error) {
    return '错误: $error';
  }

  @override
  String preview_failed(String error) {
    return '预览失败: $error';
  }

  @override
  String loading_model(String modelId) {
    return '正在加载 $modelId...';
  }

  @override
  String model_loaded(String modelId, String backend) {
    return '模型已加载: $modelId ($backend)';
  }

  @override
  String get no_model_loaded => '未加载任何模型。点击 “管理设备端模型” 以下载并加载模型。';

  @override
  String loading_model_error(String error) {
    return '错误: $error';
  }

  @override
  String get delete_conversation => '删除对话吗？';

  @override
  String get nav_history => '历史';

  @override
  String get nav_servers => '服务器';

  @override
  String get nav_local_models => '本地模型';

  @override
  String get nav_tts => '语音合成';

  @override
  String get nav_personas => '角色';

  @override
  String get nav_settings => '设置';

  @override
  String get nav_new_chat => '新聊天';

  @override
  String get search_hint => '搜索对话...';

  @override
  String get no_server_selected => '未选择服务器';

  @override
  String get switch_server => '切换服务器';

  @override
  String get switch_server_subtitle => '选择要连接的服务器';

  @override
  String get manage_servers => '管理服务器';

  @override
  String get open_source => '开源';

  @override
  String get open_source_desc => 'LocalMind 是开源项目。可在 GitHub 上关注我们的进展或参与贡献。';

  @override
  String get star_on_github => '在 GitHub 上点亮 Star';

  @override
  String get add_more => '添加更多';

  @override
  String get on_github => '在 GitHub 上';

  @override
  String get could_not_open_github => '无法打开 GitHub。';

  @override
  String get settings_title => '设置';

  @override
  String get settings_appearance => '外观';

  @override
  String get settings_language => '语言';

  @override
  String get language_system_default => '系统默认';

  @override
  String get settings_tts => '语音合成 (TTS)';

  @override
  String get settings_android_assistant => 'Android 助手';

  @override
  String get assistant_default_title => '默认语音助手';

  @override
  String get assistant_default_description =>
      '将 Localmind 设置为 Android 系统默认的语音助手。';

  @override
  String get assistant_status_active => 'Localmind 已设置为默认助手';

  @override
  String get assistant_status_available => '可将 Localmind 设置为默认助手';

  @override
  String get assistant_status_manual => '打开系统设置并手动选择 Localmind';

  @override
  String get assistant_status_unsupported => '默认助手设置仅适用于 Android 7.0+';

  @override
  String get assistant_status_checking => '正在检查助手状态…';

  @override
  String get assistant_set_default => '设置默认助手';

  @override
  String get assistant_open_settings => '打开助手设置';

  @override
  String assistant_error(Object error) {
    return '错误: $error';
  }

  @override
  String get settings_behavior => '行为';

  @override
  String get settings_on_device => '设备端推理';

  @override
  String get settings_default_server => '默认服务器';

  @override
  String get settings_default_persona => '默认角色';

  @override
  String get settings_default_model => '默认模型';

  @override
  String get settings_default_model_desc => '开始新聊天时自动选择。';

  @override
  String get settings_privacy => '隐私';

  @override
  String get settings_data_management => '数据管理';

  @override
  String get settings_about => '关于';

  @override
  String get theme => '主题';

  @override
  String get theme_system => '系统';

  @override
  String get theme_light => '亮色';

  @override
  String get theme_dark => '暗色';

  @override
  String get theme_claude => 'Claude';

  @override
  String get font_size => '字体大小';

  @override
  String get font_size_desc => '调整聊天中的文本大小。';

  @override
  String get font_preview => '敏捷的棕色狐狸跳过那只懒狗。';

  @override
  String get code_theme_dark => '代码主题 (暗色)';

  @override
  String get code_theme_light => '代码主题 (亮色)';

  @override
  String get code_theme_desc => '选择代码块的语法高亮主题。';

  @override
  String get tts_engine => 'TTS 引擎';

  @override
  String get tts_engine_system => '系统 TTS';

  @override
  String get tts_engine_kitten => 'Kitten TTS';

  @override
  String get voice => '语音';

  @override
  String get voice_female => '女声';

  @override
  String get voice_male => '男声';

  @override
  String get voice_other => '其他';

  @override
  String get tts_speed => 'TTS 速度';

  @override
  String get tts_speed_desc => '调整播放速率。';

  @override
  String get manage_tts_models => '管理 TTS 模型';

  @override
  String get manage_on_device_models => '管理设备端模型';

  @override
  String get enable_smart_reply => '智能回复';

  @override
  String get ai_user_response_enabled => 'AI 用户消息 (长按发送)';

  @override
  String get ai_user_response_enabled_desc => '长按发送按钮 3 秒钟以让 AI 撰写并发送您的下一条消息';

  @override
  String get ai_user_response_tooltip => '使用 AI 生成用户消息';

  @override
  String get streaming_responses => '流式响应';

  @override
  String get auto_generate_titles => '自动生成标题';

  @override
  String get send_on_enter => '按 Enter 键发送';

  @override
  String get show_system_messages => '显示系统消息';

  @override
  String get show_system_messages_desc => '当没有选定角色时，每次请求都发送默认的助手系统提示词';

  @override
  String get show_system_messages_in_chat => '在聊天中显示系统消息';

  @override
  String get show_system_messages_in_chat_desc =>
      '将系统消息 (例如来自导入的备份) 作为对话中的可见气泡显示';

  @override
  String get auto_collapse_thinking => '自动折叠思考过程';

  @override
  String get auto_collapse_thinking_desc => '存在主要回复时，在生成完成后自动折叠推理过程';

  @override
  String get auto_collapse_tool_calls => 'Collapse Tool Calls';

  @override
  String get auto_collapse_tool_calls_desc =>
      'Show the tool calls of a reply as a short list of steps. Tap a step to see its details.';

  @override
  String get haptic_feedback => '触觉反馈';

  @override
  String get enable_mcp => '启用 MCP';

  @override
  String get new_chat_mcp_default => '新聊天默认启用 MCP';

  @override
  String get mcp_tool_round_limit => 'Tool call limit per reply';

  @override
  String mcp_tool_round_limit_desc(int max) {
    return 'How many rounds of tool calls a model can make in one reply, up to $max. After the last round it has to answer.';
  }

  @override
  String get show_data_indicator => '显示数据指示器';

  @override
  String get privacy_info => '\"LocalMind 绝不查看您的数据\"';

  @override
  String get delete_all_conversations => '删除所有对话';

  @override
  String get reset_settings_defaults => '重置设置至默认值';

  @override
  String get chat_title => 'LocalMind';

  @override
  String get chat_parameters_tooltip => '聊天参数';

  @override
  String get change_persona => '更换角色';

  @override
  String get set_persona => '设置角色';

  @override
  String get remove_persona => '删除角色';

  @override
  String get clear_conversation => '清除对话';

  @override
  String get connection_error => '连接错误。请检查您的服务器。';

  @override
  String get disconnected => '与服务器断开连接。';

  @override
  String get configure => '配置';

  @override
  String get select_model => '选择模型';

  @override
  String get select_persona => '选择角色';

  @override
  String get manage_personas => '管理角色';

  @override
  String get personas_combine_hint => '选定的角色将被合并';

  @override
  String get start_conversation => '开始对话';

  @override
  String get recent_chats => '最近聊天';

  @override
  String get see_all => '查看全部';

  @override
  String get quick_write => '帮我写一个函数';

  @override
  String get quick_explain => '解释这段代码';

  @override
  String get quick_debug => '帮我调试这个';

  @override
  String get quick_async => '我该如何使用 async/await？';

  @override
  String get history_missing_title => '历史记录丢失';

  @override
  String get history_missing_desc => '此聊天中的消息已被删除，或历史记录已损坏。';

  @override
  String get technical_details => '技术细节';

  @override
  String get last_error => '上次错误:';

  @override
  String get copy_info => '复制信息';

  @override
  String get conversation_id => '对话 ID';

  @override
  String get created_at => '创建于';

  @override
  String get expected_messages => '预期消息';

  @override
  String get debug_dialog_desc => '用以帮助识别同步问题的诊断信息。';

  @override
  String get chat_input_hint => '问任何问题';

  @override
  String get send_message_tooltip => '发送消息';

  @override
  String get stop_generation_tooltip => '停止生成';

  @override
  String get attach_images_tooltip => '附加图片';

  @override
  String get start_listening_tooltip => '开始聆听';

  @override
  String get stop_listening_tooltip => '停止聆听';

  @override
  String tool_label(String toolCallId) {
    return '工具: $toolCallId';
  }

  @override
  String get tool_unknown => '工具: 未知';

  @override
  String get message_options => '消息选项';

  @override
  String get copy_markdown => '复制为 Markdown';

  @override
  String get copied_markdown => '已复制为 Markdown';

  @override
  String get read_aloud => '朗读';

  @override
  String get stop_reading => '停止朗读';

  @override
  String get more => '更多';

  @override
  String character_count(int length) {
    return '$length 个字符';
  }

  @override
  String get edit_message => '编辑消息';

  @override
  String get edit_message_desc => '保存将移除下方助手的回复并重新生成。';

  @override
  String get save_regenerate => '保存并重新生成';

  @override
  String get chat_settings_title => '聊天设置';

  @override
  String get reset_defaults => '重置默认值';

  @override
  String get parameters_tab => '参数';

  @override
  String get mcp_tab => 'MCP';

  @override
  String get temperature => '温度';

  @override
  String get temperature_desc => '控制随机性：较高 = 创意，较低 = 专注';

  @override
  String get top_p => 'Top P';

  @override
  String get top_p_desc => '核采样阈值';

  @override
  String get max_tokens => '最大 Token 数';

  @override
  String get max_tokens_desc => '响应限制';

  @override
  String get context_length => '上下文长度';

  @override
  String get context_length_desc => '历史窗口';

  @override
  String get context_sliding_title => 'Context shifting';

  @override
  String get context_sliding_desc =>
      'Drop older messages when the context fills up, keeping the system prompt and your latest message. A limit on recent messages applies to every request.';

  @override
  String get context_history_limit_label => 'Recent messages to keep';

  @override
  String get context_history_limit_auto => 'Auto';

  @override
  String context_history_limit_count(int count) {
    return '$count msgs';
  }

  @override
  String get mcp_disabled_warning => 'MCP 已在全局被禁用。请在设置中启用以使用这些功能。';

  @override
  String get mcp_enable_chat => '为此聊天启用 MCP';

  @override
  String mcp_connection_failed(String error) {
    return '连接失败：$error';
  }

  @override
  String get mcp_tools_unsupported_runtime =>
      '此模型的运行环境暂不支持调用工具。切换到 Gemma (LiteRT) 模型或服务器模型即可使用 MCP 工具。';

  @override
  String get auto_execute_tools => '自动执行工具';

  @override
  String get beta_label => 'Beta';

  @override
  String get experimental_label => '实验性';

  @override
  String get add_ephemeral_mcp => '添加临时 MCP 服务器';

  @override
  String get mcp_label_placeholder => '标签';

  @override
  String get mcp_url_placeholder => 'URL (https://...)';

  @override
  String get active_integrations => '活动集成';

  @override
  String get import_mcp_json => '导入 JSON';

  @override
  String get import_mcp_json_dialog_title => '导入 MCP 配置 JSON';

  @override
  String get import_mcp_json_instructions =>
      '直接从 LM Studio (mcp.json) 复制 mcpServers JSON 或在下方粘贴插件数组：';

  @override
  String get import_mcp_json_placeholder => '在此粘贴 mcpServers JSON 或插件列表...';

  @override
  String mcp_import_success(int count) {
    return '已成功导入 $count 个集成';
  }

  @override
  String get mcp_import_failed => 'JSON 中未找到有效的 MCP 集成';

  @override
  String get enable_notifications => '启用通知';

  @override
  String get enable_notifications_desc => '在模型下载完成时获得通知。';

  @override
  String get chat_history_title => '聊天历史';

  @override
  String get conversation_just_now => '刚刚';

  @override
  String conversation_minutes_ago(int minutes) {
    return '$minutes分钟前';
  }

  @override
  String conversation_hours_ago(int hours) {
    return '$hours小时前';
  }

  @override
  String get conversation_yesterday => '昨天';

  @override
  String conversation_days_ago(int days) {
    return '$days天前';
  }

  @override
  String conversation_date(int month, int day, int year) {
    return '$month/$day/$year';
  }

  @override
  String get options_tooltip => '选项';

  @override
  String get no_results_found => '未找到结果';

  @override
  String get no_conversations_yet => '尚无对话';

  @override
  String get try_different_search => '尝试不同的搜索词';

  @override
  String get start_new_conversation => '开始新对话';

  @override
  String get rename_conversation => '重命名对话';

  @override
  String get enter_new_title => '输入新标题';

  @override
  String get pinned_section => '已 pin';

  @override
  String get today_section => '今天';

  @override
  String get yesterday_section => '昨天';

  @override
  String get previous_7_days => '前 7 天';

  @override
  String get previous_30_days => '前 30 天';

  @override
  String get older_section => '更早';

  @override
  String get onboarding_choose_language => '选择语言';

  @override
  String get onboarding_choose_language_desc => '选择您首选的语言。您随时可以在设置中更改此项。';

  @override
  String get onboarding_localmind => 'LOCALMIND';

  @override
  String get onboarding_connect_server => '连接您的\n服务器';

  @override
  String get onboarding_connect_desc =>
      '连接到 LM Studio、Ollama 或\nOpenRouter，开启您的私有 AI\n体验。';

  @override
  String get openai_compatible_api => 'OpenAI 兼容 API';

  @override
  String get https_requires_ssl => 'HTTPS 需要 SSL';

  @override
  String get most_local_setups_use_http => '大多数本地配置使用 http://';

  @override
  String get onboarding_welcome => '欢迎使用 LocalMind';

  @override
  String get server_type_on_device => '设备端';

  @override
  String get server_type_lm_studio => 'LM Studio';

  @override
  String get server_type_ollama => 'Ollama';

  @override
  String get server_type_ollama_cloud => 'Ollama Cloud';

  @override
  String get server_type_ollama_cloud_sub => '托管云服务';

  @override
  String get server_type_ollama_cloud_display => 'Ollama Cloud';

  @override
  String get server_address_ollama_cloud => 'ollama.com';

  @override
  String get ollama_cloud_disclosure =>
      '连接 Ollama Cloud 后，您的聊天消息和输入将被发送至 Ollama 的托管服务器进行推理。LocalMind 不会跟踪或存储您的对话。您可以随时在 ollama.com/settings/keys 撤销此密钥。';

  @override
  String get api_key_required_ollama_cloud => 'Ollama Cloud 需要 API 密钥';

  @override
  String get api_key_hint_ollama_cloud => '粘贴您的 Ollama Cloud API 密钥';

  @override
  String get add_server_ollama_cloud_subtitle =>
      '使用来自 ollama.com/settings/keys 的 API 密钥连接到 Ollama Cloud，以访问托管云端模型。';

  @override
  String get add_server_openrouter_subtitle =>
      '使用有效的 API 密钥通过 OpenRouter 连接，并为此配置文件做好模型路由准备。';

  @override
  String get add_server_requesty_subtitle =>
      '使用有效的 API 密钥通过 Requesty 连接，并为此配置文件做好模型路由准备。';

  @override
  String get add_server_standard_compute_subtitle =>
      '使用有效的 API 密钥通过 Standard Compute 连接，并为此配置文件做好模型路由准备。';

  @override
  String get add_server_quicksilver_pro_subtitle =>
      '使用有效的 API 密钥通过 QuickSilver Pro 连接，并为此配置文件做好模型路由准备。';

  @override
  String get add_server_endpoint_subtitle => '配置本地或自托管端点，然后在保存前验证连接。';

  @override
  String get server_type_openrouter => 'OpenRouter';

  @override
  String get server_type_requesty => 'Requesty';

  @override
  String get server_type_standard_compute => 'Standard Compute';

  @override
  String get server_type_quicksilver_pro => 'QuickSilver Pro';

  @override
  String get server_type_openrouter_sub => '统一云';

  @override
  String get server_type_requesty_sub => '统一云';

  @override
  String get server_type_standard_compute_sub => '统一云';

  @override
  String get server_type_quicksilver_pro_sub => '统一云';

  @override
  String get ready_continue => '准备好继续';

  @override
  String get waiting_selection => '等待选择';

  @override
  String get setup_connection => '设置连接';

  @override
  String setup_connection_desc(String server) {
    return '配置您的 $server 服务器以开始聊天。';
  }

  @override
  String get server_name => '服务器名称';

  @override
  String get name_required => '需要名称';

  @override
  String get name_max_50 => '最多 50 个字符';

  @override
  String get host_label => '主机 / IP 地址';

  @override
  String get host_required => '需要主机地址';

  @override
  String get port_label => '端口';

  @override
  String get port_required => '需要端口';

  @override
  String get port_invalid => '必须是数字';

  @override
  String get port_range => '输入有效的端口号 (1-65535)';

  @override
  String get api_key_required => 'API 密钥 *';

  @override
  String get api_key_optional => 'API 密钥 (可选)';

  @override
  String get api_key_required_openrouter => 'OpenRouter 需要 API 密钥';

  @override
  String get api_key_required_requesty => 'Requesty 需要 API 密钥';

  @override
  String get api_key_required_standard_compute => 'Standard Compute 需要 API 密钥';

  @override
  String get api_key_required_quicksilver_pro => 'QuickSilver Pro 需要 API 密钥';

  @override
  String get api_key_format => 'OpenRouter API 密钥以 sk- 开头';

  @override
  String get my_server_hint => '我的服务器';

  @override
  String get name_length_validation => '名称必须在 50 个字符以内';

  @override
  String get host_valid => '输入有效的主机名或 IP 地址';

  @override
  String get api_key_hint_openrouter => 'sk-...';

  @override
  String get api_key_hint_requesty => 'rqsty-...';

  @override
  String get api_key_hint_standard_compute => 'sk_live_...';

  @override
  String get api_key_hint_quicksilver_pro => 'sk-...';

  @override
  String get api_key_hint_generic => '适用于已验证的服务器';

  @override
  String get update_server => '更新服务器';

  @override
  String get save_server => '保存服务器';

  @override
  String get server_updated => '服务器已更新';

  @override
  String get server_added => '服务器已添加';

  @override
  String get download_model_title => '下载模型';

  @override
  String get download_model_desc => '选择要下载的模型。\n它将在您的设备上本地运行。';

  @override
  String get no_model_downloaded_title => '尚未下载模型';

  @override
  String get no_model_downloaded_desc =>
      '如要使用设备端 AI，至少需要下载或选择一个模型。你可以现在选择模型，也可以先跳过，稍后在设置中下载。';

  @override
  String get choose_a_model => '选择模型';

  @override
  String get skip_for_now => '暂时跳过';

  @override
  String get download_in_progress_title => '正在下载';

  @override
  String get download_in_progress_desc =>
      '模型正在下载。你可以等待下载完成，也可以让下载在后台继续并接着使用应用。';

  @override
  String get wait_for_download => '等待';

  @override
  String get continue_anyway => '仍要继续';

  @override
  String get download_model_required_hint => '设备端聊天至少需要一个已下载的模型。';

  @override
  String get on_device_android_only => '设备端推理当前仅可在 Android 上使用。';

  @override
  String get total_ram => '总内存';

  @override
  String get available => '可用';

  @override
  String ram_min_required(String fileSize) {
    return '最低要求 $fileSize GB 内存 (RAM)';
  }

  @override
  String download_progress(String percent, String speed) {
    return '$percent% • $speed';
  }

  @override
  String eta_label(String eta) {
    return '预计剩余时间: $eta';
  }

  @override
  String paused_progress(String percent) {
    return '已暂停 - $percent%';
  }

  @override
  String ram_warning_body_download(String ram, String totalMemory) {
    return '此模型需要至少 $ram GB 内存，但您的设备仅有 $totalMemory。它可能无法正常运行，或会导致应用崩溃。';
  }

  @override
  String ram_warning_body_load(String availableRAM, String ram) {
    return '您的设备当前有 $availableRAM 可用内存，但此模型推荐至少 $ram GB。加载它可能会失败或导致系统不稳定。';
  }

  @override
  String get choose_theme => '选择主题';

  @override
  String get choose_theme_desc => '个性化应用程序外观。您随时可以在设置中更改此项。';

  @override
  String get theme_card_system => '系统';

  @override
  String get theme_card_system_sub => '匹配您的设备设置';

  @override
  String get theme_card_light => '亮色';

  @override
  String get theme_card_light_sub => '干净明亮';

  @override
  String get theme_card_dark => '暗色';

  @override
  String get theme_card_dark_sub => '保护眼睛';

  @override
  String get theme_card_claude => 'Claude';

  @override
  String get theme_card_claude_sub => '温馨的桃色色调主题';

  @override
  String get stay_updated => '保持更新';

  @override
  String get stay_updated_desc => '在您的 AI 模型下载完成或长时间运行的任务结束时获得通知。';

  @override
  String get notification_benefit_downloads => '模型下载进度';

  @override
  String get notification_benefit_completions => '生成完成';

  @override
  String get notification_benefit_background => '后台任务状态';

  @override
  String get allow_notifications => '允许通知';

  @override
  String get servers_title => '服务器';

  @override
  String get no_servers_yet => '尚无服务器';

  @override
  String get no_servers_desc => '添加您的首个服务器以开始与 AI 模型聊天。';

  @override
  String get add_server => '添加服务器';

  @override
  String switched_to_server(String name) {
    return '已切换到 $name';
  }

  @override
  String get edit_server => '编辑服务器';

  @override
  String get add_server_title => '添加服务器';

  @override
  String get server_type_label => '服务器类型';

  @override
  String get server_icon_label => '服务器图标';

  @override
  String get default_icon => '默认图标';

  @override
  String get server_type_lm_studio_display => 'LM Studio';

  @override
  String get server_type_openai_display => '兼容 OpenAI';

  @override
  String get server_type_ollama_display => 'Ollama';

  @override
  String get server_type_openrouter_display => 'OpenRouter';

  @override
  String get server_type_requesty_display => 'Requesty';

  @override
  String get server_type_standard_compute_display => 'Standard Compute';

  @override
  String get server_type_quicksilver_pro_display => 'QuickSilver Pro';

  @override
  String get server_type_on_device_display => '设备端';

  @override
  String get server_address_openrouter => 'openrouter.ai';

  @override
  String get server_address_requesty => 'router.requesty.ai';

  @override
  String get server_address_standard_compute => 'api.stdcmpt.com';

  @override
  String get server_address_quicksilver_pro => 'api.quicksilverpro.io';

  @override
  String get server_address_on_device => '本地推理';

  @override
  String server_address_format(String host, String port) {
    return '$host:$port';
  }

  @override
  String get default_badge => '默认';

  @override
  String get set_as_default => '设为默认';

  @override
  String get select_icon => '选择图标';

  @override
  String get select_icon_desc => '为您的服务器选择一个图标';

  @override
  String get search_icons_hint => '搜索图标...';

  @override
  String get server_icon_stack => '服务器堆栈';

  @override
  String get server_icon_stack2 => '服务器堆栈 02';

  @override
  String get server_icon_stack3 => '服务器堆栈 03';

  @override
  String get server_icon_cloud => '云';

  @override
  String get server_icon_cloud_server => '云端服务器';

  @override
  String get server_icon_mcp => 'MCP 服务器';

  @override
  String get server_icon_database => '数据库';

  @override
  String get server_icon_database1 => '数据库 01';

  @override
  String get server_icon_database2 => '数据库 02';

  @override
  String get server_icon_cpu => 'CPU';

  @override
  String get server_icon_chip => '芯片';

  @override
  String get server_icon_chip2 => '芯片 02';

  @override
  String get server_icon_computer => '电脑';

  @override
  String get server_icon_laptop => '笔记本电脑';

  @override
  String get server_icon_terminal => '电脑终端';

  @override
  String get server_icon_code => '代码';

  @override
  String get server_icon_ai_brain => 'AI 大脑';

  @override
  String get server_icon_ai_brain2 => 'AI 大脑 02';

  @override
  String get server_icon_ai_cloud => 'AI 云端';

  @override
  String get server_icon_ai_network => 'AI 网络';

  @override
  String get server_icon_ai_chat => 'AI 聊天';

  @override
  String get server_icon_cellular => '蜂窝网络';

  @override
  String get server_icon_plug1 => '插头 01';

  @override
  String get server_icon_plug2 => '插头 02';

  @override
  String get server_icon_bot => '机器人';

  @override
  String get server_icon_bot2 => '机器人 02';

  @override
  String get server_icon_robotic => '机器人声音';

  @override
  String get server_icon_rocket => '火箭';

  @override
  String get server_icon_star => 'Star';

  @override
  String get server_icon_settings1 => '设置 01';

  @override
  String get server_icon_settings2 => '设置 02';

  @override
  String get server_icon_home1 => '主页 01';

  @override
  String get server_icon_home2 => '主页 02';

  @override
  String get server_icon_folder1 => '文件夹 01';

  @override
  String get server_icon_folder2 => '文件夹 02';

  @override
  String get server_icon_file1 => '文件 01';

  @override
  String get server_icon_lock => '锁';

  @override
  String get server_icon_key => '钥匙 01';

  @override
  String get server_icon_link => '链接 01';

  @override
  String get server_icon_globe => '地球仪';

  @override
  String get server_icon_api => 'API';

  @override
  String get server_icon_arrow_right => '右箭头 01';

  @override
  String get server_icon_check => '勾选圆圈';

  @override
  String get server_icon_alert => '警报圆圈';

  @override
  String get server_icon_info => '信息圆圈';

  @override
  String get server_icon_zap => 'Zap';

  @override
  String get server_icon_cloud_upload => '云端上传';

  @override
  String get server_icon_cloud_download => '云端下载';

  @override
  String get server_icon_refresh => '刷新';

  @override
  String get server_icon_hard_drive => '硬盘';

  @override
  String get server_icon_drive => '驱动器';

  @override
  String get personas_title => '角色';

  @override
  String get persona_category_general => '通用';

  @override
  String get persona_category_coding => '编程';

  @override
  String get persona_category_education => '教育';

  @override
  String get persona_category_creative => '创意';

  @override
  String get persona_builtin_section => '内置';

  @override
  String get persona_my_section => '我的角色';

  @override
  String get clone_edit => '克隆并编辑';

  @override
  String get builtin_badge => '内置';

  @override
  String get no_personas_found => '未找到任何角色';

  @override
  String get no_personas_desc => '创建您的第一个角色以定制 AI 行为。';

  @override
  String get edit_persona => '编辑角色';

  @override
  String get create_persona => '创建角色';

  @override
  String get create_persona_button => '创建';

  @override
  String get emoji_label => '表情符号';

  @override
  String get name_label => '名称';

  @override
  String get my_persona_hint => '我的角色';

  @override
  String get category_label => '分类';

  @override
  String get description_optional => '描述 (可选)';

  @override
  String get description_hint => '此角色要做的是...';

  @override
  String get system_prompt => '系统提示词';

  @override
  String character_count_max(int currentLen) {
    return '$currentLen/4000';
  }

  @override
  String get no_prompt_placeholder => '尚无提示词...';

  @override
  String get prompt_hint => '你是一个得力的助手...';

  @override
  String get prompt_required => '需要系统提示词';

  @override
  String get prompt_max_chars => '最多 4000 个字符';

  @override
  String prompt_length_warning(int count) {
    return '较长的提示词（$count 个字符）会占用更多模型上下文窗口，在较小的模型上可能导致回复变慢或出错。';
  }

  @override
  String get advanced_settings => '高级设置';

  @override
  String get temperature_label => '温度 (0.0-2.0)';

  @override
  String get top_p_label => 'Top P (0.0-1.0)';

  @override
  String get temp_hint => '0.7';

  @override
  String get top_p_hint => '0.9';

  @override
  String get range_0_2 => '0.0-2.0';

  @override
  String get range_0_1 => '0.0-1.0';

  @override
  String get persona_updated => '角色已更新';

  @override
  String get persona_created => '角色已创建';

  @override
  String get tts_models_title => '语音合成模型';

  @override
  String get always_available => '始终可用';

  @override
  String get tts_system_desc => '使用您设备内置的语音合成引擎。\n无需额外下载。语音选择依赖您的设备系统设置。';

  @override
  String get downloading_status => '正在下载...';

  @override
  String tts_kitten_desc(String size) {
    return '拥有 8 种表现力声音的闪电般高速神经网络 TTS。\n需要下载 $size。';
  }

  @override
  String tts_piper_desc(String size) {
    return '快速离线 Piper 语音，拥有 2 种极具表现力的声音。\n每个声音需要下载 $size。';
  }

  @override
  String tts_kokoro_desc(String size) {
    return 'Most natural offline voices with 11 English voices.\nRequires $size download.';
  }

  @override
  String engine_spec(String sizeMb, String ramMb, int voiceCount) {
    return '$sizeMb MB · $ramMb MB 内存 · $voiceCount 种语音';
  }

  @override
  String get on_device_models_title => '设备端模型';

  @override
  String get settings_huggingface_token => 'Hugging Face 令牌（可选）';

  @override
  String get settings_huggingface_token_desc =>
      '仅对受限模型必需（例如 Gemma）。可在 huggingface.co/settings/tokens 获取令牌。';

  @override
  String get settings_huggingface_token_set => '令牌已保存';

  @override
  String get settings_huggingface_token_cleared => '令牌已清除';

  @override
  String get model_requires_huggingface_token => '需要 Hugging Face 令牌';

  @override
  String get model_missing_huggingface_token =>
      '此模型在 Hugging Face 上受限。请在“设置 → 设备端推理”中添加令牌后再下载。';

  @override
  String get set_huggingface_token => '设置令牌';

  @override
  String get clear_huggingface_token => '清除';

  @override
  String get edit_huggingface_token_dialog_title => 'Hugging Face 访问令牌';

  @override
  String get huggingface_token_dialog_hint => 'hf_…';

  @override
  String get server_type_ollama_desc => '本地 AI 引擎。无需 API 密钥。';

  @override
  String get server_type_on_device_desc => '在您的手机上运行。某些模型需要 Hugging Face 令牌。';

  @override
  String get server_type_lm_studio_desc => '本地 API 服务器。无需 API 密钥。';

  @override
  String get available_models => '可用模型';

  @override
  String get device_memory => '设备内存';

  @override
  String get ram_usage => '内存占用';

  @override
  String get memory_healthy => '健康';

  @override
  String get memory_critical => '严重警告';

  @override
  String get memory_low => '偏低';

  @override
  String ram_used(String percent) {
    return '已使用 $percent%';
  }

  @override
  String get available_ram => '可用内存';

  @override
  String get total_capacity => '总容量';

  @override
  String get loaded_status => '已加载';

  @override
  String get inference_backend => '推理后端';

  @override
  String get backend_ios_notice => 'iOS 上仅支持 CPU 后端。';

  @override
  String get backend_cpu_desc => '适用于所有设备。兼容性最好。';

  @override
  String get backend_gpu_desc => 'OpenCL 加速。在支持 of 设备上运行更快。';

  @override
  String get backend_npu_desc => '厂商 NPU (高通/联发科)。最快的推理速度。';

  @override
  String get select_model_title => '选择模型';

  @override
  String get refresh_models => '刷新模型';

  @override
  String get search_models_hint => '搜索模型...';

  @override
  String get no_server_connected => '未连接服务器';

  @override
  String get add_server_first => '请先添加服务器以查看可用模型。';

  @override
  String get failed_load_models => '加载模型失败';

  @override
  String get no_models_available => '无可用模型';

  @override
  String no_models_match(String searchQuery) {
    return '没有匹配 \"$searchQuery\" 的模型';
  }

  @override
  String model_load_failed(String error) {
    return '加载模型失败: $error';
  }

  @override
  String model_unloaded_ollama(String name) {
    return '在 keep-alive 时间过去后，$name 将被自动卸载';
  }

  @override
  String model_unloaded_success(String name) {
    return '$name 已成功卸载';
  }

  @override
  String model_unload_failed(String error) {
    return '卸载模型失败: $error';
  }

  @override
  String get unload_from_server => '从服务器卸载';

  @override
  String context_chip(String ctx) {
    return '$ctx 上下文 (ctx)';
  }

  @override
  String get unload_all_models => '卸载所有模型';

  @override
  String loaded_models_count(int count) {
    return '已加载 $count 个模型';
  }

  @override
  String get all_models_unloaded => '所有模型已卸载';

  @override
  String get branch_chat => '分支聊天';

  @override
  String get branch_chat_desc => '从此消息开始新建聊天';

  @override
  String get edit_assistant_message_desc => '编辑助手消息的内容';

  @override
  String switch_to_model(String modelName, Object model) {
    return '切换到模型 $model';
  }

  @override
  String download_notification_title(String modelName) {
    return '正在下载 $modelName...';
  }

  @override
  String get download_complete_notification => '下载完成！';

  @override
  String download_complete_body(String modelName) {
    return '$modelName 已成功下载。';
  }

  @override
  String download_failed_notification(String error) {
    return '下载失败: $error';
  }

  @override
  String download_failed_body(String modelName) {
    return '下载 $modelName 失败。';
  }

  @override
  String get engine_name_system => '系统 TTS';

  @override
  String get engine_tagline_system => '内置设备引擎';

  @override
  String get engine_name_kitten => 'Kitten TTS';

  @override
  String get engine_tagline_kitten => '高速神经网络 TTS';

  @override
  String get engine_name_sherpa => 'Sherpa ONNX VITS';

  @override
  String get engine_tagline_sherpa => '离线 Piper 语音';

  @override
  String get voice_jasper => 'Jasper';

  @override
  String get voice_bella => 'Bella';

  @override
  String get voice_bruno => 'Bruno';

  @override
  String get voice_luna => 'Luna';

  @override
  String get voice_hugo => 'Hugo';

  @override
  String get voice_rosie => 'Rosie';

  @override
  String get voice_leo => 'Leo';

  @override
  String get voice_kiki => 'Kiki';

  @override
  String get voice_lessac => 'Lessac (美音)';

  @override
  String get voice_ryan => 'Ryan (美音)';

  @override
  String get model_qwen_3 => 'Qwen 3 0.6B';

  @override
  String get model_qwen_3_desc => '最小的通用聊天模型。响应速度快，内存消耗低。';

  @override
  String get model_license_apache => 'Apache-2.0';

  @override
  String get model_qwen_25 => 'Qwen 2.5 1.5B Instruct';

  @override
  String get model_qwen_25_desc => '平衡的质量和大小。适合一般对话。';

  @override
  String get model_deepseek => 'DeepSeek R1 Distill Qwen 1.5B';

  @override
  String get model_deepseek_desc => '推理与思维链模型。最适合逻辑任务。';

  @override
  String get model_license_mit => 'MIT';

  @override
  String get model_gemma => 'Gemma 4 E2B Instruct';

  @override
  String get model_gemma_desc => 'Google 旗舰模型。最高质量，需要更多内存。';

  @override
  String export_header(String date) {
    return '*导出自 LocalMind — $date*';
  }

  @override
  String get export_role_user => '## 👤 用户';

  @override
  String get export_role_assistant => '## 🤖 助手';

  @override
  String get export_role_system => '## ⚙️ 系统';

  @override
  String get export_role_tool => '## 🔧 工具';

  @override
  String get export_text_user => '[用户]';

  @override
  String get export_text_assistant => '[助手]';

  @override
  String get export_text_system => '[系统]';

  @override
  String get export_text_tool => '[工具]';

  @override
  String get export_label_user => '用户';

  @override
  String get export_label_assistant => '助手';

  @override
  String get export_label_system => '系统';

  @override
  String get export_label_tool => '工具';

  @override
  String get select_model_hint => '选择一个模型以开始聊天';

  @override
  String get test_notification_title => '测试通知';

  @override
  String get test_notification_body => '这是用于展示模型下载进度的测试通知。';

  @override
  String get tts_supports_background => '支持后台播放（原生音频格式）';

  @override
  String get tts_other_services_background_note => '注意：其他TTS服务支持后台播放（原生音频格式）。';

  @override
  String get gguf_imported_models_title => 'Imported GGUF models';

  @override
  String get gguf_imported_models_empty_subtitle =>
      'Import a GGUF from your device or add one from Hugging Face. Imported models run locally with llama.cpp.';

  @override
  String get gguf_imported_models_ready =>
      'imported models ready for local inference.';

  @override
  String get gguf_curated_models_subtitle =>
      'Curated on-device models you can download and manage inside LocalMind.';

  @override
  String get gguf_only_supported =>
      'Only GGUF models are supported for this import.';

  @override
  String get gguf_imported_from_local_file => 'imported from local file.';

  @override
  String get gguf_import_failed => 'Failed to import GGUF model';

  @override
  String get gguf_imported_from_huggingface => 'imported from Hugging Face.';

  @override
  String get gguf_import_canceled => 'GGUF import canceled.';

  @override
  String get gguf_enter_huggingface_url => 'Enter a Hugging Face GGUF URL.';

  @override
  String get gguf_only_official_huggingface_urls =>
      'Only official Hugging Face GGUF URLs are supported.';

  @override
  String get gguf_use_https_url =>
      'Use an HTTPS Hugging Face URL for GGUF import.';

  @override
  String get gguf_url_must_point_to_file =>
      'The Hugging Face URL must point directly to a .gguf file.';

  @override
  String get gguf_unable_to_detect_file_name =>
      'Unable to determine the GGUF file name.';

  @override
  String get gguf_download_empty =>
      'The downloaded GGUF file was empty or missing.';

  @override
  String get gguf_selected_file_missing =>
      'Selected model file does not exist.';

  @override
  String get gguf_import_action => 'Import GGUF';

  @override
  String get gguf_overview_title => 'Add/import your models';

  @override
  String get gguf_overview_subtitle =>
      'Import a GGUF or LiteRT model from local storage, from a URL, or search Hugging Face. Imported models stay on this device.';

  @override
  String get gguf_imported_count_label => 'imported';

  @override
  String get gguf_local_files_label => 'local files';

  @override
  String get gguf_huggingface_label => 'Hugging Face';

  @override
  String get gguf_import_local_title => 'Import local GGUF';

  @override
  String get gguf_import_local_subtitle => 'Copy a .gguf file from this device';

  @override
  String get gguf_import_huggingface_title => 'Import from Hugging Face';

  @override
  String get gguf_import_huggingface_subtitle =>
      'Paste a GGUF URL or repo path';

  @override
  String get gguf_no_imported_title => 'No imported GGUF models yet';

  @override
  String get gguf_no_imported_subtitle =>
      'You can bring your own GGUF file from device storage or paste a Hugging Face URL or repo path that points to a .gguf file.';

  @override
  String get gguf_import_huggingface_dialog_title =>
      'Import GGUF from Hugging Face';

  @override
  String get gguf_import_huggingface_dialog_subtitle =>
      'Paste a direct GGUF URL or a Hugging Face repo path like `owner/repo/blob/main/model.gguf`. Blob links are converted automatically.';

  @override
  String get gguf_url_or_repo_path => 'GGUF URL or repo path';

  @override
  String get paste => 'Paste';

  @override
  String get gguf_browse => 'Browse GGUFs';

  @override
  String get gguf_huggingface_token_ready => 'Hugging Face token ready';

  @override
  String get gguf_huggingface_token_optional =>
      'Token optional but recommended';

  @override
  String get gguf_huggingface_token_ready_desc =>
      'Your saved token will be used automatically for gated or private repositories.';

  @override
  String get gguf_huggingface_token_optional_desc =>
      'Requires a Hugging Face token. Add one in Settings if this GGUF is gated or private.';

  @override
  String get gguf_downloading => 'Downloading GGUF';

  @override
  String get gguf_preparing => 'Preparing';

  @override
  String get gguf_preparing_download => 'Preparing download...';

  @override
  String get gguf_cancel_import => 'Cancel import';

  @override
  String get clipboard_empty => 'Clipboard is empty.';

  @override
  String get could_not_open_huggingface => 'Could not open Hugging Face.';

  @override
  String get gguf_paste_url_error =>
      'Paste a Hugging Face GGUF URL or repo path.';

  @override
  String get gguf_blob_link => 'Blob link';

  @override
  String get gguf_repository_label => 'Repository';

  @override
  String get gguf_detected_path_label => 'Detected path';

  @override
  String get gguf_imported_section_label => 'Imported GGUF';

  @override
  String get gguf_already_available => 'Already available on this device';

  @override
  String get gguf_curated_models_short => 'Curated on-device models';

  @override
  String get gguf_vision_projector => '视觉投影器';

  @override
  String get gguf_attach_projector => '添加视觉投影器';

  @override
  String get gguf_change_projector => '更换视觉投影器';

  @override
  String get gguf_remove_projector => '移除投影器';

  @override
  String get gguf_projector_attached => '已成功添加视觉投影器';

  @override
  String get gguf_projector_removed => '已移除视觉投影器';

  @override
  String gguf_projector_auto_detected(String name) {
    return '已自动检测并关联视觉投影器：$name';
  }

  @override
  String get gguf_is_projector_file => '所选文件是视觉投影器（mmproj），不是独立模型。';

  @override
  String get gguf_projector_url_label => '视觉投影器 URL（可选 mmproj）';

  @override
  String get gguf_projector_url_hint =>
      'https://huggingface.co/.../mmproj-...gguf';

  @override
  String get gguf_vision_not_supported_error =>
      '当前模型不支持图片附件。请添加视觉投影器（mmproj），或选择支持视觉的模型。';

  @override
  String get execute_tool_title => 'Execute Tool';

  @override
  String get execute_tool_request_desc =>
      'The model is requesting to execute the following tool:';

  @override
  String get reject => 'Reject';

  @override
  String get approve => 'Approve';

  @override
  String get tool_always_accept => 'Always accept';

  @override
  String tool_always_accept_title(String tool) {
    return 'Always accept $tool?';
  }

  @override
  String get tool_always_accept_desc =>
      'The tool will run without asking, in this conversation or in all of them. You can undo this in the MCP settings.';

  @override
  String tool_approval_server(String server) {
    return 'From the MCP server $server';
  }

  @override
  String tool_always_accept_server_only(String server) {
    return 'It covers this tool from $server only.';
  }

  @override
  String get tool_always_accept_this_chat => 'This conversation';

  @override
  String get tool_always_accept_all_chats => 'All conversations';

  @override
  String get tool_always_accept_back => 'Back';

  @override
  String get auto_approved_tools_all_chats => 'Tools that run without asking';

  @override
  String get auto_approved_tools_this_chat =>
      'Tools that run without asking in this conversation';

  @override
  String auto_approved_tool_remove(String tool) {
    return 'Ask again before running $tool';
  }

  @override
  String get server_type_help =>
      'Pick the provider before filling connection details.';

  @override
  String get server_identity_title => 'Identity';

  @override
  String get server_identity_desc =>
      'Name this server and choose how it appears in the list.';

  @override
  String get server_connection_title => 'Connection';

  @override
  String get server_connection_desc =>
      'Use the address and port exposed by your server.';

  @override
  String get server_authentication_title => 'Authentication';

  @override
  String get server_authentication_required_desc =>
      'OpenRouter requires an API key before testing.';

  @override
  String get server_authentication_required_desc_requesty =>
      'Requesty requires an API key before testing.';

  @override
  String get server_authentication_required_desc_standard_compute =>
      'Standard Compute requires an API key before testing.';

  @override
  String get server_authentication_required_desc_quicksilver_pro =>
      'QuickSilver Pro requires an API key before testing.';

  @override
  String get server_authentication_optional_desc =>
      'Leave the API key empty if this server does not require one.';

  @override
  String get mcp_tools_title => 'MCP Tools';

  @override
  String get available_tools => 'Available tools';

  @override
  String get unable_load_tools => 'Unable to load tools';

  @override
  String get no_tools_registered => 'No tools registered';

  @override
  String get no_tools_registered_desc =>
      'Enable the example MCP server or add MCP integrations from chat settings.';

  @override
  String get example_mcp_server_title => 'Example MCP server';

  @override
  String get example_mcp_server_desc =>
      'Registers example.echo and example.word_count through the same MCP tool provider used by external servers.';

  @override
  String get disable_example_server => 'Disable example server';

  @override
  String get enable_example_server => 'Enable example server';

  @override
  String get built_in_label => 'Built-in';

  @override
  String get highlights_label => 'Highlights';

  @override
  String get built_with_label => 'Built with';

  @override
  String get local_label => 'Local';

  @override
  String get gguf_format_label => 'GGUF';

  @override
  String get tool_status_requested => 'Requested';

  @override
  String get tool_status_approved => 'Approved';

  @override
  String get tool_status_rejected => 'Rejected';

  @override
  String get tool_status_running => 'Running';

  @override
  String get tool_status_done => 'Done';

  @override
  String get tool_status_failed => 'Failed';

  @override
  String get model_favorite_toggle => '切换收藏';

  @override
  String get model_set_default => '设为默认模型';

  @override
  String get model_clear_default => '取消默认模型';

  @override
  String get model_default_badge => '默认';

  @override
  String get model_note_label => '备注';

  @override
  String get model_note_hint => '为此模型添加个人备注...';

  @override
  String get model_update_available => 'Update available';

  @override
  String get model_update_button => 'Update';

  @override
  String get unload_models_before_load => '加载前卸载模型';

  @override
  String get settings_allow_background_downloads =>
      'Allow background downloads';

  @override
  String get settings_allow_background_downloads_desc =>
      'Continue downloading models when you switch apps or lock your screen.';

  @override
  String get settings_download_over_wifi_only => 'Download over WiFi only';

  @override
  String get settings_download_over_wifi_only_desc =>
      'Only download models when an eligible WiFi or unmetered connection is available.';

  @override
  String get temp_chat_keyboard_incognito => '临时聊天中的隐私键盘';

  @override
  String get temp_chat_keyboard_incognito_desc => '请求系统键盘在临时聊天期间不保存输入历史记录';

  @override
  String get resume_last_chat => '恢复上次聊天';

  @override
  String get resume_last_chat_desc => '启动时自动打开您上次活跃的对话';

  @override
  String get export_all_data => '导出所有数据';

  @override
  String get import_all_data => '导入所有数据';

  @override
  String get export_data_success => '数据导出成功';

  @override
  String get import_data_success => '数据导入成功';

  @override
  String import_data_failed(String error) {
    return '导入数据失败';
  }

  @override
  String get import_data_confirm => '这将用导入的数据替换您当前的所有数据。是否继续？';

  @override
  String get import_settings_confirm => '这将用导入的设置替换您当前的设置。是否继续？';

  @override
  String get export_conversations => '导出对话';

  @override
  String get import_conversations => '导入对话';

  @override
  String get export_personas => '导出角色';

  @override
  String get import_personas => '导入角色';

  @override
  String get export_settings => '导出设置';

  @override
  String get import_settings => '导入设置';

  @override
  String get export_all_zip => '导出全部 (ZIP)';

  @override
  String get import_all_zip => '导入全部 (ZIP)';

  @override
  String get duplicate_chat => '复制聊天';

  @override
  String get duplicate_chat_success => '聊天复制成功';

  @override
  String get move_to_folder => '移动到文件夹';

  @override
  String get remove_from_folder => '从文件夹中移除';

  @override
  String get create_folder => '创建文件夹';

  @override
  String get new_folder => '新文件夹';

  @override
  String get folder_name_hint => '输入文件夹名称...';

  @override
  String get all_chats => '所有聊天';

  @override
  String get unfiled_chats => '未分类聊天';

  @override
  String get create => '创建';

  @override
  String get server_path_prefix_label => '服务器路径前缀';

  @override
  String get server_path_prefix_hint => '服务器 API 路径的可选前缀 (例如 /v1)';

  @override
  String get search_message_contents => '搜索消息内容...';

  @override
  String get message_search_results => '消息搜索结果';

  @override
  String get saved_messages_title => '已保存的消息';

  @override
  String get nav_saved_messages => '保存消息';

  @override
  String get saved_messages_empty => '尚无保存的消息';

  @override
  String get save_message => '保存消息';

  @override
  String get message_saved => '消息已保存';

  @override
  String token_count(int count) {
    return 'Token 数: $count';
  }

  @override
  String estimated_token_count(int count) {
    return '预估 Token 数: $count';
  }

  @override
  String get test_tts_section_title => '文字转语音测试';

  @override
  String get test_tts_hint => '输入内容以测试声音...';

  @override
  String get test_speak_button => '朗读';

  @override
  String get scroll_to_bottom => '滚动到底部';

  @override
  String get generate_ai_response => '生成 AI 回复';

  @override
  String get no_response => '无回复';

  @override
  String get export => '导出';

  @override
  String get import => '导入';

  @override
  String get conversations_label => '对话';

  @override
  String get personas_label => '角色';

  @override
  String get settings_label => '设置';

  @override
  String get export_conversation => '导出对话';

  @override
  String get tts_process_markdown => '处理 Markdown';

  @override
  String get tts_process_markdown_desc => '在朗读前去除 **加粗** 等格式标记';

  @override
  String get tts_skip_seconds => '跳过秒数';

  @override
  String get tts_skip_seconds_desc => '语音播放器中快进/快退的时间';

  @override
  String tts_skip_seconds_value(int seconds) {
    return '$seconds秒';
  }

  @override
  String get preview_system_prompts => '预览系统提示词';

  @override
  String get welcome_message_1 => '你好！我是您的本地 AI 助手。';

  @override
  String get welcome_message_2 => '问我任何问题——我随时恭候。';

  @override
  String get welcome_message_3 => '您的数据完全在本地处理，绝不会离开您的设备。';

  @override
  String get welcome_message_4 => '要开始，请从顶部栏中选择一个模型，或在模型管理部分中添加一个新模型。';

  @override
  String get temporary_chat => '临时聊天';

  @override
  String get temporary_chat_desc => '此聊天中的消息不会保存到历史记录中';

  @override
  String get temporary_chat_banner => '临时聊天处于活动状态——消息将不保存到历史记录';

  @override
  String get temporary_chat_save_warning_title => '保存临时聊天？';

  @override
  String get temporary_chat_save_warning_body => '此聊天未保存到您的历史记录中。您想现在保存吗？';

  @override
  String get save_to_history => '保存到历史记录';

  @override
  String get share_conversation => '分享对话';

  @override
  String get download_tts_audio => '下载音频';

  @override
  String get tts_download_unavailable => '音频下载不可用';

  @override
  String get tts_download_no_audio => '没有生成的可供下载的音频';

  @override
  String get tts_download_success => '音频保存成功';

  @override
  String get return_to_chat => '返回聊天';

  @override
  String get return_to_temp_chat => '返回临时聊天';

  @override
  String get insert_saved_message => '插入已保存的消息';

  @override
  String get insert_saved_message_desc => '将您已保存的文本片段添加到聊天中';

  @override
  String get model_info => '模型信息';

  @override
  String get model_name => '模型名称';

  @override
  String get model_identifier => '模型标识符';

  @override
  String get model_capabilities => '能力';

  @override
  String get model_api_pricing => 'API 价格（每 100 万 token）';

  @override
  String get not_available => '不可用';

  @override
  String get save_message_folders => '保存到文件夹';

  @override
  String get remove_from_saved => '从已保存中移除';

  @override
  String get message_already_saved => '消息已保存';

  @override
  String get stream_ttft => '首个 Token 延迟';

  @override
  String get stream_tokens_per_sec => '每秒 Token 数';

  @override
  String get stream_stop_reason => '停止原因';

  @override
  String get stream_input_tokens => '输入 Token 数';

  @override
  String get stream_output_tokens => '输出 Token 数';

  @override
  String get stream_generation_time => '生成时间';

  @override
  String get stream_cost => 'Cost';

  @override
  String reply_cost_tooltip(String cost) {
    return 'Estimated cost: $cost';
  }

  @override
  String get attach_image => '附加图片';

  @override
  String get attach_text_document => '附加文本文件';

  @override
  String get attach_shortcut_camera => '相机';

  @override
  String get attach_shortcut_images => '照片';

  @override
  String get attach_shortcut_documents => '文件';

  @override
  String get attach_shortcut_saved => '已保存';

  @override
  String get add_attachment => '添加附件';

  @override
  String get add_to_chat => '添加到聊天';

  @override
  String get choose_what_to_attach => '您想添加什么？';

  @override
  String get choose_attachment_subtitle => '选择要附加到消息的来源';

  @override
  String get photo_permission_denied => '相册权限被拒绝';

  @override
  String get select_model_prompt => '选择模型';

  @override
  String get characters_label => '字符数';

  @override
  String get exit_temporary_chat_title => '退出临时聊天？';

  @override
  String get exit_temporary_chat_body => '这将永久删除当前的对话。是否继续？';

  @override
  String get saved_message_temp_snap_unavailable => '临时聊天中不支持消息快照';

  @override
  String get filter_title => '筛选聊天';

  @override
  String get filter_pinned => '已置顶';

  @override
  String get filter_archived => '已归档';

  @override
  String get filter_temp_chats => '临时聊天';

  @override
  String get filter_user_messages => '用户消息';

  @override
  String get filter_assistant_messages => '助手消息';

  @override
  String get archive_chat => '归档聊天';

  @override
  String get unarchive_chat => '取消归档';

  @override
  String conversation_message_count(int count) {
    return '$count 条消息';
  }

  @override
  String conversation_character_count(int count) {
    return '$count 个字符';
  }

  @override
  String get generate_title_with_ai => '使用 AI 生成标题';

  @override
  String get generating_title => '正在生成标题...';

  @override
  String get generate_title_failed => '无法生成标题';

  @override
  String get lm_studio_model_browser_title => '模型浏览器';

  @override
  String get lm_studio_model_search_hint => '搜索模型...';

  @override
  String get lm_studio_staff_picks => '编辑精选';

  @override
  String get lm_studio_community_models => '社区模型';

  @override
  String get lm_studio_no_models => '未找到模型';

  @override
  String lm_studio_models_count(int count) {
    return '$count 个模型';
  }

  @override
  String get lm_studio_browse_models => '在 LM Studio 中浏览模型';

  @override
  String get lm_studio_model_search => '模型搜索';

  @override
  String get lm_studio_downloads_title => '下载';

  @override
  String get lm_studio_choose_quant => '选择量化版本';

  @override
  String get lm_studio_use_default_quant => '使用默认量化版本';

  @override
  String get lm_studio_recommended => '推荐';

  @override
  String get lm_studio_clear_downloads => '清除已完成的下载';

  @override
  String get lm_studio_no_downloads => '无活动中的下载';

  @override
  String get lm_studio_downloads_disclaimer => '模型下载直接从 Hugging Face 获取。';

  @override
  String get lm_studio_staff_pick => '推荐模型';

  @override
  String get lm_studio_params => '参数';

  @override
  String get lm_studio_arch => '架构';

  @override
  String get lm_studio_domain => '领域';

  @override
  String get lm_studio_format => '格式';

  @override
  String get lm_studio_vision => '视觉能力';

  @override
  String get lm_studio_tool_use => '工具调用';

  @override
  String get lm_studio_reasoning => '推理能力';

  @override
  String get openrouter_pricing_free => '免费';

  @override
  String openrouter_pricing_tooltip(String input, String output) {
    return '输入 $input / 输出 $output（每 100 万 token）';
  }

  @override
  String get lm_studio_download_options => '下载选项';

  @override
  String get lm_studio_download => '下载';

  @override
  String lm_studio_download_size(String size) {
    return '下载大小';
  }

  @override
  String lm_studio_downloading_percent(int percent) {
    return '正在下载: $percent%';
  }

  @override
  String get lm_studio_readme_unavailable => '此模型无 README 说明文件。';

  @override
  String get lm_studio_full_gpu_offload => '支持完全 GPU 卸载';

  @override
  String get lm_studio_partial_gpu_offload => '支持部分 GPU 卸载';

  @override
  String get lm_studio_likely_too_large => '可能过大';

  @override
  String get lm_studio_available_ram_gb => '可用 RAM (GB, 可选)';

  @override
  String get lm_studio_available_vram_gb => '可用 VRAM (GB, 可选)';

  @override
  String get lm_studio_memory_settings_title => '用于推荐的内存大小';

  @override
  String get lm_studio_memory_settings_desc => '用于在模型浏览器中预估模型是否可以在您的设备上运行。';

  @override
  String get think_button_label => '思考';

  @override
  String get thinking_mode_title => '思考模式';

  @override
  String get reasoning_effort_low => '低';

  @override
  String get reasoning_effort_medium => '中';

  @override
  String get reasoning_effort_high => '高';

  @override
  String get reasoning_effort_minimal => '极低';

  @override
  String get reasoning_effort_xhigh => '极高';

  @override
  String get reasoning_effort_max => '最大';

  @override
  String get reasoning_effort_off => '关闭';

  @override
  String get could_not_read_file => '无法读取文件';

  @override
  String get server_offline => '服务器已离线';

  @override
  String get could_not_establish_connection =>
      '无法与服务器建立连接。请检查您的服务器是否正在运行，以及主机/端口设置是否正确。';

  @override
  String get retry_connection => '重试连接';

  @override
  String get tokens_label => 'Token 数';

  @override
  String get enter_context_length => '输入上下文长度...';

  @override
  String get openrouter_disclosure =>
      '连接此提供商后，您的聊天消息和输入将被发送到他们的服务器。LocalMind 不会跟踪或存储您的对话。';

  @override
  String get requesty_disclosure =>
      '连接此提供商后，您的聊天消息和输入将被发送到他们的服务器。LocalMind 不会跟踪或存储您的对话。';

  @override
  String get standard_compute_disclosure =>
      '连接此提供商后，您的聊天消息和输入将被发送到他们的服务器。LocalMind 不会跟踪或存储您的对话。';

  @override
  String get quicksilver_pro_disclosure =>
      '连接此提供商后，您的聊天消息和输入将被发送到他们的服务器。LocalMind 不会跟踪或存储您的对话。';

  @override
  String get welcome_message_cloud => '您的消息将发送到您连接的提供商。';

  @override
  String get privacy_policy => '隐私政策';

  @override
  String get cloud_sync => 'S3 云同步';

  @override
  String get cloud_sync_description => '与您自己的 S3 兼容服务器进行端到端加密同步';

  @override
  String get cloud_sync_endpoint => '端点 URL';

  @override
  String get cloud_sync_bucket => '存储桶';

  @override
  String get cloud_sync_region => '区域';

  @override
  String get cloud_sync_prefix => '前缀';

  @override
  String get cloud_sync_access_key => '访问密钥 ID';

  @override
  String get cloud_sync_secret_key => '秘密访问密钥';

  @override
  String get cloud_sync_session_token => '会话令牌（可选）';

  @override
  String get cloud_sync_passphrase => '加密密码短语';

  @override
  String get cloud_sync_confirm_passphrase => '确认密码短语';

  @override
  String get cloud_sync_path_style => '使用路径样式寻址';

  @override
  String get cloud_sync_allow_http => '允许不安全的 HTTP';

  @override
  String get cloud_sync_http_warning => 'HTTP 会向网络暴露请求信息和凭据。仅在可信的本地 S3 服务器上使用。';

  @override
  String get cloud_sync_test => '测试连接';

  @override
  String get cloud_sync_enable => '启用加密同步';

  @override
  String get cloud_sync_now => '立即同步';

  @override
  String get cloud_sync_disconnect => '断开此设备';

  @override
  String get cloud_sync_last_synced => '上次同步';

  @override
  String get cloud_sync_never => '从未';

  @override
  String get cloud_sync_conflicts => '已保留冲突';

  @override
  String get cloud_sync_passphrase_mismatch => '密码短语不匹配';

  @override
  String get crash_report_title => '出了点问题';

  @override
  String get crash_report_stack_trace => '堆栈跟踪';

  @override
  String get crash_report_tap_to_expand => '点击展开';

  @override
  String get crash_report_button => '报告此崩溃';

  @override
  String get crash_try_again => '重试';

  @override
  String get crash_report_empty_stack => '<空>';

  @override
  String get crash_report_disclaimer =>
      '报告将打开已预填诊断信息的 GitHub。由您掌控 — 不会自动提交任何内容。请在提交前检查并删除敏感内容。';

  @override
  String get crash_report_copied => '已复制到剪贴板';

  @override
  String get report_a_problem => '报告问题';

  @override
  String get rename_folder => '重命名文件夹';

  @override
  String get delete_folder => '删除文件夹';

  @override
  String get delete_folder_title => '删除文件夹？';

  @override
  String delete_folder_body(String name) {
    return '确定要删除\"$name\"吗？其中的对话或已保存的消息将移回\"未分类\"。此操作无法撤销。';
  }

  @override
  String get folder_name_required => '请输入文件夹名称';

  @override
  String get model_required_toast => '您需要先选择一个模型';

  @override
  String get settings_concise_voice_responses => '简短语音模式回复';

  @override
  String get settings_concise_voice_responses_desc =>
      '在语音模式下保持 LLM 回复简短（1个短段落）并提出后续问题。';

  @override
  String get s3_connection_succeeded => 'S3 连接成功。';

  @override
  String failed_to_open_url(String error) {
    return '无法打开 URL: $error';
  }

  @override
  String failed_to_copy(String error) {
    return '复制失败: $error';
  }

  @override
  String get file_explorer_not_found => '未找到文件管理器。请确认设备已安装并启用了文件管理应用。';

  @override
  String export_data_failed(String error) {
    return '导出备份失败：$error';
  }

  @override
  String file_pick_failed(String error) {
    return '选择文件失败：$error';
  }

  @override
  String image_pick_failed(String error) {
    return '选择图片失败：$error';
  }

  @override
  String get calendar_access => '日历访问权限';

  @override
  String get calendar_access_desc => '允许 AI 读取和创建日历事件';

  @override
  String get calendar_permission_denied => '日历权限被拒绝。请在设备设置中授予日历访问权限。';

  @override
  String get location_access => '位置访问权限';

  @override
  String get location_access_desc => '允许 AI 获取你当前的位置和地点名称';

  @override
  String get location_permission_denied => '位置权限被拒绝。请在设备设置中授予位置访问权限。';

  @override
  String get builtin_ai_not_supported => '此设备不支持内置 AI。';

  @override
  String get builtin_ai_unsupported_desc =>
      '你的设备硬件或操作系统不支持设备端系统 AI（例如 Gemini Nano / Apple Intelligence）。请选择可下载的模型。';

  @override
  String get builtin_ai_unsupported_chip => '不支持';

  @override
  String get builtin_ai_enable => '启用';

  @override
  String get model_reasoning_default => '模型默认';

  @override
  String get model_reasoning_on => '开启';

  @override
  String get model_reasoning_help => '应用于下一条回复。如果模型的聊天模板支持，关闭后将禁用思考。';

  @override
  String get model_reasoning_save_error => '无法保存思考模式。请重试。';

  @override
  String get on_device_engine_failed_error =>
      '设备端模型已停止响应，通常是因为对话超出了上下文窗口。正在重新加载模型。请重试、开始新对话，或在设置中增加上下文长度。';

  @override
  String get stt_error_no_match => '未识别到语音。点按重试。';

  @override
  String get stt_error_speech_timeout => '未检测到语音。点按重试。';

  @override
  String get stt_error_permission => '麦克风权限被拒绝。';

  @override
  String get stt_error_busy => '语音识别正忙，请重试。';

  @override
  String get stt_error_network => '网络错误。请检查网络连接后重试。';

  @override
  String get stt_error_audio => '录音出错，请检查麦克风。';

  @override
  String get stt_error_client => '语音识别服务无法启动。请确认已安装语音输入应用并将其设为默认语音识别器，然后重试。';

  @override
  String get stt_error_language => '此设备上的语音识别器不支持你的语言。';

  @override
  String get stt_error_unavailable =>
      '此设备上未找到语音识别服务。请安装语音输入应用（例如 FUTO Voice Input）并将其设为默认语音识别器。';

  @override
  String stt_error_generic(String code) {
    return '语音识别错误：$code';
  }

  @override
  String get send_temperature_to_api => '发送 Temperature';

  @override
  String get send_top_p_to_api => '发送 Top P';

  @override
  String get send_sampling_params_desc =>
      '对于拒绝此参数的服务商或模型（例如部分推理模型）请关闭。适用于所有远程服务器的对话。';

  @override
  String get default_system_prompt => '默认系统提示词';

  @override
  String get default_system_prompt_desc => '用于没有角色且没有专属系统提示词的对话。';

  @override
  String get default_system_prompt_hint => '你是一个乐于助人的助手……';

  @override
  String get max_tokens_model_desc =>
      'Response limit. This model has its own, and changing it here changes it for the model.';

  @override
  String get default_max_tokens => 'Default Max Tokens';

  @override
  String get default_max_tokens_desc =>
      'The longest reply a model may write, thinking included. A chat or a model can have its own limit.';

  @override
  String get model_max_tokens_label => 'Max tokens for this model';

  @override
  String model_max_tokens_hint(int count) {
    return 'Default ($count)';
  }

  @override
  String get model_max_tokens_help =>
      'Leave empty to use the default. A chat\'s own limit still wins.';

  @override
  String background_generation_notice(String title) {
    return '“$title”仍在生成回复。完成后即可在此发送。点按打开。';
  }

  @override
  String get background_generation_notice_untitled =>
      '另一个对话仍在生成回复。完成后即可在此发送。点按打开。';

  @override
  String background_generation_notice_info(String title) {
    return '正在后台回复“$title”。点按打开。';
  }

  @override
  String get background_generation_notice_info_untitled => '另一个对话正在后台回复。点按打开。';

  @override
  String background_generation_notice_multiple(int count) {
    return '$count 个对话正在后台回复。';
  }

  @override
  String get background_generation_chat_untitled => '未命名对话';

  @override
  String get model_loaded_status => '已加载';

  @override
  String get new_chat_title => '尽管问吧。';

  @override
  String get new_chat_on_device_headline => '一切都留在这部手机上。';

  @override
  String get new_chat_on_device_detail => '回复就在本机生成——无需上传，无需账号，离线也能用。';

  @override
  String new_chat_self_hosted_headline(String server) {
    return '由 $server 回答。';
  }

  @override
  String get new_chat_self_hosted_detail => '消息发送到你自己的服务器，而不是第三方。';

  @override
  String new_chat_endpoint_detail(String server) {
    return '消息将发送到 $server，一个兼容 OpenAI 的端点。';
  }

  @override
  String get new_chat_cloud_headline => '由云端回答。';

  @override
  String new_chat_router_detail(String provider) {
    return '消息将发送到 $provider 及其转发到的模型提供商。';
  }

  @override
  String get new_chat_ollama_cloud_detail => '消息将发送到 Ollama 的云服务。';

  @override
  String get new_chat_no_server_headline => '选择一个模型开始吧。';

  @override
  String get new_chat_no_server_detail => '在本机运行一个模型，或连接服务器。';

  @override
  String get new_chat_works_offline => '离线可用';

  @override
  String get new_chat_no_model => '未选择模型';

  @override
  String get new_chat_not_connected => '未连接';

  @override
  String get attach_send_as_assistant => '以助手身份发送';

  @override
  String get attach_send_as_assistant_desc => '将你的消息添加为回复，不会生成内容。';

  @override
  String get chat_input_hint_assistant => '写下助手的回复';

  @override
  String get settings_section_general => '通用';

  @override
  String get settings_section_chat => '聊天';

  @override
  String get settings_section_voice => '语音';

  @override
  String get settings_section_models => '模型';

  @override
  String get settings_section_data => '隐私与数据';

  @override
  String get settings_search_hint => '搜索设置';

  @override
  String get settings_more_chat_options => '更多聊天选项';

  @override
  String get settings_group_replies => '回复';

  @override
  String get settings_group_prompt => '系统提示词与参数';

  @override
  String get settings_group_composer => '输入框';

  @override
  String get sidebar_section_chats => '聊天';

  @override
  String get sidebar_section_models => '模型';

  @override
  String get sidebar_section_app => '应用';

  @override
  String get add_models_button => '添加模型';

  @override
  String get curated_models_title => '精选模型';

  @override
  String curated_models_count(Object count) {
    return '$count 个模型';
  }

  @override
  String get your_models_title => '你的模型';

  @override
  String your_models_count(Object count) {
    return '已添加 $count 个';
  }

  @override
  String get remove_model_from_list => '从列表中移除';

  @override
  String get delete_model_file_first => '请先删除模型文件';

  @override
  String get add_model_title => '添加模型';

  @override
  String get add_model_gguf_tab => 'GGUF';

  @override
  String get add_model_litert_tab => 'LiteRT';

  @override
  String get add_model_gguf_url_label => 'Hugging Face GGUF URL';

  @override
  String get add_model_litert_url_label => 'Hugging Face LiteRT URL';

  @override
  String get add_model_add_from_url => '通过 URL 添加';

  @override
  String get add_model_pick_local_file => '选择本地文件';

  @override
  String get add_model_search_gguf => '搜索 GGUF 模型';

  @override
  String get add_model_search_litert => '搜索 LiteRT 模型';

  @override
  String get add_model_searching => '正在搜索...';

  @override
  String get add_model_search => '搜索';

  @override
  String get add_model_loading_files => '正在加载文件...';

  @override
  String get add_model_cancel => '取消';

  @override
  String add_model_files_in(Object repo) {
    return '$repo 中的文件';
  }

  @override
  String get add_model_no_gguf_files => '未找到 GGUF 文件。';

  @override
  String get add_model_no_litert_files => '未找到 LiteRT 文件。';

  @override
  String get add_model_added => '已添加';

  @override
  String get add_model_add => '添加';

  @override
  String get add_model_gguf_added => '已添加 GGUF 模型';

  @override
  String get add_model_litert_added => '已添加 LiteRT 模型';

  @override
  String add_model_file_added(Object name) {
    return '已添加 $name';
  }

  @override
  String get add_model_already_added => '模型已添加';

  @override
  String get model_still_stopping => '模型仍在停止中，请稍后重试。';

  @override
  String get localApiTitle => '本地 API';

  @override
  String get localApiIntro => '通过兼容 OpenAI 的 API，在其他应用中使用已加载的模型。切换应用前请先启动服务器。';

  @override
  String get localApiRunning => '本地 API 正在运行';

  @override
  String get localApiStopped => '服务器已停止';

  @override
  String get localApiStarting => '正在启动服务器…';

  @override
  String get localApiStopping => '正在停止服务器…';

  @override
  String get localApiRotating => '正在更换 API 密钥…';

  @override
  String get localApiModelRequired => '请先加载已下载的 LiteRT 模型或导入的 GGUF 模型。';

  @override
  String get localApiInvalidPort => '请输入 1024 到 65535 之间的端口号。';

  @override
  String get localApiStartFailed => 'Android 无法启动服务器。请在 LocalMind 打开时重试。';

  @override
  String get localApiPortUnavailable => '无法监听此端口。请尝试其他端口。';

  @override
  String get localApiKeyFailed => '无法访问 API 密钥。';

  @override
  String get localApiModelId => '模型 ID';

  @override
  String get localApiTextAndTools => '文本和工具调用';

  @override
  String get localApiTextOnly => '仅文本';

  @override
  String get localApiPort => '端口';

  @override
  String get localApiLan => '允许本地网络中的其他设备访问';

  @override
  String get localApiLanHint => '仅在可信网络中使用。HTTP 不会加密提示词或 API 密钥。';

  @override
  String get localApiStart => '启动服务器';

  @override
  String get localApiStop => '停止服务器';

  @override
  String get localApiUrl => '本设备的基础 URL';

  @override
  String get localApiLanUrl => '本地网络的基础 URL';

  @override
  String get localApiNoLan => '没有可用的本地网络地址。';

  @override
  String get localApiKey => 'API 密钥';

  @override
  String get localApiShowKey => '显示 API 密钥';

  @override
  String get localApiHideKey => '隐藏 API 密钥';

  @override
  String get localApiRotateKey => '更换 API 密钥';

  @override
  String get localApiRotateHint => '当前密钥将停止使用。请在已连接的应用中更新为新密钥。';

  @override
  String localApiCopy(String label) {
    return '复制$label';
  }

  @override
  String get localApiCopied => '已复制到剪贴板';

  @override
  String get image_generation => '图像生成';

  @override
  String get image_model_ids => '图像模型 ID';

  @override
  String get image_model_ids_hint => '输入自定义 ID，以逗号或换行分隔。';

  @override
  String get image_generation_prompt => '描述你想生成的图像';

  @override
  String get image_generation_temporary => '图像生成仅适用于会保存记录的聊天。请开启会保存记录的聊天来生成图像。';

  @override
  String get image_generation_remove_attachments => '请先移除附件，再生成图像。';

  @override
  String get image_generation_unavailable =>
      '此服务器或模型未提供兼容的 Images API。请检查服务器 URL 和模型 ID。';

  @override
  String get image_generation_auth => '请检查 API 密钥，以及该密钥是否有权访问此图像模型。';

  @override
  String get image_generation_quota => '服务提供方已达到速率限制或配额上限。请检查账户后重试。';

  @override
  String get image_generation_rejected => '服务提供方拒绝了图像请求。请检查提示词后重试。';

  @override
  String get image_generation_timeout => '图像生成超时。请等服务提供方恢复后重试。';

  @override
  String get image_generation_invalid => '服务提供方返回了无效或不受支持的图像。';

  @override
  String get image_generation_failed => '无法生成图像。请检查连接后重试。';

  @override
  String get image_generation_save_failed => '无法保存生成的图像。请检查可用存储空间后重试。';

  @override
  String get image_generation_share => '分享图像';

  @override
  String get onDeviceSearchModels => '搜索模型';

  @override
  String get onDeviceSearching => '正在搜索...';

  @override
  String get onDeviceSearch => '搜索';

  @override
  String get onDeviceModelTypeBoth => '两者';

  @override
  String get onDeviceModelTypeLitert => 'LiteRT';

  @override
  String get onDeviceModelTypeGguf => 'llama.cpp (GGUF)';

  @override
  String get onDeviceModelTypeNone => '无';

  @override
  String get onDeviceModalityAll => '全部';

  @override
  String get onDeviceModalityText => '文本';

  @override
  String get onDeviceModalityVision => '视觉';

  @override
  String get onDeviceModalityAudio => '音频';

  @override
  String get onDeviceModalityEmbedding => '嵌入';

  @override
  String get onDeviceModalityOmni => 'Omni';

  @override
  String get onDeviceModalityUnknown => 'Unknown';

  @override
  String get downloadBackgroundActive => 'Background';

  @override
  String get downloadBackgroundDescription =>
      'This download is managed by Android and may continue while LocalMind is closed. Android may pause or defer it depending on system conditions.';

  @override
  String get downloadQueued => 'Queued';

  @override
  String get downloadWaitingToRetry => 'Waiting to retry';

  @override
  String get onDeviceEnterSearchTerm => 'Enter a search term';

  @override
  String get onDeviceFilters => 'Filters';

  @override
  String get onDeviceFramework => 'Framework';

  @override
  String get onDeviceModality => 'Modality';

  @override
  String get onDeviceParameterSize => 'Parameter size';

  @override
  String get onDeviceMinParam => '最小参数量（B）';

  @override
  String get onDeviceMaxParam => '最大参数量（B）';

  @override
  String get onDeviceIncludeUnknownSizes => '包含大小未知的模型';

  @override
  String get onDeviceSplitModels => '拆分模型';

  @override
  String get onDeviceImportFromUrl => '通过 URL 导入';

  @override
  String get onDeviceImportFromDevice => 'Import from device';

  @override
  String get onDeviceAddModelFromUrl => '通过 URL 添加模型';

  @override
  String get onDeviceHuggingFaceUrl => 'Hugging Face URL';

  @override
  String get onDeviceUpdateAvailable => '有可用更新';

  @override
  String get onDeviceCheckForUpdates => '检查更新';

  @override
  String get onDeviceAdded => '已添加';

  @override
  String get onDeviceSplitModel => '拆分模型';

  @override
  String get onDevicePickGguf => '选择 GGUF';

  @override
  String get onDevicePickLitert => '选择 LiteRT';

  @override
  String onDeviceUnknownSizeHidden(int count) {
    return '已隐藏 $count 个大小未知的模型';
  }

  @override
  String get onDeviceSortBy => '排序方式';

  @override
  String get onDeviceSortTrending => '趋势';

  @override
  String get onDeviceSortMostLikes => '最多点赞';

  @override
  String get onDeviceSortMostDownloads => '最多下载';

  @override
  String get onDeviceSortRecentlyCreated => '最近创建';

  @override
  String get onDeviceSortRecentlyUpdated => '最近更新';

  @override
  String get onDeviceSortMostParameters => '参数最多';

  @override
  String get onDeviceSortLeastParameters => '参数最少';

  @override
  String get onDeviceSortParamHint => '参数排序会重新排列下载量最高的 100 个匹配结果';

  @override
  String get conversation_tags => '标签';

  @override
  String get conversation_tags_desc => '按主题归类对话。除文件夹外，一个对话还可以有多个标签。';

  @override
  String get conversation_tags_add_hint => '输入标签后按回车';

  @override
  String get conversation_tags_existing => '你的标签';

  @override
  String get conversation_tags_add => '添加标签';

  @override
  String get conversation_tags_edit => '编辑标签';

  @override
  String get turn_instruction_title => '下一条回复的指令';

  @override
  String get turn_instruction_desc => '仅作用于你的下一条消息，附加在对话的提示词之后。';

  @override
  String get turn_instruction_hint => '例如：用三个要点回答';

  @override
  String get turn_instruction_remove => '移除指令';

  @override
  String get turn_instruction_chip_label => '下一条回复：';

  @override
  String get read_images_on_device => '为纯文本模型读取照片';

  @override
  String get read_images_on_device_desc =>
      '当设备上的模型无法查看图片时，会在本机识别照片中的文字和物体，并以文本形式发送。数据不会离开你的手机。';

  @override
  String get web_search_title => '网页搜索';

  @override
  String get web_search_enable_desc =>
      '允许对话在网上查找信息。搜索词会发送给你选择的服务商，网页由本设备直接获取。默认关闭。';

  @override
  String get web_search_provider => '搜索服务商';

  @override
  String get web_search_searxng_url => 'SearXNG 地址';

  @override
  String get web_search_searxng_hint => 'https://searx.example.com';

  @override
  String get web_search_searxng_help =>
      '使用你自己的 SearXNG 实例。在其 settings.yml 的 search → formats 中启用 JSON 格式。';

  @override
  String get web_search_api_key => 'API 密钥';

  @override
  String get web_search_api_key_saved => '已保存密钥。输入新密钥即可替换。';

  @override
  String get web_search_remove_key => '移除已保存的密钥';

  @override
  String get web_search_test => '测试搜索';

  @override
  String web_search_test_ok(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '搜索可用：$count 条结果。',
      zero: '搜索成功，但没有返回结果。',
    );
    return '$_temp0';
  }

  @override
  String web_search_test_failed(String error) {
    return '搜索失败：$error';
  }

  @override
  String get web_search_tools_note =>
      '支持工具的模型在对话开启工具时，也可以调用 web.search 和 web.fetch。每次调用都需要你批准。';

  @override
  String get attach_search_web => '搜索网页';

  @override
  String get attach_search_web_desc => '回复前先在网上查找这条消息';

  @override
  String get web_search_next_chip => '此消息已开启网页搜索';

  @override
  String get web_search_next_off => '关闭网页搜索';

  @override
  String get gguf_mtp_only_file =>
      '此 GGUF 仅包含多 token 预测（MTP）草稿层，并非完整模型，因此无法单独运行。请从同一仓库下载主模型文件。';

  @override
  String get app_update_ready => '更新已下载。重启 LocalMind 即可安装。';

  @override
  String get app_update_restart => '重启';

  @override
  String get server_type_stable_diffusion => 'Stable Diffusion';

  @override
  String get server_type_stable_diffusion_display => 'Stable Diffusion';

  @override
  String get add_server_stable_diffusion_subtitle =>
      '连接到使用 --api 启动的 Automatic1111、Forge 或 SD.Next 服务器。其模型可在图像聊天和 [picture] 标签中绘制图像。';

  @override
  String get server_type_local_dream => 'Local Dream';

  @override
  String get server_type_local_dream_display => 'Local Dream';

  @override
  String get add_server_local_dream_subtitle =>
      'Connect to Local Dream on this device (127.0.0.1:8808 in Host Mode or :8081) or over LAN for NPU/GPU image generation.';

  @override
  String get stable_diffusion_options => '图像选项';

  @override
  String get stable_diffusion_steps => '步数';

  @override
  String get stable_diffusion_width => '宽度';

  @override
  String get stable_diffusion_height => '高度';

  @override
  String get stable_diffusion_options_hint => '留空则使用 25 步和 512 × 512 的尺寸。';

  @override
  String get picture_tags_title => '图片标签';

  @override
  String get picture_tags_desc =>
      '允许聊天模型通过编写 [picture]图片描述[/picture] 在回复中添加图片。你选择的图像模型会绘制这些图片。';

  @override
  String get picture_tags_enable => '在回复中绘制图片';

  @override
  String get picture_tags_model => '图像模型';

  @override
  String get picture_tags_choose_model => '选择图像模型';

  @override
  String get picture_tags_no_models =>
      '未找到图像模型。请添加 Stable Diffusion 服务器，或在兼容 OpenAI 的服务器中添加图像模型 ID。';

  @override
  String get picture_tags_model_missing => '所选图像模型已不可用。请选择其他模型。';

  @override
  String get picture_tag_drawing => '正在绘制图片…';

  @override
  String get picture_tag_failed => '无法绘制此图片。';

  @override
  String get picture_tag_no_model => '请在“设置 › 图片标签”中选择图像模型，以绘制此图片。';

  @override
  String get memory_title => '记忆';

  @override
  String get memory_intro =>
      '只需向 LocalMind 介绍一次自己，每个对话都会知道。记忆保存在此设备上，并添加到每个对话的系统提示词中，因此你所对话的服务器会收到它。';

  @override
  String get memory_enabled => '在对话中使用记忆';

  @override
  String get memory_enabled_desc => '在任何人设之外，将你的资料和已保存的记忆添加到每个对话。临时对话从不使用。';

  @override
  String get memory_about_you => '关于你';

  @override
  String get memory_about_you_hint => '你的名字、工作、兴趣、喜欢的回复方式…';

  @override
  String get memory_about_you_empty => '还没有内容。点按写几句关于你自己的话。';

  @override
  String get memory_saved => '已保存的记忆';

  @override
  String get memory_empty => '还没有记忆。添加你希望每个对话都记住的事情。';

  @override
  String get memory_add => '添加记忆';

  @override
  String get memory_edit => '编辑记忆';

  @override
  String get memory_hint => '例如：我是素食者';

  @override
  String get memory_clear_all => '全部忘记';

  @override
  String get memory_clear_all_confirm => '删除你的资料和所有已保存的记忆？此操作无法撤销。';

  @override
  String get nav_library => '资料库';

  @override
  String get library_title => '资料库';

  @override
  String get library_add => '添加文档';

  @override
  String get library_empty_title => '你的文档资料库';

  @override
  String get library_empty_body =>
      '添加 PDF、笔记和文本文件。LocalMind 会在本设备上为它们建立索引，任何对话都可以使用。';

  @override
  String get library_search_hint => '搜索资料库';

  @override
  String get library_indexing => '正在为文档建立索引…';

  @override
  String library_passages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 个段落',
    );
    return '$_temp0';
  }

  @override
  String library_part(int number) {
    return '第 $number 部分';
  }

  @override
  String get library_delete_title => '移除文档？';

  @override
  String library_delete_body(String name) {
    return '“$name”将从资料库中移除，并从本设备删除。';
  }

  @override
  String get library_remove => '移除';

  @override
  String library_added(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已添加 $count 个文档',
    );
    return '$_temp0';
  }

  @override
  String library_not_added(String names) {
    return '无法添加：$names';
  }

  @override
  String get library_privacy_note =>
      '文档仅在本设备上建立索引和存储。当对话使用资料库时，匹配的段落会发送给该对话的模型，该模型可能运行在服务器上。';

  @override
  String get library_use_in_chat => '使用我的资料库';

  @override
  String get library_use_in_chat_desc => '在此对话中每条消息都搜索你的文档';

  @override
  String get library_chip => '此对话已启用资料库';

  @override
  String get library_chip_off => '停止使用资料库';

  @override
  String get gguf_diagnostics_copy => 'Copy GGUF diagnostics';

  @override
  String get gguf_diagnostics_copy_hint =>
      'Share this report if on-device replies become slow. It holds timings and memory figures, not your messages.';

  @override
  String get gguf_diagnostics_copied => 'Diagnostics copied to the clipboard';

  @override
  String get web_search_save_and_test => '保存并测试';

  @override
  String get web_search_api_key_hint => '粘贴你的 API 密钥';

  @override
  String get web_search_replace_key_hint => '粘贴新密钥以替换已保存的密钥';

  @override
  String get web_search_key_saved => 'API 密钥已保存';

  @override
  String web_search_get_key(String provider) {
    return '获取 $provider 密钥';
  }

  @override
  String get web_search_show_key => '显示密钥';

  @override
  String get web_search_hide_key => '隐藏密钥';

  @override
  String get sys_voice_title => 'Device voice';

  @override
  String get sys_voice_default => 'Default';

  @override
  String get sys_voice_default_desc => 'The voice your device chooses';

  @override
  String get sys_voice_quality_premium => 'Premium';

  @override
  String get sys_voice_quality_enhanced => 'Enhanced';

  @override
  String get sys_voice_quality_high => 'High quality';

  @override
  String get sys_voice_needs_internet => 'Needs internet';

  @override
  String get sys_voice_refresh => 'Refresh voices';

  @override
  String get sys_voice_preview => 'Preview voice';

  @override
  String get sys_voice_show_all => 'Show all languages and effects';

  @override
  String get sys_voice_show_less => 'Show fewer';

  @override
  String get sys_voice_empty => 'No voices found on this device';

  @override
  String get sys_voice_hint_title => 'Want a more natural voice?';

  @override
  String get sys_voice_hint_body =>
      'Your device can download free, higher quality voices.';

  @override
  String get sys_voice_get_better => 'Get better voices';

  @override
  String get sys_voice_guide_title => 'Download better voices';

  @override
  String get sys_voice_guide_intro =>
      'Enhanced and Premium voices sound far more natural than the default. They are free to download.';

  @override
  String get sys_voice_guide_step1 =>
      'Open the Settings app and tap Accessibility.';

  @override
  String get sys_voice_guide_step2 => 'Tap Spoken Content, then Voices.';

  @override
  String get sys_voice_guide_step3 => 'Choose your language, then a voice.';

  @override
  String get sys_voice_guide_step4 =>
      'Download an Enhanced or Premium version.';

  @override
  String get sys_voice_guide_step5 => 'Come back here and tap Refresh voices.';

  @override
  String get sys_voice_guide_done => 'Got it';

  @override
  String get tts_now_speaking => 'Now speaking';

  @override
  String get tts_device_default_voice => 'Device default';

  @override
  String get tts_try_your_own_text => 'Try your own text';

  @override
  String get tts_engines_title => 'Voice engines';

  @override
  String get tts_engine_device => 'Device voices';

  @override
  String get tts_badge_recommended => 'Recommended';

  @override
  String get tts_badge_builtin => 'Built-in · no download';

  @override
  String get tts_badge_smallest => 'Smallest';

  @override
  String get tts_engine_built_in => 'Built in';

  @override
  String tts_engine_spec_compact(String sizeMb, int voiceCount) {
    return '$sizeMb MB · $voiceCount voices';
  }

  @override
  String tts_use_engine_now(String engine) {
    return 'Use $engine now';
  }

  @override
  String tts_download_progress(String percent, String received, String total) {
    return '$percent% · $received / $total MB';
  }

  @override
  String tts_delete_engine(String name) {
    return 'Delete $name';
  }

  @override
  String get tts_more_options => 'More options';

  @override
  String tts_preview_voice_tooltip(String name) {
    return 'Preview $name';
  }

  @override
  String get tts_accent_us => '美式英语';

  @override
  String get tts_accent_uk => '英式英语';

  @override
  String get on_device_context_limit_error =>
      'This message exceeded the on-device model\'s context limit. Try increasing Context Length in model settings (if supported by the model), shortening the message or tool output, or starting a new chat.';

  @override
  String on_device_context_length_limit(int tokens) {
    return 'Model maximum: $tokens tokens';
  }

  @override
  String get thinking_only_max_tokens_notice =>
      'The model reached the max tokens limit while thinking and did not produce a final answer. Increase Max Tokens in chat settings or continue the reply.';

  @override
  String get thinking_only_no_answer_notice =>
      'The model finished thinking without producing a final answer. Try regenerating or increasing Max Tokens.';

  @override
  String get limit_max_tokens => 'Limit max tokens';

  @override
  String get max_tokens_unlimited => 'Unlimited';

  @override
  String get limit_max_tokens_desc =>
      'Turn off to let the server or model decide when to stop instead of capping each reply.';

  @override
  String setup_mounting_title(String model) {
    return '正在挂载 $model';
  }

  @override
  String get setup_mounting_desc => '正在将模型载入内存，首次加载可能需要一点时间。';

  @override
  String setup_mounted_title(String model) {
    return '$model 已就绪';
  }

  @override
  String get setup_mounted_note => '在低端设备上，刚开始可能会有些卡顿。如果太慢，可以换一个模型，或使用本地服务器。';

  @override
  String get setup_try_chatting => '试着聊聊';
}

/// The translations for Chinese, as used in Taiwan (`zh_TW`).
class AppLocalizationsZhTw extends AppLocalizationsZh {
  AppLocalizationsZhTw() : super('zh_TW');

  @override
  String get setup_question => '你想在哪裡執行 AI？';

  @override
  String get setup_phone => '在此裝置上';

  @override
  String get setup_phone_detail => '下載一次即可離線聊天，不需要帳號。';

  @override
  String get setup_computer => '在我的電腦上';

  @override
  String get setup_cloud => '使用雲端服務';

  @override
  String get setup_later => '先逛逛';

  @override
  String get setup_start => '設定 AI';

  @override
  String get setup_browse => '瀏覽所有模型';

  @override
  String get setup_download => '下載並聊天';

  @override
  String get setup_chat => '開始聊天';

  @override
  String get setup_connect => '連接伺服器';

  @override
  String get setup_highlight_offline_title => '私密離線執行';

  @override
  String get setup_highlight_offline_desc => '無需帳號，直接在裝置本地執行，飛航模式下也能正常聊天。';

  @override
  String get setup_highlight_servers_title => '隨時連接電腦或雲端';

  @override
  String get setup_highlight_servers_desc =>
      '支援連接 Ollama、LM Studio、OpenRouter、Requesty 或任何 OpenAI 相容服務。';

  @override
  String get setup_highlight_multimodal_title => '語音、圖片與文件';

  @override
  String get setup_highlight_multimodal_desc =>
      '支援本機語音免持對話，也能在聊天中直接附加照片和 PDF 文件。';

  @override
  String get setup_highlight_tools_title => '角色、記憶與工具';

  @override
  String get setup_highlight_tools_desc => '建立自訂助手、跨對話記住偏好，並串接各種 MCP 工具。';

  @override
  String get setup_highlight_background_title => '背景持續下載';

  @override
  String get setup_highlight_background_desc => '下載期間可隨時切換其他應用程式，進度會持續顯示於通知列。';

  @override
  String get setup_notification_title => '保持背景下載';

  @override
  String get setup_notification_desc =>
      'LocalMind 使用通知來顯示下載進度，並在您切換應用程式時讓模型於背景持續下載。';

  @override
  String get app_name => 'LocalMind';

  @override
  String get app_tagline => '您的 AI。您的裝置。您的規則。';

  @override
  String get app_version => '1.0.0';

  @override
  String get cancel => '取消';

  @override
  String get confirm => '確認';

  @override
  String get delete => '刪除';

  @override
  String get save => '儲存';

  @override
  String get retry => '重試';

  @override
  String get close => '關閉';

  @override
  String get done => '完成';

  @override
  String get continue_action => '繼續';

  @override
  String get skip => '跳過';

  @override
  String get install => '安裝';

  @override
  String get download => '下載';

  @override
  String get resume => '繼續';

  @override
  String get pause => '暫停';

  @override
  String get stop => '停止';

  @override
  String get edit => '編輯';

  @override
  String get preview => '預覽';

  @override
  String get unload => '卸載';

  @override
  String get load => '載入';

  @override
  String get rename => '重新命名';

  @override
  String get pin => '釘選';

  @override
  String get unpin => '取消釘選';

  @override
  String get share => '分享';

  @override
  String get copy => '複製';

  @override
  String get copied => '已複製！';

  @override
  String get copied_to_clipboard => '已複製到剪貼簿';

  @override
  String get select => '選擇';

  @override
  String get active => '已啟用';

  @override
  String get all => '全部';

  @override
  String get none => '無';

  @override
  String get none_selected => '未選擇';

  @override
  String get online => '線上';

  @override
  String get connected => '已連線';

  @override
  String get checking => '正在檢查';

  @override
  String get offline => '離線';

  @override
  String get error => '錯誤';

  @override
  String get unknown_error => '未知錯誤';

  @override
  String get not_now => '暫不';

  @override
  String get enable => '啟用';

  @override
  String get proceed_anyway => '仍然繼續';

  @override
  String get test_connection => '測試連線';

  @override
  String get testing => '正在測試...';

  @override
  String get connection_successful => '連線成功！';

  @override
  String get connection_failed => '連線失敗。請檢查您的設定。';

  @override
  String get connection_failed_unreachable =>
      '無法連線至伺服器。請確認位址和連接埠、伺服器是否在你的網路上監聽（而非僅限 localhost），以及 LocalMind 是否已獲准存取區域網路。';

  @override
  String get connection_failed_timeout => '伺服器未能及時回應。請確認裝置與伺服器連線至相同網路或 VPN。';

  @override
  String get connection_failed_tls =>
      '安全連線失敗。請檢查伺服器憑證；如果伺服器未使用 HTTPS，請改用 http://。';

  @override
  String connection_failed_unauthorized(int status) {
    return '伺服器拒絕了請求（HTTP $status）。請檢查 API 金鑰。';
  }

  @override
  String get connection_failed_not_found =>
      '伺服器有回應，但找不到預期的 API 路由。請檢查伺服器類型、連接埠和路徑前綴。';

  @override
  String connection_failed_status(int status) {
    return '伺服器回應 HTTP $status。';
  }

  @override
  String get connection_failed_missing_key => '此供應商需要 API 金鑰。';

  @override
  String get connection_warning_lmstudio_native =>
      '已連線，但僅能透過相容 OpenAI 的 /v1 路由連線。聊天功能會使用 LM Studio 原生的 /api/v1 路由，請確認你的 Proxy 有轉送這些路由。';

  @override
  String get context_length_server_default => '伺服器預設值';

  @override
  String get context_length_use_server_default => '使用伺服器預設值';

  @override
  String get save_continue => '儲存並繼續';

  @override
  String get save_changes => '儲存變更';

  @override
  String get finish_setup => '完成設定';

  @override
  String get start_new_chat => '開始新對話';

  @override
  String get cannot_undo => '此操作無法復原。';

  @override
  String get ram_warning => '記憶體警告';

  @override
  String get recommended => '推薦';

  @override
  String get may_be_large => '可能對此裝置來說過大';

  @override
  String get calculating => '正在計算...';

  @override
  String get download_failed => '下載失敗';

  @override
  String get downloaded => '已下載';

  @override
  String get not_downloaded => '未下載';

  @override
  String get installed => '已安裝';

  @override
  String get not_installed => '未安裝';

  @override
  String get loading => '正在載入...';

  @override
  String get thinking => '正在思考';

  @override
  String get processing => '正在處理...';

  @override
  String get initializing => '正在初始化...';

  @override
  String get ready => '就緒';

  @override
  String get preparing_app => '正在準備應用程式...';

  @override
  String get initializing_services => '正在初始化服務...';

  @override
  String get configuring_server => '正在設定伺服器...';

  @override
  String get startup_failed => '啟動失敗';

  @override
  String get something_went_wrong => '出了點問題';

  @override
  String get delete_model_title => '刪除模型';

  @override
  String delete_model_body(String name) {
    return '您確定要刪除 $name 嗎？';
  }

  @override
  String delete_model_body_with_size(String name, String size) {
    return '您確定要刪除 $name 嗎？這將釋放約 $size 的空間。\n\n如有需要，您稍後可以重新下載此模型。';
  }

  @override
  String get delete_voice_title => '刪除語音';

  @override
  String delete_voice_body(String name, String size) {
    return '您確定要刪除 $name 嗎？這將釋放約 $size 的空間。\n\n如有需要，您稍後可以重新下載此語音。';
  }

  @override
  String get delete_server_title => '刪除伺服器';

  @override
  String delete_server_body(String name) {
    return '您確定要刪除 \"$name\" 嗎？此操作無法復原。';
  }

  @override
  String get delete_conversation_title => '要刪除對話嗎？';

  @override
  String delete_conversation_body(String title) {
    return '您確定要刪除 \"$title\" 嗎？此操作無法復原。';
  }

  @override
  String get delete_message_title => '要刪除訊息嗎？';

  @override
  String delete_persona_title(String name) {
    return '要刪除 \"$name\" 嗎？';
  }

  @override
  String get delete_persona_body => '此操作無法復原。';

  @override
  String get delete_builtin_persona_body => '這是一個內置角色。您稍後可以在「設定」中將其恢復。';

  @override
  String get restore_builtin_personas => '恢復預設角色';

  @override
  String get restore_builtin_personas_desc => '重新添加您已刪除的任何內置角色';

  @override
  String get restore_builtin_personas_success => '已恢復預設角色';

  @override
  String get clear_personas => '清除角色';

  @override
  String get enable_image_compression => '發送前壓縮圖片';

  @override
  String get enable_image_compression_desc => '調整並壓縮附加圖片的大小，以使上傳大小保持在伺服器限制內';

  @override
  String get image_compression_level => '壓縮強度';

  @override
  String get image_compression_level_desc => '較高的壓縮強度會生成質量較低但上傳更小的圖片';

  @override
  String get image_compression_level_low => '低';

  @override
  String get image_compression_level_medium => '中';

  @override
  String get image_compression_level_high => '高';

  @override
  String get sort_models_tooltip => '排序模型';

  @override
  String get sort_by_favorites => '收藏優先';

  @override
  String get sort_by_name => '名稱 (A-Z)';

  @override
  String get sort_by_size_smallest => '大小 (從小到大)';

  @override
  String get sort_by_size_largest => '大小 (從大到小)';

  @override
  String get sort_by_context_length => '上下文長度';

  @override
  String bulk_ai_rename_progress(int done, int total) {
    return '正在重命名 $done/$total...';
  }

  @override
  String selected_count(int count) {
    return '已選擇 $count 個';
  }

  @override
  String get ai_rename_tooltip => '使用 AI 重命名所選內容';

  @override
  String get new_chat_in_folder_tooltip => '在此資料夾中新建聊天';

  @override
  String total_tokens_count(int count) {
    return '$count 個 Token';
  }

  @override
  String get smart_replies_use_persona => '在智能回覆中應用角色';

  @override
  String get smart_replies_use_persona_desc => '建議的回覆將符合當前啟用角色的語氣，而不是通用的助手語氣';

  @override
  String get keep_persona_on_new_chat => '新聊天保留角色';

  @override
  String get keep_persona_on_new_chat_desc => '開始新聊天時不要清除選定的角色';

  @override
  String get role_swap_button_enabled => '顯示角色切換按鈕';

  @override
  String get role_swap_button_enabled_desc =>
      '在聊天輸入框中顯示一個按鈕，允許您以助手而非用戶的身份發送消息，而不生成任何回覆';

  @override
  String get processing_prompt_label => '正在處理提示…';

  @override
  String get processing_image_label => '正在處理圖片…';

  @override
  String get generating_label => '正在生成…';

  @override
  String get prompts_processed_label => '已處理提示數';

  @override
  String get prompt_processing_indicator_enabled => '顯示提示處理進度';

  @override
  String get prompt_processing_indicator_enabled_desc =>
      '在聊天輸入框上方顯示即時提示處理進度和每個聊天的已處理提示數。';

  @override
  String get send_as_user_tooltip => '以用戶身份發送';

  @override
  String get send_as_assistant_tooltip => '以助手身份發送 (無回覆)';

  @override
  String get insert_without_generating_tooltip => '僅插入不生成回覆';

  @override
  String get token_usage_title => 'Token 使用情況';

  @override
  String get total_tokens_label => '已用 Token';

  @override
  String get usage_percent_label => '已用上下文';

  @override
  String get export_choice_title => '匯出';

  @override
  String get export_choice_body => '您希望如何匯出此內容？';

  @override
  String get copy_to_clipboard => '複製到剪貼簿';

  @override
  String bulk_export_conversations_success(int count) {
    return '已成功匯出 $count 個對話';
  }

  @override
  String get bulk_ai_rename_confirm_title => '使用 AI 重命名？';

  @override
  String bulk_ai_rename_confirm_body(int count) {
    return '這將請求 AI 為每個選定的 $count 個對話生成新標題，替換其當前的標題。此操作可能需要一些時間，且無法撤銷。';
  }

  @override
  String get sort_by_modified_date => '最近修改';

  @override
  String get sort_by_created_date => '創建日期';

  @override
  String get sort_title => '排序';

  @override
  String get clear_conversation_title => '要清除對話嗎？';

  @override
  String get clear_conversation_body => '這會刪除此對話中的所有訊息。';

  @override
  String get clear => '清除';

  @override
  String label_completed(String label) {
    return '$label 已完成';
  }

  @override
  String error_with_message(String error) {
    return '錯誤: $error';
  }

  @override
  String preview_failed(String error) {
    return '預覽失敗: $error';
  }

  @override
  String loading_model(String modelId) {
    return '正在載入 $modelId...';
  }

  @override
  String model_loaded(String modelId, String backend) {
    return '模型已載入: $modelId ($backend)';
  }

  @override
  String get no_model_loaded => '未載入任何模型。點擊「管理裝置端模型」以下載並載入模型。';

  @override
  String loading_model_error(String error) {
    return '錯誤: $error';
  }

  @override
  String get delete_conversation => '要刪除對話嗎？';

  @override
  String get nav_history => '歷史';

  @override
  String get nav_servers => '伺服器';

  @override
  String get nav_local_models => '本機模型';

  @override
  String get nav_tts => '語音合成';

  @override
  String get nav_personas => '角色';

  @override
  String get nav_settings => '設定';

  @override
  String get nav_new_chat => '新對話';

  @override
  String get search_hint => '搜尋對話...';

  @override
  String get no_server_selected => '未選擇伺服器';

  @override
  String get switch_server => '切換伺服器';

  @override
  String get switch_server_subtitle => '選擇要連線的伺服器';

  @override
  String get manage_servers => '管理伺服器';

  @override
  String get open_source => '開源';

  @override
  String get open_source_desc => 'LocalMind 是開源專案。可在 GitHub 上關注我們的進展或參與貢獻。';

  @override
  String get star_on_github => '在 GitHub 上點亮 Star';

  @override
  String get add_more => '新增更多';

  @override
  String get on_github => '在 GitHub 上';

  @override
  String get could_not_open_github => '無法開啟 GitHub。';

  @override
  String get settings_title => '設定';

  @override
  String get settings_appearance => '外觀';

  @override
  String get settings_language => '語言';

  @override
  String get language_system_default => '系統預設';

  @override
  String get settings_tts => '語音合成 (TTS)';

  @override
  String get settings_android_assistant => 'Android 助理';

  @override
  String get assistant_default_title => '預設語音助理';

  @override
  String get assistant_default_description =>
      '將 Localmind 設定為 Android 系統預設的語音助理。';

  @override
  String get assistant_status_active => 'Localmind 已設定為預設助理';

  @override
  String get assistant_status_available => '可將 Localmind 設定為預設助理';

  @override
  String get assistant_status_manual => '開啟系統設定並手動選擇 Localmind';

  @override
  String get assistant_status_unsupported => '預設助理設定僅適用於 Android 7.0+';

  @override
  String get assistant_status_checking => '正在檢查助理狀態…';

  @override
  String get assistant_set_default => '設定預設助理';

  @override
  String get assistant_open_settings => '開啟助理設定';

  @override
  String assistant_error(Object error) {
    return '錯誤: $error';
  }

  @override
  String get settings_behavior => '行為';

  @override
  String get settings_on_device => '裝置端推論';

  @override
  String get settings_default_server => '預設伺服器';

  @override
  String get settings_default_persona => '預設角色';

  @override
  String get settings_default_model => '預設模型';

  @override
  String get settings_default_model_desc => '開始新聊天時自動選擇。';

  @override
  String get settings_privacy => '隱私';

  @override
  String get settings_data_management => '資料管理';

  @override
  String get settings_about => '關於';

  @override
  String get theme => '主題';

  @override
  String get theme_system => '系統';

  @override
  String get theme_light => '淺色';

  @override
  String get theme_dark => '深色';

  @override
  String get theme_claude => 'Claude';

  @override
  String get font_size => '字型大小';

  @override
  String get font_size_desc => '調整對話中的文字大小。';

  @override
  String get font_preview => '敏捷的棕色狐狸跳過那隻懶狗。';

  @override
  String get code_theme_dark => '程式碼主題 (深色)';

  @override
  String get code_theme_light => '程式碼主題 (淺色)';

  @override
  String get code_theme_desc => '選擇程式碼區塊的語法醒目提示主題。';

  @override
  String get tts_engine => 'TTS 引擎';

  @override
  String get tts_engine_system => '系統 TTS';

  @override
  String get tts_engine_kitten => 'Kitten TTS';

  @override
  String get voice => '語音';

  @override
  String get voice_female => '女聲';

  @override
  String get voice_male => '男聲';

  @override
  String get voice_other => '其他';

  @override
  String get tts_speed => 'TTS 速度';

  @override
  String get tts_speed_desc => '調整播放速率。';

  @override
  String get manage_tts_models => '管理 TTS 模型';

  @override
  String get manage_on_device_models => '管理裝置端模型';

  @override
  String get enable_smart_reply => '智慧回覆';

  @override
  String get ai_user_response_enabled => 'AI 用戶消息 (長按發送)';

  @override
  String get ai_user_response_enabled_desc => '長按發送按鈕 3 秒鐘以讓 AI 撰寫並發送您的下一條消息';

  @override
  String get ai_user_response_tooltip => '使用 AI 生成用戶消息';

  @override
  String get streaming_responses => '串流響應';

  @override
  String get auto_generate_titles => '自動生成標題';

  @override
  String get send_on_enter => '按 Enter 鍵發送';

  @override
  String get show_system_messages => '顯示系統訊息';

  @override
  String get show_system_messages_desc => '當沒有選定角色時，每次請求都發送預設的助手系統提示詞';

  @override
  String get show_system_messages_in_chat => '在聊天中顯示系統消息';

  @override
  String get show_system_messages_in_chat_desc =>
      '將系統消息 (例如來自導入的備份) 作為對話中的可見氣泡顯示';

  @override
  String get auto_collapse_thinking => '自動摺疊思考過程';

  @override
  String get auto_collapse_thinking_desc => '存在主要回覆時，在生成完成後自動摺疊推理過程';

  @override
  String get haptic_feedback => '觸覺回饋';

  @override
  String get enable_mcp => '啟用 MCP';

  @override
  String get new_chat_mcp_default => '新對話預設啟用 MCP';

  @override
  String get show_data_indicator => '顯示數據指示器';

  @override
  String get privacy_info => '「LocalMind 絕不查看您的數據」';

  @override
  String get delete_all_conversations => '刪除所有對話';

  @override
  String get reset_settings_defaults => '重設設定至預設值';

  @override
  String get chat_title => 'LocalMind';

  @override
  String get chat_parameters_tooltip => '對話參數';

  @override
  String get change_persona => '更換角色';

  @override
  String get set_persona => '設定角色';

  @override
  String get remove_persona => '刪除角色';

  @override
  String get clear_conversation => '清除對話';

  @override
  String get connection_error => '連線錯誤。請檢查您的伺服器。';

  @override
  String get disconnected => '與伺服器斷開連線。';

  @override
  String get configure => '設定';

  @override
  String get select_model => '選擇模型';

  @override
  String get select_persona => '選擇角色';

  @override
  String get manage_personas => '管理角色';

  @override
  String get personas_combine_hint => '選定的角色將被合併';

  @override
  String get start_conversation => '開始對話';

  @override
  String get recent_chats => '最近對話';

  @override
  String get see_all => '查看全部';

  @override
  String get quick_write => '幫我寫一個函式';

  @override
  String get quick_explain => '解釋這段程式碼';

  @override
  String get quick_debug => '幫我偵錯這個';

  @override
  String get quick_async => '我該如何使用 async/await？';

  @override
  String get history_missing_title => '歷史紀錄遺失';

  @override
  String get history_missing_desc => '此對話中的訊息已被刪除，或歷史紀錄已損壞。';

  @override
  String get technical_details => '技術細節';

  @override
  String get last_error => '上次錯誤:';

  @override
  String get copy_info => '複製資訊';

  @override
  String get conversation_id => '對話 ID';

  @override
  String get created_at => '建立於';

  @override
  String get expected_messages => '預期訊息';

  @override
  String get debug_dialog_desc => '用以協助識別同步問題的診斷資訊。';

  @override
  String get chat_input_hint => '詢問任何問題';

  @override
  String get send_message_tooltip => '發送訊息';

  @override
  String get stop_generation_tooltip => '停止生成';

  @override
  String get attach_images_tooltip => '附加圖片';

  @override
  String get start_listening_tooltip => '開始聆聽';

  @override
  String get stop_listening_tooltip => '停止聆聽';

  @override
  String tool_label(String toolCallId) {
    return '工具: $toolCallId';
  }

  @override
  String get tool_unknown => '工具: 未知';

  @override
  String get message_options => '訊息選項';

  @override
  String get copy_markdown => '複製為 Markdown';

  @override
  String get copied_markdown => '已複製為 Markdown';

  @override
  String get read_aloud => '朗讀';

  @override
  String get stop_reading => '停止朗讀';

  @override
  String get more => '更多';

  @override
  String character_count(int length) {
    return '$length 個字元';
  }

  @override
  String get edit_message => '編輯訊息';

  @override
  String get edit_message_desc => '儲存將移除下方助理的回覆並重新生成。';

  @override
  String get save_regenerate => '儲存並重新生成';

  @override
  String get chat_settings_title => '對話設定';

  @override
  String get reset_defaults => '重設預設值';

  @override
  String get parameters_tab => '參數';

  @override
  String get mcp_tab => 'MCP';

  @override
  String get temperature => '溫度';

  @override
  String get temperature_desc => '控制隨機性：較高 = 創意，較低 = 專注';

  @override
  String get top_p => 'Top P';

  @override
  String get top_p_desc => '核取樣門檻';

  @override
  String get max_tokens => '最大 Token 數';

  @override
  String get max_tokens_desc => '回應限制';

  @override
  String get context_length => '上下文長度';

  @override
  String get context_length_desc => '歷史視窗';

  @override
  String get mcp_disabled_warning => 'MCP 已在全域被停用。請在設定中啟用以使用這些功能。';

  @override
  String get mcp_enable_chat => '為此對話啟用 MCP';

  @override
  String mcp_connection_failed(String error) {
    return '無法連線：$error';
  }

  @override
  String get mcp_tools_unsupported_runtime =>
      '此模型的執行環境目前無法呼叫工具。請切換至 Gemma（LiteRT）模型或伺服器模型，以使用 MCP 工具。';

  @override
  String get auto_execute_tools => '自動執行工具';

  @override
  String get beta_label => 'Beta';

  @override
  String get experimental_label => '實驗性';

  @override
  String get add_ephemeral_mcp => '新增臨時 MCP 伺服器';

  @override
  String get mcp_label_placeholder => '標籤';

  @override
  String get mcp_url_placeholder => 'URL (https://...)';

  @override
  String get active_integrations => '活動整合';

  @override
  String get import_mcp_json => '匯入 JSON';

  @override
  String get import_mcp_json_dialog_title => '匯入 MCP 設定 JSON';

  @override
  String get import_mcp_json_instructions =>
      '直接從 LM Studio (mcp.json) 複製 mcpServers JSON 或在下方貼上擴充功能陣列：';

  @override
  String get import_mcp_json_placeholder => '在此貼上 mcpServers JSON 或擴充功能清單...';

  @override
  String mcp_import_success(int count) {
    return '已成功匯入 $count 個整合';
  }

  @override
  String get mcp_import_failed => 'JSON 中未找到有效的 MCP 整合';

  @override
  String get enable_notifications => '啟用通知';

  @override
  String get enable_notifications_desc => '在模型下載完成時獲得通知。';

  @override
  String get chat_history_title => '對話歷史';

  @override
  String get conversation_just_now => '剛剛';

  @override
  String conversation_minutes_ago(int minutes) {
    return '$minutes分鐘前';
  }

  @override
  String conversation_hours_ago(int hours) {
    return '$hours小時前';
  }

  @override
  String get conversation_yesterday => '昨天';

  @override
  String conversation_days_ago(int days) {
    return '$days天前';
  }

  @override
  String conversation_date(int month, int day, int year) {
    return '$month/$day/$year';
  }

  @override
  String get options_tooltip => '選項';

  @override
  String get no_results_found => '未找到結果';

  @override
  String get no_conversations_yet => '尚無對話';

  @override
  String get try_different_search => '嘗試不同的搜尋詞';

  @override
  String get start_new_conversation => '開始新對話';

  @override
  String get rename_conversation => '重新命名對話';

  @override
  String get enter_new_title => '輸入新標題';

  @override
  String get pinned_section => '已釘選';

  @override
  String get today_section => '今天';

  @override
  String get yesterday_section => '昨天';

  @override
  String get previous_7_days => '前 7 天';

  @override
  String get previous_30_days => '前 30 天';

  @override
  String get older_section => '更早';

  @override
  String get onboarding_choose_language => '選擇語言';

  @override
  String get onboarding_choose_language_desc => '選擇您偏好的語言。您隨時可以在設定中變更此項。';

  @override
  String get onboarding_localmind => 'LOCALMIND';

  @override
  String get onboarding_connect_server => '連線您的\n伺服器';

  @override
  String get onboarding_connect_desc =>
      '連線到 LM Studio、Ollama 或\nOpenRouter，開啟您的私有 AI\n體驗。';

  @override
  String get openai_compatible_api => 'OpenAI 相容 API';

  @override
  String get https_requires_ssl => 'HTTPS 需要 SSL';

  @override
  String get most_local_setups_use_http => '大多數本機配置使用 http://';

  @override
  String get onboarding_welcome => '歡迎使用 LocalMind';

  @override
  String get server_type_on_device => '裝置端';

  @override
  String get server_type_lm_studio => 'LM Studio';

  @override
  String get server_type_ollama => 'Ollama';

  @override
  String get server_type_ollama_cloud => 'Ollama Cloud';

  @override
  String get server_type_ollama_cloud_sub => '託管雲端服務';

  @override
  String get server_type_ollama_cloud_display => 'Ollama Cloud';

  @override
  String get server_address_ollama_cloud => 'ollama.com';

  @override
  String get ollama_cloud_disclosure =>
      '連線至 Ollama Cloud 後，您的聊天訊息與輸入將傳送至 Ollama 的託管伺服器進行推論。LocalMind 不會追蹤或儲存您的對話。您可隨時在 ollama.com/settings/keys 撤銷此金鑰。';

  @override
  String get api_key_required_ollama_cloud => 'Ollama Cloud 需要 API 金鑰';

  @override
  String get api_key_hint_ollama_cloud => '貼上您的 Ollama Cloud API 金鑰';

  @override
  String get add_server_ollama_cloud_subtitle =>
      '使用來自 ollama.com/settings/keys 的 API 金鑰連線至 Ollama Cloud，以存取託管雲端模型。';

  @override
  String get add_server_openrouter_subtitle =>
      '使用有效的 API 金鑰透過 OpenRouter 連線，並為此設定檔做好模型路由準備。';

  @override
  String get add_server_requesty_subtitle =>
      '使用有效的 API 金鑰透過 Requesty 連線，並為此設定檔做好模型路由準備。';

  @override
  String get add_server_standard_compute_subtitle =>
      '使用有效的 API 金鑰透過 Standard Compute 連線，並為此設定檔做好模型路由準備。';

  @override
  String get add_server_quicksilver_pro_subtitle =>
      '使用有效的 API 金鑰透過 QuickSilver Pro 連線，並為此設定檔做好模型路由準備。';

  @override
  String get add_server_endpoint_subtitle => '設定本地或自託管端點，並在儲存前驗證連線。';

  @override
  String get server_type_openrouter => 'OpenRouter';

  @override
  String get server_type_requesty => 'Requesty';

  @override
  String get server_type_standard_compute => 'Standard Compute';

  @override
  String get server_type_quicksilver_pro => 'QuickSilver Pro';

  @override
  String get server_type_openrouter_sub => '統一雲端';

  @override
  String get server_type_requesty_sub => '統一雲端';

  @override
  String get server_type_standard_compute_sub => '統一雲端';

  @override
  String get server_type_quicksilver_pro_sub => '統一雲端';

  @override
  String get ready_continue => '準備好繼續';

  @override
  String get waiting_selection => '等待選擇';

  @override
  String get setup_connection => '設定連線';

  @override
  String setup_connection_desc(String server) {
    return '設定您的 $server 伺服器以開始對話。';
  }

  @override
  String get server_name => '伺服器名稱';

  @override
  String get name_required => '需要名稱';

  @override
  String get name_max_50 => '最多 50 個字元';

  @override
  String get host_label => '主機 / IP 地址';

  @override
  String get host_required => '需要主機地址';

  @override
  String get port_label => '連接埠';

  @override
  String get port_required => '需要連接埠';

  @override
  String get port_invalid => '必須是數字';

  @override
  String get port_range => '輸入有效的連接埠號碼 (1-65535)';

  @override
  String get api_key_required => 'API 金鑰 *';

  @override
  String get api_key_optional => 'API 金鑰 (選填)';

  @override
  String get api_key_required_openrouter => 'OpenRouter 需要 API 金鑰';

  @override
  String get api_key_required_requesty => 'Requesty 需要 API 金鑰';

  @override
  String get api_key_required_standard_compute => 'Standard Compute 需要 API 金鑰';

  @override
  String get api_key_required_quicksilver_pro => 'QuickSilver Pro 需要 API 金鑰';

  @override
  String get api_key_format => 'OpenRouter API 金鑰以 sk- 開頭';

  @override
  String get my_server_hint => '我的伺服器';

  @override
  String get name_length_validation => '名稱必須在 50 個字元以內';

  @override
  String get host_valid => '輸入有效的主機名稱或 IP 地址';

  @override
  String get api_key_hint_openrouter => 'sk-...';

  @override
  String get api_key_hint_requesty => 'rqsty-...';

  @override
  String get api_key_hint_standard_compute => 'sk_live_...';

  @override
  String get api_key_hint_quicksilver_pro => 'sk-...';

  @override
  String get api_key_hint_generic => '適用於已驗證的伺服器';

  @override
  String get update_server => '更新伺服器';

  @override
  String get save_server => '儲存伺服器';

  @override
  String get server_updated => '伺服器已更新';

  @override
  String get server_added => '伺服器已新增';

  @override
  String get download_model_title => '下載模型';

  @override
  String get download_model_desc => '選擇要下載的模型。\n它將在您的裝置上本機執行。';

  @override
  String get no_model_downloaded_title => '尚未下載模型';

  @override
  String get no_model_downloaded_desc =>
      '若要使用裝置端 AI，你需要下載或選取至少一個模型。你可以現在選擇模型，或先略過，之後再到設定下載。';

  @override
  String get choose_a_model => '選擇模型';

  @override
  String get skip_for_now => '暫時略過';

  @override
  String get download_in_progress_title => '正在下載';

  @override
  String get download_in_progress_desc => '模型正在下載中。你可以等下載完成，或讓下載在背景繼續並先進行其他操作。';

  @override
  String get wait_for_download => '等待';

  @override
  String get continue_anyway => '仍要繼續';

  @override
  String get download_model_required_hint => '裝置端聊天至少需要一個已下載的模型。';

  @override
  String get on_device_android_only => '裝置端推論目前僅可在 Android 上使用。';

  @override
  String get total_ram => '總記憶體';

  @override
  String get available => '可用';

  @override
  String ram_min_required(String fileSize) {
    return '最低要求 $fileSize GB 記憶體 (RAM)';
  }

  @override
  String download_progress(String percent, String speed) {
    return '$percent% • $speed';
  }

  @override
  String eta_label(String eta) {
    return '預計剩餘時間: $eta';
  }

  @override
  String paused_progress(String percent) {
    return '已暫停 - $percent%';
  }

  @override
  String ram_warning_body_download(String ram, String totalMemory) {
    return '此模型需要至少 $ram GB 記憶體，但您的裝置僅有 $totalMemory。它可能無法正常執行，或會導致應用程式當機。';
  }

  @override
  String ram_warning_body_load(String availableRAM, String ram) {
    return '您的裝置目前有 $availableRAM 可用記憶體，但此模型推薦至少 $ram GB。載入它可能會失敗或導致系統不穩定。';
  }

  @override
  String get choose_theme => '選擇主題';

  @override
  String get choose_theme_desc => '個人化應用程式外觀。您隨時可以在設定中變更此項。';

  @override
  String get theme_card_system => '系統';

  @override
  String get theme_card_system_sub => '符合您的裝置設定';

  @override
  String get theme_card_light => '淺色';

  @override
  String get theme_card_light_sub => '乾淨明亮';

  @override
  String get theme_card_dark => '深色';

  @override
  String get theme_card_dark_sub => '保護眼睛';

  @override
  String get theme_card_claude => 'Claude';

  @override
  String get theme_card_claude_sub => '溫馨的桃色色調主題';

  @override
  String get stay_updated => '保持更新';

  @override
  String get stay_updated_desc => '在您的 AI 模型下載完成或長時間執行的任務結束時獲得通知。';

  @override
  String get notification_benefit_downloads => '模型下載進度';

  @override
  String get notification_benefit_completions => '生成完成';

  @override
  String get notification_benefit_background => '背景工作狀態';

  @override
  String get allow_notifications => '允許通知';

  @override
  String get servers_title => '伺服器';

  @override
  String get no_servers_yet => '尚無伺服器';

  @override
  String get no_servers_desc => '新增您的首個伺服器以開始與 AI 模型對話。';

  @override
  String get add_server => '新增伺服器';

  @override
  String switched_to_server(String name) {
    return '已切換到 $name';
  }

  @override
  String get edit_server => '編輯伺服器';

  @override
  String get add_server_title => '新增伺服器';

  @override
  String get server_type_label => '伺服器類型';

  @override
  String get server_icon_label => '伺服器圖示';

  @override
  String get default_icon => '預設圖示';

  @override
  String get server_type_lm_studio_display => 'LM Studio';

  @override
  String get server_type_openai_display => '相容 OpenAI';

  @override
  String get server_type_ollama_display => 'Ollama';

  @override
  String get server_type_openrouter_display => 'OpenRouter';

  @override
  String get server_type_requesty_display => 'Requesty';

  @override
  String get server_type_standard_compute_display => 'Standard Compute';

  @override
  String get server_type_quicksilver_pro_display => 'QuickSilver Pro';

  @override
  String get server_type_on_device_display => '裝置端';

  @override
  String get server_address_openrouter => 'openrouter.ai';

  @override
  String get server_address_requesty => 'router.requesty.ai';

  @override
  String get server_address_standard_compute => 'api.stdcmpt.com';

  @override
  String get server_address_quicksilver_pro => 'api.quicksilverpro.io';

  @override
  String get server_address_on_device => '本機推論';

  @override
  String server_address_format(String host, String port) {
    return '$host:$port';
  }

  @override
  String get default_badge => '預設';

  @override
  String get set_as_default => '設為預設';

  @override
  String get select_icon => '選擇圖示';

  @override
  String get select_icon_desc => '為您的伺服器選擇一個圖示';

  @override
  String get search_icons_hint => '搜尋圖示...';

  @override
  String get server_icon_stack => '伺服器堆疊';

  @override
  String get server_icon_stack2 => '伺服器堆疊 02';

  @override
  String get server_icon_stack3 => '伺服器堆疊 03';

  @override
  String get server_icon_cloud => '雲端';

  @override
  String get server_icon_cloud_server => '雲端伺服器';

  @override
  String get server_icon_mcp => 'MCP 伺服器';

  @override
  String get server_icon_database => '資料庫';

  @override
  String get server_icon_database1 => '資料庫 01';

  @override
  String get server_icon_database2 => '資料庫 02';

  @override
  String get server_icon_cpu => 'CPU';

  @override
  String get server_icon_chip => '晶片';

  @override
  String get server_icon_chip2 => '晶片 02';

  @override
  String get server_icon_computer => '電腦';

  @override
  String get server_icon_laptop => '筆記型電腦';

  @override
  String get server_icon_terminal => '終端機';

  @override
  String get server_icon_code => '程式碼';

  @override
  String get server_icon_ai_brain => 'AI 大腦';

  @override
  String get server_icon_ai_brain2 => 'AI 大腦 02';

  @override
  String get server_icon_ai_cloud => 'AI 雲端';

  @override
  String get server_icon_ai_network => 'AI 網路';

  @override
  String get server_icon_ai_chat => 'AI 對話';

  @override
  String get server_icon_cellular => '蜂窩網路';

  @override
  String get server_icon_plug1 => '插頭 01';

  @override
  String get server_icon_plug2 => '插頭 02';

  @override
  String get server_icon_bot => '機器人';

  @override
  String get server_icon_bot2 => '機器人 02';

  @override
  String get server_icon_robotic => '機器人聲音';

  @override
  String get server_icon_rocket => '火箭';

  @override
  String get server_icon_star => 'Star';

  @override
  String get server_icon_settings1 => '設定 01';

  @override
  String get server_icon_settings2 => '設定 02';

  @override
  String get server_icon_home1 => '首頁 01';

  @override
  String get server_icon_home2 => '首頁 02';

  @override
  String get server_icon_folder1 => '資料夾 01';

  @override
  String get server_icon_folder2 => '資料夾 02';

  @override
  String get server_icon_file1 => '檔案 01';

  @override
  String get server_icon_lock => '鎖';

  @override
  String get server_icon_key => '鑰匙 01';

  @override
  String get server_icon_link => '連結 01';

  @override
  String get server_icon_globe => '地球儀';

  @override
  String get server_icon_api => 'API';

  @override
  String get server_icon_arrow_right => '右箭頭 01';

  @override
  String get server_icon_check => '勾選圓圈';

  @override
  String get server_icon_alert => '警報圓圈';

  @override
  String get server_icon_info => '資訊圓圈';

  @override
  String get server_icon_zap => 'Zap';

  @override
  String get server_icon_cloud_upload => '雲端上傳';

  @override
  String get server_icon_cloud_download => '雲端下載';

  @override
  String get server_icon_refresh => '重新整理';

  @override
  String get server_icon_hard_drive => '硬碟';

  @override
  String get server_icon_drive => '磁碟機';

  @override
  String get personas_title => '角色';

  @override
  String get persona_category_general => '通用';

  @override
  String get persona_category_coding => '程式設計';

  @override
  String get persona_category_education => '教育';

  @override
  String get persona_category_creative => '創意';

  @override
  String get persona_builtin_section => '內建';

  @override
  String get persona_my_section => '我的角色';

  @override
  String get clone_edit => '複製並編輯';

  @override
  String get builtin_badge => '內建';

  @override
  String get no_personas_found => '未找到任何角色';

  @override
  String get no_personas_desc => '建立您的第一個角色以定制 AI 行為。';

  @override
  String get edit_persona => '編輯角色';

  @override
  String get create_persona => '建立角色';

  @override
  String get create_persona_button => '建立';

  @override
  String get emoji_label => '表情符號';

  @override
  String get name_label => '名稱';

  @override
  String get my_persona_hint => '我的角色';

  @override
  String get category_label => '分類';

  @override
  String get description_optional => '描述 (選填)';

  @override
  String get description_hint => '此角色要做的是...';

  @override
  String get system_prompt => '系統提示詞';

  @override
  String character_count_max(int currentLen) {
    return '$currentLen/4000';
  }

  @override
  String get no_prompt_placeholder => '尚無提示詞...';

  @override
  String get prompt_hint => '你是一個得力的助手...';

  @override
  String get prompt_required => '需要系統提示詞';

  @override
  String get prompt_max_chars => '最多 4000 個字元';

  @override
  String prompt_length_warning(int count) {
    return '較長的提示詞（$count 個字元）會佔用更多模型上下文視窗，在較小的模型上可能導致回覆變慢或出錯。';
  }

  @override
  String get advanced_settings => '進階設定';

  @override
  String get temperature_label => '溫度 (0.0-2.0)';

  @override
  String get top_p_label => 'Top P (0.0-1.0)';

  @override
  String get temp_hint => '0.7';

  @override
  String get top_p_hint => '0.9';

  @override
  String get range_0_2 => '0.0-2.0';

  @override
  String get range_0_1 => '0.0-1.0';

  @override
  String get persona_updated => '角色已更新';

  @override
  String get persona_created => '角色已建立';

  @override
  String get tts_models_title => '語音合成模型';

  @override
  String get always_available => '始終可用';

  @override
  String get tts_system_desc => '使用您裝置內建的語音合成引擎。\n無需額外下載。語音選擇依賴您的裝置系統設定。';

  @override
  String get downloading_status => '正在下載...';

  @override
  String tts_kitten_desc(String size) {
    return '擁有 8 種表現力聲音的閃電般高速類神經網路 TTS。\n需要下載 $size。';
  }

  @override
  String tts_piper_desc(String size) {
    return '快速離線 Piper 語音，擁有 2 種極極具表現力的聲音。\n每個聲音需要下載 $size。';
  }

  @override
  String tts_kokoro_desc(String size) {
    return 'Most natural offline voices with 11 English voices.\nRequires $size download.';
  }

  @override
  String engine_spec(String sizeMb, String ramMb, int voiceCount) {
    return '$sizeMb MB · $ramMb MB 記憶體 · $voiceCount 種語音';
  }

  @override
  String get on_device_models_title => '裝置端模型';

  @override
  String get settings_huggingface_token => 'Hugging Face 權杖（選用）';

  @override
  String get settings_huggingface_token_desc =>
      '僅限受限制模型需要（例如 Gemma）。可在 huggingface.co/settings/tokens 取得權杖。';

  @override
  String get settings_huggingface_token_set => '權杖已儲存';

  @override
  String get settings_huggingface_token_cleared => '權杖已清除';

  @override
  String get model_requires_huggingface_token => '需要 Hugging Face 權杖';

  @override
  String get model_missing_huggingface_token =>
      '此模型在 Hugging Face 上受限制。請在「設定 → 裝置端推論」中加入權杖後再下載。';

  @override
  String get set_huggingface_token => '設定權杖';

  @override
  String get clear_huggingface_token => '清除';

  @override
  String get edit_huggingface_token_dialog_title => 'Hugging Face 存取權杖';

  @override
  String get huggingface_token_dialog_hint => 'hf_…';

  @override
  String get server_type_ollama_desc => '本機 AI 引擎。不需要 API 金鑰。';

  @override
  String get server_type_on_device_desc => '在您的手機上執行。某些模型需要 Hugging Face 權杖。';

  @override
  String get server_type_lm_studio_desc => '本機 API 伺服器。不需要 API 金鑰。';

  @override
  String get available_models => '可用模型';

  @override
  String get device_memory => '裝置記憶體';

  @override
  String get ram_usage => '記憶體佔用';

  @override
  String get memory_healthy => '健康';

  @override
  String get memory_critical => '嚴重警告';

  @override
  String get memory_low => '偏低';

  @override
  String ram_used(String percent) {
    return '已使用 $percent%';
  }

  @override
  String get available_ram => '可用記憶體';

  @override
  String get total_capacity => '總容量';

  @override
  String get loaded_status => '已載入';

  @override
  String get inference_backend => '推論後端';

  @override
  String get backend_ios_notice => 'iOS 上僅支援 CPU 後端。';

  @override
  String get backend_cpu_desc => '適用於所有裝置。相容性最好。';

  @override
  String get backend_gpu_desc => 'OpenCL 加速。在支援的裝置上執行更快。';

  @override
  String get backend_npu_desc => '廠商 NPU (高通/聯發科)。最快的推論速度。';

  @override
  String get select_model_title => '選擇模型';

  @override
  String get refresh_models => '重新整理模型';

  @override
  String get search_models_hint => '搜尋模型...';

  @override
  String get no_server_connected => '未連線伺服器';

  @override
  String get add_server_first => '請先新增伺服器以查看可用模型。';

  @override
  String get failed_load_models => '載入模型失敗';

  @override
  String get no_models_available => '無可用模型';

  @override
  String no_models_match(String searchQuery) {
    return '沒有符合 \"$searchQuery\" 的模型';
  }

  @override
  String model_load_failed(String error) {
    return '載入模型失敗: $error';
  }

  @override
  String model_unloaded_ollama(String name) {
    return '在 keep-alive 時間過去後，$name 將被自動卸載';
  }

  @override
  String model_unloaded_success(String name) {
    return '$name 已成功卸載';
  }

  @override
  String model_unload_failed(String error) {
    return '卸載模型失敗: $error';
  }

  @override
  String get unload_from_server => '從伺服器卸載';

  @override
  String context_chip(String ctx) {
    return '$ctx 上下文 (ctx)';
  }

  @override
  String get unload_all_models => '卸載所有模型';

  @override
  String loaded_models_count(int count) {
    return '已載入 $count 個模型';
  }

  @override
  String get all_models_unloaded => '所有模型已卸載';

  @override
  String get branch_chat => '分支聊天';

  @override
  String get branch_chat_desc => '從此消息開始新建聊天';

  @override
  String get edit_assistant_message_desc => '編輯助手消息的內容';

  @override
  String switch_to_model(String modelName, Object model) {
    return '切換到模型 $model';
  }

  @override
  String download_notification_title(String modelName) {
    return '正在下載 $modelName...';
  }

  @override
  String get download_complete_notification => '下載完成！';

  @override
  String download_complete_body(String modelName) {
    return '$modelName 已成功下載。';
  }

  @override
  String download_failed_notification(String error) {
    return '下載失敗: $error';
  }

  @override
  String download_failed_body(String modelName) {
    return '下載 $modelName 失敗。';
  }

  @override
  String get engine_name_system => '系統 TTS';

  @override
  String get engine_tagline_system => '內建裝置引擎';

  @override
  String get engine_name_kitten => 'Kitten TTS';

  @override
  String get engine_tagline_kitten => '高速類神經網路 TTS';

  @override
  String get engine_name_sherpa => 'Sherpa ONNX VITS';

  @override
  String get engine_tagline_sherpa => '離線 Piper 語音';

  @override
  String get voice_jasper => 'Jasper';

  @override
  String get voice_bella => 'Bella';

  @override
  String get voice_bruno => 'Bruno';

  @override
  String get voice_luna => 'Luna';

  @override
  String get voice_hugo => 'Hugo';

  @override
  String get voice_rosie => 'Rosie';

  @override
  String get voice_leo => 'Leo';

  @override
  String get voice_kiki => 'Kiki';

  @override
  String get voice_lessac => 'Lessac (美音)';

  @override
  String get voice_ryan => 'Ryan (美音)';

  @override
  String get model_qwen_3 => 'Qwen 3 0.6B';

  @override
  String get model_qwen_3_desc => '最小的通用對話模型。回應速度快，記憶體消耗低。';

  @override
  String get model_license_apache => 'Apache-2.0';

  @override
  String get model_qwen_25 => 'Qwen 2.5 1.5B Instruct';

  @override
  String get model_qwen_25_desc => '平衡的品質和大小。適合一般對話。';

  @override
  String get model_deepseek => 'DeepSeek R1 Distill Qwen 1.5B';

  @override
  String get model_deepseek_desc => '推論與思考鏈模型。最適合邏輯任務。';

  @override
  String get model_license_mit => 'MIT';

  @override
  String get model_gemma => 'Gemma 4 E2B Instruct';

  @override
  String get model_gemma_desc => 'Google 旗艦模型。最高品質，需要更多記憶體。';

  @override
  String export_header(String date) {
    return '*匯出自 LocalMind — $date*';
  }

  @override
  String get export_role_user => '## 👤 使用者';

  @override
  String get export_role_assistant => '## 🤖 助理';

  @override
  String get export_role_system => '## ⚙️ 系統';

  @override
  String get export_role_tool => '## 🔧 工具';

  @override
  String get export_text_user => '[使用者]';

  @override
  String get export_text_assistant => '[助理]';

  @override
  String get export_text_system => '[系統]';

  @override
  String get export_text_tool => '[工具]';

  @override
  String get export_label_user => '使用者';

  @override
  String get export_label_assistant => '助理';

  @override
  String get export_label_system => '系統';

  @override
  String get export_label_tool => '工具';

  @override
  String get select_model_hint => '選擇一個模型以開始對話';

  @override
  String get test_notification_title => '測試通知';

  @override
  String get test_notification_body => '這是用於展示模型下載進度的測試通知。';

  @override
  String get tts_supports_background => '支援背景播放（原生音訊格式）';

  @override
  String get tts_other_services_background_note =>
      '注意：其他 TTS 服務支援背景播放（原生音訊格式）。';

  @override
  String get gguf_imported_models_title => 'Imported GGUF models';

  @override
  String get gguf_imported_models_empty_subtitle =>
      'Import a GGUF from your device or add one from Hugging Face. Imported models run locally with llama.cpp.';

  @override
  String get gguf_imported_models_ready =>
      'imported models ready for local inference.';

  @override
  String get gguf_curated_models_subtitle =>
      'Curated on-device models you can download and manage inside LocalMind.';

  @override
  String get gguf_only_supported =>
      'Only GGUF models are supported for this import.';

  @override
  String get gguf_imported_from_local_file => 'imported from local file.';

  @override
  String get gguf_import_failed => 'Failed to import GGUF model';

  @override
  String get gguf_imported_from_huggingface => 'imported from Hugging Face.';

  @override
  String get gguf_import_canceled => 'GGUF import canceled.';

  @override
  String get gguf_enter_huggingface_url => 'Enter a Hugging Face GGUF URL.';

  @override
  String get gguf_only_official_huggingface_urls =>
      'Only official Hugging Face GGUF URLs are supported.';

  @override
  String get gguf_use_https_url =>
      'Use an HTTPS Hugging Face URL for GGUF import.';

  @override
  String get gguf_url_must_point_to_file =>
      'The Hugging Face URL must point directly to a .gguf file.';

  @override
  String get gguf_unable_to_detect_file_name =>
      'Unable to determine the GGUF file name.';

  @override
  String get gguf_download_empty =>
      'The downloaded GGUF file was empty or missing.';

  @override
  String get gguf_selected_file_missing =>
      'Selected model file does not exist.';

  @override
  String get gguf_import_action => 'Import GGUF';

  @override
  String get gguf_overview_title => 'Add/import your models';

  @override
  String get gguf_overview_subtitle =>
      'Import a GGUF or LiteRT model from local storage, from a URL, or search Hugging Face. Imported models stay on this device.';

  @override
  String get gguf_imported_count_label => 'imported';

  @override
  String get gguf_local_files_label => 'local files';

  @override
  String get gguf_huggingface_label => 'Hugging Face';

  @override
  String get gguf_import_local_title => 'Import local GGUF';

  @override
  String get gguf_import_local_subtitle => 'Copy a .gguf file from this device';

  @override
  String get gguf_import_huggingface_title => 'Import from Hugging Face';

  @override
  String get gguf_import_huggingface_subtitle =>
      'Paste a GGUF URL or repo path';

  @override
  String get gguf_no_imported_title => 'No imported GGUF models yet';

  @override
  String get gguf_no_imported_subtitle =>
      'You can bring your own GGUF file from device storage or paste a Hugging Face URL or repo path that points to a .gguf file.';

  @override
  String get gguf_import_huggingface_dialog_title =>
      'Import GGUF from Hugging Face';

  @override
  String get gguf_import_huggingface_dialog_subtitle =>
      'Paste a direct GGUF URL or a Hugging Face repo path like `owner/repo/blob/main/model.gguf`. Blob links are converted automatically.';

  @override
  String get gguf_url_or_repo_path => 'GGUF URL or repo path';

  @override
  String get paste => 'Paste';

  @override
  String get gguf_browse => 'Browse GGUFs';

  @override
  String get gguf_huggingface_token_ready => 'Hugging Face token ready';

  @override
  String get gguf_huggingface_token_optional =>
      'Token optional but recommended';

  @override
  String get gguf_huggingface_token_ready_desc =>
      'Your saved token will be used automatically for gated or private repositories.';

  @override
  String get gguf_huggingface_token_optional_desc =>
      'Requires a Hugging Face token. Add one in Settings if this GGUF is gated or private.';

  @override
  String get gguf_downloading => 'Downloading GGUF';

  @override
  String get gguf_preparing => 'Preparing';

  @override
  String get gguf_preparing_download => 'Preparing download...';

  @override
  String get gguf_cancel_import => 'Cancel import';

  @override
  String get clipboard_empty => 'Clipboard is empty.';

  @override
  String get could_not_open_huggingface => 'Could not open Hugging Face.';

  @override
  String get gguf_paste_url_error =>
      'Paste a Hugging Face GGUF URL or repo path.';

  @override
  String get gguf_blob_link => 'Blob link';

  @override
  String get gguf_repository_label => 'Repository';

  @override
  String get gguf_detected_path_label => 'Detected path';

  @override
  String get gguf_imported_section_label => 'Imported GGUF';

  @override
  String get gguf_already_available => 'Already available on this device';

  @override
  String get gguf_curated_models_short => 'Curated on-device models';

  @override
  String get gguf_vision_projector => '視覺投影器';

  @override
  String get gguf_attach_projector => '附加視覺投影器';

  @override
  String get gguf_change_projector => '變更視覺投影器';

  @override
  String get gguf_remove_projector => '移除投影器';

  @override
  String get gguf_projector_attached => '已成功附加視覺投影器';

  @override
  String get gguf_projector_removed => '已移除視覺投影器';

  @override
  String gguf_projector_auto_detected(String name) {
    return '已自動偵測並連結視覺投影器：$name';
  }

  @override
  String get gguf_is_projector_file => '所選檔案是視覺投影器（mmproj），不是獨立模型。';

  @override
  String get gguf_projector_url_label => '視覺投影器 URL（選填 mmproj）';

  @override
  String get gguf_projector_url_hint =>
      'https://huggingface.co/.../mmproj-...gguf';

  @override
  String get gguf_vision_not_supported_error =>
      '目前使用的模型不支援圖片附件。請附加視覺投影器（mmproj），或選擇支援視覺的模型。';

  @override
  String get execute_tool_title => 'Execute Tool';

  @override
  String get execute_tool_request_desc =>
      'The model is requesting to execute the following tool:';

  @override
  String get reject => 'Reject';

  @override
  String get approve => 'Approve';

  @override
  String get server_type_help =>
      'Pick the provider before filling connection details.';

  @override
  String get server_identity_title => 'Identity';

  @override
  String get server_identity_desc =>
      'Name this server and choose how it appears in the list.';

  @override
  String get server_connection_title => 'Connection';

  @override
  String get server_connection_desc =>
      'Use the address and port exposed by your server.';

  @override
  String get server_authentication_title => 'Authentication';

  @override
  String get server_authentication_required_desc =>
      'OpenRouter requires an API key before testing.';

  @override
  String get server_authentication_required_desc_requesty =>
      'Requesty requires an API key before testing.';

  @override
  String get server_authentication_required_desc_standard_compute =>
      'Standard Compute requires an API key before testing.';

  @override
  String get server_authentication_required_desc_quicksilver_pro =>
      'QuickSilver Pro requires an API key before testing.';

  @override
  String get server_authentication_optional_desc =>
      'Leave the API key empty if this server does not require one.';

  @override
  String get mcp_tools_title => 'MCP Tools';

  @override
  String get available_tools => 'Available tools';

  @override
  String get unable_load_tools => 'Unable to load tools';

  @override
  String get no_tools_registered => 'No tools registered';

  @override
  String get no_tools_registered_desc =>
      'Enable the example MCP server or add MCP integrations from chat settings.';

  @override
  String get example_mcp_server_title => 'Example MCP server';

  @override
  String get example_mcp_server_desc =>
      'Registers example.echo and example.word_count through the same MCP tool provider used by external servers.';

  @override
  String get disable_example_server => 'Disable example server';

  @override
  String get enable_example_server => 'Enable example server';

  @override
  String get built_in_label => 'Built-in';

  @override
  String get highlights_label => 'Highlights';

  @override
  String get built_with_label => 'Built with';

  @override
  String get local_label => 'Local';

  @override
  String get gguf_format_label => 'GGUF';

  @override
  String get tool_status_requested => 'Requested';

  @override
  String get tool_status_approved => 'Approved';

  @override
  String get tool_status_rejected => 'Rejected';

  @override
  String get tool_status_running => 'Running';

  @override
  String get tool_status_done => 'Done';

  @override
  String get tool_status_failed => 'Failed';

  @override
  String get model_favorite_toggle => '切換收藏';

  @override
  String get model_set_default => '設為預設模型';

  @override
  String get model_clear_default => '取消預設模型';

  @override
  String get model_default_badge => '預設';

  @override
  String get model_note_label => '備註';

  @override
  String get model_note_hint => '為此模型添加個人備註...';

  @override
  String get model_update_available => 'Update available';

  @override
  String get model_update_button => 'Update';

  @override
  String get unload_models_before_load => '載入前卸載模型';

  @override
  String get settings_allow_background_downloads =>
      'Allow background downloads';

  @override
  String get settings_allow_background_downloads_desc =>
      'Continue downloading models when you switch apps or lock your screen.';

  @override
  String get settings_download_over_wifi_only => 'Download over WiFi only';

  @override
  String get settings_download_over_wifi_only_desc =>
      'Only download models when an eligible WiFi or unmetered connection is available.';

  @override
  String get temp_chat_keyboard_incognito => '臨時聊天中的隱私鍵盤';

  @override
  String get temp_chat_keyboard_incognito_desc => '請求系統鍵盤在臨時聊天期間不保存輸入歷史記錄';

  @override
  String get resume_last_chat => '恢復上次聊天';

  @override
  String get resume_last_chat_desc => '啟動時自動打開您上次活躍的對話';

  @override
  String get export_all_data => '匯出所有數據';

  @override
  String get import_all_data => '導入所有數據';

  @override
  String get export_data_success => '數據匯出成功';

  @override
  String get import_data_success => '數據導入成功';

  @override
  String import_data_failed(String error) {
    return '導入數據失敗';
  }

  @override
  String get import_data_confirm => '這將用導入的數據替換您當前的所有數據。是否繼續？';

  @override
  String get import_settings_confirm => '這將用導入的設定替換您當前的設定。是否繼續？';

  @override
  String get export_conversations => '匯出對話';

  @override
  String get import_conversations => '導入對話';

  @override
  String get export_personas => '匯出角色';

  @override
  String get import_personas => '導入角色';

  @override
  String get export_settings => '匯出設定';

  @override
  String get import_settings => '導入設定';

  @override
  String get export_all_zip => '匯出全部 (ZIP)';

  @override
  String get import_all_zip => '導入全部 (ZIP)';

  @override
  String get duplicate_chat => '複製聊天';

  @override
  String get duplicate_chat_success => '聊天複製成功';

  @override
  String get move_to_folder => '移動到資料夾';

  @override
  String get remove_from_folder => '從資料夾中移除';

  @override
  String get create_folder => '創建資料夾';

  @override
  String get new_folder => '新資料夾';

  @override
  String get folder_name_hint => '輸入資料夾名稱...';

  @override
  String get all_chats => '所有聊天';

  @override
  String get unfiled_chats => '未分類聊天';

  @override
  String get create => '創建';

  @override
  String get server_path_prefix_label => '伺服器路徑前綴';

  @override
  String get server_path_prefix_hint => '伺服器 API 路徑的可選前綴 (例如 /v1)';

  @override
  String get search_message_contents => '搜尋消息內容...';

  @override
  String get message_search_results => '消息搜尋結果';

  @override
  String get saved_messages_title => '已保存的消息';

  @override
  String get nav_saved_messages => '保存消息';

  @override
  String get saved_messages_empty => '尚無保存的消息';

  @override
  String get save_message => '保存消息';

  @override
  String get message_saved => '消息已保存';

  @override
  String token_count(int count) {
    return 'Token 數: $count';
  }

  @override
  String estimated_token_count(int count) {
    return '預估 Token 數: $count';
  }

  @override
  String get test_tts_section_title => '文字轉語音測試';

  @override
  String get test_tts_hint => '輸入內容以測試聲音...';

  @override
  String get test_speak_button => '朗讀';

  @override
  String get scroll_to_bottom => '滾動到底部';

  @override
  String get generate_ai_response => '生成 AI 回覆';

  @override
  String get no_response => '無回覆';

  @override
  String get export => '匯出';

  @override
  String get import => '導入';

  @override
  String get conversations_label => '對話';

  @override
  String get personas_label => '角色';

  @override
  String get settings_label => '設定';

  @override
  String get export_conversation => '匯出對話';

  @override
  String get tts_process_markdown => '處理 Markdown';

  @override
  String get tts_process_markdown_desc => '在朗讀前去除 **加粗** 等格式標記';

  @override
  String get tts_skip_seconds => '跳過秒數';

  @override
  String get tts_skip_seconds_desc => '語音播放器中快進/快退的時間';

  @override
  String tts_skip_seconds_value(int seconds) {
    return '$seconds秒';
  }

  @override
  String get preview_system_prompts => '預覽系統提示詞';

  @override
  String get welcome_message_1 => '你好！我是您的本地 AI 助手。';

  @override
  String get welcome_message_2 => '問我任何問題——我隨時恭候。';

  @override
  String get welcome_message_3 => '您的數據完全在本地處理，絕不會離開您的設備。';

  @override
  String get welcome_message_4 => '要開始，請從頂部欄中選擇一個模型，或在模型管理部分中添加一個新模型。';

  @override
  String get temporary_chat => '臨時聊天';

  @override
  String get temporary_chat_desc => '此聊天中的消息不會保存到歷史記錄中';

  @override
  String get temporary_chat_banner => '臨時聊天處於活動狀態——消息將不保存到歷史記錄';

  @override
  String get temporary_chat_save_warning_title => '保存臨時聊天？';

  @override
  String get temporary_chat_save_warning_body => '此聊天未保存到您的歷史記錄中。您想現在保存嗎？';

  @override
  String get save_to_history => '保存到歷史記錄';

  @override
  String get share_conversation => '分享對話';

  @override
  String get download_tts_audio => '下載音訊';

  @override
  String get tts_download_unavailable => '音訊下載不可用';

  @override
  String get tts_download_no_audio => '沒有生成的可供下載的音訊';

  @override
  String get tts_download_success => '音訊保存成功';

  @override
  String get return_to_chat => '返回聊天';

  @override
  String get return_to_temp_chat => '返回臨時聊天';

  @override
  String get insert_saved_message => '插入已保存的消息';

  @override
  String get insert_saved_message_desc => '將您已保存的文字片段添加到聊天中';

  @override
  String get model_info => '模型資訊';

  @override
  String get model_name => '模型名稱';

  @override
  String get model_identifier => '模型識別碼';

  @override
  String get model_capabilities => '能力';

  @override
  String get model_api_pricing => 'API 價格（每 100 萬 token）';

  @override
  String get not_available => '不可用';

  @override
  String get save_message_folders => '保存到資料夾';

  @override
  String get remove_from_saved => '從已保存中移除';

  @override
  String get message_already_saved => '消息已保存';

  @override
  String get stream_ttft => '首個 Token 延遲';

  @override
  String get stream_tokens_per_sec => '每秒 Token 數';

  @override
  String get stream_stop_reason => '停止原因';

  @override
  String get stream_input_tokens => '輸入 Token 數';

  @override
  String get stream_output_tokens => '輸出 Token 數';

  @override
  String get stream_generation_time => '生成時間';

  @override
  String get attach_image => '附加圖片';

  @override
  String get attach_text_document => '附加文字檔案';

  @override
  String get attach_shortcut_camera => '相機';

  @override
  String get attach_shortcut_images => '相片';

  @override
  String get attach_shortcut_documents => '檔案';

  @override
  String get attach_shortcut_saved => '已儲存';

  @override
  String get add_attachment => '添加附件';

  @override
  String get add_to_chat => '新增至聊天';

  @override
  String get choose_what_to_attach => '您想新增什麼？';

  @override
  String get choose_attachment_subtitle => '選擇要附加到訊息的來源';

  @override
  String get photo_permission_denied => '相簿權限被拒絕';

  @override
  String get select_model_prompt => '選擇模型';

  @override
  String get characters_label => '字元數';

  @override
  String get exit_temporary_chat_title => '退出臨時聊天？';

  @override
  String get exit_temporary_chat_body => '這將永久刪除當前的對話。是否繼續？';

  @override
  String get saved_message_temp_snap_unavailable => '臨時聊天中不支援消息快照';

  @override
  String get filter_title => '篩選聊天';

  @override
  String get filter_pinned => '已置頂';

  @override
  String get filter_archived => '已封存';

  @override
  String get filter_temp_chats => '臨時聊天';

  @override
  String get filter_user_messages => '用戶消息';

  @override
  String get filter_assistant_messages => '助手消息';

  @override
  String get archive_chat => '封存聊天';

  @override
  String get unarchive_chat => '取消封存';

  @override
  String conversation_message_count(int count) {
    return '$count 條消息';
  }

  @override
  String conversation_character_count(int count) {
    return '$count 個字元';
  }

  @override
  String get generate_title_with_ai => '使用 AI 生成標題';

  @override
  String get generating_title => '正在生成標題...';

  @override
  String get generate_title_failed => '無法生成標題';

  @override
  String get lm_studio_model_browser_title => '模型瀏覽器';

  @override
  String get lm_studio_model_search_hint => '搜尋模型...';

  @override
  String get lm_studio_staff_picks => '編輯精選';

  @override
  String get lm_studio_community_models => '社區模型';

  @override
  String get lm_studio_no_models => '未找到模型';

  @override
  String lm_studio_models_count(int count) {
    return '$count 個模型';
  }

  @override
  String get lm_studio_browse_models => '在 LM Studio 中瀏覽模型';

  @override
  String get lm_studio_model_search => '模型搜尋';

  @override
  String get lm_studio_downloads_title => '下載';

  @override
  String get lm_studio_choose_quant => '選擇量化版本';

  @override
  String get lm_studio_use_default_quant => '使用預設量化版本';

  @override
  String get lm_studio_recommended => '推薦';

  @override
  String get lm_studio_clear_downloads => '清除已完成的下載';

  @override
  String get lm_studio_no_downloads => '無活動中的下載';

  @override
  String get lm_studio_downloads_disclaimer => '模型下載直接從 Hugging Face 獲取。';

  @override
  String get lm_studio_staff_pick => '推薦模型';

  @override
  String get lm_studio_params => '參數';

  @override
  String get lm_studio_arch => '架構';

  @override
  String get lm_studio_domain => '領域';

  @override
  String get lm_studio_format => '格式';

  @override
  String get lm_studio_vision => '視覺能力';

  @override
  String get lm_studio_tool_use => '工具調用';

  @override
  String get lm_studio_reasoning => '推理能力';

  @override
  String get openrouter_pricing_free => '免費';

  @override
  String openrouter_pricing_tooltip(String input, String output) {
    return '輸入 $input / 輸出 $output（每 100 萬 token）';
  }

  @override
  String get lm_studio_download_options => '下載選項';

  @override
  String get lm_studio_download => '下載';

  @override
  String lm_studio_download_size(String size) {
    return '下載大小';
  }

  @override
  String lm_studio_downloading_percent(int percent) {
    return '正在下載: $percent%';
  }

  @override
  String get lm_studio_readme_unavailable => '此模型無 README 說明檔案。';

  @override
  String get lm_studio_full_gpu_offload => '支援完全 GPU 卸載';

  @override
  String get lm_studio_partial_gpu_offload => '支援部分 GPU 卸載';

  @override
  String get lm_studio_likely_too_large => '可能過大';

  @override
  String get lm_studio_available_ram_gb => '可用 RAM (GB, 可選)';

  @override
  String get lm_studio_available_vram_gb => '可用 VRAM (GB, 可选)';

  @override
  String get lm_studio_memory_settings_title => '用於推薦的記憶體大小';

  @override
  String get lm_studio_memory_settings_desc => '用於在模型瀏覽器中預估模型是否可以在您的設備上運行。';

  @override
  String get think_button_label => '思考';

  @override
  String get thinking_mode_title => '思考模式';

  @override
  String get reasoning_effort_low => '低';

  @override
  String get reasoning_effort_medium => '中';

  @override
  String get reasoning_effort_high => '高';

  @override
  String get reasoning_effort_minimal => '極低';

  @override
  String get reasoning_effort_xhigh => '極高';

  @override
  String get reasoning_effort_max => '最大';

  @override
  String get reasoning_effort_off => '關閉';

  @override
  String get could_not_read_file => '無法讀取檔案';

  @override
  String get server_offline => '伺服器已離線';

  @override
  String get could_not_establish_connection =>
      '無法與伺服器建立連線。請檢查您的伺服器是否正在運行，以及主機/埠設定是否正確。';

  @override
  String get retry_connection => '重試連線';

  @override
  String get tokens_label => 'Token 數';

  @override
  String get enter_context_length => '輸入上下文長度...';

  @override
  String get openrouter_disclosure =>
      '連接此提供者後，您的聊天訊息和輸入將被發送到他們的伺服器。LocalMind 不會追蹤或儲存您的對話。';

  @override
  String get requesty_disclosure =>
      '連接此提供者後，您的聊天訊息和輸入將被發送到他們的伺服器。LocalMind 不會追蹤或儲存您的對話。';

  @override
  String get standard_compute_disclosure =>
      '連接此提供者後，您的聊天訊息和輸入將被發送到他們的伺服器。LocalMind 不會追蹤或儲存您的對話。';

  @override
  String get quicksilver_pro_disclosure =>
      '連接此提供者後，您的聊天訊息和輸入將被發送到他們的伺服器。LocalMind 不會追蹤或儲存您的對話。';

  @override
  String get welcome_message_cloud => '您的訊息將發送到您連接的提供者。';

  @override
  String get privacy_policy => '隱私權政策';

  @override
  String get cloud_sync => 'S3 雲端同步';

  @override
  String get cloud_sync_description => '與您自己的 S3 相容伺服器進行端對端加密同步';

  @override
  String get cloud_sync_endpoint => '端點 URL';

  @override
  String get cloud_sync_bucket => '儲存桶';

  @override
  String get cloud_sync_region => '區域';

  @override
  String get cloud_sync_prefix => '前綴';

  @override
  String get cloud_sync_access_key => '存取金鑰 ID';

  @override
  String get cloud_sync_secret_key => '秘密存取金鑰';

  @override
  String get cloud_sync_session_token => '工作階段權杖（選填）';

  @override
  String get cloud_sync_passphrase => '加密密碼片語';

  @override
  String get cloud_sync_confirm_passphrase => '確認密碼片語';

  @override
  String get cloud_sync_path_style => '使用路徑樣式定址';

  @override
  String get cloud_sync_allow_http => '允許不安全的 HTTP';

  @override
  String get cloud_sync_http_warning => 'HTTP 會向網路公開請求資訊與憑證。僅限可信任的本機 S3 伺服器使用。';

  @override
  String get cloud_sync_test => '測試連線';

  @override
  String get cloud_sync_enable => '啟用加密同步';

  @override
  String get cloud_sync_now => '立即同步';

  @override
  String get cloud_sync_disconnect => '中斷此裝置連線';

  @override
  String get cloud_sync_last_synced => '上次同步';

  @override
  String get cloud_sync_never => '從未';

  @override
  String get cloud_sync_conflicts => '已保留衝突';

  @override
  String get cloud_sync_passphrase_mismatch => '密碼片語不相符';

  @override
  String get crash_report_title => '出了點問題';

  @override
  String get crash_report_stack_trace => '堆疊追蹤';

  @override
  String get crash_report_tap_to_expand => '點擊展開';

  @override
  String get crash_report_button => '回報此當機';

  @override
  String get crash_try_again => '重試';

  @override
  String get crash_report_empty_stack => '<空>';

  @override
  String get crash_report_disclaimer =>
      '回報將開啟已預先填入診斷資訊的 GitHub。由您掌控 — 不會自動提交任何內容。請在提交前檢查並移除敏感內容。';

  @override
  String get crash_report_copied => '已複製到剪貼簿';

  @override
  String get report_a_problem => '回報問題';

  @override
  String get rename_folder => '重新命名資料夾';

  @override
  String get delete_folder => '刪除資料夾';

  @override
  String get delete_folder_title => '刪除資料夾？';

  @override
  String delete_folder_body(String name) {
    return '確定要刪除「$name」嗎?其中的對話或已儲存的訊息將移回「未分類」。此操作無法復原。';
  }

  @override
  String get folder_name_required => '請輸入資料夾名稱';

  @override
  String get model_required_toast => '您需要先選擇一個模型';

  @override
  String get settings_concise_voice_responses => '精簡語音模式回應';

  @override
  String get settings_concise_voice_responses_desc =>
      '在語音模式下保持 LLM 回應精簡（1個短段落）並提出後續問題。';

  @override
  String get s3_connection_succeeded => 'S3 連線成功。';

  @override
  String failed_to_open_url(String error) {
    return '無法開啟 URL: $error';
  }

  @override
  String failed_to_copy(String error) {
    return '複製失敗: $error';
  }

  @override
  String get file_explorer_not_found => '找不到檔案瀏覽器。請確認裝置已安裝並啟用檔案管理應用程式。';

  @override
  String export_data_failed(String error) {
    return '無法匯出備份：$error';
  }

  @override
  String file_pick_failed(String error) {
    return '無法選取檔案：$error';
  }

  @override
  String image_pick_failed(String error) {
    return '無法選取圖片：$error';
  }

  @override
  String get calendar_access => '行事曆存取權';

  @override
  String get calendar_access_desc => '允許 AI 讀取及建立行事曆活動';

  @override
  String get calendar_permission_denied => '行事曆權限遭拒。請前往裝置設定授予行事曆存取權。';

  @override
  String get location_access => '位置存取權';

  @override
  String get location_access_desc => '允許 AI 取得你目前的位置和地點名稱';

  @override
  String get location_permission_denied => '位置權限遭拒。請前往裝置設定授予位置存取權。';

  @override
  String get builtin_ai_not_supported => '此裝置不支援內建 AI。';

  @override
  String get builtin_ai_unsupported_desc =>
      '你的裝置硬體或作業系統不支援裝置端系統 AI（例如 Gemini Nano／Apple Intelligence）。請改選可下載的模型。';

  @override
  String get builtin_ai_unsupported_chip => '不支援';

  @override
  String get builtin_ai_enable => '啟用';

  @override
  String get model_reasoning_default => '模型預設';

  @override
  String get model_reasoning_on => '開啟';

  @override
  String get model_reasoning_help => '套用至下一則回覆。如果模型的聊天範本支援，關閉後將停用思考。';

  @override
  String get model_reasoning_save_error => '無法儲存思考模式。請再試一次。';

  @override
  String get on_device_engine_failed_error =>
      '裝置端模型已停止回應，通常是因為對話超出了上下文視窗。正在重新載入模型。請重試、開始新對話，或在設定中增加上下文長度。';

  @override
  String get stt_error_no_match => '未辨識到語音。點按重試。';

  @override
  String get stt_error_speech_timeout => '未偵測到語音。點按重試。';

  @override
  String get stt_error_permission => '麥克風權限遭拒。';

  @override
  String get stt_error_busy => '語音辨識忙碌中，請重試。';

  @override
  String get stt_error_network => '網路錯誤。請檢查連線後重試。';

  @override
  String get stt_error_audio => '錄音發生錯誤，請檢查麥克風。';

  @override
  String get stt_error_client => '語音辨識服務無法啟動。請確認已安裝語音輸入 App 並設為預設語音辨識器，然後重試。';

  @override
  String get stt_error_language => '此裝置上的語音辨識器不支援你的語言。';

  @override
  String get stt_error_unavailable =>
      '此裝置上找不到語音辨識服務。請安裝語音輸入 App（例如 FUTO Voice Input）並設為預設語音辨識器。';

  @override
  String stt_error_generic(String code) {
    return '語音辨識錯誤：$code';
  }

  @override
  String get send_temperature_to_api => '傳送 Temperature';

  @override
  String get send_top_p_to_api => '傳送 Top P';

  @override
  String get send_sampling_params_desc =>
      '對於拒絕此參數的服務商或模型（例如部分推理模型）請關閉。適用於所有遠端伺服器的對話。';

  @override
  String get default_system_prompt => '預設系統提示詞';

  @override
  String get default_system_prompt_desc => '用於沒有角色且沒有專屬系統提示詞的對話。';

  @override
  String get default_system_prompt_hint => '你是一個樂於助人的助理……';

  @override
  String background_generation_notice(String title) {
    return '「$title」仍在產生回覆。完成後即可在此傳送。點按開啟。';
  }

  @override
  String get background_generation_notice_untitled =>
      '另一個對話仍在產生回覆。完成後即可在此傳送。點按開啟。';

  @override
  String background_generation_notice_info(String title) {
    return '正在背景回覆「$title」。點按開啟。';
  }

  @override
  String get background_generation_notice_info_untitled => '另一個對話正在背景回覆。點按開啟。';

  @override
  String background_generation_notice_multiple(int count) {
    return '$count 個對話正在背景回覆。';
  }

  @override
  String get background_generation_chat_untitled => '未命名對話';

  @override
  String get model_loaded_status => '已載入';

  @override
  String get new_chat_title => '儘管問吧。';

  @override
  String get new_chat_on_device_headline => '一切都留在這支手機上。';

  @override
  String get new_chat_on_device_detail => '回覆就在本機產生——不需上傳、不需帳號，離線也能用。';

  @override
  String new_chat_self_hosted_headline(String server) {
    return '由 $server 回答。';
  }

  @override
  String get new_chat_self_hosted_detail => '訊息會傳送到你自己的伺服器，而不是第三方。';

  @override
  String new_chat_endpoint_detail(String server) {
    return '訊息會傳送到 $server，一個相容 OpenAI 的端點。';
  }

  @override
  String get new_chat_cloud_headline => '由雲端回答。';

  @override
  String new_chat_router_detail(String provider) {
    return '訊息會傳送到 $provider 及其轉送的模型供應商。';
  }

  @override
  String get new_chat_ollama_cloud_detail => '訊息會傳送到 Ollama 的雲端服務。';

  @override
  String get new_chat_no_server_headline => '選擇一個模型開始吧。';

  @override
  String get new_chat_no_server_detail => '在本機執行模型，或連接伺服器。';

  @override
  String get new_chat_works_offline => '離線可用';

  @override
  String get new_chat_no_model => '未選擇模型';

  @override
  String get new_chat_not_connected => '未連線';

  @override
  String get attach_send_as_assistant => '以助理身分傳送';

  @override
  String get attach_send_as_assistant_desc => '將你的訊息加入為回覆，不會產生內容。';

  @override
  String get chat_input_hint_assistant => '寫下助理的回覆';

  @override
  String get settings_section_general => '一般';

  @override
  String get settings_section_chat => '聊天';

  @override
  String get settings_section_voice => '語音';

  @override
  String get settings_section_models => '模型';

  @override
  String get settings_section_data => '隱私與資料';

  @override
  String get settings_search_hint => '搜尋設定';

  @override
  String get settings_more_chat_options => '更多聊天選項';

  @override
  String get settings_group_replies => '回覆';

  @override
  String get settings_group_prompt => '系統提示詞與參數';

  @override
  String get settings_group_composer => '輸入框';

  @override
  String get sidebar_section_chats => '聊天';

  @override
  String get sidebar_section_models => '模型';

  @override
  String get sidebar_section_app => '應用程式';

  @override
  String get add_models_button => '新增模型';

  @override
  String get curated_models_title => '精選模型';

  @override
  String curated_models_count(Object count) {
    return '$count 個模型';
  }

  @override
  String get your_models_title => '你的模型';

  @override
  String your_models_count(Object count) {
    return '已新增 $count 個';
  }

  @override
  String get remove_model_from_list => '從清單移除';

  @override
  String get delete_model_file_first => '請先刪除模型檔案';

  @override
  String get add_model_title => '新增模型';

  @override
  String get add_model_gguf_tab => 'GGUF';

  @override
  String get add_model_litert_tab => 'LiteRT';

  @override
  String get add_model_gguf_url_label => 'Hugging Face GGUF URL';

  @override
  String get add_model_litert_url_label => 'Hugging Face LiteRT URL';

  @override
  String get add_model_add_from_url => '從 URL 新增';

  @override
  String get add_model_pick_local_file => '選取本機檔案';

  @override
  String get add_model_search_gguf => '搜尋 GGUF 模型';

  @override
  String get add_model_search_litert => '搜尋 LiteRT 模型';

  @override
  String get add_model_searching => '搜尋中...';

  @override
  String get add_model_search => '搜尋';

  @override
  String get add_model_loading_files => '正在載入檔案...';

  @override
  String get add_model_cancel => '取消';

  @override
  String add_model_files_in(Object repo) {
    return '$repo 中的檔案';
  }

  @override
  String get add_model_no_gguf_files => '找不到 GGUF 檔案。';

  @override
  String get add_model_no_litert_files => '找不到 LiteRT 檔案。';

  @override
  String get add_model_added => '已新增';

  @override
  String get add_model_add => '新增';

  @override
  String get add_model_gguf_added => '已新增 GGUF 模型';

  @override
  String get add_model_litert_added => '已新增 LiteRT 模型';

  @override
  String add_model_file_added(Object name) {
    return '已新增 $name';
  }

  @override
  String get add_model_already_added => '已新增此模型';

  @override
  String get model_still_stopping => '模型仍在停止中，請稍後再試。';

  @override
  String get localApiTitle => '本機 API';

  @override
  String get localApiIntro =>
      '啟動伺服器後，即可在切換至其他應用程式時，透過相容 OpenAI 的 API 使用已載入的模型。';

  @override
  String get localApiRunning => '本機 API 正在執行';

  @override
  String get localApiStopped => '伺服器已停止';

  @override
  String get localApiStarting => '正在啟動伺服器…';

  @override
  String get localApiStopping => '正在停止伺服器…';

  @override
  String get localApiRotating => '正在更換 API 金鑰…';

  @override
  String get localApiModelRequired => '請先載入已下載的 LiteRT 或匯入的 GGUF 模型。';

  @override
  String get localApiInvalidPort => '請輸入 1024 到 65535 之間的連接埠。';

  @override
  String get localApiStartFailed => 'Android 無法啟動伺服器。請在 LocalMind 開啟時重試。';

  @override
  String get localApiPortUnavailable => '無法在此連接埠監聽。請改用其他連接埠。';

  @override
  String get localApiKeyFailed => '無法存取 API 金鑰。';

  @override
  String get localApiModelId => '模型 ID';

  @override
  String get localApiTextAndTools => '文字與工具呼叫';

  @override
  String get localApiTextOnly => '僅文字';

  @override
  String get localApiPort => '連接埠';

  @override
  String get localApiLan => '允許區域網路上的其他裝置連線';

  @override
  String get localApiLanHint => '僅在可信任的網路上使用。HTTP 不會加密提示內容或 API 金鑰。';

  @override
  String get localApiStart => '啟動伺服器';

  @override
  String get localApiStop => '停止伺服器';

  @override
  String get localApiUrl => '此裝置的基礎 URL';

  @override
  String get localApiLanUrl => '區域網路基礎 URL';

  @override
  String get localApiNoLan => '沒有可用的區域網路位址。';

  @override
  String get localApiKey => 'API 金鑰';

  @override
  String get localApiShowKey => '顯示 API 金鑰';

  @override
  String get localApiHideKey => '隱藏 API 金鑰';

  @override
  String get localApiRotateKey => '更換 API 金鑰';

  @override
  String get localApiRotateHint => '目前的金鑰將會失效。請在已連線的應用程式中更新為新金鑰。';

  @override
  String localApiCopy(String label) {
    return '複製$label';
  }

  @override
  String get localApiCopied => '已複製到剪貼簿';

  @override
  String get image_generation => '圖片生成';

  @override
  String get image_model_ids => '圖片模型 ID';

  @override
  String get image_model_ids_hint => '輸入自訂 ID，以逗號或換行分隔。';

  @override
  String get image_generation_prompt => '描述你想生成的圖片';

  @override
  String get image_generation_temporary => '圖片生成僅適用於會儲存記錄的聊天。請開啟會儲存記錄的聊天來生成圖片。';

  @override
  String get image_generation_remove_attachments => '請先移除附件，再生成圖片。';

  @override
  String get image_generation_unavailable =>
      '此伺服器或模型未提供相容的 Images API。請檢查伺服器 URL 和模型 ID。';

  @override
  String get image_generation_auth => '請檢查 API 金鑰，以及該金鑰是否有權存取此圖片模型。';

  @override
  String get image_generation_quota => '供應商已達速率限制或配額上限。請檢查帳戶後再重試。';

  @override
  String get image_generation_rejected => '供應商拒絕了圖片請求。請檢查提示詞後重試。';

  @override
  String get image_generation_timeout => '圖片生成逾時。請等供應商恢復服務後重試。';

  @override
  String get image_generation_invalid => '供應商傳回了無效或不支援的圖片。';

  @override
  String get image_generation_failed => '無法生成圖片。請檢查連線後重試。';

  @override
  String get image_generation_save_failed => '無法儲存生成的圖片。請確認可用儲存空間後重試。';

  @override
  String get image_generation_share => '分享圖片';

  @override
  String get onDeviceSearchModels => '搜尋模型';

  @override
  String get onDeviceSearching => '搜尋中...';

  @override
  String get onDeviceSearch => '搜尋';

  @override
  String get onDeviceModelTypeBoth => '兩者';

  @override
  String get onDeviceModelTypeLitert => 'LiteRT';

  @override
  String get onDeviceModelTypeGguf => 'Llama.cpp (GGUF)';

  @override
  String get onDeviceModelTypeNone => '無';

  @override
  String get onDeviceModalityAll => '全部';

  @override
  String get onDeviceModalityText => '文字';

  @override
  String get onDeviceModalityVision => '視覺';

  @override
  String get onDeviceModalityAudio => '音訊';

  @override
  String get onDeviceModalityEmbedding => '嵌入';

  @override
  String get onDeviceModalityOmni => 'Omni';

  @override
  String get onDeviceModalityUnknown => 'Unknown';

  @override
  String get downloadBackgroundActive => 'Background';

  @override
  String get downloadBackgroundDescription =>
      'This download is managed by Android and may continue while LocalMind is closed. Android may pause or defer it depending on system conditions.';

  @override
  String get downloadQueued => 'Queued';

  @override
  String get downloadWaitingToRetry => 'Waiting to retry';

  @override
  String get onDeviceEnterSearchTerm => 'Enter a search term';

  @override
  String get onDeviceFilters => 'Filters';

  @override
  String get onDeviceFramework => 'Framework';

  @override
  String get onDeviceModality => 'Modality';

  @override
  String get onDeviceParameterSize => 'Parameter size';

  @override
  String get onDeviceMinParam => '最小參數量 (B)';

  @override
  String get onDeviceMaxParam => '最大參數量 (B)';

  @override
  String get onDeviceIncludeUnknownSizes => '包含大小未知的模型';

  @override
  String get onDeviceSplitModels => '分割模型';

  @override
  String get onDeviceImportFromUrl => '從 URL 匯入';

  @override
  String get onDeviceImportFromDevice => 'Import from device';

  @override
  String get onDeviceAddModelFromUrl => '從 URL 新增模型';

  @override
  String get onDeviceHuggingFaceUrl => 'Hugging Face URL';

  @override
  String get onDeviceUpdateAvailable => '有可用更新';

  @override
  String get onDeviceCheckForUpdates => '檢查更新';

  @override
  String get onDeviceAdded => '已新增';

  @override
  String get onDeviceSplitModel => '分割模型';

  @override
  String get onDevicePickGguf => '選取 GGUF';

  @override
  String get onDevicePickLitert => '選取 LiteRT';

  @override
  String onDeviceUnknownSizeHidden(int count) {
    return '已隱藏 $count 個大小未知的模型';
  }

  @override
  String get onDeviceSortBy => '排序方式';

  @override
  String get onDeviceSortTrending => '熱門';

  @override
  String get onDeviceSortMostLikes => '最多讚';

  @override
  String get onDeviceSortMostDownloads => '最多下載';

  @override
  String get onDeviceSortRecentlyCreated => '最近建立';

  @override
  String get onDeviceSortRecentlyUpdated => '最近更新';

  @override
  String get onDeviceSortMostParameters => '參數最多';

  @override
  String get onDeviceSortLeastParameters => '參數最少';

  @override
  String get onDeviceSortParamHint => '參數排序會重新排列下載次數最高的 100 個相符結果';

  @override
  String get conversation_tags => '標籤';

  @override
  String get conversation_tags_desc => '依主題歸類對話。除了資料夾外，一則對話還可以有多個標籤。';

  @override
  String get conversation_tags_add_hint => '輸入標籤後按 Enter';

  @override
  String get conversation_tags_existing => '你的標籤';

  @override
  String get conversation_tags_add => '新增標籤';

  @override
  String get conversation_tags_edit => '編輯標籤';

  @override
  String get turn_instruction_title => '下一則回覆的指示';

  @override
  String get turn_instruction_desc => '只套用於你的下一則訊息，附加在對話的提示詞之後。';

  @override
  String get turn_instruction_hint => '例如：用三個重點回答';

  @override
  String get turn_instruction_remove => '移除指示';

  @override
  String get turn_instruction_chip_label => '下一則回覆：';

  @override
  String get read_images_on_device => '為純文字模型讀取照片';

  @override
  String get read_images_on_device_desc =>
      '當裝置上的模型無法查看圖片時，會在本機辨識照片中的文字和物體，並以文字形式傳送。資料不會離開你的手機。';

  @override
  String get web_search_title => '網頁搜尋';

  @override
  String get web_search_enable_desc =>
      '允許對話在網路上查找資訊。搜尋字詞會傳送給你選擇的服務商，網頁由這台裝置直接取得。預設關閉。';

  @override
  String get web_search_provider => '搜尋服務商';

  @override
  String get web_search_searxng_url => 'SearXNG 位址';

  @override
  String get web_search_searxng_hint => 'https://searx.example.com';

  @override
  String get web_search_searxng_help =>
      '使用你自己的 SearXNG 執行個體。在其 settings.yml 的 search → formats 中啟用 JSON 格式。';

  @override
  String get web_search_api_key => 'API 金鑰';

  @override
  String get web_search_api_key_saved => '已儲存金鑰。輸入新金鑰即可取代。';

  @override
  String get web_search_remove_key => '移除已儲存的金鑰';

  @override
  String get web_search_test => '測試搜尋';

  @override
  String web_search_test_ok(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '搜尋可用：$count 筆結果。',
      zero: '搜尋成功，但沒有傳回結果。',
    );
    return '$_temp0';
  }

  @override
  String web_search_test_failed(String error) {
    return '搜尋失敗：$error';
  }

  @override
  String get web_search_tools_note =>
      '支援工具的模型在對話開啟工具時，也可以呼叫 web.search 和 web.fetch。每次呼叫都需要你核准。';

  @override
  String get attach_search_web => '搜尋網頁';

  @override
  String get attach_search_web_desc => '回覆前先在網路上查找這則訊息';

  @override
  String get web_search_next_chip => '此訊息已開啟網頁搜尋';

  @override
  String get web_search_next_off => '關閉網頁搜尋';

  @override
  String get gguf_mtp_only_file =>
      '此 GGUF 只包含多 token 預測（MTP）草稿層，並非完整模型，因此無法單獨執行。請改從同一個儲存庫下載主模型檔案。';

  @override
  String get app_update_ready => '更新已下載。重新啟動 LocalMind 即可安裝。';

  @override
  String get app_update_restart => '重新啟動';

  @override
  String get server_type_stable_diffusion => 'Stable Diffusion';

  @override
  String get server_type_stable_diffusion_display => 'Stable Diffusion';

  @override
  String get add_server_stable_diffusion_subtitle =>
      '連線至以 --api 啟動的 Automatic1111、Forge 或 SD.Next 伺服器。其模型可在圖片聊天中生成圖片，也能用於圖片標籤。';

  @override
  String get stable_diffusion_options => '圖片選項';

  @override
  String get stable_diffusion_steps => '步數';

  @override
  String get stable_diffusion_width => '寬度';

  @override
  String get stable_diffusion_height => '高度';

  @override
  String get stable_diffusion_options_hint => '留空則使用 25 步和 512 × 512。';

  @override
  String get picture_tags_title => '圖片標籤';

  @override
  String get picture_tags_desc =>
      '允許聊天模型在回覆中加入圖片，格式為 [picture]描述[/picture]。你選擇的圖片模型會繪製每張圖片。';

  @override
  String get picture_tags_enable => '在回覆中繪製圖片';

  @override
  String get picture_tags_model => '圖片模型';

  @override
  String get picture_tags_choose_model => '選擇圖片模型';

  @override
  String get picture_tags_no_models =>
      '找不到圖片模型。請新增 Stable Diffusion 伺服器，或在相容 OpenAI 的伺服器新增圖片模型 ID。';

  @override
  String get picture_tags_model_missing => '所選的圖片模型已無法使用。請選擇其他模型。';

  @override
  String get picture_tag_drawing => '正在繪製圖片…';

  @override
  String get picture_tag_failed => '無法繪製此圖片。';

  @override
  String get picture_tag_no_model => '請前往「設定 › 圖片標籤」選擇圖片模型，以繪製此圖片。';

  @override
  String get memory_title => '記憶';

  @override
  String get memory_intro =>
      '只要向 LocalMind 介紹一次自己，每個對話都會知道。記憶儲存在此裝置上，並加入每個對話的系統提示詞，因此你對話的伺服器會收到它。';

  @override
  String get memory_enabled => '在對話中使用記憶';

  @override
  String get memory_enabled_desc => '在任何角色之外，將你的資料和已儲存的記憶加入每個對話。臨時對話從不使用。';

  @override
  String get memory_about_you => '關於你';

  @override
  String get memory_about_you_hint => '你的名字、工作、興趣、喜歡的回覆方式…';

  @override
  String get memory_about_you_empty => '尚無內容。點一下寫幾句關於你自己的話。';

  @override
  String get memory_saved => '已儲存的記憶';

  @override
  String get memory_empty => '尚無記憶。加入你希望每個對話都記得的事情。';

  @override
  String get memory_add => '新增記憶';

  @override
  String get memory_edit => '編輯記憶';

  @override
  String get memory_hint => '例如：我吃素';

  @override
  String get memory_clear_all => '全部忘記';

  @override
  String get memory_clear_all_confirm => '刪除你的資料和所有已儲存的記憶？此動作無法復原。';

  @override
  String get nav_library => '資料庫';

  @override
  String get library_title => '資料庫';

  @override
  String get library_add => '新增文件';

  @override
  String get library_empty_title => '你的文件資料庫';

  @override
  String get library_empty_body =>
      '新增 PDF、筆記和文字檔。LocalMind 會在這台裝置上為它們建立索引，任何對話都能使用。';

  @override
  String get library_search_hint => '搜尋資料庫';

  @override
  String get library_indexing => '正在為文件建立索引…';

  @override
  String library_passages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 個段落',
    );
    return '$_temp0';
  }

  @override
  String library_part(int number) {
    return '第 $number 部分';
  }

  @override
  String get library_delete_title => '移除文件？';

  @override
  String library_delete_body(String name) {
    return '「$name」將從資料庫中移除，並從這台裝置刪除。';
  }

  @override
  String get library_remove => '移除';

  @override
  String library_added(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '已新增 $count 份文件',
    );
    return '$_temp0';
  }

  @override
  String library_not_added(String names) {
    return '無法新增：$names';
  }

  @override
  String get library_privacy_note =>
      '文件只會在這台裝置上建立索引和儲存。當對話使用資料庫時，相符的段落會傳送給該對話的模型，而該模型可能在伺服器上執行。';

  @override
  String get library_use_in_chat => '使用我的資料庫';

  @override
  String get library_use_in_chat_desc => '在此對話中每則訊息都搜尋你的文件';

  @override
  String get library_chip => '此對話已啟用資料庫';

  @override
  String get library_chip_off => '停止使用資料庫';

  @override
  String get web_search_save_and_test => '儲存並測試';

  @override
  String get web_search_api_key_hint => '貼上你的 API 金鑰';

  @override
  String get web_search_replace_key_hint => '貼上新金鑰以取代已儲存的金鑰';

  @override
  String get web_search_key_saved => 'API 金鑰已儲存';

  @override
  String web_search_get_key(String provider) {
    return '取得 $provider 金鑰';
  }

  @override
  String get web_search_show_key => '顯示金鑰';

  @override
  String get web_search_hide_key => '隱藏金鑰';

  @override
  String get sys_voice_title => 'Device voice';

  @override
  String get sys_voice_default => 'Default';

  @override
  String get sys_voice_default_desc => 'The voice your device chooses';

  @override
  String get sys_voice_quality_premium => 'Premium';

  @override
  String get sys_voice_quality_enhanced => 'Enhanced';

  @override
  String get sys_voice_quality_high => 'High quality';

  @override
  String get sys_voice_needs_internet => 'Needs internet';

  @override
  String get sys_voice_refresh => 'Refresh voices';

  @override
  String get sys_voice_preview => 'Preview voice';

  @override
  String get sys_voice_show_all => 'Show all languages and effects';

  @override
  String get sys_voice_show_less => 'Show fewer';

  @override
  String get sys_voice_empty => 'No voices found on this device';

  @override
  String get sys_voice_hint_title => 'Want a more natural voice?';

  @override
  String get sys_voice_hint_body =>
      'Your device can download free, higher quality voices.';

  @override
  String get sys_voice_get_better => 'Get better voices';

  @override
  String get sys_voice_guide_title => 'Download better voices';

  @override
  String get sys_voice_guide_intro =>
      'Enhanced and Premium voices sound far more natural than the default. They are free to download.';

  @override
  String get sys_voice_guide_step1 =>
      'Open the Settings app and tap Accessibility.';

  @override
  String get sys_voice_guide_step2 => 'Tap Spoken Content, then Voices.';

  @override
  String get sys_voice_guide_step3 => 'Choose your language, then a voice.';

  @override
  String get sys_voice_guide_step4 =>
      'Download an Enhanced or Premium version.';

  @override
  String get sys_voice_guide_step5 => 'Come back here and tap Refresh voices.';

  @override
  String get sys_voice_guide_done => 'Got it';

  @override
  String get tts_now_speaking => 'Now speaking';

  @override
  String get tts_device_default_voice => 'Device default';

  @override
  String get tts_try_your_own_text => 'Try your own text';

  @override
  String get tts_engines_title => 'Voice engines';

  @override
  String get tts_engine_device => 'Device voices';

  @override
  String get tts_badge_recommended => 'Recommended';

  @override
  String get tts_badge_builtin => 'Built-in · no download';

  @override
  String get tts_badge_smallest => 'Smallest';

  @override
  String get tts_engine_built_in => 'Built in';

  @override
  String tts_engine_spec_compact(String sizeMb, int voiceCount) {
    return '$sizeMb MB · $voiceCount voices';
  }

  @override
  String tts_use_engine_now(String engine) {
    return 'Use $engine now';
  }

  @override
  String tts_download_progress(String percent, String received, String total) {
    return '$percent% · $received / $total MB';
  }

  @override
  String tts_delete_engine(String name) {
    return 'Delete $name';
  }

  @override
  String get tts_more_options => 'More options';

  @override
  String tts_preview_voice_tooltip(String name) {
    return 'Preview $name';
  }

  @override
  String get tts_accent_us => '美式英語';

  @override
  String get tts_accent_uk => '英式英語';

  @override
  String setup_mounting_title(String model) {
    return '正在掛載 $model';
  }

  @override
  String get setup_mounting_desc => '正在將模型載入記憶體，首次載入可能需要一點時間。';

  @override
  String setup_mounted_title(String model) {
    return '$model 已就緒';
  }

  @override
  String get setup_mounted_note => '在低階裝置上，剛開始可能會有些卡頓。如果太慢，可以換一個模型，或使用本機伺服器。';

  @override
  String get setup_try_chatting => '試著聊聊';
}
