// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get setup_question => 'Où exécuter votre IA ?';

  @override
  String get setup_phone => 'Sur cet appareil';

  @override
  String get setup_phone_detail =>
      'Téléchargez une fois et discutez hors ligne, sans compte.';

  @override
  String get setup_computer => 'Sur mon ordinateur';

  @override
  String get setup_cloud => 'Chez un fournisseur cloud';

  @override
  String get setup_later => 'Explorer d’abord';

  @override
  String get setup_start => 'Configurer l’IA';

  @override
  String get setup_browse => 'Voir tous les modèles';

  @override
  String get setup_download => 'Télécharger et discuter';

  @override
  String get setup_chat => 'Discuter';

  @override
  String get setup_connect => 'Connecter un serveur';

  @override
  String get setup_highlight_offline_title => 'Privé et hors ligne';

  @override
  String get setup_highlight_offline_desc =>
      'Fonctionne directement sur votre appareil sans compte — même en mode avion.';

  @override
  String get setup_highlight_servers_title =>
      'Ordinateur ou cloud à tout moment';

  @override
  String get setup_highlight_servers_desc =>
      'Connectez Ollama, LM Studio, OpenRouter, Requesty ou tout serveur compatible OpenAI.';

  @override
  String get setup_highlight_multimodal_title => 'Voix, images et documents';

  @override
  String get setup_highlight_multimodal_desc =>
      'Parlez les mains libres avec la voix locale, ou joignez des photos et des PDF dans le chat.';

  @override
  String get setup_highlight_tools_title => 'Personas, mémoire et outils';

  @override
  String get setup_highlight_tools_desc =>
      'Créez des assistants personnalisés, gardez vos préférences et connectez des outils MCP.';

  @override
  String get setup_highlight_background_title => 'Se poursuit en arrière-plan';

  @override
  String get setup_highlight_background_desc =>
      'Vous pouvez changer d’application pendant le téléchargement — la progression reste dans vos notifications.';

  @override
  String get setup_notification_title => 'Gardez le téléchargement actif';

  @override
  String get setup_notification_desc =>
      'LocalMind utilise une notification pour afficher la progression et poursuivre le téléchargement du modèle en arrière-plan si vous changez d’app.';

  @override
  String get app_name => 'LocalMind';

  @override
  String get app_tagline => 'Votre IA. Votre Appareil. Vos Règles.';

  @override
  String get app_version => '1.0.0';

  @override
  String get cancel => 'Annuler';

  @override
  String get confirm => 'Confirmer';

  @override
  String get delete => 'Supprimer';

  @override
  String get save => 'Enregistrer';

  @override
  String get retry => 'Réessayer';

  @override
  String get close => 'Fermer';

  @override
  String get done => 'Terminé';

  @override
  String get continue_action => 'Continuer';

  @override
  String get skip => 'Passer';

  @override
  String get install => 'Installer';

  @override
  String get download => 'Télécharger';

  @override
  String get resume => 'Reprendre';

  @override
  String get pause => 'Pause';

  @override
  String get stop => 'Arrêter';

  @override
  String get edit => 'Modifier';

  @override
  String get preview => 'Aperçu';

  @override
  String get unload => 'Décharger';

  @override
  String get load => 'Charger';

  @override
  String get rename => 'Renommer';

  @override
  String get pin => 'Épingler';

  @override
  String get unpin => 'Désépingler';

  @override
  String get share => 'Partager';

  @override
  String get copy => 'Copier';

  @override
  String get copied => 'Copié !';

  @override
  String get copied_to_clipboard => 'Copié dans le presse-papiers';

  @override
  String get select => 'Select';

  @override
  String get active => 'Active';

  @override
  String get all => 'Tout';

  @override
  String get none => 'Aucun';

  @override
  String get none_selected => 'Nonne selected';

  @override
  String get online => 'Online';

  @override
  String get connected => 'Connected';

  @override
  String get checking => 'Checking';

  @override
  String get offline => 'Offline';

  @override
  String get error => 'Erreur';

  @override
  String get unknown_error => 'Unknown error';

  @override
  String get not_now => 'Nont Nonw';

  @override
  String get enable => 'Enable';

  @override
  String get proceed_anyway => 'Proceed Anyway';

  @override
  String get test_connection => 'Test Connection';

  @override
  String get testing => 'Testing...';

  @override
  String get connection_successful => 'Connection successful!';

  @override
  String get connection_failed => 'Connection failed. Check your settings.';

  @override
  String get connection_failed_unreachable =>
      'Impossible de joindre le serveur. Vérifiez l’adresse et le port, que le serveur accepte les connexions sur votre réseau (et pas uniquement sur localhost), et que l’accès au réseau local est autorisé pour LocalMind.';

  @override
  String get connection_failed_timeout =>
      'Le serveur n’a pas répondu à temps. Vérifiez que l’appareil et le serveur sont sur le même réseau ou VPN.';

  @override
  String get connection_failed_tls =>
      'Échec de la connexion sécurisée. Vérifiez le certificat du serveur ou utilisez http:// s’il n’utilise pas HTTPS.';

  @override
  String connection_failed_unauthorized(int status) {
    return 'Le serveur a refusé la requête (HTTP $status). Vérifiez la clé API.';
  }

  @override
  String get connection_failed_not_found =>
      'Le serveur a répondu, mais les routes API attendues sont introuvables. Vérifiez le type de serveur, le port et le préfixe du chemin.';

  @override
  String connection_failed_status(int status) {
    return 'Le serveur a répondu avec le code HTTP $status.';
  }

  @override
  String get connection_failed_missing_key =>
      'Ce fournisseur nécessite une clé API.';

  @override
  String get connection_warning_lmstudio_native =>
      'Connecté, mais uniquement via les routes /v1 compatibles avec OpenAI. Le chat utilise les routes natives /api/v1 de LM Studio ; vérifiez que votre proxy les transmet.';

  @override
  String get context_length_server_default => 'Valeur par défaut du serveur';

  @override
  String get context_length_use_server_default =>
      'Utiliser la valeur par défaut du serveur';

  @override
  String get save_continue => 'Enregistrer & Continue';

  @override
  String get save_changes => 'Enregistrer Changes';

  @override
  String get finish_setup => 'Finish Setup';

  @override
  String get start_new_chat => 'Start New Chat';

  @override
  String get cannot_undo => 'This action cannot be undone.';

  @override
  String get ram_warning => 'RAM Warning';

  @override
  String get recommended => 'RECOMMENDED';

  @override
  String get may_be_large => 'May be too large for this device';

  @override
  String get calculating => 'Calculating...';

  @override
  String get download_failed => 'Télécharger failed';

  @override
  String get downloaded => 'Downloaded';

  @override
  String get not_downloaded => 'Nont downloaded';

  @override
  String get installed => 'Installed';

  @override
  String get not_installed => 'Nont installed';

  @override
  String get loading => 'Chargement...';

  @override
  String get thinking => 'Thinking';

  @override
  String get processing => 'Processing...';

  @override
  String get initializing => 'Initializing...';

  @override
  String get ready => 'Ready';

  @override
  String get preparing_app => 'Preparing app...';

  @override
  String get initializing_services => 'Initializing services...';

  @override
  String get configuring_server => 'Configuring server...';

  @override
  String get startup_failed => 'Startup failed';

  @override
  String get something_went_wrong => 'Something went wrong';

  @override
  String get delete_model_title => 'Supprimer le modèle';

  @override
  String delete_model_body(String name) {
    return 'Voulez-vous vraiment supprimer $name ?';
  }

  @override
  String delete_model_body_with_size(String name, String size) {
    return 'Voulez-vous vraiment supprimer $name ? Cela libérera environ $size d\'espace.\n\nVous pourrez retélécharger ce modèle plus tard si nécessaire.';
  }

  @override
  String get delete_voice_title => 'Supprimer la voix';

  @override
  String delete_voice_body(String name, String size) {
    return 'Voulez-vous vraiment supprimer $name ? Cela libérera environ $size d\'espace.\n\nVous pourrez retélécharger cette voix plus tard si nécessaire.';
  }

  @override
  String get delete_server_title => 'Supprimer le serveur';

  @override
  String delete_server_body(String name) {
    return 'Voulez-vous vraiment supprimer « $name » ? Cette action est irréversible.';
  }

  @override
  String get delete_conversation_title => 'Supprimer la conversation';

  @override
  String delete_conversation_body(String title) {
    return 'Voulez-vous vraiment supprimer « $title » ? Cette action est irréversible.';
  }

  @override
  String get delete_message_title => 'Supprimer message?';

  @override
  String delete_persona_title(String name) {
    return 'Supprimer « $name » ?';
  }

  @override
  String get delete_persona_body =>
      'Voulez-vous vraiment supprimer ce persona ? Cette action ne peut pas être annulée.';

  @override
  String get delete_builtin_persona_body =>
      'This is a built-in persona. You can restore it later from Paramètres.';

  @override
  String get restore_builtin_personas => 'Restauration default personas';

  @override
  String get restore_builtin_personas_desc =>
      'Re-add any built-in personas you\'ve deleted';

  @override
  String get restore_builtin_personas_success => 'Default personas restored';

  @override
  String get clear_personas => 'Clear personas';

  @override
  String get enable_image_compression => 'Compress images before sending';

  @override
  String get enable_image_compression_desc =>
      'Resize and compress attached images so uploads stay within server limits';

  @override
  String get image_compression_level => 'Compression aggressiveness';

  @override
  String get image_compression_level_desc =>
      'Higher aggressiveness produces smaller uploads at lower quality';

  @override
  String get image_compression_level_low => 'Low';

  @override
  String get image_compression_level_medium => 'Medium';

  @override
  String get image_compression_level_high => 'High';

  @override
  String get sort_models_tooltip => 'Sort models';

  @override
  String get sort_by_favorites => 'Favorites first';

  @override
  String get sort_by_name => 'Name (A-Z)';

  @override
  String get sort_by_size_smallest => 'Size (smallest first)';

  @override
  String get sort_by_size_largest => 'Size (largest first)';

  @override
  String get sort_by_context_length => 'Context length';

  @override
  String bulk_ai_rename_progress(int done, int total) {
    return 'Renommage $done/$total...';
  }

  @override
  String selected_count(int count) {
    return '$count sélectionné(s)';
  }

  @override
  String get ai_rename_tooltip => 'Rename selected with AI';

  @override
  String get new_chat_in_folder_tooltip => 'New chat in this folder';

  @override
  String total_tokens_count(int count) {
    return '$count jetons';
  }

  @override
  String get smart_replies_use_persona => 'Use persona in smart replies';

  @override
  String get smart_replies_use_persona_desc =>
      'Suggested replies match the tone of the active persona instead of a generic assistant';

  @override
  String get keep_persona_on_new_chat => 'Keep persona on new chat';

  @override
  String get keep_persona_on_new_chat_desc =>
      'Don\'t clear the selected persona(s) after starting a new chat';

  @override
  String get role_swap_button_enabled => 'Show role-swap button';

  @override
  String get role_swap_button_enabled_desc =>
      'Show a button in the chat input to send your message as the assistant instead of the user, without generating a response';

  @override
  String get processing_prompt_label => 'Traitement du prompt…';

  @override
  String get processing_image_label => 'Traitement de l’image…';

  @override
  String get generating_label => 'Génération…';

  @override
  String get prompts_processed_label => 'Prompts traités';

  @override
  String get prompt_processing_indicator_enabled =>
      'Afficher l’indicateur de traitement du prompt';

  @override
  String get prompt_processing_indicator_enabled_desc =>
      'Afficher la progression du traitement du prompt en temps réel et le nombre de prompts traités pour chaque chat au-dessus du champ de saisie.';

  @override
  String get always_show_context_usage => 'Always show context usage';

  @override
  String get always_show_context_usage_desc =>
      'Show how much of the model\'s context a chat has used from the first message. When off, the ring appears once half the context is used.';

  @override
  String get send_as_user_tooltip => 'Send as user';

  @override
  String get send_as_assistant_tooltip => 'Send as assistant (no response)';

  @override
  String get insert_without_generating_tooltip => 'Insert without generating';

  @override
  String get token_usage_title => 'Token Usage';

  @override
  String get total_tokens_label => 'Tokens used';

  @override
  String get usage_percent_label => 'Context used';

  @override
  String get export_choice_title => 'Export';

  @override
  String get export_choice_body => 'How would you like to export this?';

  @override
  String get copy_to_clipboard => 'Copy to Clipboard';

  @override
  String bulk_export_conversations_success(int count) {
    return '$count conversations exportées';
  }

  @override
  String get bulk_ai_rename_confirm_title => 'Rename with AI?';

  @override
  String bulk_ai_rename_confirm_body(int count) {
    return 'This will ask the AI to generate a new title for each of the $count selected conversations, replacing their current titles. This can take a while and cannot be undone.';
  }

  @override
  String get sort_by_modified_date => 'Last modified';

  @override
  String get sort_by_created_date => 'Date created';

  @override
  String get sort_title => 'Sort';

  @override
  String get clear_conversation_title => 'Clear conversation?';

  @override
  String get clear_conversation_body =>
      'This will delete all messages in this conversation.';

  @override
  String get clear => 'Effacer';

  @override
  String label_completed(String label) {
    return '$label completed';
  }

  @override
  String error_with_message(String error) {
    return 'Error: $error';
  }

  @override
  String preview_failed(String error) {
    return 'Preview failed: $error';
  }

  @override
  String loading_model(String modelId) {
    return 'Loading $modelId...';
  }

  @override
  String model_loaded(String modelId, String backend) {
    return 'Modèle loaded: $modelId ($backend)';
  }

  @override
  String get no_model_loaded =>
      'Aucun model loaded. Tap \"Manage On-Device Models\" to download and load a model.';

  @override
  String loading_model_error(String error) {
    return 'Error: $error';
  }

  @override
  String get delete_conversation => 'Supprimer conversation?';

  @override
  String get nav_history => 'History';

  @override
  String get nav_servers => 'Servers';

  @override
  String get nav_local_models => 'Local Models';

  @override
  String get nav_tts => 'Text To Speech';

  @override
  String get nav_personas => 'Personas';

  @override
  String get nav_settings => 'Paramètres';

  @override
  String get nav_new_chat => 'New Chat';

  @override
  String get search_hint => 'Search conversations...';

  @override
  String get no_server_selected => 'Aucun server selected';

  @override
  String get switch_server => 'Switch Server';

  @override
  String get switch_server_subtitle => 'Choisir a server to connect to';

  @override
  String get manage_servers => 'Manage Servers';

  @override
  String get open_source => 'Open Source';

  @override
  String get open_source_desc =>
      'LocalMind is open source. Follow our progress or contribute on GitHub.';

  @override
  String get star_on_github => 'Star on GitHub';

  @override
  String get add_more => 'Ajouter more';

  @override
  String get on_github => 'on GitHub';

  @override
  String get could_not_open_github =>
      'Impossible d\'ouvrir GitHub. Veuillez réessayer plus tard.';

  @override
  String get settings_title => 'Paramètres';

  @override
  String get settings_appearance => 'Appearance';

  @override
  String get settings_language => 'Langue';

  @override
  String get language_system_default => 'Par défaut du système';

  @override
  String get settings_tts => 'Text-to-Speech';

  @override
  String get settings_android_assistant => 'Assistant Android';

  @override
  String get assistant_default_title => 'Assistant vocal par défaut';

  @override
  String get assistant_default_description =>
      'Définissez Localmind comme assistant vocal par défaut de votre système Android.';

  @override
  String get assistant_status_active =>
      'Localmind est défini comme votre assistant par défaut';

  @override
  String get assistant_status_available =>
      'Localmind peut être défini comme votre assistant par défaut';

  @override
  String get assistant_status_manual =>
      'Ouvrez les paramètres système et sélectionnez Localmind manuellement';

  @override
  String get assistant_status_unsupported =>
      'L\'assistant par défaut est disponible uniquement à partir d\'Android 7.0+';

  @override
  String get assistant_status_checking =>
      'Vérification du statut de l\'assistant…';

  @override
  String get assistant_set_default => 'Définir l\'assistant par défaut';

  @override
  String get assistant_open_settings => 'Ouvrir les paramètres de l\'assistant';

  @override
  String assistant_error(Object error) {
    return 'Erreur : $error';
  }

  @override
  String get settings_behavior => 'Behavior';

  @override
  String get settings_on_device => 'On-Device Inference';

  @override
  String get settings_default_server => 'Default Server';

  @override
  String get settings_default_persona => 'Default Persona';

  @override
  String get settings_default_model => 'Modèle par défaut';

  @override
  String get settings_default_model_desc =>
      'Sélectionné automatiquement lorsque vous démarrez un nouveau chat.';

  @override
  String get settings_privacy => 'Privacy';

  @override
  String get settings_data_management => 'Data Management';

  @override
  String get settings_about => 'À propos';

  @override
  String get theme => 'Thème';

  @override
  String get theme_system => 'System';

  @override
  String get theme_light => 'Light';

  @override
  String get theme_dark => 'Dark';

  @override
  String get theme_claude => 'Claude';

  @override
  String get font_size => 'Font Size';

  @override
  String get font_size_desc => 'Adjust text size in chat.';

  @override
  String get font_preview => 'The quick brown fox jumps over the lazy dog.';

  @override
  String get code_theme_dark => 'Code Thème (Dark)';

  @override
  String get code_theme_light => 'Code Thème (Light)';

  @override
  String get code_theme_desc =>
      'Choisir syntax highlighting theme for code blocks.';

  @override
  String get tts_engine => 'TTS Engine';

  @override
  String get tts_engine_system => 'System TTS';

  @override
  String get tts_engine_kitten => 'Kitten TTS';

  @override
  String get voice => 'Voice';

  @override
  String get voice_female => 'Female';

  @override
  String get voice_male => 'Male';

  @override
  String get voice_other => 'Other';

  @override
  String get tts_speed => 'TTS Speed';

  @override
  String get tts_speed_desc => 'Adjust the playback rate.';

  @override
  String get manage_tts_models => 'Manage TTS Models';

  @override
  String get manage_on_device_models => 'Manage On-Device Models';

  @override
  String get enable_smart_reply => 'Smart Replies';

  @override
  String get ai_user_response_enabled => 'AI user message (hold send)';

  @override
  String get ai_user_response_enabled_desc =>
      'Hold the send button for 3 seconds to have the AI write and send your next message';

  @override
  String get ai_user_response_tooltip => 'Generate user message with AI';

  @override
  String get streaming_responses => 'Streaming Responses';

  @override
  String get auto_generate_titles => 'Auto-generate Titles';

  @override
  String get send_on_enter => 'Send on Enter';

  @override
  String get show_system_messages => 'Send Default Prompt système';

  @override
  String get show_system_messages_desc =>
      'When no persona is selected, send a default assistant system prompt with each request';

  @override
  String get show_system_messages_in_chat => 'Show System Messages in Chat';

  @override
  String get show_system_messages_in_chat_desc =>
      'Display system messages (e.g. from an imported backup) as visible bubbles in the conversation';

  @override
  String get auto_collapse_thinking => 'Réduire automatiquement la réflexion';

  @override
  String get auto_collapse_thinking_desc =>
      'Réduit automatiquement le raisonnement à la fin de la génération lorsqu\'une réponse principale est présente';

  @override
  String get auto_collapse_tool_calls => 'Collapse Tool Calls';

  @override
  String get auto_collapse_tool_calls_desc =>
      'Show the tool calls of a reply as a short list of steps. Tap a step to see its details.';

  @override
  String get haptic_feedback => 'Haptic Feedback';

  @override
  String get enable_mcp => 'Enable MCP';

  @override
  String get new_chat_mcp_default => 'New Chat MCP Default';

  @override
  String get mcp_tool_round_limit => 'Tool call limit per reply';

  @override
  String mcp_tool_round_limit_desc(int max) {
    return 'How many rounds of tool calls a model can make in one reply, up to $max. After the last round it has to answer.';
  }

  @override
  String get show_data_indicator => 'Show Data Indicator';

  @override
  String get privacy_info => '\"LocalMind never sees your data\"';

  @override
  String get delete_all_conversations => 'Supprimer All Conversations';

  @override
  String get reset_settings_defaults => 'Reset Paramètres to Defaults';

  @override
  String get chat_title => 'LocalMind';

  @override
  String get chat_parameters_tooltip => 'Paramètres du chat';

  @override
  String get change_persona => 'Changer de persona';

  @override
  String get set_persona => 'Définir un persona';

  @override
  String get remove_persona => 'Retirer Persona';

  @override
  String get clear_conversation => 'Effacer la conversation';

  @override
  String get connection_error => 'Connection error. Check your server.';

  @override
  String get disconnected => 'Disconnected from server.';

  @override
  String get configure => 'Configure';

  @override
  String get select_model => 'Sélectionner Model';

  @override
  String get select_persona => 'Sélectionner Persona';

  @override
  String get manage_personas => 'Manage personas';

  @override
  String get personas_combine_hint =>
      'Sélectionner multiple personas in chat to stack their system prompts.';

  @override
  String get start_conversation => 'Start a conversation';

  @override
  String get recent_chats => 'Recent chats';

  @override
  String get see_all => 'See all';

  @override
  String get quick_write => 'Help me write a function';

  @override
  String get quick_explain => 'Explain this code';

  @override
  String get quick_debug => 'Debug this for me';

  @override
  String get quick_async => 'How do I use async/await?';

  @override
  String get history_missing_title => 'History Missing';

  @override
  String get history_missing_desc =>
      'Either the messages in this chat were deleted or the history record is corrupted.';

  @override
  String get technical_details => 'Technical Details';

  @override
  String get last_error => 'Last Error:';

  @override
  String get copy_info => 'Copy Info';

  @override
  String get conversation_id => 'Conversation ID';

  @override
  String get created_at => 'Created At';

  @override
  String get expected_messages => 'Expected Messages';

  @override
  String get debug_dialog_desc =>
      'Diagnostic information to help identify synchronization issues.';

  @override
  String get chat_input_hint => 'Ask anything';

  @override
  String get send_message_tooltip => 'Send message';

  @override
  String get stop_generation_tooltip => 'Stop generation';

  @override
  String get attach_images_tooltip => 'Attach images or text';

  @override
  String get start_listening_tooltip => 'Start listening';

  @override
  String get stop_listening_tooltip => 'Stop listening';

  @override
  String tool_label(String toolCallId) {
    return 'Tool: $toolCallId';
  }

  @override
  String get tool_unknown => 'Tool: Unknown';

  @override
  String get message_options => 'Message options';

  @override
  String get copy_markdown => 'Copier en Markdown';

  @override
  String get copied_markdown => 'Copied as Markdown';

  @override
  String get read_aloud => 'Lire à voix haute';

  @override
  String get stop_reading => 'Stop Reading';

  @override
  String get more => 'More';

  @override
  String character_count(int length) {
    return '$length characters';
  }

  @override
  String get edit_message => 'Modifier message';

  @override
  String get edit_message_desc =>
      'Saving will remove the assistant response below and regenerate.';

  @override
  String get save_regenerate => 'Enregistrer & regenerate';

  @override
  String get chat_settings_title => 'Chat Paramètres';

  @override
  String get reset_defaults => 'Reset Defaults';

  @override
  String get parameters_tab => 'Parameters';

  @override
  String get mcp_tab => 'MCP';

  @override
  String get temperature => 'Température';

  @override
  String get temperature_desc =>
      'Controls randomness: Higher = Creative, Lower = Focused';

  @override
  String get top_p => 'Top P';

  @override
  String get top_p_desc => 'Nucleus sampling threshold';

  @override
  String get max_tokens => 'Max Tokens';

  @override
  String get max_tokens_desc => 'Response limit';

  @override
  String get context_length => 'Context Length';

  @override
  String get context_length_desc => 'History window';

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
  String get mcp_disabled_warning =>
      'MCP is disabled globally. Enable it in Paramètres to use these features.';

  @override
  String get mcp_enable_chat => 'Enable MCP for this chat';

  @override
  String mcp_connection_failed(String error) {
    return 'Connexion impossible : $error';
  }

  @override
  String get mcp_tools_unsupported_runtime =>
      'L’environnement d’exécution de ce modèle ne permet pas encore d’appeler des outils. Passez à un modèle Gemma (LiteRT) ou à un modèle sur serveur pour utiliser les outils MCP.';

  @override
  String get auto_execute_tools => 'Auto-execute tools';

  @override
  String get beta_label => 'Beta';

  @override
  String get experimental_label => 'Experimental';

  @override
  String get add_ephemeral_mcp => 'Ajouter Ephemeral MCP Server';

  @override
  String get mcp_label_placeholder => 'Label';

  @override
  String get mcp_url_placeholder => 'URL (https://...)';

  @override
  String get active_integrations => 'Active Integrations';

  @override
  String get import_mcp_json => 'Importer JSON';

  @override
  String get import_mcp_json_dialog_title =>
      'Importer la configuration MCP (JSON)';

  @override
  String get import_mcp_json_instructions =>
      'Copiez votre JSON mcpServers directement depuis LM Studio (mcp.json) ou collez un tableau de plugins ci-dessous :';

  @override
  String get import_mcp_json_placeholder =>
      'Collez le JSON mcpServers ou la liste de plugins ici...';

  @override
  String mcp_import_success(int count) {
    return '$count intégration(s) importée(s) avec succès';
  }

  @override
  String get mcp_import_failed =>
      'Aucune intégration MCP valide trouvée dans le JSON';

  @override
  String get enable_notifications => 'Enable Nontifications';

  @override
  String get enable_notifications_desc =>
      'Get notified when models finish downloading.';

  @override
  String get chat_history_title => 'Chat History';

  @override
  String get conversation_just_now => 'Just now';

  @override
  String conversation_minutes_ago(int minutes) {
    return '${minutes}m ago';
  }

  @override
  String conversation_hours_ago(int hours) {
    return '${hours}h ago';
  }

  @override
  String get conversation_yesterday => 'Ouiterday';

  @override
  String conversation_days_ago(int days) {
    return '${days}d ago';
  }

  @override
  String conversation_date(int month, int day, int year) {
    return '$month/$day/$year';
  }

  @override
  String get options_tooltip => 'Options';

  @override
  String get no_results_found => 'Aucun results found';

  @override
  String get no_conversations_yet => 'Aucun conversations yet';

  @override
  String get try_different_search => 'Try a different search term';

  @override
  String get start_new_conversation => 'Start a new conversation';

  @override
  String get rename_conversation => 'Renommer la conversation';

  @override
  String get enter_new_title => 'Enter new title';

  @override
  String get pinned_section => 'PINNED';

  @override
  String get today_section => 'TODAY';

  @override
  String get yesterday_section => 'YESTERDAY';

  @override
  String get previous_7_days => 'PREVIOUS 7 DAYS';

  @override
  String get previous_30_days => 'PREVIOUS 30 DAYS';

  @override
  String get older_section => 'OLDER';

  @override
  String get onboarding_choose_language => 'Découvrez les langues de LocalMind';

  @override
  String get onboarding_choose_language_desc =>
      'Sélectionner your preferred language. You can change this anytime in settings.';

  @override
  String get onboarding_localmind => 'LocalMind';

  @override
  String get onboarding_connect_server => 'Connect Your\nServer';

  @override
  String get onboarding_connect_desc =>
      'Connect to LM Studio, Ollama,\nOllama Cloud, or OpenRouter to\nstart your private AI experience.';

  @override
  String get openai_compatible_api => 'OpenAI-compatible API';

  @override
  String get https_requires_ssl => 'HTTPS requires SSL';

  @override
  String get most_local_setups_use_http => 'Most local setups use http://';

  @override
  String get onboarding_welcome => 'Welcome to LocalMind';

  @override
  String get server_type_on_device => 'On-Device';

  @override
  String get server_type_lm_studio => 'LM Studio';

  @override
  String get server_type_ollama => 'Ollama';

  @override
  String get server_type_ollama_cloud => 'Ollama Cloud';

  @override
  String get server_type_ollama_cloud_sub => 'CLOUD MANAGED';

  @override
  String get server_type_ollama_cloud_display => 'Ollama Cloud';

  @override
  String get server_address_ollama_cloud => 'ollama.com';

  @override
  String get ollama_cloud_disclosure =>
      'By connecting Ollama Cloud, your chat messages and inputs are sent to Ollama\'s managed servers for inference. LocalMind does not track or store your conversations. You can revoke this key any time at ollama.com/settings/keys.';

  @override
  String get api_key_required_ollama_cloud =>
      'API Key required for Ollama Cloud';

  @override
  String get api_key_hint_ollama_cloud => 'Paste your Ollama Cloud API key';

  @override
  String get add_server_ollama_cloud_subtitle =>
      'Connect to Ollama Cloud with an API key from ollama.com/settings/keys to access managed cloud models.';

  @override
  String get add_server_openrouter_subtitle =>
      'Connect through OpenRouter with a valid API key and keep this profile ready for model routing.';

  @override
  String get add_server_requesty_subtitle =>
      'Connect through Requesty with a valid API key and keep this profile ready for model routing.';

  @override
  String get add_server_standard_compute_subtitle =>
      'Connect through Standard Compute with a valid API key and keep this profile ready for model routing.';

  @override
  String get add_server_quicksilver_pro_subtitle =>
      'Connect through QuickSilver Pro with a valid API key and keep this profile ready for model routing.';

  @override
  String get add_server_endpoint_subtitle =>
      'Configure a local or self-hosted endpoint, then verify the connection before saving.';

  @override
  String get server_type_openrouter => 'OpenRouter';

  @override
  String get server_type_requesty => 'Requesty';

  @override
  String get server_type_standard_compute => 'Standard Compute';

  @override
  String get server_type_quicksilver_pro => 'QuickSilver Pro';

  @override
  String get server_type_openrouter_sub => 'UNIFIED CLOUD';

  @override
  String get server_type_requesty_sub => 'UNIFIED CLOUD';

  @override
  String get server_type_standard_compute_sub => 'UNIFIED CLOUD';

  @override
  String get server_type_quicksilver_pro_sub => 'UNIFIED CLOUD';

  @override
  String get ready_continue => 'READY TO CONTINUE';

  @override
  String get waiting_selection => 'WAITING FOR SELECTION';

  @override
  String get setup_connection => 'Setup Connection';

  @override
  String setup_connection_desc(String server) {
    return 'Configure your $server server to start chatting.';
  }

  @override
  String get server_name => 'Serveur Name';

  @override
  String get name_required => 'Name required';

  @override
  String get name_max_50 => 'Max 50 characters';

  @override
  String get host_label => 'Host / IP Address';

  @override
  String get host_required => 'Host required';

  @override
  String get port_label => 'Port';

  @override
  String get port_required => 'Port required';

  @override
  String get port_invalid => 'Must be a number';

  @override
  String get port_range => 'Enter a valid port (1-65535)';

  @override
  String get api_key_required => 'API Key *';

  @override
  String get api_key_optional => 'API Key (Optional)';

  @override
  String get api_key_required_openrouter => 'API Key required for OpenRouter';

  @override
  String get api_key_required_requesty => 'API Key required for Requesty';

  @override
  String get api_key_required_standard_compute =>
      'API Key required for Standard Compute';

  @override
  String get api_key_required_quicksilver_pro =>
      'API Key required for QuickSilver Pro';

  @override
  String get api_key_format => 'OpenRouter API keys start with sk-';

  @override
  String get my_server_hint => 'My Server';

  @override
  String get name_length_validation => 'Name must be 50 characters or less';

  @override
  String get host_valid => 'Enter a valid hostname or IP address';

  @override
  String get api_key_hint_openrouter => 'sk-...';

  @override
  String get api_key_hint_requesty => 'rqsty-...';

  @override
  String get api_key_hint_standard_compute => 'sk_live_...';

  @override
  String get api_key_hint_quicksilver_pro => 'sk-...';

  @override
  String get api_key_hint_generic => 'For authenticated servers';

  @override
  String get update_server => 'Update Server';

  @override
  String get save_server => 'Enregistrer Server';

  @override
  String get server_updated => 'Serveur updated';

  @override
  String get server_added => 'Serveur added';

  @override
  String get download_model_title => 'Télécharger a Model';

  @override
  String get download_model_desc =>
      'Choisir a model to download.\nIt will run locally on your device.';

  @override
  String get no_model_downloaded_title => 'Aucun modèle téléchargé';

  @override
  String get no_model_downloaded_desc =>
      'Pour utiliser l’IA sur l’appareil, vous devez télécharger ou sélectionner au moins un modèle. Vous pouvez en choisir un maintenant, ou ignorer cette étape et en télécharger un plus tard dans les paramètres.';

  @override
  String get choose_a_model => 'Choisir un modèle';

  @override
  String get skip_for_now => 'Ignorer pour l’instant';

  @override
  String get download_in_progress_title => 'Téléchargement en cours';

  @override
  String get download_in_progress_desc =>
      'Un modèle est en cours de téléchargement. Vous pouvez attendre la fin ou continuer en arrière-plan.';

  @override
  String get wait_for_download => 'Attendre';

  @override
  String get continue_anyway => 'Continuer quand même';

  @override
  String get download_model_required_hint =>
      'Au moins un modèle téléchargé est nécessaire pour discuter avec un modèle sur l’appareil.';

  @override
  String get on_device_android_only =>
      'On-device inference is currently available on Android only.';

  @override
  String get total_ram => 'Total RAM';

  @override
  String get available => 'Available';

  @override
  String ram_min_required(String fileSize) {
    return '$fileSize GB RAM min';
  }

  @override
  String download_progress(String percent, String speed) {
    return '$percent% • $speed';
  }

  @override
  String eta_label(String eta) {
    return 'ETA: $eta';
  }

  @override
  String paused_progress(String percent) {
    return 'Paused - $percent%';
  }

  @override
  String ram_warning_body_download(String ram, String totalMemory) {
    return 'This model requires at least $ram GB RAM, but your device has $totalMemory. It may not run correctly or could cause the app to crash.';
  }

  @override
  String ram_warning_body_load(String availableRAM, String ram) {
    return 'Your device has $availableRAM available RAM, but this model recommends at least $ram GB. Loading it might fail or cause instability.';
  }

  @override
  String get choose_theme => 'Choisir Thème';

  @override
  String get choose_theme_desc =>
      'Personalize the app appearance. You can always change this later in settings.';

  @override
  String get theme_card_system => 'System';

  @override
  String get theme_card_system_sub => 'Matches your device settings';

  @override
  String get theme_card_light => 'Light';

  @override
  String get theme_card_light_sub => 'Clean and bright';

  @override
  String get theme_card_dark => 'Dark';

  @override
  String get theme_card_dark_sub => 'Easy on the eyes';

  @override
  String get theme_card_claude => 'Claude';

  @override
  String get theme_card_claude_sub => 'A warm, peach-tinted theme';

  @override
  String get stay_updated => 'Stay Updated';

  @override
  String get stay_updated_desc =>
      'Get notified when your AI models finish downloading or when long-running tasks complete.';

  @override
  String get notification_benefit_downloads => 'Modèle download progress';

  @override
  String get notification_benefit_completions => 'Generation completions';

  @override
  String get notification_benefit_background => 'Background tasks status';

  @override
  String get allow_notifications => 'Allow Nontifications';

  @override
  String get servers_title => 'Servers';

  @override
  String get no_servers_yet => 'Aucun Servers Yet';

  @override
  String get no_servers_desc =>
      'Ajouter your first server to start chatting with AI models.';

  @override
  String get add_server => 'Ajouter Server';

  @override
  String switched_to_server(String name) {
    return 'Switched to $name';
  }

  @override
  String get edit_server => 'Modifier Server';

  @override
  String get add_server_title => 'Ajouter Server';

  @override
  String get server_type_label => 'Serveur Type';

  @override
  String get server_icon_label => 'Serveur Icon';

  @override
  String get default_icon => 'Default icon';

  @override
  String get server_type_lm_studio_display => 'LM Studio';

  @override
  String get server_type_openai_display => 'OpenAI Compatible';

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
  String get server_type_on_device_display => 'On-Device';

  @override
  String get server_address_openrouter => 'openrouter.ai';

  @override
  String get server_address_requesty => 'router.requesty.ai';

  @override
  String get server_address_standard_compute => 'api.stdcmpt.com';

  @override
  String get server_address_quicksilver_pro => 'api.quicksilverpro.io';

  @override
  String get server_address_on_device => 'Local inference';

  @override
  String server_address_format(String host, String port) {
    return '$host:$port';
  }

  @override
  String get default_badge => 'Default';

  @override
  String get set_as_default => 'Set as Default';

  @override
  String get select_icon => 'Sélectionner Icon';

  @override
  String get select_icon_desc => 'Choisir an icon for your server';

  @override
  String get search_icons_hint => 'Search icons...';

  @override
  String get server_icon_stack => 'Serveur Stack';

  @override
  String get server_icon_stack2 => 'Serveur Stack 02';

  @override
  String get server_icon_stack3 => 'Serveur Stack 03';

  @override
  String get server_icon_cloud => 'Cloud';

  @override
  String get server_icon_cloud_server => 'Cloud Server';

  @override
  String get server_icon_mcp => 'MCP Server';

  @override
  String get server_icon_database => 'Database';

  @override
  String get server_icon_database1 => 'Database 01';

  @override
  String get server_icon_database2 => 'Database 02';

  @override
  String get server_icon_cpu => 'CPU';

  @override
  String get server_icon_chip => 'Chip';

  @override
  String get server_icon_chip2 => 'Chip 02';

  @override
  String get server_icon_computer => 'Computer';

  @override
  String get server_icon_laptop => 'Laptop';

  @override
  String get server_icon_terminal => 'Computer Terminal';

  @override
  String get server_icon_code => 'Code';

  @override
  String get server_icon_ai_brain => 'AI Brain';

  @override
  String get server_icon_ai_brain2 => 'AI Brain 02';

  @override
  String get server_icon_ai_cloud => 'AI Cloud';

  @override
  String get server_icon_ai_network => 'AI Network';

  @override
  String get server_icon_ai_chat => 'AI Chat';

  @override
  String get server_icon_cellular => 'Cellular Network';

  @override
  String get server_icon_plug1 => 'Plug 01';

  @override
  String get server_icon_plug2 => 'Plug 02';

  @override
  String get server_icon_bot => 'Bot';

  @override
  String get server_icon_bot2 => 'Bot 02';

  @override
  String get server_icon_robotic => 'Robotic';

  @override
  String get server_icon_rocket => 'Rocket';

  @override
  String get server_icon_star => 'Star';

  @override
  String get server_icon_settings1 => 'Paramètres 01';

  @override
  String get server_icon_settings2 => 'Paramètres 02';

  @override
  String get server_icon_home1 => 'Home 01';

  @override
  String get server_icon_home2 => 'Home 02';

  @override
  String get server_icon_folder1 => 'Folder 01';

  @override
  String get server_icon_folder2 => 'Folder 02';

  @override
  String get server_icon_file1 => 'File 01';

  @override
  String get server_icon_lock => 'Lock';

  @override
  String get server_icon_key => 'Key 01';

  @override
  String get server_icon_link => 'Link 01';

  @override
  String get server_icon_globe => 'Globe';

  @override
  String get server_icon_api => 'API';

  @override
  String get server_icon_arrow_right => 'Arrow Right 01';

  @override
  String get server_icon_check => 'Check Circle';

  @override
  String get server_icon_alert => 'Alert Circle';

  @override
  String get server_icon_info => 'Info Circle';

  @override
  String get server_icon_zap => 'Zap';

  @override
  String get server_icon_cloud_upload => 'Cloud Upload';

  @override
  String get server_icon_cloud_download => 'Cloud Download';

  @override
  String get server_icon_refresh => 'Refresh';

  @override
  String get server_icon_hard_drive => 'Hard Drive';

  @override
  String get server_icon_drive => 'Drive';

  @override
  String get personas_title => 'Personas';

  @override
  String get persona_category_general => 'General';

  @override
  String get persona_category_coding => 'Coding';

  @override
  String get persona_category_education => 'Education';

  @override
  String get persona_category_creative => 'Creative';

  @override
  String get persona_builtin_section => 'BUILT-IN';

  @override
  String get persona_my_section => 'MY PERSONAS';

  @override
  String get clone_edit => 'Clone & Edit';

  @override
  String get builtin_badge => 'Built-in';

  @override
  String get no_personas_found => 'Aucun personas found';

  @override
  String get no_personas_desc =>
      'Créer your first persona to customize AI behavior.';

  @override
  String get edit_persona => 'Modifier Persona';

  @override
  String get create_persona => 'Créer Persona';

  @override
  String get create_persona_button => 'Create';

  @override
  String get emoji_label => 'Emoji';

  @override
  String get name_label => 'Name';

  @override
  String get my_persona_hint => 'My Persona';

  @override
  String get category_label => 'Category';

  @override
  String get description_optional => 'Description (optional)';

  @override
  String get description_hint => 'What this persona does...';

  @override
  String get system_prompt => 'Prompt système';

  @override
  String character_count_max(int currentLen) {
    return '$currentLen/4000';
  }

  @override
  String get no_prompt_placeholder => 'Aucun prompt yet...';

  @override
  String get prompt_hint => 'You are a helpful assistant...';

  @override
  String get prompt_required => 'System prompt is required';

  @override
  String get prompt_max_chars => 'Max 4000 characters';

  @override
  String prompt_length_warning(int count) {
    return 'Les prompts longs ($count caractères) utilisent davantage la fenêtre de contexte du modèle et peuvent ralentir les réponses ou provoquer des erreurs sur les petits modèles.';
  }

  @override
  String get advanced_settings => 'Advanced Paramètres';

  @override
  String get temperature_label => 'Température (0.0-2.0)';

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
  String get persona_updated => 'Persona updated';

  @override
  String get persona_created => 'Persona created';

  @override
  String get tts_models_title => 'Text To Speech Models';

  @override
  String get always_available => 'Always available';

  @override
  String get tts_system_desc =>
      'Uses your device\'s built-in text-to-speech engine.\nAucun downloads required. Voice selection uses your device\'s system settings.';

  @override
  String get downloading_status => 'Downloading...';

  @override
  String tts_kitten_desc(String size) {
    return 'Lightning-fast neural TTS with 8 expressive voices.\nRequires $size download.';
  }

  @override
  String tts_piper_desc(String size) {
    return 'Fast offline Piper voices with 2 expressive voices.\nRequires $size download per voice.';
  }

  @override
  String tts_kokoro_desc(String size) {
    return 'Most natural offline voices with 11 English voices.\nRequires $size download.';
  }

  @override
  String engine_spec(String sizeMb, String ramMb, int voiceCount) {
    return '$sizeMb MB · $ramMb MB RAM · $voiceCount voices';
  }

  @override
  String get on_device_models_title => 'On-Device Models';

  @override
  String get settings_huggingface_token => 'Hugging Face Token (Optional)';

  @override
  String get settings_huggingface_token_desc =>
      'Required only for gated models (e.g. Gemma). Get a token at huggingface.co/settings/tokens.';

  @override
  String get settings_huggingface_token_set => 'Token saved';

  @override
  String get settings_huggingface_token_cleared => 'Token cleared';

  @override
  String get model_requires_huggingface_token =>
      'Requires a Hugging Face token';

  @override
  String get model_missing_huggingface_token =>
      'This model is gated on Hugging Face. Ajouter a token in Paramètres → On-Device Inference to download it.';

  @override
  String get set_huggingface_token => 'Set token';

  @override
  String get clear_huggingface_token => 'Clear';

  @override
  String get edit_huggingface_token_dialog_title => 'Hugging Face Access Token';

  @override
  String get huggingface_token_dialog_hint => 'hf_…';

  @override
  String get server_type_ollama_desc =>
      'Local AI engine. Aucun API key required.';

  @override
  String get server_type_on_device_desc =>
      'Runs on your phone. Some models need a Hugging Face token.';

  @override
  String get server_type_lm_studio_desc =>
      'Local API server. Aucun API key required.';

  @override
  String get available_models => 'Available Models';

  @override
  String get device_memory => 'Device Memory';

  @override
  String get ram_usage => 'RAM Usage';

  @override
  String get memory_healthy => 'Healthy';

  @override
  String get memory_critical => 'Critical';

  @override
  String get memory_low => 'Low';

  @override
  String ram_used(String percent) {
    return '$percent% used';
  }

  @override
  String get available_ram => 'Available RAM';

  @override
  String get total_capacity => 'Total Capacity';

  @override
  String get loaded_status => 'Loaded';

  @override
  String get inference_backend => 'Inference Backend';

  @override
  String get backend_ios_notice => 'Only CPU backend is available on iOS.';

  @override
  String get backend_cpu_desc => 'Works on all devices. Most compatible.';

  @override
  String get backend_gpu_desc =>
      'OpenCL acceleration. Faster on supported devices.';

  @override
  String get backend_npu_desc =>
      'Vendor NPU (Qualcomm/MediaTek). Fastest inference.';

  @override
  String get select_model_title => 'Sélectionner un modèle';

  @override
  String get refresh_models => 'Refresh models';

  @override
  String get search_models_hint => 'Search models...';

  @override
  String get no_server_connected => 'Aucun server connected';

  @override
  String get add_server_first =>
      'Ajouter a server first to see available models.';

  @override
  String get failed_load_models => 'Failed to load models';

  @override
  String get no_models_available => 'Aucun models available';

  @override
  String no_models_match(String searchQuery) {
    return 'Aucun models match \"$searchQuery\"';
  }

  @override
  String model_load_failed(String error) {
    return 'Failed to load model: $error';
  }

  @override
  String model_unloaded_ollama(String name) {
    return 'Unload requested for $name. If Ollama is reachable, the model is released immediately.';
  }

  @override
  String model_unloaded_success(String name) {
    return '$name unloaded successfully';
  }

  @override
  String model_unload_failed(String error) {
    return 'Failed to unload model: $error';
  }

  @override
  String get unload_from_server => 'Unload from server';

  @override
  String context_chip(String ctx) {
    return '$ctx ctx';
  }

  @override
  String get unload_all_models => 'Unload all';

  @override
  String loaded_models_count(int count) {
    return '$count loaded';
  }

  @override
  String get all_models_unloaded => 'All models unloaded';

  @override
  String get branch_chat => 'Créer une branche';

  @override
  String get branch_chat_desc => 'Start a new conversation from this message';

  @override
  String get edit_assistant_message_desc =>
      'Modifier the assistant response text.';

  @override
  String switch_to_model(String modelName, Object model) {
    return 'Switch to $modelName';
  }

  @override
  String download_notification_title(String modelName) {
    return 'Downloading $modelName...';
  }

  @override
  String get download_complete_notification => 'Télécharger complete!';

  @override
  String download_complete_body(String modelName) {
    return '$modelName has been downloaded successfully.';
  }

  @override
  String download_failed_notification(String error) {
    return 'Télécharger failed: $error';
  }

  @override
  String download_failed_body(String modelName) {
    return 'Failed to download $modelName.';
  }

  @override
  String get engine_name_system => 'System TTS';

  @override
  String get engine_tagline_system => 'Built-in device engine';

  @override
  String get engine_name_kitten => 'Kitten TTS';

  @override
  String get engine_tagline_kitten => 'High-speed neural TTS';

  @override
  String get engine_name_sherpa => 'Sherpa ONNX VITS';

  @override
  String get engine_tagline_sherpa => 'Offline Piper voices';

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
  String get voice_lessac => 'Lessac (US)';

  @override
  String get voice_ryan => 'Ryan (US)';

  @override
  String get model_qwen_3 => 'Qwen 3 0.6B';

  @override
  String get model_qwen_3_desc =>
      'Smallest general-purpose chat model. Fast responses, low memory usage.';

  @override
  String get model_license_apache => 'Apache-2.0';

  @override
  String get model_qwen_25 => 'Qwen 2.5 1.5B Instruct';

  @override
  String get model_qwen_25_desc =>
      'Balanced quality and size. Good for general conversation.';

  @override
  String get model_deepseek => 'DeepSeek R1 Distill Qwen 1.5B';

  @override
  String get model_deepseek_desc =>
      'Reasoning and chain-of-thought model. Best for logical tasks.';

  @override
  String get model_license_mit => 'MIT';

  @override
  String get model_gemma => 'Gemma 4 E2B Instruct';

  @override
  String get model_gemma_desc =>
      'Google flagship model. Highest quality, requires more RAM.';

  @override
  String export_header(String date) {
    return '*Exported from LocalMind — $date*';
  }

  @override
  String get export_role_user => '## 👤 User';

  @override
  String get export_role_assistant => '## 🤖 Assistant';

  @override
  String get export_role_system => '## ⚙️ System';

  @override
  String get export_role_tool => '## 🔧 Tool';

  @override
  String get export_text_user => '[USER]';

  @override
  String get export_text_assistant => '[ASSISTANT]';

  @override
  String get export_text_system => '[SYSTEM]';

  @override
  String get export_text_tool => '[TOOL]';

  @override
  String get export_label_user => 'USER';

  @override
  String get export_label_assistant => 'ASSISTANT';

  @override
  String get export_label_system => 'SYSTEM';

  @override
  String get export_label_tool => 'TOOL';

  @override
  String get select_model_hint => 'Sélectionner a model to start chatting';

  @override
  String get test_notification_title => 'Test notification';

  @override
  String get test_notification_body =>
      'This is a test notification for model download progress.';

  @override
  String get tts_supports_background =>
      'Supports background playback as native audio';

  @override
  String get tts_other_services_background_note =>
      'Nonte: The other TTS services support background playback as native audio.';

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
  String get gguf_no_imported_title => 'Aucun imported GGUF models yet';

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
      'Requires a Hugging Face token. Ajouter one in Paramètres if this GGUF is gated or private.';

  @override
  String get gguf_downloading => 'Downloading GGUF';

  @override
  String get gguf_preparing => 'Preparing';

  @override
  String get gguf_preparing_download => 'Preparing download...';

  @override
  String get gguf_cancel_import => 'Annuler import';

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
  String get gguf_vision_projector => 'Projecteur de vision';

  @override
  String get gguf_attach_projector => 'Joindre un projecteur de vision';

  @override
  String get gguf_change_projector => 'Modifier le projecteur de vision';

  @override
  String get gguf_remove_projector => 'Retirer le projecteur';

  @override
  String get gguf_projector_attached =>
      'Projecteur de vision associé avec succès';

  @override
  String get gguf_projector_removed => 'Projecteur de vision retiré';

  @override
  String gguf_projector_auto_detected(String name) {
    return 'Projecteur de vision détecté automatiquement et associé : $name';
  }

  @override
  String get gguf_is_projector_file =>
      'Le fichier sélectionné est un projecteur de vision (mmproj), et non un modèle autonome.';

  @override
  String get gguf_projector_url_label =>
      'URL du projecteur de vision (mmproj facultatif)';

  @override
  String get gguf_projector_url_hint =>
      'https://huggingface.co/.../mmproj-...gguf';

  @override
  String get gguf_vision_not_supported_error =>
      'Le modèle actif ne prend pas en charge les images jointes. Joignez un projecteur de vision (mmproj) ou sélectionnez un modèle compatible avec les images.';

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
  String get no_tools_registered => 'Aucun tools registered';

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
  String get model_favorite_toggle => 'Toggle favorite';

  @override
  String get model_set_default => 'Définir comme modèle par défaut';

  @override
  String get model_clear_default => 'Retirer comme modèle par défaut';

  @override
  String get model_default_badge => 'Par défaut';

  @override
  String get model_note_label => 'Nonte';

  @override
  String get model_note_hint => 'Ajouter a note about this model…';

  @override
  String get model_update_available => 'Update available';

  @override
  String get model_update_button => 'Update';

  @override
  String get unload_models_before_load =>
      'Unload all models before loading a new one';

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
  String get temp_chat_keyboard_incognito =>
      'Incognito keyboard in temporary chat';

  @override
  String get temp_chat_keyboard_incognito_desc =>
      'Disables keyboard learning and suggestions in temporary chats (e.g. SwiftKey incognito).';

  @override
  String get resume_last_chat => 'Resume last chat on launch';

  @override
  String get resume_last_chat_desc =>
      'Restauration your last open conversation when reopening the app.';

  @override
  String get export_all_data => 'Export all data';

  @override
  String get import_all_data => 'Import all data';

  @override
  String get export_data_success => 'Sauvegarde exported successfully';

  @override
  String get import_data_success => 'Sauvegarde imported successfully';

  @override
  String import_data_failed(String error) {
    return 'Failed to import backup: $error';
  }

  @override
  String get import_data_confirm =>
      'Import conversations and custom personas from this backup? Existing items with the same IDs will be updated.';

  @override
  String get import_settings_confirm =>
      'Replace current settings with the imported backup?';

  @override
  String get export_conversations => 'Export conversations';

  @override
  String get import_conversations => 'Import conversations';

  @override
  String get export_personas => 'Export personas';

  @override
  String get import_personas => 'Import personas';

  @override
  String get export_settings => 'Export settings';

  @override
  String get import_settings => 'Import settings';

  @override
  String get export_all_zip => 'Export all (ZIP)';

  @override
  String get import_all_zip => 'Import all (ZIP)';

  @override
  String get duplicate_chat => 'Duplicate chat';

  @override
  String get duplicate_chat_success => 'Chat duplicated';

  @override
  String get move_to_folder => 'Déplacer vers un dossier';

  @override
  String get remove_from_folder => 'Retirer from folder';

  @override
  String get create_folder => 'Créer folder';

  @override
  String get new_folder => 'New folder';

  @override
  String get folder_name_hint => 'Folder name';

  @override
  String get all_chats => 'All';

  @override
  String get unfiled_chats => 'Unfiled';

  @override
  String get create => 'Create';

  @override
  String get server_path_prefix_label => 'API path prefix';

  @override
  String get server_path_prefix_hint => '/your-secret-token';

  @override
  String get search_message_contents => 'Search message contents';

  @override
  String get message_search_results => 'Message matches';

  @override
  String get saved_messages_title => 'Saved Messages';

  @override
  String get nav_saved_messages => 'Saved Messages';

  @override
  String get saved_messages_empty =>
      'Aucun saved messages yet. Bookmark a message from its options menu.';

  @override
  String get save_message => 'Enregistrer le message';

  @override
  String get message_saved => 'Message saved';

  @override
  String token_count(int count) {
    return '$count tokens';
  }

  @override
  String estimated_token_count(int count) {
    return '~$count tokens (estimated)';
  }

  @override
  String get test_tts_section_title => 'Test voice';

  @override
  String get test_tts_hint => 'Enter text to hear the current TTS engine…';

  @override
  String get test_speak_button => 'Speak';

  @override
  String get scroll_to_bottom => 'Scroll to bottom';

  @override
  String get generate_ai_response => 'Generate AI response';

  @override
  String get no_response => 'Aucun response';

  @override
  String get export => 'Export';

  @override
  String get import => 'Import';

  @override
  String get conversations_label => 'Conversations';

  @override
  String get personas_label => 'Personas';

  @override
  String get settings_label => 'Paramètres';

  @override
  String get export_conversation => 'Exporter la conversation';

  @override
  String get tts_process_markdown => 'Process markdown for speech';

  @override
  String get tts_process_markdown_desc =>
      'Strip formatting like **bold** before reading aloud';

  @override
  String get tts_skip_seconds => 'Skip interval';

  @override
  String get tts_skip_seconds_desc =>
      'Forward and rewind jump size during playback';

  @override
  String tts_skip_seconds_value(int seconds) {
    return '${seconds}s';
  }

  @override
  String get preview_system_prompts => 'Preview system prompts';

  @override
  String get welcome_message_1 => 'What can I help you with today?';

  @override
  String get welcome_message_2 => 'Ask me anything — I\'m ready when you are.';

  @override
  String get welcome_message_3 =>
      'Your data is processed locally and never leaves your device.';

  @override
  String get welcome_message_4 => 'Need ideas? Try one of the quick prompts.';

  @override
  String get temporary_chat => 'Temporary chat';

  @override
  String get temporary_chat_desc => 'Chats aren\'t saved to history.';

  @override
  String get temporary_chat_banner => 'Temporary chat — not saved to history';

  @override
  String get temporary_chat_save_warning_title =>
      'Enregistrer message in temporary chat?';

  @override
  String get temporary_chat_save_warning_body =>
      'This chat is temporary and hidden from history. The saved message will still appear in Saved Messages.';

  @override
  String get save_to_history => 'Enregistrer to history';

  @override
  String get share_conversation => 'Partager la conversation';

  @override
  String get download_tts_audio => 'Télécharger audio';

  @override
  String get tts_download_unavailable =>
      'Télécharger is only available for Piper and Kitten TTS';

  @override
  String get tts_download_no_audio => 'Aucun audio available to download yet';

  @override
  String get tts_download_success => 'Audio saved';

  @override
  String get return_to_chat => 'Return to chat';

  @override
  String get return_to_temp_chat => 'Return to temporary chat';

  @override
  String get insert_saved_message => 'Insert saved message';

  @override
  String get insert_saved_message_desc =>
      'Choisir a saved message to add to your input';

  @override
  String get model_info => 'Modèle info';

  @override
  String get model_name => 'Modèle name';

  @override
  String get model_identifier => 'Identifier';

  @override
  String get model_capabilities => 'Capacités';

  @override
  String get model_api_pricing => 'Tarifs de l\'API (par 1M de tokens)';

  @override
  String get not_available => 'Nont available';

  @override
  String get save_message_folders => 'Enregistrer message';

  @override
  String get remove_from_saved => 'Retirer from saved';

  @override
  String get message_already_saved => 'Saved';

  @override
  String get stream_ttft => 'Time to first token';

  @override
  String get stream_tokens_per_sec => 'Tokens per second';

  @override
  String get stream_stop_reason => 'Stop reason';

  @override
  String get stream_input_tokens => 'Input tokens';

  @override
  String get stream_output_tokens => 'Output tokens';

  @override
  String get stream_generation_time => 'Generation time';

  @override
  String get stream_cost => 'Cost';

  @override
  String reply_cost_tooltip(String cost) {
    return 'Estimated cost: $cost';
  }

  @override
  String get attach_image => 'Photos';

  @override
  String get attach_text_document => 'Documents';

  @override
  String get attach_shortcut_camera => 'Appareil photo';

  @override
  String get attach_shortcut_images => 'Photos';

  @override
  String get attach_shortcut_documents => 'Files';

  @override
  String get attach_shortcut_saved => 'Saved';

  @override
  String get add_attachment => 'Ajouter attachment';

  @override
  String get add_to_chat => 'Ajouter to chat';

  @override
  String get choose_what_to_attach => 'What would you like to add?';

  @override
  String get choose_attachment_subtitle =>
      'Pick a source to attach to your message';

  @override
  String get photo_permission_denied =>
      'Photo access is required to attach images';

  @override
  String get select_model_prompt => 'Sélectionner model';

  @override
  String get characters_label => 'Characters';

  @override
  String get exit_temporary_chat_title => 'Exit temporary chat?';

  @override
  String get exit_temporary_chat_body =>
      'This will discard the current temporary chat and return to a new chat.';

  @override
  String get saved_message_temp_snap_unavailable =>
      'This message was saved from a temporary chat and can\'t be opened in its original conversation.';

  @override
  String get filter_title => 'Filter';

  @override
  String get filter_pinned => 'Pinned';

  @override
  String get filter_archived => 'Archived';

  @override
  String get filter_temp_chats => 'Temporary chats';

  @override
  String get filter_user_messages => 'User messages';

  @override
  String get filter_assistant_messages => 'Assistant messages';

  @override
  String get archive_chat => 'Archive';

  @override
  String get unarchive_chat => 'Unarchive';

  @override
  String conversation_message_count(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count messages',
      one: '1 message',
    );
    return '$_temp0';
  }

  @override
  String conversation_character_count(int count) {
    return '$count chars';
  }

  @override
  String get generate_title_with_ai => 'Generate with AI';

  @override
  String get generating_title => 'Generating...';

  @override
  String get generate_title_failed => 'Could not generate a title';

  @override
  String get lm_studio_model_browser_title => 'Browse models';

  @override
  String get lm_studio_model_search_hint => 'Search models by name or author…';

  @override
  String get lm_studio_staff_picks => 'Staff picks';

  @override
  String get lm_studio_community_models => 'Community models';

  @override
  String get lm_studio_no_models => 'Aucun models found';

  @override
  String lm_studio_models_count(int count) {
    return '$count models';
  }

  @override
  String get lm_studio_browse_models => 'Browse & download';

  @override
  String get lm_studio_model_search => 'LMS Modèle Search';

  @override
  String get lm_studio_downloads_title => 'Downloads';

  @override
  String get lm_studio_choose_quant => 'Choisir a download option';

  @override
  String get lm_studio_use_default_quant => 'Use default';

  @override
  String get lm_studio_recommended => 'Recommended';

  @override
  String get lm_studio_clear_downloads => 'Clear finished';

  @override
  String get lm_studio_no_downloads => 'Aucun downloads yet';

  @override
  String get lm_studio_downloads_disclaimer =>
      'Downloads run on the LM Studio host. Pausing, stopping, and deleting models must be done on that computer — not from this app.';

  @override
  String get lm_studio_staff_pick => 'Staff pick';

  @override
  String get lm_studio_params => 'PARAMS';

  @override
  String get lm_studio_arch => 'ARCH';

  @override
  String get lm_studio_domain => 'DOMAIN';

  @override
  String get lm_studio_format => 'FORMAT';

  @override
  String get lm_studio_vision => 'Vision';

  @override
  String get lm_studio_tool_use => 'Tool use';

  @override
  String get lm_studio_reasoning => 'Reasoning';

  @override
  String get openrouter_pricing_free => 'Gratuit';

  @override
  String openrouter_pricing_tooltip(String input, String output) {
    return 'Entrée $input / Sortie $output par 1M de tokens';
  }

  @override
  String get lm_studio_download_options => 'Télécharger options';

  @override
  String get lm_studio_download => 'Download';

  @override
  String lm_studio_download_size(String size) {
    return 'Télécharger $size';
  }

  @override
  String lm_studio_downloading_percent(int percent) {
    return 'Downloading $percent%';
  }

  @override
  String get lm_studio_readme_unavailable =>
      'README not available for this model.';

  @override
  String get lm_studio_full_gpu_offload => 'Full GPU offload possible';

  @override
  String get lm_studio_partial_gpu_offload => 'Partial GPU offload possible';

  @override
  String get lm_studio_likely_too_large => 'Likely too large';

  @override
  String get lm_studio_available_ram_gb => 'Available RAM (GB, optional)';

  @override
  String get lm_studio_available_vram_gb => 'Available VRAM (GB, optional)';

  @override
  String get lm_studio_memory_settings_title => 'Memory for recommendations';

  @override
  String get lm_studio_memory_settings_desc =>
      'Used to estimate whether models fit on your machine in the model browser.';

  @override
  String get think_button_label => 'Think';

  @override
  String get thinking_mode_title => 'Thinking mode';

  @override
  String get reasoning_effort_low => 'Low';

  @override
  String get reasoning_effort_medium => 'Medium';

  @override
  String get reasoning_effort_high => 'High';

  @override
  String get reasoning_effort_minimal => 'Minimal';

  @override
  String get reasoning_effort_xhigh => 'Très élevé';

  @override
  String get reasoning_effort_max => 'Maximal';

  @override
  String get reasoning_effort_off => 'Désactivé';

  @override
  String get could_not_read_file => 'Could not read file';

  @override
  String get server_offline => 'Serveur Offline';

  @override
  String get could_not_establish_connection =>
      'Could not establish a connection to the server. Please check if your server is running and the host/port settings are correct.';

  @override
  String get retry_connection => 'Retry Connection';

  @override
  String get tokens_label => 'Tokens';

  @override
  String get enter_context_length => 'Enter context length...';

  @override
  String get openrouter_disclosure =>
      'By connecting this provider, your chat messages and inputs will be sent to their servers. LocalMind does not track or store your conversations.';

  @override
  String get requesty_disclosure =>
      'By connecting this provider, your chat messages and inputs will be sent to their servers. LocalMind does not track or store your conversations.';

  @override
  String get standard_compute_disclosure =>
      'By connecting this provider, your chat messages and inputs will be sent to their servers. LocalMind does not track or store your conversations.';

  @override
  String get quicksilver_pro_disclosure =>
      'By connecting this provider, your chat messages and inputs will be sent to their servers. LocalMind does not track or store your conversations.';

  @override
  String get welcome_message_cloud =>
      'Your messages are sent to your connected provider.';

  @override
  String get privacy_policy => 'Politique de confidentialité';

  @override
  String get cloud_sync => 'S3 Synchronisation Cloud';

  @override
  String get cloud_sync_description =>
      'End-to-end encrypted sync to your own S3-compatible server';

  @override
  String get cloud_sync_endpoint => 'Endpoint URL';

  @override
  String get cloud_sync_bucket => 'Bucket';

  @override
  String get cloud_sync_region => 'Region';

  @override
  String get cloud_sync_prefix => 'Prefix';

  @override
  String get cloud_sync_access_key => 'Access key ID';

  @override
  String get cloud_sync_secret_key => 'Secret access key';

  @override
  String get cloud_sync_session_token => 'Session token (optional)';

  @override
  String get cloud_sync_passphrase => 'Encryption passphrase';

  @override
  String get cloud_sync_confirm_passphrase => 'Confirm passphrase';

  @override
  String get cloud_sync_path_style => 'Use path-style addressing';

  @override
  String get cloud_sync_allow_http => 'Allow insecure HTTP';

  @override
  String get cloud_sync_http_warning =>
      'HTTP exposes request metadata and credentials to the network. Use it only for a trusted local S3 server.';

  @override
  String get cloud_sync_test => 'Test connection';

  @override
  String get cloud_sync_enable => 'Enable encrypted sync';

  @override
  String get cloud_sync_now => 'Sync now';

  @override
  String get cloud_sync_disconnect => 'Disconnect this device';

  @override
  String get cloud_sync_last_synced => 'Last synced';

  @override
  String get cloud_sync_never => 'Never';

  @override
  String get cloud_sync_conflicts => 'Conflicts preserved';

  @override
  String get cloud_sync_passphrase_mismatch => 'Passphrases do not match';

  @override
  String get crash_report_title => 'Something went wrong';

  @override
  String get crash_report_stack_trace => 'Stack trace';

  @override
  String get crash_report_tap_to_expand => 'Tap to expand';

  @override
  String get crash_report_button => 'Report this crash';

  @override
  String get crash_try_again => 'Try again';

  @override
  String get crash_report_empty_stack => '<empty>';

  @override
  String get crash_report_disclaimer =>
      'Reporting opens GitHub with diagnostics prefilled. You stay in control — nothing is submitted automatically. Please review and remove any sensitive content before submitting.';

  @override
  String get crash_report_copied => 'Copied to clipboard';

  @override
  String get report_a_problem => 'Report a problem';

  @override
  String get rename_folder => 'Rename folder';

  @override
  String get delete_folder => 'Supprimer folder';

  @override
  String get delete_folder_title => 'Supprimer folder?';

  @override
  String delete_folder_body(String name) {
    return 'Are you sure you want to delete \"$name\"? Conversations or saved messages inside will be moved back to \"Unfiled\". This cannot be undone.';
  }

  @override
  String get folder_name_required => 'Please enter a folder name';

  @override
  String get model_required_toast => 'You need to select a model first';

  @override
  String get settings_concise_voice_responses =>
      'Réponses concises en mode vocal';

  @override
  String get settings_concise_voice_responses_desc =>
      'Conservez les réponses du LLM concises (1 court paragraphe) et posez des questions de suivi en mode vocal.';

  @override
  String get s3_connection_succeeded => 'Connexion S3 réussie.';

  @override
  String failed_to_open_url(String error) {
    return 'Échec de l\'ouverture de l\'URL : $error';
  }

  @override
  String failed_to_copy(String error) {
    return 'Échec de la copie : $error';
  }

  @override
  String get file_explorer_not_found =>
      'Aucun explorateur de fichiers trouvé. Vérifiez qu’une application de gestion de fichiers est installée et activée sur votre appareil.';

  @override
  String export_data_failed(String error) {
    return 'Échec de l’exportation de la sauvegarde : $error';
  }

  @override
  String file_pick_failed(String error) {
    return 'Échec de la sélection du fichier : $error';
  }

  @override
  String image_pick_failed(String error) {
    return 'Échec de la sélection de l’image : $error';
  }

  @override
  String get calendar_access => 'Accès au calendrier';

  @override
  String get calendar_access_desc =>
      'Autoriser l’IA à consulter et créer des événements dans le calendrier';

  @override
  String get calendar_permission_denied =>
      'Accès au calendrier refusé. Autorisez l’accès au calendrier dans les paramètres de votre appareil.';

  @override
  String get location_access => 'Accès à la position';

  @override
  String get location_access_desc =>
      'Autoriser l’IA à accéder à votre position actuelle et au nom du lieu';

  @override
  String get location_permission_denied =>
      'Accès à la position refusé. Autorisez l’accès à la position dans les paramètres de votre appareil.';

  @override
  String get builtin_ai_not_supported =>
      'L’IA intégrée n’est pas prise en charge sur cet appareil.';

  @override
  String get builtin_ai_unsupported_desc =>
      'Le matériel ou le système d’exploitation de votre appareil ne prend pas en charge l’IA système sur l’appareil (par ex. Gemini Nano / Apple Intelligence). Choisissez plutôt un modèle téléchargeable.';

  @override
  String get builtin_ai_unsupported_chip => 'Non pris en charge';

  @override
  String get builtin_ai_enable => 'Activer';

  @override
  String get model_reasoning_default => 'Par défaut du modèle';

  @override
  String get model_reasoning_on => 'Activé';

  @override
  String get model_reasoning_help =>
      'S’applique à la prochaine réponse. Désactivé coupe le raisonnement si le modèle de conversation le permet.';

  @override
  String get model_reasoning_save_error =>
      'Impossible d’enregistrer le mode de réflexion. Veuillez réessayer.';

  @override
  String get on_device_engine_failed_error =>
      'Le modèle sur l\'appareil ne répond plus, généralement parce que la conversation a dépassé sa fenêtre de contexte. Le modèle est en cours de rechargement. Réessayez, démarrez une nouvelle discussion ou augmentez la longueur du contexte dans les paramètres.';

  @override
  String get stt_error_no_match =>
      'Aucune parole reconnue. Touchez pour réessayer.';

  @override
  String get stt_error_speech_timeout =>
      'Aucune parole détectée. Touchez pour réessayer.';

  @override
  String get stt_error_permission => 'Autorisation du micro refusée.';

  @override
  String get stt_error_busy =>
      'La reconnaissance vocale est occupée. Veuillez réessayer.';

  @override
  String get stt_error_network =>
      'Erreur réseau. Vérifiez votre connexion et réessayez.';

  @override
  String get stt_error_audio =>
      'Erreur d\'enregistrement audio. Vérifiez votre micro.';

  @override
  String get stt_error_client =>
      'Le service de reconnaissance vocale n\'a pas pu démarrer. Vérifiez qu\'une application de saisie vocale est installée et définie comme reconnaissance vocale par défaut, puis réessayez.';

  @override
  String get stt_error_language =>
      'La reconnaissance vocale de cet appareil ne prend pas en charge votre langue.';

  @override
  String get stt_error_unavailable =>
      'Aucun service de reconnaissance vocale trouvé sur cet appareil. Installez une application de saisie vocale (par exemple FUTO Voice Input) et définissez-la comme reconnaissance vocale par défaut.';

  @override
  String stt_error_generic(String code) {
    return 'Erreur de reconnaissance vocale : $code';
  }

  @override
  String get send_temperature_to_api => 'Envoyer la température';

  @override
  String get send_top_p_to_api => 'Envoyer Top P';

  @override
  String get send_sampling_params_desc =>
      'Désactivez-le pour les fournisseurs ou modèles qui refusent ce paramètre (par exemple certains modèles de raisonnement). S\'applique à toutes les discussions avec des serveurs distants.';

  @override
  String get default_system_prompt => 'Prompt système par défaut';

  @override
  String get default_system_prompt_desc =>
      'Utilisé pour les discussions sans persona ni prompt système spécifique.';

  @override
  String get default_system_prompt_hint => 'Tu es un assistant serviable…';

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
    return 'Réponse en cours dans « $title ». Vous pourrez envoyer ici une fois terminée. Touchez pour ouvrir.';
  }

  @override
  String get background_generation_notice_untitled =>
      'Une autre discussion est encore en train de répondre. Vous pourrez envoyer ici une fois terminée. Touchez pour ouvrir.';

  @override
  String background_generation_notice_info(String title) {
    return 'Réponse en cours dans « $title » en arrière-plan. Touchez pour ouvrir.';
  }

  @override
  String get background_generation_notice_info_untitled =>
      'Une autre discussion répond en arrière-plan. Touchez pour ouvrir.';

  @override
  String background_generation_notice_multiple(int count) {
    return '$count discussions répondent en arrière-plan.';
  }

  @override
  String get background_generation_chat_untitled => 'Discussion sans titre';

  @override
  String get model_loaded_status => 'Chargé';

  @override
  String get new_chat_title => 'Demandez ce que vous voulez.';

  @override
  String get new_chat_on_device_headline => 'Tout reste sur ce téléphone.';

  @override
  String get new_chat_on_device_detail =>
      'Les réponses sont générées ici même : aucun envoi, aucun compte, fonctionne hors ligne.';

  @override
  String new_chat_self_hosted_headline(String server) {
    return 'Réponse de $server.';
  }

  @override
  String get new_chat_self_hosted_detail =>
      'Les messages vont à votre propre serveur, pas à un tiers.';

  @override
  String new_chat_endpoint_detail(String server) {
    return 'Les messages sont envoyés à $server, un point de terminaison compatible OpenAI.';
  }

  @override
  String get new_chat_cloud_headline => 'Réponses depuis le cloud.';

  @override
  String new_chat_router_detail(String provider) {
    return 'Les messages sont envoyés à $provider et au fournisseur de modèle vers lequel il les dirige.';
  }

  @override
  String get new_chat_ollama_cloud_detail =>
      'Les messages sont envoyés au service cloud d\'Ollama.';

  @override
  String get new_chat_no_server_headline =>
      'Choisissez un modèle pour commencer.';

  @override
  String get new_chat_no_server_detail =>
      'Exécutez-en un sur ce téléphone ou connectez un serveur.';

  @override
  String get new_chat_works_offline => 'Fonctionne hors ligne';

  @override
  String get new_chat_no_model => 'Aucun modèle sélectionné';

  @override
  String get new_chat_not_connected => 'Non connecté';

  @override
  String get attach_send_as_assistant => 'Envoyer en tant qu\'assistant';

  @override
  String get attach_send_as_assistant_desc =>
      'Ajoute votre message comme réponse ; rien n\'est généré.';

  @override
  String get chat_input_hint_assistant => 'Rédigez la réponse de l\'assistant';

  @override
  String get settings_section_general => 'Général';

  @override
  String get settings_section_chat => 'Chat';

  @override
  String get settings_section_voice => 'Voix';

  @override
  String get settings_section_models => 'Modèles';

  @override
  String get settings_section_data => 'Confidentialité et données';

  @override
  String get settings_search_hint => 'Rechercher dans les réglages';

  @override
  String get settings_more_chat_options => 'Plus d\'options de chat';

  @override
  String get settings_group_replies => 'Réponses';

  @override
  String get settings_group_prompt => 'Prompt système et paramètres';

  @override
  String get settings_group_composer => 'Zone de saisie';

  @override
  String get sidebar_section_chats => 'Conversations';

  @override
  String get sidebar_section_models => 'Modèles';

  @override
  String get sidebar_section_app => 'App';

  @override
  String get add_models_button => 'Ajouter des modèles';

  @override
  String get curated_models_title => 'Modèles sélectionnés';

  @override
  String curated_models_count(Object count) {
    return '$count modèles';
  }

  @override
  String get your_models_title => 'Vos modèles';

  @override
  String your_models_count(Object count) {
    return '$count ajoutés';
  }

  @override
  String get remove_model_from_list => 'Retirer de la liste';

  @override
  String get delete_model_file_first =>
      'Supprimez d’abord le fichier du modèle';

  @override
  String get add_model_title => 'Ajouter un modèle';

  @override
  String get add_model_gguf_tab => 'GGUF';

  @override
  String get add_model_litert_tab => 'LiteRT';

  @override
  String get add_model_gguf_url_label => 'URL GGUF de Hugging Face';

  @override
  String get add_model_litert_url_label => 'URL LiteRT de Hugging Face';

  @override
  String get add_model_add_from_url => 'Ajouter depuis une URL';

  @override
  String get add_model_pick_local_file => 'Sélectionner un fichier local';

  @override
  String get add_model_search_gguf => 'Rechercher des modèles GGUF';

  @override
  String get add_model_search_litert => 'Rechercher des modèles LiteRT';

  @override
  String get add_model_searching => 'Recherche...';

  @override
  String get add_model_search => 'Rechercher';

  @override
  String get add_model_loading_files => 'Chargement des fichiers...';

  @override
  String get add_model_cancel => 'Annuler';

  @override
  String add_model_files_in(Object repo) {
    return 'Fichiers dans $repo';
  }

  @override
  String get add_model_no_gguf_files => 'Aucun fichier GGUF trouvé.';

  @override
  String get add_model_no_litert_files => 'Aucun fichier LiteRT trouvé.';

  @override
  String get add_model_added => 'Ajouté';

  @override
  String get add_model_add => 'Ajouter';

  @override
  String get add_model_gguf_added => 'Modèle GGUF ajouté';

  @override
  String get add_model_litert_added => 'Modèle LiteRT ajouté';

  @override
  String add_model_file_added(Object name) {
    return '$name ajouté';
  }

  @override
  String get add_model_already_added => 'Modèle déjà ajouté';

  @override
  String get model_still_stopping =>
      'Le modèle est en cours d’arrêt. Veuillez patienter avant de réessayer.';

  @override
  String get localApiTitle => 'API locale';

  @override
  String get localApiIntro =>
      'Utilisez votre modèle chargé dans d’autres applications avec une API compatible avec OpenAI. Démarrez le serveur avant de changer d’application.';

  @override
  String get localApiRunning => 'API locale en cours d’exécution';

  @override
  String get localApiStopped => 'Serveur arrêté';

  @override
  String get localApiStarting => 'Démarrage du serveur…';

  @override
  String get localApiStopping => 'Arrêt du serveur…';

  @override
  String get localApiRotating => 'Remplacement de la clé API…';

  @override
  String get localApiModelRequired =>
      'Chargez d’abord un modèle LiteRT téléchargé ou un modèle GGUF importé.';

  @override
  String get localApiInvalidPort =>
      'Saisissez un port compris entre 1024 et 65535.';

  @override
  String get localApiStartFailed =>
      'Android n’a pas pu démarrer le serveur. Réessayez lorsque LocalMind est ouvert.';

  @override
  String get localApiPortUnavailable =>
      'Impossible d’écouter sur ce port. Essayez un autre port.';

  @override
  String get localApiKeyFailed => 'Impossible d’accéder à la clé API.';

  @override
  String get localApiModelId => 'ID du modèle';

  @override
  String get localApiTextAndTools => 'Texte et appels d’outils';

  @override
  String get localApiTextOnly => 'Texte uniquement';

  @override
  String get localApiPort => 'Port';

  @override
  String get localApiLan => 'Autoriser les autres appareils du réseau local';

  @override
  String get localApiLanHint =>
      'Utilisez cette option uniquement sur un réseau de confiance. HTTP ne chiffre ni les prompts ni la clé API.';

  @override
  String get localApiStart => 'Démarrer le serveur';

  @override
  String get localApiStop => 'Arrêter le serveur';

  @override
  String get localApiUrl => 'URL de base sur cet appareil';

  @override
  String get localApiLanUrl => 'URL de base sur le réseau local';

  @override
  String get localApiNoLan =>
      'Aucune adresse du réseau local n’est disponible.';

  @override
  String get localApiKey => 'Clé API';

  @override
  String get localApiShowKey => 'Afficher la clé API';

  @override
  String get localApiHideKey => 'Masquer la clé API';

  @override
  String get localApiRotateKey => 'Remplacer la clé API';

  @override
  String get localApiRotateHint =>
      'La clé actuelle cessera de fonctionner. Mettez à jour la clé dans vos applications connectées.';

  @override
  String localApiCopy(String label) {
    return 'Copier $label';
  }

  @override
  String get localApiCopied => 'Copié dans le presse-papiers';

  @override
  String get image_generation => 'Génération d’images';

  @override
  String get image_model_ids => 'Identifiants des modèles d’image';

  @override
  String get image_model_ids_hint =>
      'Séparez les identifiants personnalisés par des virgules ou des sauts de ligne.';

  @override
  String get image_generation_prompt => 'Décrivez l’image à créer';

  @override
  String get image_generation_temporary =>
      'La génération d’images est disponible dans les discussions enregistrées. Démarrez une discussion enregistrée pour créer une image.';

  @override
  String get image_generation_remove_attachments =>
      'Retirez les pièces jointes avant de générer une image.';

  @override
  String get image_generation_unavailable =>
      'Ce serveur ou ce modèle ne propose pas d’API Images compatible. Vérifiez l’URL du serveur et l’ID du modèle.';

  @override
  String get image_generation_auth =>
      'Vérifiez la clé API et qu’elle permet d’accéder à ce modèle d’image.';

  @override
  String get image_generation_quota =>
      'Le fournisseur a atteint sa limite de requêtes ou son quota. Vérifiez votre compte avant de réessayer.';

  @override
  String get image_generation_rejected =>
      'Le fournisseur a refusé la demande d’image. Vérifiez le prompt et réessayez.';

  @override
  String get image_generation_timeout =>
      'La génération d’images a expiré. Réessayez lorsque le fournisseur sera disponible.';

  @override
  String get image_generation_invalid =>
      'Le fournisseur a renvoyé une image invalide ou non prise en charge.';

  @override
  String get image_generation_failed =>
      'Impossible de générer une image. Vérifiez la connexion et réessayez.';

  @override
  String get image_generation_save_failed =>
      'Impossible d’enregistrer l’image générée. Vérifiez l’espace de stockage disponible et réessayez.';

  @override
  String get image_generation_share => 'Partager l’image';

  @override
  String get onDeviceSearchModels => 'Rechercher des modèles';

  @override
  String get onDeviceSearching => 'Recherche...';

  @override
  String get onDeviceSearch => 'Rechercher';

  @override
  String get onDeviceModelTypeBoth => 'Les deux';

  @override
  String get onDeviceModelTypeLitert => 'LiteRT';

  @override
  String get onDeviceModelTypeGguf => 'llama.cpp (GGUF)';

  @override
  String get onDeviceModelTypeNone => 'Aucun';

  @override
  String get onDeviceModalityAll => 'Tout';

  @override
  String get onDeviceModalityText => 'Texte';

  @override
  String get onDeviceModalityVision => 'Vision';

  @override
  String get onDeviceModalityAudio => 'Audio';

  @override
  String get onDeviceModalityEmbedding => 'Embeddings';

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
  String get onDeviceMinParam => 'Min. Md';

  @override
  String get onDeviceMaxParam => 'Max. Md';

  @override
  String get onDeviceIncludeUnknownSizes => 'Inclure les tailles inconnues';

  @override
  String get onDeviceSplitModels => 'Modèles fractionnés';

  @override
  String get onDeviceImportFromUrl => 'Importer depuis une URL';

  @override
  String get onDeviceImportFromDevice => 'Import from device';

  @override
  String get onDeviceAddModelFromUrl => 'Ajouter un modèle depuis une URL';

  @override
  String get onDeviceHuggingFaceUrl => 'URL Hugging Face';

  @override
  String get onDeviceUpdateAvailable => 'Mise à jour disponible';

  @override
  String get onDeviceCheckForUpdates => 'Rechercher des mises à jour';

  @override
  String get onDeviceAdded => 'Ajouté';

  @override
  String get onDeviceSplitModel => 'Modèle fractionné';

  @override
  String get onDevicePickGguf => 'Sélectionner un fichier GGUF';

  @override
  String get onDevicePickLitert => 'Sélectionner un fichier LiteRT';

  @override
  String onDeviceUnknownSizeHidden(int count) {
    return '$count modèles de taille inconnue masqués';
  }

  @override
  String get onDeviceSortBy => 'Trier par';

  @override
  String get onDeviceSortTrending => 'Tendances';

  @override
  String get onDeviceSortMostLikes => 'Les plus aimés';

  @override
  String get onDeviceSortMostDownloads => 'Plus de téléchargements';

  @override
  String get onDeviceSortRecentlyCreated => 'Récemment créé';

  @override
  String get onDeviceSortRecentlyUpdated => 'Récemment mis à jour';

  @override
  String get onDeviceSortMostParameters => 'Plus de paramètres';

  @override
  String get onDeviceSortLeastParameters => 'Moins de paramètres';

  @override
  String get onDeviceSortParamHint =>
      'Le tri par paramètres réordonne les 100 correspondances les plus téléchargées';

  @override
  String get conversation_tags => 'Étiquettes';

  @override
  String get conversation_tags_desc =>
      'Regroupez les discussions par sujet. Une discussion peut avoir plusieurs étiquettes en plus d\'un dossier.';

  @override
  String get conversation_tags_add_hint =>
      'Ajoutez une étiquette, puis appuyez sur Entrée';

  @override
  String get conversation_tags_existing => 'Vos étiquettes';

  @override
  String get conversation_tags_add => 'Ajouter des étiquettes';

  @override
  String get conversation_tags_edit => 'Modifier les étiquettes';

  @override
  String get turn_instruction_title => 'Instruction pour la prochaine réponse';

  @override
  String get turn_instruction_desc =>
      'S\'applique uniquement à votre prochain message, en plus du prompt de la discussion.';

  @override
  String get turn_instruction_hint => 'ex. : Réponds en trois puces';

  @override
  String get turn_instruction_remove => 'Supprimer l\'instruction';

  @override
  String get turn_instruction_chip_label => 'Prochaine réponse :';

  @override
  String get read_images_on_device => 'Lire les photos pour les modèles texte';

  @override
  String get read_images_on_device_desc =>
      'Quand un modèle sur l\'appareil ne voit pas les images, le texte et les objets de votre photo sont lus sur cet appareil et envoyés sous forme de texte. Rien ne quitte votre téléphone.';

  @override
  String get web_search_title => 'Recherche web';

  @override
  String get web_search_enable_desc =>
      'Permet aux discussions de chercher sur le web. Vos mots-clés sont envoyés au fournisseur choisi et les pages sont récupérées depuis cet appareil. Désactivée par défaut.';

  @override
  String get web_search_provider => 'Fournisseur de recherche';

  @override
  String get web_search_searxng_url => 'Adresse SearXNG';

  @override
  String get web_search_searxng_hint => 'https://searx.example.com';

  @override
  String get web_search_searxng_help =>
      'Utilisez votre propre instance SearXNG. Activez le format JSON dans search → formats de son settings.yml.';

  @override
  String get web_search_api_key => 'Clé API';

  @override
  String get web_search_api_key_saved =>
      'Une clé est enregistrée. Saisissez-en une nouvelle pour la remplacer.';

  @override
  String get web_search_remove_key => 'Supprimer la clé enregistrée';

  @override
  String get web_search_test => 'Tester la recherche';

  @override
  String web_search_test_ok(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'La recherche fonctionne : $count résultats.',
      one: 'La recherche fonctionne : 1 résultat.',
      zero: 'La recherche a fonctionné mais n’a renvoyé aucun résultat.',
    );
    return '$_temp0';
  }

  @override
  String web_search_test_failed(String error) {
    return 'Échec de la recherche : $error';
  }

  @override
  String get web_search_tools_note =>
      'Les modèles qui utilisent des outils peuvent aussi appeler web.search et web.fetch quand les outils sont activés dans une discussion. Vous approuvez chaque appel.';

  @override
  String get attach_search_web => 'Rechercher sur le web';

  @override
  String get attach_search_web_desc =>
      'Chercher ce message en ligne avant de répondre';

  @override
  String get web_search_next_chip => 'Recherche web activée pour ce message';

  @override
  String get web_search_next_off => 'Désactiver la recherche web';

  @override
  String get gguf_mtp_only_file =>
      'Ce fichier GGUF ne contient que les couches de brouillon de prédiction multi-jetons (MTP), pas le modèle complet : il ne peut donc pas fonctionner seul. Téléchargez plutôt le fichier du modèle principal depuis le même dépôt.';

  @override
  String get app_update_ready =>
      'Une mise à jour a été téléchargée. Redémarrez LocalMind pour l\'installer.';

  @override
  String get app_update_restart => 'Redémarrer';

  @override
  String get server_type_stable_diffusion => 'Stable Diffusion';

  @override
  String get server_type_stable_diffusion_display => 'Stable Diffusion';

  @override
  String get add_server_stable_diffusion_subtitle =>
      'Connectez-vous à un serveur Automatic1111, Forge ou SD.Next lancé avec --api. Ses modèles génèrent des images dans les chats d’images et les balises picture.';

  @override
  String get server_type_local_dream => 'Local Dream';

  @override
  String get server_type_local_dream_display => 'Local Dream';

  @override
  String get add_server_local_dream_subtitle =>
      'Connect to Local Dream on this device (127.0.0.1:8808 in Host Mode or :8081) or over LAN for NPU/GPU image generation.';

  @override
  String get stable_diffusion_options => 'Options d’image';

  @override
  String get stable_diffusion_steps => 'Étapes';

  @override
  String get stable_diffusion_width => 'Largeur';

  @override
  String get stable_diffusion_height => 'Hauteur';

  @override
  String get stable_diffusion_options_hint =>
      'Laissez vide pour utiliser 25 étapes en 512 × 512.';

  @override
  String get picture_tags_title => 'Balises [picture]';

  @override
  String get picture_tags_desc =>
      'Permettez aux modèles de chat d’ajouter des images aux réponses en écrivant [picture]une description[/picture]. Le modèle d’image choisi génère chaque image.';

  @override
  String get picture_tags_enable => 'Générer des images dans les réponses';

  @override
  String get picture_tags_model => 'Modèle d’image';

  @override
  String get picture_tags_choose_model => 'Choisir un modèle d’image';

  @override
  String get picture_tags_no_models =>
      'Aucun modèle d’image trouvé. Ajoutez un serveur Stable Diffusion ou un ID de modèle d’image à un serveur compatible avec OpenAI.';

  @override
  String get picture_tags_model_missing =>
      'Le modèle d’image choisi n’est plus disponible. Choisissez-en un autre.';

  @override
  String get picture_tag_drawing => 'Création de l’image…';

  @override
  String get picture_tag_failed => 'Impossible de créer cette image.';

  @override
  String get picture_tag_no_model =>
      'Choisissez un modèle d’image dans Paramètres › Balises [picture] pour créer cette image.';

  @override
  String get memory_title => 'Mémoire';

  @override
  String get memory_intro =>
      'Présentez-vous une fois à LocalMind et chaque discussion le saura. La mémoire est enregistrée sur cet appareil et ajoutée au prompt système de chaque discussion : le serveur avec lequel vous discutez la reçoit donc.';

  @override
  String get memory_enabled => 'Utiliser la mémoire dans les discussions';

  @override
  String get memory_enabled_desc =>
      'Ajoute votre profil et vos souvenirs enregistrés à chaque discussion, en plus de toute persona. Les discussions temporaires ne l\'utilisent jamais.';

  @override
  String get memory_about_you => 'À propos de vous';

  @override
  String get memory_about_you_hint =>
      'Votre nom, métier, centres d\'intérêt, le style de réponse que vous préférez…';

  @override
  String get memory_about_you_empty =>
      'Rien pour l\'instant. Touchez pour écrire quelques lignes sur vous.';

  @override
  String get memory_saved => 'Souvenirs enregistrés';

  @override
  String get memory_empty =>
      'Aucun souvenir pour l\'instant. Ajoutez des faits que chaque discussion doit retenir.';

  @override
  String get memory_add => 'Ajouter un souvenir';

  @override
  String get memory_edit => 'Modifier le souvenir';

  @override
  String get memory_hint => 'Par exemple : je suis végétarien';

  @override
  String get memory_clear_all => 'Tout oublier';

  @override
  String get memory_clear_all_confirm =>
      'Supprimer votre profil et tous les souvenirs enregistrés ? Cette action est irréversible.';

  @override
  String get nav_library => 'Bibliothèque';

  @override
  String get library_title => 'Bibliothèque';

  @override
  String get library_add => 'Ajouter des documents';

  @override
  String get library_empty_title => 'Votre bibliothèque de documents';

  @override
  String get library_empty_body =>
      'Ajoutez des PDF, des notes et des fichiers texte. LocalMind les indexe sur cet appareil pour que chaque chat puisse s\'en servir.';

  @override
  String get library_search_hint => 'Rechercher dans votre bibliothèque';

  @override
  String get library_indexing => 'Indexation des documents…';

  @override
  String library_passages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count passages',
      one: '1 passage',
    );
    return '$_temp0';
  }

  @override
  String library_part(int number) {
    return 'Partie $number';
  }

  @override
  String get library_delete_title => 'Retirer le document ?';

  @override
  String library_delete_body(String name) {
    return '« $name » sera retiré de votre bibliothèque et supprimé de cet appareil.';
  }

  @override
  String get library_remove => 'Retirer';

  @override
  String library_added(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count documents ajoutés',
      one: '1 document ajouté',
    );
    return '$_temp0';
  }

  @override
  String library_not_added(String names) {
    return 'Impossible d\'ajouter : $names';
  }

  @override
  String get library_privacy_note =>
      'Les documents sont indexés et stockés uniquement sur cet appareil. Quand un chat utilise votre bibliothèque, les passages correspondants sont envoyés au modèle de ce chat, qui peut tourner sur un serveur.';

  @override
  String get library_use_in_chat => 'Utiliser ma bibliothèque';

  @override
  String get library_use_in_chat_desc =>
      'Rechercher dans vos documents à chaque message de ce chat';

  @override
  String get library_chip => 'Bibliothèque activée pour ce chat';

  @override
  String get library_chip_off => 'Ne plus utiliser la bibliothèque';

  @override
  String get gguf_diagnostics_copy => 'Copy GGUF diagnostics';

  @override
  String get gguf_diagnostics_copy_hint =>
      'Share this report if on-device replies become slow. It holds timings and memory figures, not your messages.';

  @override
  String get gguf_diagnostics_copied => 'Diagnostics copied to the clipboard';

  @override
  String get web_search_save_and_test => 'Enregistrer et tester';

  @override
  String get web_search_api_key_hint => 'Collez votre clé API';

  @override
  String get web_search_replace_key_hint =>
      'Collez une nouvelle clé pour remplacer celle enregistrée';

  @override
  String get web_search_key_saved => 'Clé API enregistrée';

  @override
  String web_search_get_key(String provider) {
    return 'Obtenir une clé $provider';
  }

  @override
  String get web_search_show_key => 'Afficher la clé';

  @override
  String get web_search_hide_key => 'Masquer la clé';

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
  String get tts_accent_us => 'Anglais US';

  @override
  String get tts_accent_uk => 'Anglais UK';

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
    return 'Chargement de $model';
  }

  @override
  String get setup_mounting_desc =>
      'Chargement du modèle en mémoire. Cela peut prendre un moment la première fois.';

  @override
  String setup_mounted_title(String model) {
    return '$model est prêt';
  }

  @override
  String get setup_mounted_note =>
      'Sur les appareils d’entrée de gamme, l’application peut sembler peu réactive au début. Si c’est trop lent, essayez un autre modèle ou utilisez un serveur local.';

  @override
  String get setup_try_chatting => 'Essayer le chat';
}
