// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get setup_question => 'Wo soll deine KI laufen?';

  @override
  String get setup_phone => 'Auf diesem Gerät';

  @override
  String get setup_phone_detail =>
      'Einmal herunterladen und offline chatten. Kein Konto nötig.';

  @override
  String get setup_computer => 'Auf meinem Computer';

  @override
  String get setup_cloud => 'Bei einem Cloud-Anbieter';

  @override
  String get setup_later => 'Erst umsehen';

  @override
  String get setup_start => 'KI einrichten';

  @override
  String get setup_browse => 'Alle Modelle ansehen';

  @override
  String get setup_download => 'Laden und chatten';

  @override
  String get setup_chat => 'Chat starten';

  @override
  String get setup_connect => 'Server verbinden';

  @override
  String get setup_highlight_offline_title => 'Privat & offline';

  @override
  String get setup_highlight_offline_desc =>
      'Läuft direkt auf deinem Gerät ohne Konto – funktioniert sogar im Flugmodus.';

  @override
  String get setup_highlight_servers_title => 'Jederzeit Desktop oder Cloud';

  @override
  String get setup_highlight_servers_desc =>
      'Verbinde Ollama, LM Studio, OpenRouter, Requesty oder jeden OpenAI-kompatiblen Server.';

  @override
  String get setup_highlight_multimodal_title => 'Sprache, Bilder & Dokumente';

  @override
  String get setup_highlight_multimodal_desc =>
      'Sprich freihändig mit lokaler Spracherkennung oder füge Fotos und PDFs im Chat hinzu.';

  @override
  String get setup_highlight_tools_title => 'Personas, Speicher & Tools';

  @override
  String get setup_highlight_tools_desc =>
      'Erstelle eigene Assistenten, merke dir Vorlieben über Chats hinweg und verbinde MCP-Tools.';

  @override
  String get setup_highlight_background_title => 'Läuft im Hintergrund weiter';

  @override
  String get setup_highlight_background_desc =>
      'Du kannst problemlos die App wechseln – der Fortschritt bleibt in den Benachrichtigungen.';

  @override
  String get setup_notification_title => 'Download im Hintergrund fortsetzen';

  @override
  String get setup_notification_desc =>
      'LocalMind nutzt eine Benachrichtigung, um den Fortschritt anzuzeigen und den Modell-Download beim App-Wechsel weiterlaufen zu lassen.';

  @override
  String get app_name => 'LocalMind';

  @override
  String get app_tagline => 'Ihre KI. Ihr Gerät. Ihre Regeln.';

  @override
  String get app_version => '1.0.0';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get confirm => 'Bestätigen';

  @override
  String get delete => 'Löschen';

  @override
  String get save => 'Speichern';

  @override
  String get retry => 'Wiederholen';

  @override
  String get close => 'Schließen';

  @override
  String get done => 'Fertig';

  @override
  String get continue_action => 'Weiter';

  @override
  String get skip => 'Überspringen';

  @override
  String get install => 'Installieren';

  @override
  String get download => 'Herunterladen';

  @override
  String get resume => 'Fortsetzen';

  @override
  String get pause => 'Pausieren';

  @override
  String get stop => 'Stoppen';

  @override
  String get edit => 'Bearbeiten';

  @override
  String get preview => 'Vorschau';

  @override
  String get unload => 'Entladen';

  @override
  String get load => 'Laden';

  @override
  String get rename => 'Umbenennen';

  @override
  String get pin => 'Anheften';

  @override
  String get unpin => 'Ablösen';

  @override
  String get share => 'Teilen';

  @override
  String get copy => 'Kopieren';

  @override
  String get copied => 'Kopiert!';

  @override
  String get copied_to_clipboard => 'In Zwischenablage kopiert';

  @override
  String get select => 'Select';

  @override
  String get active => 'Active';

  @override
  String get all => 'Alle';

  @override
  String get none => 'Keine';

  @override
  String get none_selected => 'None selected';

  @override
  String get online => 'Online';

  @override
  String get connected => 'Connected';

  @override
  String get checking => 'Checking';

  @override
  String get offline => 'Offline';

  @override
  String get error => 'Fehler';

  @override
  String get unknown_error => 'Unknown error';

  @override
  String get not_now => 'Not Now';

  @override
  String get enable => 'Enable';

  @override
  String get proceed_anyway => 'Proceed Anyway';

  @override
  String get test_connection => 'Verbindung testen';

  @override
  String get testing => 'Testing...';

  @override
  String get connection_successful => 'Verbindung erfolgreich!';

  @override
  String get connection_failed =>
      'Verbindung fehlgeschlagen. Überprüfen Sie Ihre Einstellungen.';

  @override
  String get connection_failed_unreachable =>
      'Der Server ist nicht erreichbar. Prüfe Adresse und Port, ob der Server im Netzwerk lauscht (nicht nur auf localhost) und ob LocalMind Zugriff auf das lokale Netzwerk hat.';

  @override
  String get connection_failed_timeout =>
      'Der Server hat nicht rechtzeitig geantwortet. Prüfe, ob sich Gerät und Server im selben Netzwerk oder VPN befinden.';

  @override
  String get connection_failed_tls =>
      'Die sichere Verbindung ist fehlgeschlagen. Prüfe das Serverzertifikat oder verwende http://, falls der Server kein HTTPS nutzt.';

  @override
  String connection_failed_unauthorized(int status) {
    return 'Der Server hat die Anfrage abgelehnt (HTTP $status). Prüfe den API-Schlüssel.';
  }

  @override
  String get connection_failed_not_found =>
      'Der Server hat geantwortet, aber nicht unter den erwarteten API-Routen. Prüfe Servertyp, Port und Pfadpräfix.';

  @override
  String connection_failed_status(int status) {
    return 'Der Server hat mit HTTP $status geantwortet.';
  }

  @override
  String get connection_failed_missing_key =>
      'Für diesen Anbieter ist ein API-Schlüssel erforderlich.';

  @override
  String get connection_warning_lmstudio_native =>
      'Verbunden, aber nur über die OpenAI-kompatiblen /v1-Routen. Der Chat nutzt die nativen /api/v1-Routen von LM Studio. Stelle sicher, dass dein Proxy diese weiterleitet.';

  @override
  String get context_length_server_default => 'Serverstandard';

  @override
  String get context_length_use_server_default => 'Serverstandard verwenden';

  @override
  String get save_continue => 'Speichern & Continue';

  @override
  String get save_changes => 'Speichern Changes';

  @override
  String get finish_setup => 'Finish Setup';

  @override
  String get start_new_chat => 'Start New Chat';

  @override
  String get cannot_undo => 'This action cannot be undone.';

  @override
  String get ram_warning => 'RAM Warnung';

  @override
  String get recommended => 'RECOMMENDED';

  @override
  String get may_be_large => 'May be too large for this device';

  @override
  String get calculating => 'Calculating...';

  @override
  String get download_failed => 'Download fehlgeschlagen';

  @override
  String get downloaded => 'Downloaded';

  @override
  String get not_downloaded => 'Not downloaded';

  @override
  String get installed => 'Installed';

  @override
  String get not_installed => 'Not installed';

  @override
  String get loading => 'Wird geladen…';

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
  String get delete_model_title => 'Modell löschen?';

  @override
  String delete_model_body(String name) {
    return 'Möchten Sie $name wirklich löschen?';
  }

  @override
  String delete_model_body_with_size(String name, String size) {
    return 'Möchten Sie $name wirklich löschen? Dadurch werden ca. $size Speicherplatz freigegeben.\n\nSie können dieses Modell später bei Bedarf erneut herunterladen.';
  }

  @override
  String get delete_voice_title => 'Löschen Voice';

  @override
  String delete_voice_body(String name, String size) {
    return 'Möchten Sie wirklich löschen: $name? This will free up approximately $size of space.\n\nYou can download this voice again later if needed.';
  }

  @override
  String get delete_server_title => 'Server löschen?';

  @override
  String delete_server_body(String name) {
    return 'Möchten Sie den Server \"$name\" wirklich löschen? Dies kann nicht rückgängig gemacht werden.';
  }

  @override
  String get delete_conversation_title => 'Unterhaltung löschen?';

  @override
  String delete_conversation_body(String title) {
    return 'Möchten Sie \"$title\" wirklich löschen? Dies kann nicht rückgängig gemacht werden.';
  }

  @override
  String get delete_message_title => 'Löschen message?';

  @override
  String delete_persona_title(String name) {
    return '\"$name\" löschen?';
  }

  @override
  String get delete_persona_body =>
      'Dies kann nicht rückgängig gemacht werden.';

  @override
  String get delete_builtin_persona_body =>
      'This is a built-in persona. You can restore it later from Einstellungen.';

  @override
  String get restore_builtin_personas => 'Restore default personas';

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
    return 'Renaming $done/$total...';
  }

  @override
  String selected_count(int count) {
    return '$count ausgewählt';
  }

  @override
  String get ai_rename_tooltip => 'Rename selected with AI';

  @override
  String get new_chat_in_folder_tooltip => 'New chat in this folder';

  @override
  String total_tokens_count(int count) {
    return '$count Tokens';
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
  String get processing_prompt_label => 'Prompt wird verarbeitet…';

  @override
  String get processing_image_label => 'Bild wird verarbeitet…';

  @override
  String get generating_label => 'Wird generiert…';

  @override
  String get prompts_processed_label => 'Verarbeitete Prompts';

  @override
  String get prompt_processing_indicator_enabled =>
      'Fortschritt der Prompt-Verarbeitung anzeigen';

  @override
  String get prompt_processing_indicator_enabled_desc =>
      'Zeige den Fortschritt der Prompt-Verarbeitung und die Anzahl der pro Chat verarbeiteten Prompts über dem Eingabefeld an.';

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
    return 'Exported $count conversations';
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
  String get clear => 'Leeren';

  @override
  String label_completed(String label) {
    return '$label completed';
  }

  @override
  String error_with_message(String error) {
    return 'Fehler: $error';
  }

  @override
  String preview_failed(String error) {
    return 'Vorschau fehlgeschlagen: $error';
  }

  @override
  String loading_model(String modelId) {
    return 'Lade $modelId…';
  }

  @override
  String model_loaded(String modelId, String backend) {
    return 'Modell geladen: $modelId ($backend)';
  }

  @override
  String get no_model_loaded =>
      'No model loaded. Tap \"Manage On-Device Modelle\" to download and load a model.';

  @override
  String loading_model_error(String error) {
    return 'Fehler: $error';
  }

  @override
  String get delete_conversation => 'Unterhaltung löschen';

  @override
  String get nav_history => 'History';

  @override
  String get nav_servers => 'Server';

  @override
  String get nav_local_models => 'Local Modelle';

  @override
  String get nav_tts => 'Sprachmodelle';

  @override
  String get nav_personas => 'Personas';

  @override
  String get nav_settings => 'Einstellungen';

  @override
  String get nav_new_chat => 'New Chat';

  @override
  String get search_hint => 'Suchen conversations...';

  @override
  String get no_server_selected => 'No server selected';

  @override
  String get switch_server => 'Switch Server';

  @override
  String get switch_server_subtitle => 'Choose a server to connect to';

  @override
  String get manage_servers => 'Manage Servers';

  @override
  String get open_source => 'Open Source';

  @override
  String get open_source_desc => 'LocalMind ist Open-Source-Software.';

  @override
  String get star_on_github => 'Star on GitHub';

  @override
  String get add_more => 'Hinzufügen more';

  @override
  String get on_github => 'on GitHub';

  @override
  String get could_not_open_github =>
      'GitHub konnte nicht geöffnet werden. Bitte versuchen Sie es später erneut.';

  @override
  String get settings_title => 'Einstellungen';

  @override
  String get settings_appearance => 'Erscheinungsbild';

  @override
  String get settings_language => 'Sprache';

  @override
  String get language_system_default => 'Systemstandard';

  @override
  String get settings_tts => 'Text-to-Speech (TTS)';

  @override
  String get settings_android_assistant => 'Android-Assistent';

  @override
  String get assistant_default_title => 'Standard-Sprachassistent';

  @override
  String get assistant_default_description =>
      'Legen Sie Localmind als Ihren Standard-Sprachassistenten auf Android fest.';

  @override
  String get assistant_status_active =>
      'Localmind ist als Standard-Assistent festgelegt';

  @override
  String get assistant_status_available =>
      'Localmind kann als Standard-Assistent festgelegt werden';

  @override
  String get assistant_status_manual =>
      'Öffnen Sie die Systemeinstellungen und wählen Sie Localmind manuell aus';

  @override
  String get assistant_status_unsupported =>
      'Die Standard-Assistenteneinstellung ist nur ab Android 7.0+ verfügbar';

  @override
  String get assistant_status_checking => 'Assistentenstatus wird überprüft…';

  @override
  String get assistant_set_default => 'Standard-Assistent festlegen';

  @override
  String get assistant_open_settings => 'Assistenteneinstellungen öffnen';

  @override
  String assistant_error(Object error) {
    return 'Fehler: $error';
  }

  @override
  String get settings_behavior => 'Verhalten';

  @override
  String get settings_on_device => 'On-Device Inference';

  @override
  String get settings_default_server => 'Standardserver';

  @override
  String get settings_default_persona => 'Standard-Persona';

  @override
  String get settings_default_model => 'Standardmodell';

  @override
  String get settings_default_model_desc =>
      'Automatically selected when you start a new chat.';

  @override
  String get settings_privacy => 'Datenschutz & Daten';

  @override
  String get settings_data_management => 'Data Management';

  @override
  String get settings_about => 'Über LocalMind';

  @override
  String get theme => 'Theme';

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
  String get code_theme_dark => 'Code Theme (Dark)';

  @override
  String get code_theme_light => 'Code Theme (Light)';

  @override
  String get code_theme_desc =>
      'Choose syntax highlighting theme for code blocks.';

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
  String get manage_tts_models => 'Manage TTS Modelle';

  @override
  String get manage_on_device_models => 'Manage On-Device Modelle';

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
  String get show_system_messages => 'Send Default System Prompt';

  @override
  String get show_system_messages_desc =>
      'When no persona is selected, send a default assistant system prompt with each request';

  @override
  String get show_system_messages_in_chat => 'Show System Messages in Chat';

  @override
  String get show_system_messages_in_chat_desc =>
      'Display system messages (e.g. from an imported backup) as visible bubbles in the conversation';

  @override
  String get auto_collapse_thinking => 'Denkprozess automatisch einklappen';

  @override
  String get auto_collapse_thinking_desc =>
      'Denkprozess nach Abschluss der Antwort automatisch einklappen, wenn eine Hauptantwort vorhanden ist';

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
  String get delete_all_conversations => 'Löschen All Conversations';

  @override
  String get reset_settings_defaults => 'Reset Einstellungen to Defaults';

  @override
  String get chat_title => 'LocalMind';

  @override
  String get chat_parameters_tooltip => 'Chat-Parameter';

  @override
  String get change_persona => 'Persona ändern';

  @override
  String get set_persona => 'Persona festlegen';

  @override
  String get remove_persona => 'Entfernen Persona';

  @override
  String get clear_conversation => 'Unterhaltung leeren';

  @override
  String get connection_error => 'Connection error. Check your server.';

  @override
  String get disconnected => 'Disconnected from server.';

  @override
  String get configure => 'Configure';

  @override
  String get select_model => 'Modell auswählen';

  @override
  String get select_persona => 'Persona auswählen';

  @override
  String get manage_personas => 'Manage personas';

  @override
  String get personas_combine_hint =>
      'Select multiple personas in chat to stack their system prompts.';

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
  String get last_error => 'Last Fehler:';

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
  String get copy_markdown => 'Als Markdown kopieren';

  @override
  String get copied_markdown => 'Copied as Markdown';

  @override
  String get read_aloud => 'Vorlesen';

  @override
  String get stop_reading => 'Stop Reading';

  @override
  String get more => 'More';

  @override
  String character_count(int length) {
    return '$length Zeichen';
  }

  @override
  String get edit_message => 'Nachricht bearbeiten';

  @override
  String get edit_message_desc =>
      'Saving will remove the assistant response below and regenerate.';

  @override
  String get save_regenerate => 'Speichern & regenerate';

  @override
  String get chat_settings_title => 'Chat Einstellungen';

  @override
  String get reset_defaults => 'Reset Defaults';

  @override
  String get parameters_tab => 'Parameters';

  @override
  String get mcp_tab => 'MCP';

  @override
  String get temperature => 'Temperatur';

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
      'MCP is disabled globally. Enable it in Einstellungen to use these features.';

  @override
  String get mcp_enable_chat => 'Enable MCP for this chat';

  @override
  String mcp_connection_failed(String error) {
    return 'Verbindung fehlgeschlagen: $error';
  }

  @override
  String get mcp_tools_unsupported_runtime =>
      'Die Laufzeitumgebung dieses Modells unterstützt noch keine Tool-Aufrufe. Wechsle zu einem Gemma-Modell (LiteRT) oder einem Servermodell, um MCP-Tools zu verwenden.';

  @override
  String get auto_execute_tools => 'Auto-execute tools';

  @override
  String get beta_label => 'Beta';

  @override
  String get experimental_label => 'Experimental';

  @override
  String get add_ephemeral_mcp => 'Hinzufügen Ephemeral MCP Server';

  @override
  String get mcp_label_placeholder => 'Label';

  @override
  String get mcp_url_placeholder => 'URL (https://...)';

  @override
  String get active_integrations => 'Active Integrations';

  @override
  String get import_mcp_json => 'Import JSON';

  @override
  String get import_mcp_json_dialog_title => 'Import MCP Config JSON';

  @override
  String get import_mcp_json_instructions =>
      'Copy your mcpServers JSON directly from LM Studio (mcp.json) or paste a plugin array below:';

  @override
  String get import_mcp_json_placeholder =>
      'Paste mcpServers JSON or plugin list here...';

  @override
  String mcp_import_success(int count) {
    return '$count Integration(en) erfolgreich importiert';
  }

  @override
  String get mcp_import_failed => 'No valid MCP integrations found in JSON';

  @override
  String get enable_notifications => 'Enable Notifications';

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
  String get conversation_yesterday => 'Yesterday';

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
  String get no_results_found => 'No results found';

  @override
  String get no_conversations_yet => 'No conversations yet';

  @override
  String get try_different_search => 'Try a different search term';

  @override
  String get start_new_conversation => 'Start a new conversation';

  @override
  String get rename_conversation => 'Unterhaltung umbenennen';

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
  String get onboarding_choose_language => 'Wählen Sie Ihre Sprache';

  @override
  String get onboarding_choose_language_desc =>
      'Sie können dies später jederzeit in den Einstellungen ändern.';

  @override
  String get onboarding_localmind => 'LOCALMIND';

  @override
  String get onboarding_connect_server => 'Connect Your\nServer';

  @override
  String get onboarding_connect_desc =>
      'Geben Sie die Verbindungsdetails für Ihren KI-Server ein.';

  @override
  String get openai_compatible_api => 'OpenAI-compatible API';

  @override
  String get https_requires_ssl => 'HTTPS requires SSL';

  @override
  String get most_local_setups_use_http => 'Most local setups use http://';

  @override
  String get onboarding_welcome => 'Willkommen bei LocalMind';

  @override
  String get server_type_on_device => 'Auf dem Gerät';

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
  String get ready_continue => 'BEREIT ZUM FORTFAHREN';

  @override
  String get waiting_selection => 'WAITING FOR SELECTION';

  @override
  String get setup_connection => 'Setup Connection';

  @override
  String setup_connection_desc(String server) {
    return 'Configure your $server server to start chatting.';
  }

  @override
  String get server_name => 'Servername';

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
  String get save_server => 'Speichern Server';

  @override
  String get server_updated => 'Server updated';

  @override
  String get server_added => 'Server added';

  @override
  String get download_model_title => 'Download a Modell';

  @override
  String get download_model_desc =>
      'Choose a model to download.\nIt will run locally on your device.';

  @override
  String get no_model_downloaded_title => 'Kein Modell heruntergeladen';

  @override
  String get no_model_downloaded_desc =>
      'Für die lokale KI-Nutzung musst du mindestens ein Modell herunterladen oder auswählen. Du kannst jetzt ein Modell auswählen oder diesen Schritt überspringen und später in den Einstellungen eines herunterladen.';

  @override
  String get choose_a_model => 'Modell auswählen';

  @override
  String get skip_for_now => 'Jetzt überspringen';

  @override
  String get download_in_progress_title => 'Download läuft';

  @override
  String get download_in_progress_desc =>
      'Ein Modell wird gerade heruntergeladen. Du kannst warten, bis der Download abgeschlossen ist, oder im Hintergrund fortfahren.';

  @override
  String get wait_for_download => 'Warten';

  @override
  String get continue_anyway => 'Trotzdem fortfahren';

  @override
  String get download_model_required_hint =>
      'Für den lokalen Chat ist mindestens ein heruntergeladenes Modell erforderlich.';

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
  String get choose_theme => 'Choose Theme';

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
  String get notification_benefit_downloads => 'Modell download progress';

  @override
  String get notification_benefit_completions => 'Generation completions';

  @override
  String get notification_benefit_background => 'Background tasks status';

  @override
  String get allow_notifications => 'Allow Notifications';

  @override
  String get servers_title => 'Servers';

  @override
  String get no_servers_yet => 'No Servers Yet';

  @override
  String get no_servers_desc =>
      'Hinzufügen your first server to start chatting with AI models.';

  @override
  String get add_server => 'Server hinzufügen';

  @override
  String switched_to_server(String name) {
    return 'Switched to $name';
  }

  @override
  String get edit_server => 'Server bearbeiten';

  @override
  String get add_server_title => 'Hinzufügen Server';

  @override
  String get server_type_label => 'Server Type';

  @override
  String get server_icon_label => 'Server Icon';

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
  String get select_icon => 'Select Icon';

  @override
  String get select_icon_desc => 'Choose an icon for your server';

  @override
  String get search_icons_hint => 'Suchen icons...';

  @override
  String get server_icon_stack => 'Server Stack';

  @override
  String get server_icon_stack2 => 'Server Stack 02';

  @override
  String get server_icon_stack3 => 'Server Stack 03';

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
  String get server_icon_settings1 => 'Einstellungen 01';

  @override
  String get server_icon_settings2 => 'Einstellungen 02';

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
  String get persona_category_general => 'Allgemein';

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
  String get clone_edit => 'Clone & Bearbeiten';

  @override
  String get builtin_badge => 'Built-in';

  @override
  String get no_personas_found => 'No personas found';

  @override
  String get no_personas_desc =>
      'Create your first persona to customize AI behavior.';

  @override
  String get edit_persona => 'Persona bearbeiten';

  @override
  String get create_persona => 'Persona erstellen';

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
  String get system_prompt => 'System-Prompt';

  @override
  String character_count_max(int currentLen) {
    return '$currentLen/4000';
  }

  @override
  String get no_prompt_placeholder => 'No prompt yet...';

  @override
  String get prompt_hint => 'You are a helpful assistant...';

  @override
  String get prompt_required => 'System prompt is required';

  @override
  String get prompt_max_chars => 'Max 4000 characters';

  @override
  String prompt_length_warning(int count) {
    return 'Lange Prompts ($count Zeichen) beanspruchen mehr vom Kontextfenster des Modells und können Antworten verlangsamen oder bei kleineren Modellen Fehler verursachen.';
  }

  @override
  String get advanced_settings => 'Erweitert Einstellungen';

  @override
  String get temperature_label => 'Temperature (0.0-2.0)';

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
  String get tts_models_title => 'Text To Speech Modelle';

  @override
  String get always_available => 'Always available';

  @override
  String get tts_system_desc =>
      'Uses your device\'s built-in text-to-speech engine.\nNo downloads required. Voice selection uses your device\'s system settings.';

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
  String get on_device_models_title => 'On-Device Modelle';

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
      'This model is gated on Hugging Face. Hinzufügen a token in Einstellungen → On-Device Inference to download it.';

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
      'Lokal auf Ihrem Computer oder im Netzwerk ausgeführt';

  @override
  String get server_type_on_device_desc =>
      'Modelle direkt auf diesem Gerät ausführen';

  @override
  String get server_type_lm_studio_desc =>
      'Verbindung zur lokalen LM Studio Entwickler-API';

  @override
  String get available_models => 'Available Modelle';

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
  String get select_model_title => 'Modell auswählen';

  @override
  String get refresh_models => 'Refresh models';

  @override
  String get search_models_hint => 'Suchen models...';

  @override
  String get no_server_connected => 'No server connected';

  @override
  String get add_server_first =>
      'Hinzufügen a server first to see available models.';

  @override
  String get failed_load_models => 'Fehlgeschlagen beim load models';

  @override
  String get no_models_available => 'Keine Modelle verfügbar';

  @override
  String no_models_match(String searchQuery) {
    return 'No models match \"$searchQuery\"';
  }

  @override
  String model_load_failed(String error) {
    return 'Fehlgeschlagen beim load model: $error';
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
    return 'Fehlgeschlagen beim unload model: $error';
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
  String get branch_chat => 'Chat verzweigen';

  @override
  String get branch_chat_desc => 'Start a new conversation from this message';

  @override
  String get edit_assistant_message_desc =>
      'Bearbeiten the assistant response text.';

  @override
  String switch_to_model(String modelName, Object model) {
    return 'Switch to $modelName';
  }

  @override
  String download_notification_title(String modelName) {
    return 'Downloading $modelName...';
  }

  @override
  String get download_complete_notification => 'Download abgeschlossen!';

  @override
  String download_complete_body(String modelName) {
    return '$modelName has been downloaded successfully.';
  }

  @override
  String download_failed_notification(String error) {
    return 'Download fehlgeschlagen: $error';
  }

  @override
  String download_failed_body(String modelName) {
    return 'Fehlgeschlagen beim download $modelName.';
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
  String get select_model_hint => 'Wählen Sie ein Modell to start chatting';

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
      'Note: The other TTS services support background playback as native audio.';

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
  String get gguf_import_failed => 'Fehlgeschlagen beim import GGUF model';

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
      'Requires a Hugging Face token. Hinzufügen one in Einstellungen if this GGUF is gated or private.';

  @override
  String get gguf_downloading => 'Downloading GGUF';

  @override
  String get gguf_preparing => 'Preparing';

  @override
  String get gguf_preparing_download => 'Preparing download...';

  @override
  String get gguf_cancel_import => 'Abbrechen import';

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
  String get gguf_vision_projector => 'Bildprojektor';

  @override
  String get gguf_attach_projector => 'Bildprojektor hinzufügen';

  @override
  String get gguf_change_projector => 'Bildprojektor ändern';

  @override
  String get gguf_remove_projector => 'Projektor entfernen';

  @override
  String get gguf_projector_attached => 'Bildprojektor hinzugefügt';

  @override
  String get gguf_projector_removed => 'Bildprojektor entfernt';

  @override
  String gguf_projector_auto_detected(String name) {
    return 'Bildprojektor automatisch erkannt und verknüpft: $name';
  }

  @override
  String get gguf_is_projector_file =>
      'Die ausgewählte Datei ist ein Bildprojektor (mmproj), kein eigenständiges Modell.';

  @override
  String get gguf_projector_url_label =>
      'Bildprojektor-URL (optionale mmproj-Datei)';

  @override
  String get gguf_projector_url_hint =>
      'https://huggingface.co/.../mmproj-...gguf';

  @override
  String get gguf_vision_not_supported_error =>
      'Das aktive Modell unterstützt keine Bildanhänge. Füge einen Bildprojektor (mmproj) hinzu oder wähle ein Modell mit Bildunterstützung.';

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
  String get tool_status_failed => 'Fehlgeschlagen';

  @override
  String get model_favorite_toggle => 'Toggle favorite';

  @override
  String get model_set_default => 'Set as default model';

  @override
  String get model_clear_default => 'Entfernen as default model';

  @override
  String get model_default_badge => 'Default';

  @override
  String get model_note_label => 'Note';

  @override
  String get model_note_hint => 'Hinzufügen a note about this model…';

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
      'Restore your last open conversation when reopening the app.';

  @override
  String get export_all_data => 'Export all data';

  @override
  String get import_all_data => 'Import all data';

  @override
  String get export_data_success => 'Backup exported successfully';

  @override
  String get import_data_success => 'Backup imported successfully';

  @override
  String import_data_failed(String error) {
    return 'Fehlgeschlagen beim import backup: $error';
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
  String get move_to_folder => 'In Ordner verschieben';

  @override
  String get remove_from_folder => 'Entfernen from folder';

  @override
  String get create_folder => 'Create folder';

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
  String get search_message_contents => 'Suchen message contents';

  @override
  String get message_search_results => 'Message matches';

  @override
  String get saved_messages_title => 'Saved Messages';

  @override
  String get nav_saved_messages => 'Saved Messages';

  @override
  String get saved_messages_empty =>
      'No saved messages yet. Bookmark a message from its options menu.';

  @override
  String get save_message => 'Nachricht speichern';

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
  String get no_response => 'No response';

  @override
  String get export => 'Export';

  @override
  String get import => 'Import';

  @override
  String get conversations_label => 'Conversations';

  @override
  String get personas_label => 'Personas';

  @override
  String get settings_label => 'Einstellungen';

  @override
  String get export_conversation => 'Unterhaltung exportieren';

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
      'Speichern message in temporary chat?';

  @override
  String get temporary_chat_save_warning_body =>
      'This chat is temporary and hidden from history. The saved message will still appear in Saved Messages.';

  @override
  String get save_to_history => 'Speichern to history';

  @override
  String get share_conversation => 'Unterhaltung teilen';

  @override
  String get download_tts_audio => 'Download audio';

  @override
  String get tts_download_unavailable =>
      'Download is only available for Piper and Kitten TTS';

  @override
  String get tts_download_no_audio => 'No audio available to download yet';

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
      'Choose a saved message to add to your input';

  @override
  String get model_info => 'Modell info';

  @override
  String get model_name => 'Modell name';

  @override
  String get model_identifier => 'Identifier';

  @override
  String get model_capabilities => 'Capabilities';

  @override
  String get model_api_pricing => 'API pricing (per 1M tokens)';

  @override
  String get not_available => 'Not available';

  @override
  String get save_message_folders => 'Speichern message';

  @override
  String get remove_from_saved => 'Entfernen from saved';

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
  String get attach_shortcut_camera => 'Kamera';

  @override
  String get attach_shortcut_images => 'Photos';

  @override
  String get attach_shortcut_documents => 'Files';

  @override
  String get attach_shortcut_saved => 'Saved';

  @override
  String get add_attachment => 'Hinzufügen attachment';

  @override
  String get add_to_chat => 'Hinzufügen to chat';

  @override
  String get choose_what_to_attach => 'What would you like to add?';

  @override
  String get choose_attachment_subtitle =>
      'Pick a source to attach to your message';

  @override
  String get photo_permission_denied =>
      'Photo access is required to attach images';

  @override
  String get select_model_prompt => 'Select model';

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
  String get lm_studio_model_search_hint => 'Suchen models by name or author…';

  @override
  String get lm_studio_staff_picks => 'Staff picks';

  @override
  String get lm_studio_community_models => 'Community models';

  @override
  String get lm_studio_no_models => 'Keine Modelle gefunden';

  @override
  String lm_studio_models_count(int count) {
    return '$count models';
  }

  @override
  String get lm_studio_browse_models => 'Browse & download';

  @override
  String get lm_studio_model_search => 'LMS Modell Suchen';

  @override
  String get lm_studio_downloads_title => 'Downloads';

  @override
  String get lm_studio_choose_quant => 'Choose a download option';

  @override
  String get lm_studio_use_default_quant => 'Use default';

  @override
  String get lm_studio_recommended => 'Recommended';

  @override
  String get lm_studio_clear_downloads => 'Clear finished';

  @override
  String get lm_studio_no_downloads => 'No downloads yet';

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
  String get openrouter_pricing_free => 'Free';

  @override
  String openrouter_pricing_tooltip(String input, String output) {
    return 'Input $input / Output $output per 1M tokens';
  }

  @override
  String get lm_studio_download_options => 'Download options';

  @override
  String get lm_studio_download => 'Download';

  @override
  String lm_studio_download_size(String size) {
    return 'Download $size';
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
  String get reasoning_effort_xhigh => 'X-High';

  @override
  String get reasoning_effort_max => 'Max';

  @override
  String get reasoning_effort_off => 'Off';

  @override
  String get could_not_read_file => 'Could not read file';

  @override
  String get server_offline => 'Server Offline';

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
  String get privacy_policy => 'Privacy Policy';

  @override
  String get cloud_sync => 'S3 Cloud Sync';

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
  String get crash_report_copied => 'In Zwischenablage kopiert';

  @override
  String get report_a_problem => 'Problem melden';

  @override
  String get rename_folder => 'Ordner umbenennen';

  @override
  String get delete_folder => 'Ordner löschen';

  @override
  String get delete_folder_title => 'Ordner löschen?';

  @override
  String delete_folder_body(String name) {
    return 'Möchten Sie den Ordner \"$name\" wirklich löschen? Enthaltene Unterhaltungen oder gespeicherte Nachrichten werden nach \"Unsortiert\" verschoben. Dies kann nicht rückgängig gemacht werden.';
  }

  @override
  String get folder_name_required => 'Bitte geben Sie einen Ordnernamen ein';

  @override
  String get model_required_toast => 'Sie müssen zuerst ein Modell auswählen';

  @override
  String get settings_concise_voice_responses =>
      'Prägnante Sprachmodus-Antworten';

  @override
  String get settings_concise_voice_responses_desc =>
      'Halten Sie LLM-Antworten im Sprachmodus kurz (1 kurzer Absatz) und stellen Sie Nachfragen.';

  @override
  String get s3_connection_succeeded => 'S3-Verbindung erfolgreich.';

  @override
  String failed_to_open_url(String error) {
    return 'URL konnte nicht geöffnet werden: $error';
  }

  @override
  String failed_to_copy(String error) {
    return 'Kopieren fehlgeschlagen: $error';
  }

  @override
  String get file_explorer_not_found =>
      'Kein Datei-Explorer gefunden. Stelle sicher, dass auf deinem Gerät eine Dateimanager-App installiert und aktiviert ist.';

  @override
  String export_data_failed(String error) {
    return 'Sicherung konnte nicht exportiert werden: $error';
  }

  @override
  String file_pick_failed(String error) {
    return 'Datei konnte nicht ausgewählt werden: $error';
  }

  @override
  String image_pick_failed(String error) {
    return 'Bild konnte nicht ausgewählt werden: $error';
  }

  @override
  String get calendar_access => 'Kalenderzugriff';

  @override
  String get calendar_access_desc =>
      'Der KI erlauben, Kalendertermine zu lesen und zu erstellen';

  @override
  String get calendar_permission_denied =>
      'Kalenderzugriff verweigert. Erlaube den Zugriff in den Geräteeinstellungen.';

  @override
  String get location_access => 'Standortzugriff';

  @override
  String get location_access_desc =>
      'Der KI erlauben, deinen aktuellen Standort mit Ortsnamen abzurufen';

  @override
  String get location_permission_denied =>
      'Standortzugriff verweigert. Erlaube den Zugriff in den Geräteeinstellungen.';

  @override
  String get builtin_ai_not_supported =>
      'Die integrierte KI wird auf diesem Gerät nicht unterstützt.';

  @override
  String get builtin_ai_unsupported_desc =>
      'Die Hardware oder das Betriebssystem deines Geräts unterstützt keine integrierte System-KI auf dem Gerät (z. B. Gemini Nano / Apple Intelligence). Wähle stattdessen ein herunterladbares Modell.';

  @override
  String get builtin_ai_unsupported_chip => 'Nicht unterstützt';

  @override
  String get builtin_ai_enable => 'Aktivieren';

  @override
  String get model_reasoning_default => 'Modellstandard';

  @override
  String get model_reasoning_on => 'Ein';

  @override
  String get model_reasoning_help =>
      'Gilt für die nächste Antwort. Aus deaktiviert das Denken, sofern die Chatvorlage des Modells dies unterstützt.';

  @override
  String get model_reasoning_save_error =>
      'Denkmodus konnte nicht gespeichert werden. Bitte erneut versuchen.';

  @override
  String get on_device_engine_failed_error =>
      'Das On-Device-Modell reagiert nicht mehr, meist weil die Unterhaltung das Kontextfenster überschritten hat. Das Modell wird neu geladen. Versuche es erneut, starte einen neuen Chat oder erhöhe die Kontextlänge in den Einstellungen.';

  @override
  String get stt_error_no_match =>
      'Keine Sprache erkannt. Tippe, um es erneut zu versuchen.';

  @override
  String get stt_error_speech_timeout =>
      'Keine Sprache erkannt. Tippe, um es erneut zu versuchen.';

  @override
  String get stt_error_permission => 'Mikrofonberechtigung verweigert.';

  @override
  String get stt_error_busy =>
      'Die Spracherkennung ist beschäftigt. Bitte versuche es erneut.';

  @override
  String get stt_error_network =>
      'Netzwerkfehler. Bitte prüfe deine Verbindung und versuche es erneut.';

  @override
  String get stt_error_audio =>
      'Fehler bei der Audioaufnahme. Bitte prüfe dein Mikrofon.';

  @override
  String get stt_error_client =>
      'Der Spracherkennungsdienst konnte nicht gestartet werden. Stelle sicher, dass eine Spracheingabe-App installiert und als Standard-Spracherkennung festgelegt ist, und versuche es erneut.';

  @override
  String get stt_error_language =>
      'Die Spracherkennung auf diesem Gerät unterstützt deine Sprache nicht.';

  @override
  String get stt_error_unavailable =>
      'Auf diesem Gerät wurde kein Spracherkennungsdienst gefunden. Installiere eine Spracheingabe-App (zum Beispiel FUTO Voice Input) und lege sie als Standard-Spracherkennung fest.';

  @override
  String stt_error_generic(String code) {
    return 'Fehler bei der Spracherkennung: $code';
  }

  @override
  String get send_temperature_to_api => 'Temperatur senden';

  @override
  String get send_top_p_to_api => 'Top P senden';

  @override
  String get send_sampling_params_desc =>
      'Für Anbieter oder Modelle deaktivieren, die diesen Parameter ablehnen (z. B. einige Reasoning-Modelle). Gilt für alle Chats mit Remote-Servern.';

  @override
  String get default_system_prompt => 'Standard-Systemprompt';

  @override
  String get default_system_prompt_desc =>
      'Wird für Chats ohne Persona und ohne eigenen Systemprompt verwendet.';

  @override
  String get default_system_prompt_hint => 'Du bist ein hilfreicher Assistent…';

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
    return 'Antwort in „$title“ läuft noch. Du kannst hier senden, sobald sie fertig ist. Tippen zum Öffnen.';
  }

  @override
  String get background_generation_notice_untitled =>
      'Ein anderer Chat antwortet noch. Du kannst hier senden, sobald er fertig ist. Tippen zum Öffnen.';

  @override
  String background_generation_notice_info(String title) {
    return 'Antwort in „$title“ im Hintergrund. Tippen zum Öffnen.';
  }

  @override
  String get background_generation_notice_info_untitled =>
      'Ein anderer Chat antwortet im Hintergrund. Tippen zum Öffnen.';

  @override
  String background_generation_notice_multiple(int count) {
    return '$count Chats antworten im Hintergrund.';
  }

  @override
  String get background_generation_chat_untitled => 'Chat ohne Titel';

  @override
  String get model_loaded_status => 'Geladen';

  @override
  String get new_chat_title => 'Frag einfach.';

  @override
  String get new_chat_on_device_headline => 'Alles bleibt auf diesem Telefon.';

  @override
  String get new_chat_on_device_detail =>
      'Antworten entstehen direkt hier – kein Upload, kein Konto, funktioniert offline.';

  @override
  String new_chat_self_hosted_headline(String server) {
    return 'Antwortet: $server.';
  }

  @override
  String get new_chat_self_hosted_detail =>
      'Nachrichten gehen an deinen eigenen Server, nicht an Dritte.';

  @override
  String new_chat_endpoint_detail(String server) {
    return 'Nachrichten werden an $server gesendet, einen OpenAI-kompatiblen Endpunkt.';
  }

  @override
  String get new_chat_cloud_headline => 'Antworten aus der Cloud.';

  @override
  String new_chat_router_detail(String provider) {
    return 'Nachrichten werden an $provider und den Modellanbieter gesendet, an den es weiterleitet.';
  }

  @override
  String get new_chat_ollama_cloud_detail =>
      'Nachrichten werden an den Cloud-Dienst von Ollama gesendet.';

  @override
  String get new_chat_no_server_headline => 'Wähle ein Modell, um zu starten.';

  @override
  String get new_chat_no_server_detail =>
      'Führe eines auf diesem Telefon aus oder verbinde einen Server.';

  @override
  String get new_chat_works_offline => 'Funktioniert offline';

  @override
  String get new_chat_no_model => 'Kein Modell ausgewählt';

  @override
  String get new_chat_not_connected => 'Nicht verbunden';

  @override
  String get attach_send_as_assistant => 'Als Assistent senden';

  @override
  String get attach_send_as_assistant_desc =>
      'Fügt deine Nachricht als Antwort hinzu; es wird nichts generiert.';

  @override
  String get chat_input_hint_assistant => 'Antwort des Assistenten schreiben';

  @override
  String get settings_section_general => 'Allgemein';

  @override
  String get settings_section_chat => 'Chat';

  @override
  String get settings_section_voice => 'Stimme';

  @override
  String get settings_section_models => 'Modelle';

  @override
  String get settings_section_data => 'Datenschutz & Daten';

  @override
  String get settings_search_hint => 'Einstellungen durchsuchen';

  @override
  String get settings_more_chat_options => 'Weitere Chat-Optionen';

  @override
  String get settings_group_replies => 'Antworten';

  @override
  String get settings_group_prompt => 'Systemprompt & Parameter';

  @override
  String get settings_group_composer => 'Eingabefeld';

  @override
  String get sidebar_section_chats => 'Chats';

  @override
  String get sidebar_section_models => 'Modelle';

  @override
  String get sidebar_section_app => 'App';

  @override
  String get add_models_button => 'Modelle hinzufügen';

  @override
  String get curated_models_title => 'Empfohlene Modelle';

  @override
  String curated_models_count(Object count) {
    return '$count Modelle';
  }

  @override
  String get your_models_title => 'Deine Modelle';

  @override
  String your_models_count(Object count) {
    return '$count hinzugefügt';
  }

  @override
  String get remove_model_from_list => 'Aus Liste entfernen';

  @override
  String get delete_model_file_first => 'Zuerst Modelldatei löschen';

  @override
  String get add_model_title => 'Modell hinzufügen';

  @override
  String get add_model_gguf_tab => 'GGUF';

  @override
  String get add_model_litert_tab => 'LiteRT';

  @override
  String get add_model_gguf_url_label => 'Hugging Face-GGUF-URL';

  @override
  String get add_model_litert_url_label => 'Hugging Face-LiteRT-URL';

  @override
  String get add_model_add_from_url => 'Über URL hinzufügen';

  @override
  String get add_model_pick_local_file => 'Lokale Datei auswählen';

  @override
  String get add_model_search_gguf => 'GGUF-Modelle suchen';

  @override
  String get add_model_search_litert => 'LiteRT-Modelle suchen';

  @override
  String get add_model_searching => 'Suche läuft...';

  @override
  String get add_model_search => 'Suchen';

  @override
  String get add_model_loading_files => 'Dateien werden geladen...';

  @override
  String get add_model_cancel => 'Abbrechen';

  @override
  String add_model_files_in(Object repo) {
    return 'Dateien in $repo';
  }

  @override
  String get add_model_no_gguf_files => 'Keine GGUF-Dateien gefunden.';

  @override
  String get add_model_no_litert_files => 'Keine LiteRT-Dateien gefunden.';

  @override
  String get add_model_added => 'Hinzugefügt';

  @override
  String get add_model_add => 'Hinzufügen';

  @override
  String get add_model_gguf_added => 'GGUF-Modell hinzugefügt';

  @override
  String get add_model_litert_added => 'LiteRT-Modell hinzugefügt';

  @override
  String add_model_file_added(Object name) {
    return '$name hinzugefügt';
  }

  @override
  String get add_model_already_added => 'Modell bereits hinzugefügt';

  @override
  String get model_still_stopping =>
      'Das Modell wird noch angehalten. Bitte warten Sie, bevor Sie es erneut versuchen.';

  @override
  String get localApiTitle => 'Lokale API';

  @override
  String get localApiIntro =>
      'Verwende dein geladenes Modell in anderen Apps über eine OpenAI-kompatible API. Starte den Server, bevor du zu einer anderen App wechselst.';

  @override
  String get localApiRunning => 'Lokale API läuft';

  @override
  String get localApiStopped => 'Server angehalten';

  @override
  String get localApiStarting => 'Server wird gestartet…';

  @override
  String get localApiStopping => 'Server wird angehalten…';

  @override
  String get localApiRotating => 'API-Schlüssel wird ersetzt…';

  @override
  String get localApiModelRequired =>
      'Lade zuerst ein heruntergeladenes LiteRT- oder importiertes GGUF-Modell.';

  @override
  String get localApiInvalidPort =>
      'Gib einen Port zwischen 1024 und 65535 ein.';

  @override
  String get localApiStartFailed =>
      'Android konnte den Server nicht starten. Versuche es erneut, während LocalMind geöffnet ist.';

  @override
  String get localApiPortUnavailable =>
      'Dieser Port kann nicht verwendet werden. Versuche es mit einem anderen Port.';

  @override
  String get localApiKeyFailed =>
      'Auf den API-Schlüssel konnte nicht zugegriffen werden.';

  @override
  String get localApiModelId => 'Modell-ID';

  @override
  String get localApiTextAndTools => 'Text und Tool-Aufrufe';

  @override
  String get localApiTextOnly => 'Nur Text';

  @override
  String get localApiPort => 'Port';

  @override
  String get localApiLan => 'Andere Geräte im lokalen Netzwerk zulassen';

  @override
  String get localApiLanHint =>
      'Verwende diese Option nur in einem vertrauenswürdigen Netzwerk. HTTP verschlüsselt weder Prompts noch den API-Schlüssel.';

  @override
  String get localApiStart => 'Server starten';

  @override
  String get localApiStop => 'Server anhalten';

  @override
  String get localApiUrl => 'Basis-URL für dieses Gerät';

  @override
  String get localApiLanUrl => 'Basis-URL im lokalen Netzwerk';

  @override
  String get localApiNoLan =>
      'Keine Adresse für das lokale Netzwerk verfügbar.';

  @override
  String get localApiKey => 'API-Schlüssel';

  @override
  String get localApiShowKey => 'API-Schlüssel anzeigen';

  @override
  String get localApiHideKey => 'API-Schlüssel ausblenden';

  @override
  String get localApiRotateKey => 'API-Schlüssel ersetzen';

  @override
  String get localApiRotateHint =>
      'Der aktuelle Schlüssel funktioniert dann nicht mehr. Aktualisiere den Schlüssel in deinen verbundenen Apps.';

  @override
  String localApiCopy(String label) {
    return '$label kopieren';
  }

  @override
  String get localApiCopied => 'In die Zwischenablage kopiert';

  @override
  String get image_generation => 'Bildgenerierung';

  @override
  String get image_model_ids => 'Bildmodell-IDs';

  @override
  String get image_model_ids_hint =>
      'Eigene IDs durch Kommas oder Zeilenumbrüche trennen.';

  @override
  String get image_generation_prompt =>
      'Beschreibe das Bild, das du erstellen möchtest';

  @override
  String get image_generation_temporary =>
      'Bilder lassen sich in gespeicherten Chats erstellen. Starte einen gespeicherten Chat, um ein Bild zu erstellen.';

  @override
  String get image_generation_remove_attachments =>
      'Entferne die Anhänge, bevor du ein Bild erstellst.';

  @override
  String get image_generation_unavailable =>
      'Dieser Server oder dieses Modell bietet keine kompatible Images API. Prüfe die Server-URL und die Modell-ID.';

  @override
  String get image_generation_auth =>
      'Prüfe den API-Schlüssel und ob er auf dieses Bildmodell zugreifen kann.';

  @override
  String get image_generation_quota =>
      'Der Anbieter hat das Rate-Limit oder Kontingent erreicht. Prüfe dein Konto, bevor du es erneut versuchst.';

  @override
  String get image_generation_rejected =>
      'Der Anbieter hat die Bildanfrage abgelehnt. Prüfe den Prompt und versuche es erneut.';

  @override
  String get image_generation_timeout =>
      'Zeitüberschreitung bei der Bildgenerierung. Versuche es erneut, wenn der Anbieter verfügbar ist.';

  @override
  String get image_generation_invalid =>
      'Der Anbieter hat ein ungültiges oder nicht unterstütztes Bild zurückgegeben.';

  @override
  String get image_generation_failed =>
      'Bild konnte nicht generiert werden. Prüfe die Verbindung und versuche es erneut.';

  @override
  String get image_generation_save_failed =>
      'Generiertes Bild konnte nicht gespeichert werden. Prüfe den verfügbaren Speicherplatz und versuche es erneut.';

  @override
  String get image_generation_share => 'Bild teilen';

  @override
  String get onDeviceSearchModels => 'Modelle suchen';

  @override
  String get onDeviceSearching => 'Suche läuft...';

  @override
  String get onDeviceSearch => 'Suchen';

  @override
  String get onDeviceModelTypeBoth => 'Beide';

  @override
  String get onDeviceModelTypeLitert => 'LiteRT';

  @override
  String get onDeviceModelTypeGguf => 'llama.cpp (GGUF)';

  @override
  String get onDeviceModelTypeNone => 'Keine';

  @override
  String get onDeviceModalityAll => 'Alle';

  @override
  String get onDeviceModalityText => 'Text';

  @override
  String get onDeviceModalityVision => 'Bild';

  @override
  String get onDeviceModalityAudio => 'Audio';

  @override
  String get onDeviceModalityEmbedding => 'Embedding';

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
  String get onDeviceMinParam => 'Min. B';

  @override
  String get onDeviceMaxParam => 'Max. B';

  @override
  String get onDeviceIncludeUnknownSizes => 'Unbekannte Größen einschließen';

  @override
  String get onDeviceSplitModels => 'Geteilte Modelle';

  @override
  String get onDeviceImportFromUrl => 'Über URL importieren';

  @override
  String get onDeviceImportFromDevice => 'Import from device';

  @override
  String get onDeviceAddModelFromUrl => 'Modell über URL hinzufügen';

  @override
  String get onDeviceHuggingFaceUrl => 'Hugging Face-URL';

  @override
  String get onDeviceUpdateAvailable => 'Update verfügbar';

  @override
  String get onDeviceCheckForUpdates => 'Nach Updates suchen';

  @override
  String get onDeviceAdded => 'Hinzugefügt';

  @override
  String get onDeviceSplitModel => 'Modell aufteilen';

  @override
  String get onDevicePickGguf => 'GGUF auswählen';

  @override
  String get onDevicePickLitert => 'LiteRT auswählen';

  @override
  String onDeviceUnknownSizeHidden(int count) {
    return '$count Modelle mit unbekannter Größe ausgeblendet';
  }

  @override
  String get onDeviceSortBy => 'Sortieren nach';

  @override
  String get onDeviceSortTrending => 'Im Trend';

  @override
  String get onDeviceSortMostLikes => 'Meiste Likes';

  @override
  String get onDeviceSortMostDownloads => 'Meiste Downloads';

  @override
  String get onDeviceSortRecentlyCreated => 'Kürzlich erstellt';

  @override
  String get onDeviceSortRecentlyUpdated => 'Kürzlich aktualisiert';

  @override
  String get onDeviceSortMostParameters => 'Meiste Parameter';

  @override
  String get onDeviceSortLeastParameters => 'Wenigste Parameter';

  @override
  String get onDeviceSortParamHint =>
      'Die Parametersortierung ordnet die 100 meist heruntergeladenen Treffer neu';

  @override
  String get conversation_tags => 'Tags';

  @override
  String get conversation_tags_desc =>
      'Ordne Chats nach Thema. Ein Chat kann zusätzlich zu einem Ordner mehrere Tags haben.';

  @override
  String get conversation_tags_add_hint => 'Tag eingeben, dann Enter drücken';

  @override
  String get conversation_tags_existing => 'Deine Tags';

  @override
  String get conversation_tags_add => 'Tags hinzufügen';

  @override
  String get conversation_tags_edit => 'Tags bearbeiten';

  @override
  String get turn_instruction_title => 'Anweisung für die nächste Antwort';

  @override
  String get turn_instruction_desc =>
      'Gilt nur für deine nächste Nachricht, zusätzlich zum Prompt des Chats.';

  @override
  String get turn_instruction_hint => 'z. B. Antworte in drei Stichpunkten';

  @override
  String get turn_instruction_remove => 'Anweisung entfernen';

  @override
  String get turn_instruction_chip_label => 'Nächste Antwort:';

  @override
  String get read_images_on_device => 'Fotos für reine Textmodelle lesen';

  @override
  String get read_images_on_device_desc =>
      'Wenn ein On-Device-Modell keine Bilder sehen kann, werden Text und Objekte in deinem Foto auf diesem Gerät erkannt und als Text gesendet. Nichts verlässt dein Telefon.';

  @override
  String get web_search_title => 'Websuche';

  @override
  String get web_search_enable_desc =>
      'Chats dürfen im Web nachschlagen. Deine Suchbegriffe gehen an den gewählten Anbieter, Seiten werden von diesem Gerät abgerufen. Standardmäßig aus.';

  @override
  String get web_search_provider => 'Suchanbieter';

  @override
  String get web_search_searxng_url => 'SearXNG-Adresse';

  @override
  String get web_search_searxng_hint => 'https://searx.example.com';

  @override
  String get web_search_searxng_help =>
      'Nutze deine eigene SearXNG-Instanz. Aktiviere in deren settings.yml unter search → formats das JSON-Format.';

  @override
  String get web_search_api_key => 'API-Schlüssel';

  @override
  String get web_search_api_key_saved =>
      'Ein Schlüssel ist gespeichert. Gib einen neuen ein, um ihn zu ersetzen.';

  @override
  String get web_search_remove_key => 'Gespeicherten Schlüssel entfernen';

  @override
  String get web_search_test => 'Suche testen';

  @override
  String web_search_test_ok(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Suche funktioniert: $count Ergebnisse.',
      one: 'Suche funktioniert: 1 Ergebnis.',
      zero: 'Die Suche hat funktioniert, aber keine Ergebnisse geliefert.',
    );
    return '$_temp0';
  }

  @override
  String web_search_test_failed(String error) {
    return 'Suche fehlgeschlagen: $error';
  }

  @override
  String get web_search_tools_note =>
      'Modelle mit Werkzeugen können auch web.search und web.fetch aufrufen, wenn Werkzeuge im Chat aktiv sind. Du bestätigst jeden Aufruf.';

  @override
  String get attach_search_web => 'Im Web suchen';

  @override
  String get attach_search_web_desc =>
      'Diese Nachricht vor der Antwort online nachschlagen';

  @override
  String get web_search_next_chip => 'Websuche für diese Nachricht an';

  @override
  String get web_search_next_off => 'Websuche ausschalten';

  @override
  String get gguf_mtp_only_file =>
      'Diese GGUF-Datei enthält nur die Entwurfsschichten für Multi-Token-Prediction (MTP), nicht das vollständige Modell, und kann daher nicht allein ausgeführt werden. Lade stattdessen die Hauptmodelldatei aus demselben Repository herunter.';

  @override
  String get app_update_ready =>
      'Ein Update wurde heruntergeladen. Starte LocalMind neu, um es zu installieren.';

  @override
  String get app_update_restart => 'Neu starten';

  @override
  String get server_type_stable_diffusion => 'Stable Diffusion';

  @override
  String get server_type_stable_diffusion_display => 'Stable Diffusion';

  @override
  String get add_server_stable_diffusion_subtitle =>
      'Verbinde dich mit einem Automatic1111-, Forge- oder SD.Next-Server, der mit --api gestartet wurde. Seine Modelle erzeugen Bilder in Bild-Chats und für Bild-Tags.';

  @override
  String get server_type_local_dream => 'Local Dream';

  @override
  String get server_type_local_dream_display => 'Local Dream';

  @override
  String get add_server_local_dream_subtitle =>
      'Connect to Local Dream on this device (127.0.0.1:8808 in Host Mode or :8081) or over LAN for NPU/GPU image generation.';

  @override
  String get stable_diffusion_options => 'Bildoptionen';

  @override
  String get stable_diffusion_steps => 'Schritte';

  @override
  String get stable_diffusion_width => 'Breite';

  @override
  String get stable_diffusion_height => 'Höhe';

  @override
  String get stable_diffusion_options_hint =>
      'Leer lassen, um 25 Schritte bei 512 × 512 zu verwenden.';

  @override
  String get picture_tags_title => 'Bild-Tags';

  @override
  String get picture_tags_desc =>
      'Ermögliche Chatmodellen, Bilder zu Antworten hinzuzufügen, indem sie [picture]eine Beschreibung[/picture] schreiben. Das ausgewählte Bildmodell erstellt die Bilder.';

  @override
  String get picture_tags_enable => 'Bilder in Antworten erstellen';

  @override
  String get picture_tags_model => 'Bildmodell';

  @override
  String get picture_tags_choose_model => 'Bildmodell auswählen';

  @override
  String get picture_tags_no_models =>
      'Keine Bildmodelle gefunden. Füge einen Stable Diffusion-Server oder eine Modell-ID für ein Bildmodell auf einem OpenAI-kompatiblen Server hinzu.';

  @override
  String get picture_tags_model_missing =>
      'Das ausgewählte Bildmodell ist nicht mehr verfügbar. Wähle ein anderes aus.';

  @override
  String get picture_tag_drawing => 'Bild wird erstellt…';

  @override
  String get picture_tag_failed => 'Dieses Bild konnte nicht erstellt werden.';

  @override
  String get picture_tag_no_model =>
      'Wähle unter Einstellungen › Bild-Tags ein Bildmodell aus, um dieses Bild zu erstellen.';

  @override
  String get memory_title => 'Gedächtnis';

  @override
  String get memory_intro =>
      'Erzähl LocalMind einmal von dir, und jeder Chat weiß es. Das Gedächtnis wird auf diesem Gerät gespeichert und dem Systemprompt jedes Chats hinzugefügt, daher erhält es der Server, mit dem du chattest.';

  @override
  String get memory_enabled => 'Gedächtnis in Chats verwenden';

  @override
  String get memory_enabled_desc =>
      'Fügt dein Profil und gespeicherte Erinnerungen jedem Chat hinzu, zusätzlich zu einer Persona. Temporäre Chats nutzen es nie.';

  @override
  String get memory_about_you => 'Über dich';

  @override
  String get memory_about_you_hint =>
      'Dein Name, Beruf, Interessen, wie du Antworten magst…';

  @override
  String get memory_about_you_empty =>
      'Noch nichts. Tippe, um ein paar Zeilen über dich zu schreiben.';

  @override
  String get memory_saved => 'Gespeicherte Erinnerungen';

  @override
  String get memory_empty =>
      'Noch keine Erinnerungen. Füge Fakten hinzu, die sich jeder Chat merken soll.';

  @override
  String get memory_add => 'Erinnerung hinzufügen';

  @override
  String get memory_edit => 'Erinnerung bearbeiten';

  @override
  String get memory_hint => 'Zum Beispiel: Ich bin Vegetarier';

  @override
  String get memory_clear_all => 'Alles vergessen';

  @override
  String get memory_clear_all_confirm =>
      'Dein Profil und alle gespeicherten Erinnerungen löschen? Das kann nicht rückgängig gemacht werden.';

  @override
  String get nav_library => 'Bibliothek';

  @override
  String get library_title => 'Bibliothek';

  @override
  String get library_add => 'Dokumente hinzufügen';

  @override
  String get library_empty_title => 'Deine Dokumentbibliothek';

  @override
  String get library_empty_body =>
      'Füge PDFs, Notizen und Textdateien hinzu. LocalMind indexiert sie auf diesem Gerät, damit jeder Chat darauf zugreifen kann.';

  @override
  String get library_search_hint => 'Bibliothek durchsuchen';

  @override
  String get library_indexing => 'Dokumente werden indexiert…';

  @override
  String library_passages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Abschnitte',
      one: '1 Abschnitt',
    );
    return '$_temp0';
  }

  @override
  String library_part(int number) {
    return 'Teil $number';
  }

  @override
  String get library_delete_title => 'Dokument entfernen?';

  @override
  String library_delete_body(String name) {
    return '„$name“ wird aus deiner Bibliothek entfernt und von diesem Gerät gelöscht.';
  }

  @override
  String get library_remove => 'Entfernen';

  @override
  String library_added(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Dokumente hinzugefügt',
      one: '1 Dokument hinzugefügt',
    );
    return '$_temp0';
  }

  @override
  String library_not_added(String names) {
    return 'Nicht hinzugefügt: $names';
  }

  @override
  String get library_privacy_note =>
      'Dokumente werden nur auf diesem Gerät indexiert und gespeichert. Nutzt ein Chat deine Bibliothek, werden die passenden Abschnitte an das Modell dieses Chats gesendet, das auf einem Server laufen kann.';

  @override
  String get library_use_in_chat => 'Meine Bibliothek nutzen';

  @override
  String get library_use_in_chat_desc =>
      'Bei jeder Nachricht in diesem Chat deine Dokumente durchsuchen';

  @override
  String get library_chip => 'Bibliothek für diesen Chat aktiv';

  @override
  String get library_chip_off => 'Bibliothek nicht mehr nutzen';

  @override
  String get gguf_diagnostics_copy => 'Copy GGUF diagnostics';

  @override
  String get gguf_diagnostics_copy_hint =>
      'Share this report if on-device replies become slow. It holds timings and memory figures, not your messages.';

  @override
  String get gguf_diagnostics_copied => 'Diagnostics copied to the clipboard';

  @override
  String get web_search_save_and_test => 'Speichern und testen';

  @override
  String get web_search_api_key_hint => 'API-Schlüssel einfügen';

  @override
  String get web_search_replace_key_hint =>
      'Neuen Schlüssel einfügen, um den gespeicherten zu ersetzen';

  @override
  String get web_search_key_saved => 'API-Schlüssel gespeichert';

  @override
  String web_search_get_key(String provider) {
    return '$provider-Schlüssel holen';
  }

  @override
  String get web_search_show_key => 'Schlüssel anzeigen';

  @override
  String get web_search_hide_key => 'Schlüssel verbergen';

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
  String get tts_accent_us => 'US-Englisch';

  @override
  String get tts_accent_uk => 'UK-Englisch';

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
    return '$model wird geladen';
  }

  @override
  String get setup_mounting_desc =>
      'Das Modell wird in den Speicher geladen. Beim ersten Mal kann das einen Moment dauern.';

  @override
  String setup_mounted_title(String model) {
    return '$model ist bereit';
  }

  @override
  String get setup_mounted_note =>
      'Auf schwächeren Geräten kann es anfangs etwas träge wirken. Wenn es zu langsam ist, probiere ein anderes Modell oder nutze einen lokalen Server.';

  @override
  String get setup_try_chatting => 'Chat ausprobieren';
}
