import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_ar.dart';
import 'app_localizations_bn.dart';
import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_es.dart';
import 'app_localizations_fr.dart';
import 'app_localizations_hi.dart';
import 'app_localizations_it.dart';
import 'app_localizations_ja.dart';
import 'app_localizations_ko.dart';
import 'app_localizations_pl.dart';
import 'app_localizations_pt.dart';
import 'app_localizations_ro.dart';
import 'app_localizations_ru.dart';
import 'app_localizations_tr.dart';
import 'app_localizations_vi.dart';
import 'app_localizations_zh.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('ar'),
    Locale('bn'),
    Locale('de'),
    Locale('en'),
    Locale('es'),
    Locale('fr'),
    Locale('hi'),
    Locale('it'),
    Locale('ja'),
    Locale('ko'),
    Locale('pl'),
    Locale('pt'),
    Locale('ro'),
    Locale('ru'),
    Locale('tr'),
    Locale('vi'),
    Locale('zh'),
    Locale('zh', 'TW'),
  ];

  /// No description provided for @setup_question.
  ///
  /// In en, this message translates to:
  /// **'Where should your AI run?'**
  String get setup_question;

  /// No description provided for @setup_phone.
  ///
  /// In en, this message translates to:
  /// **'On this device'**
  String get setup_phone;

  /// No description provided for @setup_phone_detail.
  ///
  /// In en, this message translates to:
  /// **'Download once and chat offline. No account needed.'**
  String get setup_phone_detail;

  /// No description provided for @setup_computer.
  ///
  /// In en, this message translates to:
  /// **'On my computer'**
  String get setup_computer;

  /// No description provided for @setup_cloud.
  ///
  /// In en, this message translates to:
  /// **'With a cloud provider'**
  String get setup_cloud;

  /// No description provided for @setup_later.
  ///
  /// In en, this message translates to:
  /// **'Explore first'**
  String get setup_later;

  /// No description provided for @setup_start.
  ///
  /// In en, this message translates to:
  /// **'Set up AI'**
  String get setup_start;

  /// No description provided for @setup_browse.
  ///
  /// In en, this message translates to:
  /// **'Browse all models'**
  String get setup_browse;

  /// No description provided for @setup_download.
  ///
  /// In en, this message translates to:
  /// **'Download & chat'**
  String get setup_download;

  /// No description provided for @setup_chat.
  ///
  /// In en, this message translates to:
  /// **'Start chatting'**
  String get setup_chat;

  /// No description provided for @setup_connect.
  ///
  /// In en, this message translates to:
  /// **'Connect a server'**
  String get setup_connect;

  /// No description provided for @setup_highlight_offline_title.
  ///
  /// In en, this message translates to:
  /// **'Private & offline'**
  String get setup_highlight_offline_title;

  /// No description provided for @setup_highlight_offline_desc.
  ///
  /// In en, this message translates to:
  /// **'Runs directly on your device with no account required — works even in airplane mode.'**
  String get setup_highlight_offline_desc;

  /// No description provided for @setup_highlight_servers_title.
  ///
  /// In en, this message translates to:
  /// **'Desktop or cloud anytime'**
  String get setup_highlight_servers_title;

  /// No description provided for @setup_highlight_servers_desc.
  ///
  /// In en, this message translates to:
  /// **'Connect Ollama, LM Studio, OpenRouter, Requesty, or any OpenAI-compatible server.'**
  String get setup_highlight_servers_desc;

  /// No description provided for @setup_highlight_multimodal_title.
  ///
  /// In en, this message translates to:
  /// **'Voice, images & documents'**
  String get setup_highlight_multimodal_title;

  /// No description provided for @setup_highlight_multimodal_desc.
  ///
  /// In en, this message translates to:
  /// **'Talk hands-free with on-device speech, or attach photos and PDFs right in chat.'**
  String get setup_highlight_multimodal_desc;

  /// No description provided for @setup_highlight_tools_title.
  ///
  /// In en, this message translates to:
  /// **'Personas, memory & tools'**
  String get setup_highlight_tools_title;

  /// No description provided for @setup_highlight_tools_desc.
  ///
  /// In en, this message translates to:
  /// **'Create custom assistants, save preferences across chats, and connect MCP tools.'**
  String get setup_highlight_tools_desc;

  /// No description provided for @setup_highlight_background_title.
  ///
  /// In en, this message translates to:
  /// **'Continues in the background'**
  String get setup_highlight_background_title;

  /// No description provided for @setup_highlight_background_desc.
  ///
  /// In en, this message translates to:
  /// **'Feel free to switch apps while it finishes — progress stays in your notification bar.'**
  String get setup_highlight_background_desc;

  /// No description provided for @setup_notification_title.
  ///
  /// In en, this message translates to:
  /// **'Keep your download running'**
  String get setup_notification_title;

  /// No description provided for @setup_notification_desc.
  ///
  /// In en, this message translates to:
  /// **'LocalMind uses a notification to show download progress and keep your model downloading in the background if you switch apps.'**
  String get setup_notification_desc;

  /// Application display name
  ///
  /// In en, this message translates to:
  /// **'LocalMind'**
  String get app_name;

  /// Application tagline shown in settings and splash
  ///
  /// In en, this message translates to:
  /// **'Your AI. Your Device. Your Rules.'**
  String get app_tagline;

  /// Application version number
  ///
  /// In en, this message translates to:
  /// **'1.0.0'**
  String get app_version;

  /// Generic cancel button label
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// Generic confirm button label
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get confirm;

  /// Generic delete button label
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get delete;

  /// Generic save button label
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get save;

  /// Generic retry button label
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// Generic close button label
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get close;

  /// Generic done button label
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// Generic continue button label
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continue_action;

  /// Generic skip button label
  ///
  /// In en, this message translates to:
  /// **'Skip'**
  String get skip;

  /// Install action button
  ///
  /// In en, this message translates to:
  /// **'Install'**
  String get install;

  /// Download action button
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get download;

  /// Resume download button
  ///
  /// In en, this message translates to:
  /// **'Resume'**
  String get resume;

  /// Pause download button
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get pause;

  /// Stop action button
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get stop;

  /// Edit action label
  ///
  /// In en, this message translates to:
  /// **'Edit'**
  String get edit;

  /// Preview action label
  ///
  /// In en, this message translates to:
  /// **'Preview'**
  String get preview;

  /// Unload model action
  ///
  /// In en, this message translates to:
  /// **'Unload'**
  String get unload;

  /// Load model action
  ///
  /// In en, this message translates to:
  /// **'Load'**
  String get load;

  /// Rename action label
  ///
  /// In en, this message translates to:
  /// **'Rename'**
  String get rename;

  /// Pin conversation action
  ///
  /// In en, this message translates to:
  /// **'Pin'**
  String get pin;

  /// Unpin conversation action
  ///
  /// In en, this message translates to:
  /// **'Unpin'**
  String get unpin;

  /// Share action label
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get share;

  /// Copy action label
  ///
  /// In en, this message translates to:
  /// **'Copy'**
  String get copy;

  /// Copied confirmation text
  ///
  /// In en, this message translates to:
  /// **'Copied!'**
  String get copied;

  /// Snackbar message after copy
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get copied_to_clipboard;

  /// Select action button
  ///
  /// In en, this message translates to:
  /// **'Select'**
  String get select;

  /// Active status badge
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get active;

  /// All filter label
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all;

  /// No selection label
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get none;

  /// Dropdown placeholder when nothing selected
  ///
  /// In en, this message translates to:
  /// **'None selected'**
  String get none_selected;

  /// Connection status online
  ///
  /// In en, this message translates to:
  /// **'Online'**
  String get online;

  /// Server connection status when actively connected
  ///
  /// In en, this message translates to:
  /// **'Connected'**
  String get connected;

  /// Server connection status while being tested
  ///
  /// In en, this message translates to:
  /// **'Checking'**
  String get checking;

  /// Connection status offline
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get offline;

  /// Error status text
  ///
  /// In en, this message translates to:
  /// **'Error'**
  String get error;

  /// Fallback unknown error message
  ///
  /// In en, this message translates to:
  /// **'Unknown error'**
  String get unknown_error;

  /// Dismiss action for notifications
  ///
  /// In en, this message translates to:
  /// **'Not Now'**
  String get not_now;

  /// Enable action button
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get enable;

  /// Proceed despite warning
  ///
  /// In en, this message translates to:
  /// **'Proceed Anyway'**
  String get proceed_anyway;

  /// Button to test server connection
  ///
  /// In en, this message translates to:
  /// **'Test Connection'**
  String get test_connection;

  /// Button label while testing connection
  ///
  /// In en, this message translates to:
  /// **'Testing...'**
  String get testing;

  /// Connection test success message
  ///
  /// In en, this message translates to:
  /// **'Connection successful!'**
  String get connection_successful;

  /// Connection test failure message
  ///
  /// In en, this message translates to:
  /// **'Connection failed. Check your settings.'**
  String get connection_failed;

  /// Connection test failed because no socket could be opened
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t reach the server. Check the address and port, that the server listens on your network (not only localhost), and that Local Network access is allowed for LocalMind.'**
  String get connection_failed_unreachable;

  /// Connection test timed out
  ///
  /// In en, this message translates to:
  /// **'The server didn\'t respond in time. Check that the device and the server are on the same network or VPN.'**
  String get connection_failed_timeout;

  /// Connection test failed during the TLS handshake
  ///
  /// In en, this message translates to:
  /// **'Secure connection failed. Check the server\'s certificate, or use http:// if it doesn\'t use HTTPS.'**
  String get connection_failed_tls;

  /// Connection test got 401 or 403
  ///
  /// In en, this message translates to:
  /// **'The server rejected the request (HTTP {status}). Check the API key.'**
  String connection_failed_unauthorized(int status);

  /// Connection test got 404 on every probed endpoint
  ///
  /// In en, this message translates to:
  /// **'The server answered, but not on the expected API routes. Check the server type, port, and path prefix.'**
  String get connection_failed_not_found;

  /// Connection test got an unexpected HTTP status
  ///
  /// In en, this message translates to:
  /// **'The server answered with HTTP {status}.'**
  String connection_failed_status(int status);

  /// Connection test skipped because the API key is empty
  ///
  /// In en, this message translates to:
  /// **'This provider needs an API key.'**
  String get connection_failed_missing_key;

  /// LM Studio setup reached /v1/models but not the native /api/v1 API
  ///
  /// In en, this message translates to:
  /// **'Connected, but only through the OpenAI-compatible /v1 routes. Chat uses LM Studio\'s native /api/v1 routes, so make sure your proxy forwards them.'**
  String get connection_warning_lmstudio_native;

  /// Label shown when LocalMind does not send a context length and the server keeps its own
  ///
  /// In en, this message translates to:
  /// **'Server default'**
  String get context_length_server_default;

  /// Button that stops sending an explicit context length
  ///
  /// In en, this message translates to:
  /// **'Use server default'**
  String get context_length_use_server_default;

  /// Save and proceed button
  ///
  /// In en, this message translates to:
  /// **'Save & Continue'**
  String get save_continue;

  /// Save changes button
  ///
  /// In en, this message translates to:
  /// **'Save Changes'**
  String get save_changes;

  /// Complete onboarding button
  ///
  /// In en, this message translates to:
  /// **'Finish Setup'**
  String get finish_setup;

  /// Button to start a new chat
  ///
  /// In en, this message translates to:
  /// **'Start New Chat'**
  String get start_new_chat;

  /// Warning for destructive actions
  ///
  /// In en, this message translates to:
  /// **'This action cannot be undone.'**
  String get cannot_undo;

  /// RAM warning dialog title
  ///
  /// In en, this message translates to:
  /// **'RAM Warning'**
  String get ram_warning;

  /// Recommended badge on model cards
  ///
  /// In en, this message translates to:
  /// **'RECOMMENDED'**
  String get recommended;

  /// Warning when model may exceed device RAM
  ///
  /// In en, this message translates to:
  /// **'May be too large for this device'**
  String get may_be_large;

  /// ETA placeholder during download
  ///
  /// In en, this message translates to:
  /// **'Calculating...'**
  String get calculating;

  /// Download failure status
  ///
  /// In en, this message translates to:
  /// **'Download failed'**
  String get download_failed;

  /// Download completed status
  ///
  /// In en, this message translates to:
  /// **'Downloaded'**
  String get downloaded;

  /// Model not yet downloaded
  ///
  /// In en, this message translates to:
  /// **'Not downloaded'**
  String get not_downloaded;

  /// Installed status
  ///
  /// In en, this message translates to:
  /// **'Installed'**
  String get installed;

  /// Not installed status
  ///
  /// In en, this message translates to:
  /// **'Not installed'**
  String get not_installed;

  /// Generic loading indicator text
  ///
  /// In en, this message translates to:
  /// **'Loading...'**
  String get loading;

  /// Model thinking indicator
  ///
  /// In en, this message translates to:
  /// **'Thinking'**
  String get thinking;

  /// Processing indicator text
  ///
  /// In en, this message translates to:
  /// **'Processing...'**
  String get processing;

  /// Initializing status
  ///
  /// In en, this message translates to:
  /// **'Initializing...'**
  String get initializing;

  /// Ready status text
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get ready;

  /// Bootstrap stage message
  ///
  /// In en, this message translates to:
  /// **'Preparing app...'**
  String get preparing_app;

  /// Bootstrap stage message
  ///
  /// In en, this message translates to:
  /// **'Initializing services...'**
  String get initializing_services;

  /// Bootstrap stage message
  ///
  /// In en, this message translates to:
  /// **'Configuring server...'**
  String get configuring_server;

  /// Bootstrap error message
  ///
  /// In en, this message translates to:
  /// **'Startup failed'**
  String get startup_failed;

  /// Generic error heading on bootstrap screen
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get something_went_wrong;

  /// Delete model dialog title
  ///
  /// In en, this message translates to:
  /// **'Delete Model'**
  String get delete_model_title;

  /// Delete model confirmation dialog body
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete {name}?'**
  String delete_model_body(String name);

  /// Delete model dialog body with size info
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete {name}? This will free up approximately {size} of space.\n\nYou can download this model again later if needed.'**
  String delete_model_body_with_size(String name, String size);

  /// Delete voice confirmation dialog title
  ///
  /// In en, this message translates to:
  /// **'Delete Voice'**
  String get delete_voice_title;

  /// Delete voice confirmation dialog body
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete {name}? This will free up approximately {size} of space.\n\nYou can download this voice again later if needed.'**
  String delete_voice_body(String name, String size);

  /// Delete server confirmation dialog title
  ///
  /// In en, this message translates to:
  /// **'Delete Server'**
  String get delete_server_title;

  /// Delete server confirmation body
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{name}\"? This cannot be undone.'**
  String delete_server_body(String name);

  /// Delete conversation dialog title
  ///
  /// In en, this message translates to:
  /// **'Delete conversation?'**
  String get delete_conversation_title;

  /// Delete conversation dialog body
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{title}\"? This cannot be undone.'**
  String delete_conversation_body(String title);

  /// Delete message dialog title
  ///
  /// In en, this message translates to:
  /// **'Delete message?'**
  String get delete_message_title;

  /// Delete persona dialog title
  ///
  /// In en, this message translates to:
  /// **'Delete \"{name}\"?'**
  String delete_persona_title(String name);

  /// Delete persona dialog body
  ///
  /// In en, this message translates to:
  /// **'This cannot be undone.'**
  String get delete_persona_body;

  /// Delete built-in persona dialog body
  ///
  /// In en, this message translates to:
  /// **'This is a built-in persona. You can restore it later from Settings.'**
  String get delete_builtin_persona_body;

  /// Settings action to re-add any deleted built-in personas
  ///
  /// In en, this message translates to:
  /// **'Restore default personas'**
  String get restore_builtin_personas;

  /// Settings description for restore built-in personas
  ///
  /// In en, this message translates to:
  /// **'Re-add any built-in personas you\'ve deleted'**
  String get restore_builtin_personas_desc;

  /// Snackbar after restoring built-in personas
  ///
  /// In en, this message translates to:
  /// **'Default personas restored'**
  String get restore_builtin_personas_success;

  /// Button to clear all selected personas in the picker
  ///
  /// In en, this message translates to:
  /// **'Clear personas'**
  String get clear_personas;

  /// Settings toggle to enable/disable automatic image compression
  ///
  /// In en, this message translates to:
  /// **'Compress images before sending'**
  String get enable_image_compression;

  /// Description for the image compression toggle
  ///
  /// In en, this message translates to:
  /// **'Resize and compress attached images so uploads stay within server limits'**
  String get enable_image_compression_desc;

  /// Label for the image compression level selector
  ///
  /// In en, this message translates to:
  /// **'Compression aggressiveness'**
  String get image_compression_level;

  /// Description for the image compression level selector
  ///
  /// In en, this message translates to:
  /// **'Higher aggressiveness produces smaller uploads at lower quality'**
  String get image_compression_level_desc;

  /// Low image compression aggressiveness
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get image_compression_level_low;

  /// Medium image compression aggressiveness
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get image_compression_level_medium;

  /// High image compression aggressiveness
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get image_compression_level_high;

  /// Tooltip for the model list sort button
  ///
  /// In en, this message translates to:
  /// **'Sort models'**
  String get sort_models_tooltip;

  /// Sort models with favorites first, then alphabetically
  ///
  /// In en, this message translates to:
  /// **'Favorites first'**
  String get sort_by_favorites;

  /// Sort models alphabetically by name
  ///
  /// In en, this message translates to:
  /// **'Name (A-Z)'**
  String get sort_by_name;

  /// Sort models by file size, smallest first
  ///
  /// In en, this message translates to:
  /// **'Size (smallest first)'**
  String get sort_by_size_smallest;

  /// Sort models by file size, largest first
  ///
  /// In en, this message translates to:
  /// **'Size (largest first)'**
  String get sort_by_size_largest;

  /// Sort models by max context length, largest first
  ///
  /// In en, this message translates to:
  /// **'Context length'**
  String get sort_by_context_length;

  /// Progress text while AI-renaming multiple conversations
  ///
  /// In en, this message translates to:
  /// **'Renaming {done}/{total}...'**
  String bulk_ai_rename_progress(int done, int total);

  /// Header shown in selection mode
  ///
  /// In en, this message translates to:
  /// **'{count} selected'**
  String selected_count(int count);

  /// Tooltip for bulk AI rename button
  ///
  /// In en, this message translates to:
  /// **'Rename selected with AI'**
  String get ai_rename_tooltip;

  /// Tooltip for the history screen new-chat FAB
  ///
  /// In en, this message translates to:
  /// **'New chat in this folder'**
  String get new_chat_in_folder_tooltip;

  /// Total token count shown under the chat text field
  ///
  /// In en, this message translates to:
  /// **'{count} tokens'**
  String total_tokens_count(int count);

  /// Settings toggle to include persona system prompt when generating smart reply suggestions
  ///
  /// In en, this message translates to:
  /// **'Use persona in smart replies'**
  String get smart_replies_use_persona;

  /// Description for the smart-replies-use-persona toggle
  ///
  /// In en, this message translates to:
  /// **'Suggested replies match the tone of the active persona instead of a generic assistant'**
  String get smart_replies_use_persona_desc;

  /// Settings toggle to not clear persona selection when starting a new chat
  ///
  /// In en, this message translates to:
  /// **'Keep persona on new chat'**
  String get keep_persona_on_new_chat;

  /// Description for the keep-persona-on-new-chat toggle
  ///
  /// In en, this message translates to:
  /// **'Don\'t clear the selected persona(s) after starting a new chat'**
  String get keep_persona_on_new_chat_desc;

  /// Settings toggle to show a button that lets the user send a message as the assistant role
  ///
  /// In en, this message translates to:
  /// **'Show role-swap button'**
  String get role_swap_button_enabled;

  /// Description for the role-swap-button-enabled toggle
  ///
  /// In en, this message translates to:
  /// **'Show a button in the chat input to send your message as the assistant instead of the user, without generating a response'**
  String get role_swap_button_enabled_desc;

  /// Status shown in the composer while the request is being processed before the first token arrives.
  ///
  /// In en, this message translates to:
  /// **'Processing prompt…'**
  String get processing_prompt_label;

  /// Status shown while an on-device model is encoding an image, before the first token arrives.
  ///
  /// In en, this message translates to:
  /// **'Processing image…'**
  String get processing_image_label;

  /// Status shown in the composer while the reply is streaming.
  ///
  /// In en, this message translates to:
  /// **'Generating…'**
  String get generating_label;

  /// Label for the per-chat prompts-processed counter chip.
  ///
  /// In en, this message translates to:
  /// **'Prompts processed'**
  String get prompts_processed_label;

  /// Settings toggle to show the live prompt-processing indicator and prompts-processed chip in the composer.
  ///
  /// In en, this message translates to:
  /// **'Show prompt processing indicator'**
  String get prompt_processing_indicator_enabled;

  /// Description for the prompt processing indicator toggle.
  ///
  /// In en, this message translates to:
  /// **'Show live prompt-processing progress and the per-chat prompts-processed count above the chat input.'**
  String get prompt_processing_indicator_enabled_desc;

  /// Settings toggle to show the context usage ring in the composer from the start of a chat.
  ///
  /// In en, this message translates to:
  /// **'Always show context usage'**
  String get always_show_context_usage;

  /// Description for the always show context usage toggle.
  ///
  /// In en, this message translates to:
  /// **'Show how much of the model\'s context a chat has used from the first message. When off, the ring appears once half the context is used.'**
  String get always_show_context_usage_desc;

  /// Tooltip for the role-swap button when it will send as the user role
  ///
  /// In en, this message translates to:
  /// **'Send as user'**
  String get send_as_user_tooltip;

  /// Tooltip for the role-swap button when it will send as the assistant role
  ///
  /// In en, this message translates to:
  /// **'Send as assistant (no response)'**
  String get send_as_assistant_tooltip;

  /// Tooltip shown for long-pressing the send button to insert a message without generating a response
  ///
  /// In en, this message translates to:
  /// **'Insert without generating'**
  String get insert_without_generating_tooltip;

  /// Title of the sheet shown when tapping the token usage indicator
  ///
  /// In en, this message translates to:
  /// **'Token Usage'**
  String get token_usage_title;

  /// Label for the total token count row in the token usage sheet
  ///
  /// In en, this message translates to:
  /// **'Tokens used'**
  String get total_tokens_label;

  /// Label for the percentage-of-context-length row in the token usage sheet
  ///
  /// In en, this message translates to:
  /// **'Context used'**
  String get usage_percent_label;

  /// Title for the copy-vs-share export choice dialog
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get export_choice_title;

  /// Body text for the copy-vs-share export choice dialog
  ///
  /// In en, this message translates to:
  /// **'How would you like to export this?'**
  String get export_choice_body;

  /// Button to copy export content to the clipboard
  ///
  /// In en, this message translates to:
  /// **'Copy to Clipboard'**
  String get copy_to_clipboard;

  /// Success message after bulk-exporting conversations
  ///
  /// In en, this message translates to:
  /// **'Exported {count} conversations'**
  String bulk_export_conversations_success(int count);

  /// Title for the bulk AI rename confirmation dialog
  ///
  /// In en, this message translates to:
  /// **'Rename with AI?'**
  String get bulk_ai_rename_confirm_title;

  /// Body text for the bulk AI rename confirmation dialog
  ///
  /// In en, this message translates to:
  /// **'This will ask the AI to generate a new title for each of the {count} selected conversations, replacing their current titles. This can take a while and cannot be undone.'**
  String bulk_ai_rename_confirm_body(int count);

  /// Sort history by last modified date
  ///
  /// In en, this message translates to:
  /// **'Last modified'**
  String get sort_by_modified_date;

  /// Sort history by creation date
  ///
  /// In en, this message translates to:
  /// **'Date created'**
  String get sort_by_created_date;

  /// Tooltip for the history sort button
  ///
  /// In en, this message translates to:
  /// **'Sort'**
  String get sort_title;

  /// Clear conversation dialog title
  ///
  /// In en, this message translates to:
  /// **'Clear conversation?'**
  String get clear_conversation_title;

  /// Clear conversation confirmation body
  ///
  /// In en, this message translates to:
  /// **'This will delete all messages in this conversation.'**
  String get clear_conversation_body;

  /// Clear action button
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear;

  /// Completion status message
  ///
  /// In en, this message translates to:
  /// **'{label} completed'**
  String label_completed(String label);

  /// Error display with message
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String error_with_message(String error);

  /// Audio preview failed message
  ///
  /// In en, this message translates to:
  /// **'Preview failed: {error}'**
  String preview_failed(String error);

  /// Model loading status
  ///
  /// In en, this message translates to:
  /// **'Loading {modelId}...'**
  String loading_model(String modelId);

  /// Model loaded status in settings
  ///
  /// In en, this message translates to:
  /// **'Model loaded: {modelId} ({backend})'**
  String model_loaded(String modelId, String backend);

  /// Status when no on-device model is loaded
  ///
  /// In en, this message translates to:
  /// **'No model loaded. Tap \"Manage On-Device Models\" to download and load a model.'**
  String get no_model_loaded;

  /// Model loading error status
  ///
  /// In en, this message translates to:
  /// **'Error: {error}'**
  String loading_model_error(String error);

  /// Delete conversation dialog title
  ///
  /// In en, this message translates to:
  /// **'Delete conversation?'**
  String get delete_conversation;

  /// Navigation item for chat history
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get nav_history;

  /// Navigation item for servers
  ///
  /// In en, this message translates to:
  /// **'Servers'**
  String get nav_servers;

  /// Navigation item for local on-device models
  ///
  /// In en, this message translates to:
  /// **'Local Models'**
  String get nav_local_models;

  /// Navigation item for TTS models
  ///
  /// In en, this message translates to:
  /// **'Text To Speech'**
  String get nav_tts;

  /// Navigation item for personas
  ///
  /// In en, this message translates to:
  /// **'Personas'**
  String get nav_personas;

  /// Navigation item for settings
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get nav_settings;

  /// Button to start a new chat
  ///
  /// In en, this message translates to:
  /// **'New Chat'**
  String get nav_new_chat;

  /// Search field placeholder for conversations
  ///
  /// In en, this message translates to:
  /// **'Search conversations...'**
  String get search_hint;

  /// Placeholder when no server is selected
  ///
  /// In en, this message translates to:
  /// **'No server selected'**
  String get no_server_selected;

  /// Switch server sheet title
  ///
  /// In en, this message translates to:
  /// **'Switch Server'**
  String get switch_server;

  /// Switch server sheet subtitle
  ///
  /// In en, this message translates to:
  /// **'Choose a server to connect to'**
  String get switch_server_subtitle;

  /// Button to manage servers list
  ///
  /// In en, this message translates to:
  /// **'Manage Servers'**
  String get manage_servers;

  /// GitHub repo card title
  ///
  /// In en, this message translates to:
  /// **'Open Source'**
  String get open_source;

  /// GitHub repo card description
  ///
  /// In en, this message translates to:
  /// **'LocalMind is open source. Follow our progress or contribute on GitHub.'**
  String get open_source_desc;

  /// Button to star repo on GitHub
  ///
  /// In en, this message translates to:
  /// **'Star on GitHub'**
  String get star_on_github;

  /// Label for the decorative GitHub tile on onboarding
  ///
  /// In en, this message translates to:
  /// **'Add more'**
  String get add_more;

  /// Secondary label for the decorative GitHub tile on onboarding
  ///
  /// In en, this message translates to:
  /// **'on GitHub'**
  String get on_github;

  /// Snackbar text shown when opening the GitHub repo fails
  ///
  /// In en, this message translates to:
  /// **'Could not open GitHub.'**
  String get could_not_open_github;

  /// Settings screen title
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings_title;

  /// Settings section header for appearance
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get settings_appearance;

  /// Settings section label for language selection
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get settings_language;

  /// Option to use the device's system language
  ///
  /// In en, this message translates to:
  /// **'System Default'**
  String get language_system_default;

  /// Settings section header for TTS
  ///
  /// In en, this message translates to:
  /// **'Text-to-Speech'**
  String get settings_tts;

  /// Settings section header for Android default assistant integration
  ///
  /// In en, this message translates to:
  /// **'Android Assistant'**
  String get settings_android_assistant;

  /// Title for the Android default assistant setting
  ///
  /// In en, this message translates to:
  /// **'Use LocalMind as your assistant'**
  String get assistant_default_title;

  /// Description for the Android default assistant setting
  ///
  /// In en, this message translates to:
  /// **'Launch voice mode with Android\'s assistant gesture or power-button shortcut.'**
  String get assistant_default_description;

  /// Status shown when LocalMind is the default Android assistant
  ///
  /// In en, this message translates to:
  /// **'Active'**
  String get assistant_status_active;

  /// Status shown when LocalMind can request the Android assistant role
  ///
  /// In en, this message translates to:
  /// **'Not active'**
  String get assistant_status_available;

  /// Status shown when assistant selection must be checked in Android settings
  ///
  /// In en, this message translates to:
  /// **'Check settings'**
  String get assistant_status_manual;

  /// Status shown when the Android assistant role is unavailable
  ///
  /// In en, this message translates to:
  /// **'Unavailable'**
  String get assistant_status_unsupported;

  /// Status shown while checking the Android assistant role
  ///
  /// In en, this message translates to:
  /// **'Checking…'**
  String get assistant_status_checking;

  /// Button that requests the Android default assistant role
  ///
  /// In en, this message translates to:
  /// **'Set as default assistant'**
  String get assistant_set_default;

  /// Button that opens Android assistant settings
  ///
  /// In en, this message translates to:
  /// **'Open Android assistant settings'**
  String get assistant_open_settings;

  /// Error shown when Android assistant settings cannot be opened
  ///
  /// In en, this message translates to:
  /// **'Could not open Android assistant settings.'**
  String assistant_error(Object error);

  /// Settings section header for behavior
  ///
  /// In en, this message translates to:
  /// **'Behavior'**
  String get settings_behavior;

  /// Settings section header for on-device
  ///
  /// In en, this message translates to:
  /// **'On-Device Inference'**
  String get settings_on_device;

  /// Settings section header for default server
  ///
  /// In en, this message translates to:
  /// **'Default Server'**
  String get settings_default_server;

  /// Settings section header for default persona
  ///
  /// In en, this message translates to:
  /// **'Default Persona'**
  String get settings_default_persona;

  /// Settings label for the default model used in new chats
  ///
  /// In en, this message translates to:
  /// **'Default Model'**
  String get settings_default_model;

  /// Helper text for the default model setting
  ///
  /// In en, this message translates to:
  /// **'Automatically selected when you start a new chat.'**
  String get settings_default_model_desc;

  /// Settings section header for privacy
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get settings_privacy;

  /// Settings section header for data management
  ///
  /// In en, this message translates to:
  /// **'Data Management'**
  String get settings_data_management;

  /// Settings section header for about
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get settings_about;

  /// Theme selection label
  ///
  /// In en, this message translates to:
  /// **'Theme'**
  String get theme;

  /// System theme option
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get theme_system;

  /// Light theme option
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get theme_light;

  /// Dark theme option
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get theme_dark;

  /// Claude theme option
  ///
  /// In en, this message translates to:
  /// **'Claude'**
  String get theme_claude;

  /// Font size slider label
  ///
  /// In en, this message translates to:
  /// **'Font Size'**
  String get font_size;

  /// Font size setting description
  ///
  /// In en, this message translates to:
  /// **'Adjust text size in chat.'**
  String get font_size_desc;

  /// Font preview sample text
  ///
  /// In en, this message translates to:
  /// **'The quick brown fox jumps over the lazy dog.'**
  String get font_preview;

  /// Dark code theme dropdown label
  ///
  /// In en, this message translates to:
  /// **'Code Theme (Dark)'**
  String get code_theme_dark;

  /// Light code theme dropdown label
  ///
  /// In en, this message translates to:
  /// **'Code Theme (Light)'**
  String get code_theme_light;

  /// Code theme setting description
  ///
  /// In en, this message translates to:
  /// **'Choose syntax highlighting theme for code blocks.'**
  String get code_theme_desc;

  /// TTS engine dropdown label
  ///
  /// In en, this message translates to:
  /// **'TTS Engine'**
  String get tts_engine;

  /// System TTS engine option
  ///
  /// In en, this message translates to:
  /// **'System TTS'**
  String get tts_engine_system;

  /// Kitten TTS engine option
  ///
  /// In en, this message translates to:
  /// **'Kitten TTS'**
  String get tts_engine_kitten;

  /// Voice selection label
  ///
  /// In en, this message translates to:
  /// **'Voice'**
  String get voice;

  /// Female voice gender label
  ///
  /// In en, this message translates to:
  /// **'Female'**
  String get voice_female;

  /// Male voice gender label
  ///
  /// In en, this message translates to:
  /// **'Male'**
  String get voice_male;

  /// Other voice gender label
  ///
  /// In en, this message translates to:
  /// **'Other'**
  String get voice_other;

  /// TTS speed slider label
  ///
  /// In en, this message translates to:
  /// **'TTS Speed'**
  String get tts_speed;

  /// TTS speed setting description
  ///
  /// In en, this message translates to:
  /// **'Adjust the playback rate.'**
  String get tts_speed_desc;

  /// Button to manage TTS models
  ///
  /// In en, this message translates to:
  /// **'Manage TTS Models'**
  String get manage_tts_models;

  /// Button to manage on-device models
  ///
  /// In en, this message translates to:
  /// **'Manage On-Device Models'**
  String get manage_on_device_models;

  /// Toggle for suggested reply chips shown under the last assistant message
  ///
  /// In en, this message translates to:
  /// **'Smart Replies'**
  String get enable_smart_reply;

  /// Settings toggle for AI-generated user message triggered by holding the send button
  ///
  /// In en, this message translates to:
  /// **'AI user message (hold send)'**
  String get ai_user_response_enabled;

  /// Description for the hold-to-generate-AI-user-message toggle
  ///
  /// In en, this message translates to:
  /// **'Hold the send button for 3 seconds to have the AI write and send your next message'**
  String get ai_user_response_enabled_desc;

  /// Tooltip for the AI user message button next to send
  ///
  /// In en, this message translates to:
  /// **'Generate user message with AI'**
  String get ai_user_response_tooltip;

  /// Toggle for streaming responses
  ///
  /// In en, this message translates to:
  /// **'Streaming Responses'**
  String get streaming_responses;

  /// Toggle for auto-generating conversation titles
  ///
  /// In en, this message translates to:
  /// **'Auto-generate Titles'**
  String get auto_generate_titles;

  /// Toggle for send on enter behavior
  ///
  /// In en, this message translates to:
  /// **'Send on Enter'**
  String get send_on_enter;

  /// Toggle for sending a default 'You are LocalMind' system prompt to the model when no persona is selected
  ///
  /// In en, this message translates to:
  /// **'Send Default System Prompt'**
  String get show_system_messages;

  /// Description for the send-default-system-prompt toggle
  ///
  /// In en, this message translates to:
  /// **'When no persona is selected, send a default assistant system prompt with each request'**
  String get show_system_messages_desc;

  /// Toggle for whether system-role messages are displayed as bubbles in the chat transcript
  ///
  /// In en, this message translates to:
  /// **'Show System Messages in Chat'**
  String get show_system_messages_in_chat;

  /// Description for the show-system-messages-in-chat toggle
  ///
  /// In en, this message translates to:
  /// **'Display system messages (e.g. from an imported backup) as visible bubbles in the conversation'**
  String get show_system_messages_in_chat_desc;

  /// Toggle for automatically collapsing reasoning bubbles after generation completes
  ///
  /// In en, this message translates to:
  /// **'Auto-collapse Thinking'**
  String get auto_collapse_thinking;

  /// Description for the auto-collapse thinking toggle
  ///
  /// In en, this message translates to:
  /// **'Keep the reasoning process collapsed while a reply is written and after it. Tap it to read it. It opens by itself only when a reply has no other answer.'**
  String get auto_collapse_thinking_desc;

  /// Toggle for showing tool calls and their results collapsed in chats
  ///
  /// In en, this message translates to:
  /// **'Collapse Tool Calls'**
  String get auto_collapse_tool_calls;

  /// Description for the collapse tool calls toggle
  ///
  /// In en, this message translates to:
  /// **'Show the tool calls of a reply as a short list of steps. Tap a step to see its details.'**
  String get auto_collapse_tool_calls_desc;

  /// Toggle for haptic feedback
  ///
  /// In en, this message translates to:
  /// **'Haptic Feedback'**
  String get haptic_feedback;

  /// Toggle for MCP feature
  ///
  /// In en, this message translates to:
  /// **'Enable MCP'**
  String get enable_mcp;

  /// Toggle for MCP default in new chats
  ///
  /// In en, this message translates to:
  /// **'New Chat MCP Default'**
  String get new_chat_mcp_default;

  /// Label of the number field that sets how many rounds of tool calls one reply may run
  ///
  /// In en, this message translates to:
  /// **'Tool call limit per reply'**
  String get mcp_tool_round_limit;

  /// Description of the tool call limit number field
  ///
  /// In en, this message translates to:
  /// **'How many rounds of tool calls a model can make in one reply, up to {max}. After the last round it has to answer.'**
  String mcp_tool_round_limit_desc(int max);

  /// Toggle for data indicator visibility
  ///
  /// In en, this message translates to:
  /// **'Show Data Indicator'**
  String get show_data_indicator;

  /// Privacy information text
  ///
  /// In en, this message translates to:
  /// **'\"LocalMind never sees your data\"'**
  String get privacy_info;

  /// Dangerous action button to clear all conversations
  ///
  /// In en, this message translates to:
  /// **'Delete All Conversations'**
  String get delete_all_conversations;

  /// Button to reset all settings
  ///
  /// In en, this message translates to:
  /// **'Reset Settings to Defaults'**
  String get reset_settings_defaults;

  /// Fallback chat screen title
  ///
  /// In en, this message translates to:
  /// **'LocalMind'**
  String get chat_title;

  /// Tooltip for chat parameters button
  ///
  /// In en, this message translates to:
  /// **'Chat parameters'**
  String get chat_parameters_tooltip;

  /// Menu item to change persona
  ///
  /// In en, this message translates to:
  /// **'Change persona'**
  String get change_persona;

  /// Menu item to set persona
  ///
  /// In en, this message translates to:
  /// **'Set persona'**
  String get set_persona;

  /// Menu item to remove persona
  ///
  /// In en, this message translates to:
  /// **'Remove Persona'**
  String get remove_persona;

  /// Menu item to clear conversation
  ///
  /// In en, this message translates to:
  /// **'Clear conversation'**
  String get clear_conversation;

  /// Connection error banner text
  ///
  /// In en, this message translates to:
  /// **'Connection error. Check your server.'**
  String get connection_error;

  /// Disconnected banner text
  ///
  /// In en, this message translates to:
  /// **'Disconnected from server.'**
  String get disconnected;

  /// Configure action button
  ///
  /// In en, this message translates to:
  /// **'Configure'**
  String get configure;

  /// Model selection placeholder
  ///
  /// In en, this message translates to:
  /// **'Select Model'**
  String get select_model;

  /// Persona selection sheet title
  ///
  /// In en, this message translates to:
  /// **'Select persona'**
  String get select_persona;

  /// No description provided for @manage_personas.
  ///
  /// In en, this message translates to:
  /// **'Manage personas'**
  String get manage_personas;

  /// Hint in persona manager about combining personas
  ///
  /// In en, this message translates to:
  /// **'Select multiple personas in chat to stack their system prompts.'**
  String get personas_combine_hint;

  /// Empty state heading
  ///
  /// In en, this message translates to:
  /// **'Start a conversation'**
  String get start_conversation;

  /// Recent chats section label
  ///
  /// In en, this message translates to:
  /// **'Recent chats'**
  String get recent_chats;

  /// See all link text
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get see_all;

  /// Quick prompt chip text
  ///
  /// In en, this message translates to:
  /// **'Help me write a function'**
  String get quick_write;

  /// Quick prompt chip text
  ///
  /// In en, this message translates to:
  /// **'Explain this code'**
  String get quick_explain;

  /// Quick prompt chip text
  ///
  /// In en, this message translates to:
  /// **'Debug this for me'**
  String get quick_debug;

  /// Quick prompt chip text
  ///
  /// In en, this message translates to:
  /// **'How do I use async/await?'**
  String get quick_async;

  /// Corrupted chat error title
  ///
  /// In en, this message translates to:
  /// **'History Missing'**
  String get history_missing_title;

  /// Corrupted chat error description
  ///
  /// In en, this message translates to:
  /// **'Either the messages in this chat were deleted or the history record is corrupted.'**
  String get history_missing_desc;

  /// Button for debug details
  ///
  /// In en, this message translates to:
  /// **'Technical Details'**
  String get technical_details;

  /// Diagnostic label
  ///
  /// In en, this message translates to:
  /// **'Last Error:'**
  String get last_error;

  /// Button to copy debug info
  ///
  /// In en, this message translates to:
  /// **'Copy Info'**
  String get copy_info;

  /// Debug row label
  ///
  /// In en, this message translates to:
  /// **'Conversation ID'**
  String get conversation_id;

  /// Debug row label
  ///
  /// In en, this message translates to:
  /// **'Created At'**
  String get created_at;

  /// Debug row label
  ///
  /// In en, this message translates to:
  /// **'Expected Messages'**
  String get expected_messages;

  /// Debug dialog description
  ///
  /// In en, this message translates to:
  /// **'Diagnostic information to help identify synchronization issues.'**
  String get debug_dialog_desc;

  /// Chat input field hint
  ///
  /// In en, this message translates to:
  /// **'Ask anything'**
  String get chat_input_hint;

  /// Tooltip for send button
  ///
  /// In en, this message translates to:
  /// **'Send message'**
  String get send_message_tooltip;

  /// Tooltip for stop button
  ///
  /// In en, this message translates to:
  /// **'Stop generation'**
  String get stop_generation_tooltip;

  /// Tooltip for attach button
  ///
  /// In en, this message translates to:
  /// **'Attach images or text'**
  String get attach_images_tooltip;

  /// Tooltip for start listening button
  ///
  /// In en, this message translates to:
  /// **'Start listening'**
  String get start_listening_tooltip;

  /// Tooltip for stop listening button
  ///
  /// In en, this message translates to:
  /// **'Stop listening'**
  String get stop_listening_tooltip;

  /// Tool call label in chat bubble
  ///
  /// In en, this message translates to:
  /// **'Tool: {toolCallId}'**
  String tool_label(String toolCallId);

  /// Unknown tool call fallback
  ///
  /// In en, this message translates to:
  /// **'Tool: Unknown'**
  String get tool_unknown;

  /// Message actions sheet title
  ///
  /// In en, this message translates to:
  /// **'Message options'**
  String get message_options;

  /// Copy as markdown option
  ///
  /// In en, this message translates to:
  /// **'Copy as Markdown'**
  String get copy_markdown;

  /// Copied as markdown snackbar
  ///
  /// In en, this message translates to:
  /// **'Copied as Markdown'**
  String get copied_markdown;

  /// Read aloud action
  ///
  /// In en, this message translates to:
  /// **'Read aloud'**
  String get read_aloud;

  /// Stop reading action
  ///
  /// In en, this message translates to:
  /// **'Stop Reading'**
  String get stop_reading;

  /// More actions label
  ///
  /// In en, this message translates to:
  /// **'More'**
  String get more;

  /// Character count display
  ///
  /// In en, this message translates to:
  /// **'{length} characters'**
  String character_count(int length);

  /// Edit message dialog title
  ///
  /// In en, this message translates to:
  /// **'Edit message'**
  String get edit_message;

  /// Edit message dialog description
  ///
  /// In en, this message translates to:
  /// **'Saving will remove the assistant response below and regenerate.'**
  String get edit_message_desc;

  /// Save and regenerate button
  ///
  /// In en, this message translates to:
  /// **'Save & regenerate'**
  String get save_regenerate;

  /// Chat settings sheet title
  ///
  /// In en, this message translates to:
  /// **'Chat Settings'**
  String get chat_settings_title;

  /// Reset to defaults button
  ///
  /// In en, this message translates to:
  /// **'Reset Defaults'**
  String get reset_defaults;

  /// Chat settings parameters tab
  ///
  /// In en, this message translates to:
  /// **'Parameters'**
  String get parameters_tab;

  /// Chat settings MCP tab
  ///
  /// In en, this message translates to:
  /// **'MCP'**
  String get mcp_tab;

  /// Temperature slider label
  ///
  /// In en, this message translates to:
  /// **'Temperature'**
  String get temperature;

  /// Temperature description
  ///
  /// In en, this message translates to:
  /// **'Controls randomness: Higher = Creative, Lower = Focused'**
  String get temperature_desc;

  /// Top P slider label
  ///
  /// In en, this message translates to:
  /// **'Top P'**
  String get top_p;

  /// Top P description
  ///
  /// In en, this message translates to:
  /// **'Nucleus sampling threshold'**
  String get top_p_desc;

  /// Max tokens input label
  ///
  /// In en, this message translates to:
  /// **'Max Tokens'**
  String get max_tokens;

  /// Max tokens description
  ///
  /// In en, this message translates to:
  /// **'Response limit'**
  String get max_tokens_desc;

  /// Context length input label
  ///
  /// In en, this message translates to:
  /// **'Context Length'**
  String get context_length;

  /// Context length description
  ///
  /// In en, this message translates to:
  /// **'History window'**
  String get context_length_desc;

  /// Toggle label for automatic sliding history window
  ///
  /// In en, this message translates to:
  /// **'Context shifting'**
  String get context_sliding_title;

  /// Description under the context shifting toggle
  ///
  /// In en, this message translates to:
  /// **'Drop older messages when the context fills up, keeping the system prompt and your latest message. A limit on recent messages applies to every request.'**
  String get context_sliding_desc;

  /// Label above recent-message limit chips for context shifting
  ///
  /// In en, this message translates to:
  /// **'Recent messages to keep'**
  String get context_history_limit_label;

  /// Chip label meaning automatic token-budget sliding window
  ///
  /// In en, this message translates to:
  /// **'Auto'**
  String get context_history_limit_auto;

  /// Chip label for capping kept conversation messages
  ///
  /// In en, this message translates to:
  /// **'{count} msgs'**
  String context_history_limit_count(int count);

  /// Warning when MCP is disabled
  ///
  /// In en, this message translates to:
  /// **'MCP is disabled globally. Enable it in Settings to use these features.'**
  String get mcp_disabled_warning;

  /// Toggle to enable MCP for current chat
  ///
  /// In en, this message translates to:
  /// **'Enable MCP for this chat'**
  String get mcp_enable_chat;

  /// Shown under a saved MCP server whose connection failed
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t connect: {error}'**
  String mcp_connection_failed(String error);

  /// Shown in chat settings when the loaded on-device runtime (llama.cpp or MLX) does not support tool calling
  ///
  /// In en, this message translates to:
  /// **'This model\'s runtime can\'t call tools yet. Switch to a Gemma (LiteRT) model or a server model to use MCP tools.'**
  String get mcp_tools_unsupported_runtime;

  /// Toggle for auto-executing tools
  ///
  /// In en, this message translates to:
  /// **'Auto-execute tools'**
  String get auto_execute_tools;

  /// Badge label for beta features
  ///
  /// In en, this message translates to:
  /// **'Beta'**
  String get beta_label;

  /// Badge label for experimental features
  ///
  /// In en, this message translates to:
  /// **'Experimental'**
  String get experimental_label;

  /// Section label for adding temp MCP server
  ///
  /// In en, this message translates to:
  /// **'Add Ephemeral MCP Server'**
  String get add_ephemeral_mcp;

  /// MCP label field placeholder
  ///
  /// In en, this message translates to:
  /// **'Label'**
  String get mcp_label_placeholder;

  /// MCP URL field placeholder
  ///
  /// In en, this message translates to:
  /// **'URL (https://...)'**
  String get mcp_url_placeholder;

  /// Active MCP integrations section
  ///
  /// In en, this message translates to:
  /// **'Active Integrations'**
  String get active_integrations;

  /// Button label to import MCP servers from JSON
  ///
  /// In en, this message translates to:
  /// **'Import JSON'**
  String get import_mcp_json;

  /// Dialog title for importing MCP JSON
  ///
  /// In en, this message translates to:
  /// **'Import MCP Config JSON'**
  String get import_mcp_json_dialog_title;

  /// Instructions for importing MCP JSON
  ///
  /// In en, this message translates to:
  /// **'Copy your mcpServers JSON directly from LM Studio (mcp.json) or paste a plugin array below:'**
  String get import_mcp_json_instructions;

  /// Placeholder for MCP JSON import field
  ///
  /// In en, this message translates to:
  /// **'Paste mcpServers JSON or plugin list here...'**
  String get import_mcp_json_placeholder;

  /// Toast message on successful MCP import
  ///
  /// In en, this message translates to:
  /// **'Successfully imported {count} integration(s)'**
  String mcp_import_success(int count);

  /// Toast message on failed MCP import
  ///
  /// In en, this message translates to:
  /// **'No valid MCP integrations found in JSON'**
  String get mcp_import_failed;

  /// Notification banner title
  ///
  /// In en, this message translates to:
  /// **'Enable Notifications'**
  String get enable_notifications;

  /// Notification banner subtitle
  ///
  /// In en, this message translates to:
  /// **'Get notified when models finish downloading.'**
  String get enable_notifications_desc;

  /// Chat history screen title
  ///
  /// In en, this message translates to:
  /// **'Chat History'**
  String get chat_history_title;

  /// Recent conversation timestamp
  ///
  /// In en, this message translates to:
  /// **'Just now'**
  String get conversation_just_now;

  /// Minutes ago timestamp
  ///
  /// In en, this message translates to:
  /// **'{minutes}m ago'**
  String conversation_minutes_ago(int minutes);

  /// Hours ago timestamp
  ///
  /// In en, this message translates to:
  /// **'{hours}h ago'**
  String conversation_hours_ago(int hours);

  /// Yesterday timestamp
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get conversation_yesterday;

  /// Days ago timestamp
  ///
  /// In en, this message translates to:
  /// **'{days}d ago'**
  String conversation_days_ago(int days);

  /// Full date timestamp
  ///
  /// In en, this message translates to:
  /// **'{month}/{day}/{year}'**
  String conversation_date(int month, int day, int year);

  /// Options menu tooltip
  ///
  /// In en, this message translates to:
  /// **'Options'**
  String get options_tooltip;

  /// Search empty state
  ///
  /// In en, this message translates to:
  /// **'No results found'**
  String get no_results_found;

  /// Empty conversations state
  ///
  /// In en, this message translates to:
  /// **'No conversations yet'**
  String get no_conversations_yet;

  /// Search empty state subtitle
  ///
  /// In en, this message translates to:
  /// **'Try a different search term'**
  String get try_different_search;

  /// Empty state subtitle when no conversations
  ///
  /// In en, this message translates to:
  /// **'Start a new conversation'**
  String get start_new_conversation;

  /// Rename dialog title
  ///
  /// In en, this message translates to:
  /// **'Rename conversation'**
  String get rename_conversation;

  /// Rename text field hint
  ///
  /// In en, this message translates to:
  /// **'Enter new title'**
  String get enter_new_title;

  /// Pinned conversations section header
  ///
  /// In en, this message translates to:
  /// **'PINNED'**
  String get pinned_section;

  /// Today section header
  ///
  /// In en, this message translates to:
  /// **'TODAY'**
  String get today_section;

  /// Yesterday section header
  ///
  /// In en, this message translates to:
  /// **'YESTERDAY'**
  String get yesterday_section;

  /// Previous 7 days section header
  ///
  /// In en, this message translates to:
  /// **'PREVIOUS 7 DAYS'**
  String get previous_7_days;

  /// Previous 30 days section header
  ///
  /// In en, this message translates to:
  /// **'PREVIOUS 30 DAYS'**
  String get previous_30_days;

  /// Older conversations section header
  ///
  /// In en, this message translates to:
  /// **'OLDER'**
  String get older_section;

  /// Onboarding title to select application language
  ///
  /// In en, this message translates to:
  /// **'Choose Language'**
  String get onboarding_choose_language;

  /// Onboarding description for language selection
  ///
  /// In en, this message translates to:
  /// **'Select your preferred language. You can change this anytime in settings.'**
  String get onboarding_choose_language_desc;

  /// Onboarding screen branding text
  ///
  /// In en, this message translates to:
  /// **'LOCALMIND'**
  String get onboarding_localmind;

  /// Onboarding heading for server connection
  ///
  /// In en, this message translates to:
  /// **'Connect Your\nServer'**
  String get onboarding_connect_server;

  /// Onboarding server connection description
  ///
  /// In en, this message translates to:
  /// **'Connect to LM Studio, Ollama,\nOllama Cloud, or OpenRouter to\nstart your private AI experience.'**
  String get onboarding_connect_desc;

  /// Subtitle for the OpenAI compatible server card in onboarding
  ///
  /// In en, this message translates to:
  /// **'OpenAI-compatible API'**
  String get openai_compatible_api;

  /// Hint shown when a user enters an https URL for a local server
  ///
  /// In en, this message translates to:
  /// **'HTTPS requires SSL'**
  String get https_requires_ssl;

  /// Hint shown with the HTTPS warning chip
  ///
  /// In en, this message translates to:
  /// **'Most local setups use http://'**
  String get most_local_setups_use_http;

  /// Onboarding welcome message
  ///
  /// In en, this message translates to:
  /// **'Welcome to LocalMind'**
  String get onboarding_welcome;

  /// On-device server type card title
  ///
  /// In en, this message translates to:
  /// **'On-Device'**
  String get server_type_on_device;

  /// LM Studio server type card title
  ///
  /// In en, this message translates to:
  /// **'LM Studio'**
  String get server_type_lm_studio;

  /// Ollama server type card title
  ///
  /// In en, this message translates to:
  /// **'Ollama'**
  String get server_type_ollama;

  /// Ollama Cloud server type card title
  ///
  /// In en, this message translates to:
  /// **'Ollama Cloud'**
  String get server_type_ollama_cloud;

  /// Ollama Cloud server type card subtitle
  ///
  /// In en, this message translates to:
  /// **'CLOUD MANAGED'**
  String get server_type_ollama_cloud_sub;

  /// Ollama Cloud server type display
  ///
  /// In en, this message translates to:
  /// **'Ollama Cloud'**
  String get server_type_ollama_cloud_display;

  /// Ollama Cloud default address
  ///
  /// In en, this message translates to:
  /// **'ollama.com'**
  String get server_address_ollama_cloud;

  /// Disclosure shown when connecting to Ollama Cloud about data being sent to their servers
  ///
  /// In en, this message translates to:
  /// **'By connecting Ollama Cloud, your chat messages and inputs are sent to Ollama\'s managed servers for inference. LocalMind does not track or store your conversations. You can revoke this key any time at ollama.com/settings/keys.'**
  String get ollama_cloud_disclosure;

  /// Validation: API key required for Ollama Cloud
  ///
  /// In en, this message translates to:
  /// **'API Key required for Ollama Cloud'**
  String get api_key_required_ollama_cloud;

  /// Hint for the Ollama Cloud API key input
  ///
  /// In en, this message translates to:
  /// **'Paste your Ollama Cloud API key'**
  String get api_key_hint_ollama_cloud;

  /// Add server screen subtitle for Ollama Cloud
  ///
  /// In en, this message translates to:
  /// **'Connect to Ollama Cloud with an API key from ollama.com/settings/keys to access managed cloud models.'**
  String get add_server_ollama_cloud_subtitle;

  /// Add server screen subtitle for OpenRouter
  ///
  /// In en, this message translates to:
  /// **'Connect through OpenRouter with a valid API key and keep this profile ready for model routing.'**
  String get add_server_openrouter_subtitle;

  /// Add server screen subtitle for Requesty
  ///
  /// In en, this message translates to:
  /// **'Connect through Requesty with a valid API key and keep this profile ready for model routing.'**
  String get add_server_requesty_subtitle;

  /// Add server screen subtitle for Standard Compute
  ///
  /// In en, this message translates to:
  /// **'Connect through Standard Compute with a valid API key and keep this profile ready for model routing.'**
  String get add_server_standard_compute_subtitle;

  /// Add server screen subtitle for QuickSilver Pro
  ///
  /// In en, this message translates to:
  /// **'Connect through QuickSilver Pro with a valid API key and keep this profile ready for model routing.'**
  String get add_server_quicksilver_pro_subtitle;

  /// Add server screen subtitle for endpoint-based servers
  ///
  /// In en, this message translates to:
  /// **'Configure a local or self-hosted endpoint, then verify the connection before saving.'**
  String get add_server_endpoint_subtitle;

  /// OpenRouter server type card title
  ///
  /// In en, this message translates to:
  /// **'OpenRouter'**
  String get server_type_openrouter;

  /// Requesty server type card title
  ///
  /// In en, this message translates to:
  /// **'Requesty'**
  String get server_type_requesty;

  /// Standard Compute server type card title
  ///
  /// In en, this message translates to:
  /// **'Standard Compute'**
  String get server_type_standard_compute;

  /// QuickSilver Pro server type card title
  ///
  /// In en, this message translates to:
  /// **'QuickSilver Pro'**
  String get server_type_quicksilver_pro;

  /// OpenRouter server type card subtitle
  ///
  /// In en, this message translates to:
  /// **'UNIFIED CLOUD'**
  String get server_type_openrouter_sub;

  /// Requesty server type card subtitle
  ///
  /// In en, this message translates to:
  /// **'UNIFIED CLOUD'**
  String get server_type_requesty_sub;

  /// Standard Compute server type card subtitle
  ///
  /// In en, this message translates to:
  /// **'UNIFIED CLOUD'**
  String get server_type_standard_compute_sub;

  /// QuickSilver Pro server type card subtitle
  ///
  /// In en, this message translates to:
  /// **'UNIFIED CLOUD'**
  String get server_type_quicksilver_pro_sub;

  /// Onboarding ready status
  ///
  /// In en, this message translates to:
  /// **'READY TO CONTINUE'**
  String get ready_continue;

  /// Onboarding waiting status
  ///
  /// In en, this message translates to:
  /// **'WAITING FOR SELECTION'**
  String get waiting_selection;

  /// Onboarding setup screen title
  ///
  /// In en, this message translates to:
  /// **'Setup Connection'**
  String get setup_connection;

  /// Onboarding setup description
  ///
  /// In en, this message translates to:
  /// **'Configure your {server} server to start chatting.'**
  String setup_connection_desc(String server);

  /// Server name field label
  ///
  /// In en, this message translates to:
  /// **'Server Name'**
  String get server_name;

  /// Validation: name required
  ///
  /// In en, this message translates to:
  /// **'Name required'**
  String get name_required;

  /// Validation: max 50 chars
  ///
  /// In en, this message translates to:
  /// **'Max 50 characters'**
  String get name_max_50;

  /// Host field label
  ///
  /// In en, this message translates to:
  /// **'Host / IP Address'**
  String get host_label;

  /// Validation: host required
  ///
  /// In en, this message translates to:
  /// **'Host required'**
  String get host_required;

  /// Port field label
  ///
  /// In en, this message translates to:
  /// **'Port'**
  String get port_label;

  /// Validation: port required
  ///
  /// In en, this message translates to:
  /// **'Port required'**
  String get port_required;

  /// Validation: invalid port number
  ///
  /// In en, this message translates to:
  /// **'Must be a number'**
  String get port_invalid;

  /// Validation: port range
  ///
  /// In en, this message translates to:
  /// **'Enter a valid port (1-65535)'**
  String get port_range;

  /// Required API key label
  ///
  /// In en, this message translates to:
  /// **'API Key *'**
  String get api_key_required;

  /// Optional API key label
  ///
  /// In en, this message translates to:
  /// **'API Key (Optional)'**
  String get api_key_optional;

  /// Validation: API key for OpenRouter
  ///
  /// In en, this message translates to:
  /// **'API Key required for OpenRouter'**
  String get api_key_required_openrouter;

  /// Validation: API key for Requesty
  ///
  /// In en, this message translates to:
  /// **'API Key required for Requesty'**
  String get api_key_required_requesty;

  /// Validation: API key for Standard Compute
  ///
  /// In en, this message translates to:
  /// **'API Key required for Standard Compute'**
  String get api_key_required_standard_compute;

  /// Validation: API key for QuickSilver Pro
  ///
  /// In en, this message translates to:
  /// **'API Key required for QuickSilver Pro'**
  String get api_key_required_quicksilver_pro;

  /// Validation: API key format
  ///
  /// In en, this message translates to:
  /// **'OpenRouter API keys start with sk-'**
  String get api_key_format;

  /// Server name field hint
  ///
  /// In en, this message translates to:
  /// **'My Server'**
  String get my_server_hint;

  /// Validation: name too long
  ///
  /// In en, this message translates to:
  /// **'Name must be 50 characters or less'**
  String get name_length_validation;

  /// Validation: invalid host
  ///
  /// In en, this message translates to:
  /// **'Enter a valid hostname or IP address'**
  String get host_valid;

  /// OpenRouter API key hint
  ///
  /// In en, this message translates to:
  /// **'sk-...'**
  String get api_key_hint_openrouter;

  /// Requesty API key hint
  ///
  /// In en, this message translates to:
  /// **'rqsty-...'**
  String get api_key_hint_requesty;

  /// Standard Compute API key hint
  ///
  /// In en, this message translates to:
  /// **'sk_live_...'**
  String get api_key_hint_standard_compute;

  /// QuickSilver Pro API key hint
  ///
  /// In en, this message translates to:
  /// **'sk-...'**
  String get api_key_hint_quicksilver_pro;

  /// Generic API key hint
  ///
  /// In en, this message translates to:
  /// **'For authenticated servers'**
  String get api_key_hint_generic;

  /// Update server button
  ///
  /// In en, this message translates to:
  /// **'Update Server'**
  String get update_server;

  /// Save server button
  ///
  /// In en, this message translates to:
  /// **'Save Server'**
  String get save_server;

  /// Server update snackbar
  ///
  /// In en, this message translates to:
  /// **'Server updated'**
  String get server_updated;

  /// Server added snackbar
  ///
  /// In en, this message translates to:
  /// **'Server added'**
  String get server_added;

  /// Onboarding download model screen title
  ///
  /// In en, this message translates to:
  /// **'Download a Model'**
  String get download_model_title;

  /// Onboarding download model description
  ///
  /// In en, this message translates to:
  /// **'Choose a model to download.\nIt will run locally on your device.'**
  String get download_model_desc;

  /// Title for dialog when user tries to continue without downloading a model
  ///
  /// In en, this message translates to:
  /// **'No Model Downloaded'**
  String get no_model_downloaded_title;

  /// Description for dialog when user tries to continue without downloading a model
  ///
  /// In en, this message translates to:
  /// **'To use on-device AI, you need to download or select at least one model. You can choose a model now, or skip and download one later in settings.'**
  String get no_model_downloaded_desc;

  /// Button label to dismiss warning and select or download a model
  ///
  /// In en, this message translates to:
  /// **'Choose Model'**
  String get choose_a_model;

  /// Button label to skip model download during onboarding
  ///
  /// In en, this message translates to:
  /// **'Skip for Now'**
  String get skip_for_now;

  /// Title for dialog when a model is actively downloading
  ///
  /// In en, this message translates to:
  /// **'Download in Progress'**
  String get download_in_progress_title;

  /// Description for dialog when a model is actively downloading
  ///
  /// In en, this message translates to:
  /// **'A model is currently downloading. You can wait for it to complete or continue in the background.'**
  String get download_in_progress_desc;

  /// Button label to wait for download to finish
  ///
  /// In en, this message translates to:
  /// **'Wait'**
  String get wait_for_download;

  /// Button label to continue while download runs in background
  ///
  /// In en, this message translates to:
  /// **'Continue Anyway'**
  String get continue_anyway;

  /// Hint text displayed above continue button when no model has been downloaded
  ///
  /// In en, this message translates to:
  /// **'At least one downloaded model is required for on-device chat.'**
  String get download_model_required_hint;

  /// Platform limitation notice
  ///
  /// In en, this message translates to:
  /// **'On-device inference is currently available on Android only.'**
  String get on_device_android_only;

  /// Total RAM label
  ///
  /// In en, this message translates to:
  /// **'Total RAM'**
  String get total_ram;

  /// Available label
  ///
  /// In en, this message translates to:
  /// **'Available'**
  String get available;

  /// Minimum RAM requirement label
  ///
  /// In en, this message translates to:
  /// **'{fileSize} GB RAM min'**
  String ram_min_required(String fileSize);

  /// Download progress display
  ///
  /// In en, this message translates to:
  /// **'{percent}% • {speed}'**
  String download_progress(String percent, String speed);

  /// Estimated time remaining label
  ///
  /// In en, this message translates to:
  /// **'ETA: {eta}'**
  String eta_label(String eta);

  /// Paused download status with progress
  ///
  /// In en, this message translates to:
  /// **'Paused - {percent}%'**
  String paused_progress(String percent);

  /// RAM warning during download
  ///
  /// In en, this message translates to:
  /// **'This model requires at least {ram} GB RAM, but your device has {totalMemory}. It may not run correctly or could cause the app to crash.'**
  String ram_warning_body_download(String ram, String totalMemory);

  /// RAM warning during model load
  ///
  /// In en, this message translates to:
  /// **'Your device has {availableRAM} available RAM, but this model recommends at least {ram} GB. Loading it might fail or cause instability.'**
  String ram_warning_body_load(String availableRAM, String ram);

  /// Onboarding theme selection title
  ///
  /// In en, this message translates to:
  /// **'Choose Theme'**
  String get choose_theme;

  /// Onboarding theme selection description
  ///
  /// In en, this message translates to:
  /// **'Personalize the app appearance. You can always change this later in settings.'**
  String get choose_theme_desc;

  /// System theme card title
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get theme_card_system;

  /// System theme card subtitle
  ///
  /// In en, this message translates to:
  /// **'Matches your device settings'**
  String get theme_card_system_sub;

  /// Light theme card title
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get theme_card_light;

  /// Light theme card subtitle
  ///
  /// In en, this message translates to:
  /// **'Clean and bright'**
  String get theme_card_light_sub;

  /// Dark theme card title
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get theme_card_dark;

  /// Dark theme card subtitle
  ///
  /// In en, this message translates to:
  /// **'Easy on the eyes'**
  String get theme_card_dark_sub;

  /// Claude theme card title
  ///
  /// In en, this message translates to:
  /// **'Claude'**
  String get theme_card_claude;

  /// Claude theme card subtitle
  ///
  /// In en, this message translates to:
  /// **'A warm, peach-tinted theme'**
  String get theme_card_claude_sub;

  /// Onboarding notification screen heading
  ///
  /// In en, this message translates to:
  /// **'Stay Updated'**
  String get stay_updated;

  /// Onboarding notification screen description
  ///
  /// In en, this message translates to:
  /// **'Get notified when your AI models finish downloading or when long-running tasks complete.'**
  String get stay_updated_desc;

  /// Notification benefit list item
  ///
  /// In en, this message translates to:
  /// **'Model download progress'**
  String get notification_benefit_downloads;

  /// Notification benefit list item
  ///
  /// In en, this message translates to:
  /// **'Generation completions'**
  String get notification_benefit_completions;

  /// Notification benefit list item
  ///
  /// In en, this message translates to:
  /// **'Background tasks status'**
  String get notification_benefit_background;

  /// Allow notifications button
  ///
  /// In en, this message translates to:
  /// **'Allow Notifications'**
  String get allow_notifications;

  /// Server list screen title
  ///
  /// In en, this message translates to:
  /// **'Servers'**
  String get servers_title;

  /// Empty server list title
  ///
  /// In en, this message translates to:
  /// **'No Servers Yet'**
  String get no_servers_yet;

  /// Empty server list description
  ///
  /// In en, this message translates to:
  /// **'Add your first server to start chatting with AI models.'**
  String get no_servers_desc;

  /// Add server button
  ///
  /// In en, this message translates to:
  /// **'Add Server'**
  String get add_server;

  /// Server switch snackbar
  ///
  /// In en, this message translates to:
  /// **'Switched to {name}'**
  String switched_to_server(String name);

  /// Edit server screen title
  ///
  /// In en, this message translates to:
  /// **'Edit Server'**
  String get edit_server;

  /// Add server screen title
  ///
  /// In en, this message translates to:
  /// **'Add Server'**
  String get add_server_title;

  /// Server type section label
  ///
  /// In en, this message translates to:
  /// **'Server Type'**
  String get server_type_label;

  /// Server icon section label
  ///
  /// In en, this message translates to:
  /// **'Server Icon'**
  String get server_icon_label;

  /// Default icon fallback text
  ///
  /// In en, this message translates to:
  /// **'Default icon'**
  String get default_icon;

  /// LM Studio server type display
  ///
  /// In en, this message translates to:
  /// **'LM Studio'**
  String get server_type_lm_studio_display;

  /// OpenAI compatible server type display
  ///
  /// In en, this message translates to:
  /// **'OpenAI Compatible'**
  String get server_type_openai_display;

  /// Ollama server type display
  ///
  /// In en, this message translates to:
  /// **'Ollama'**
  String get server_type_ollama_display;

  /// OpenRouter server type display
  ///
  /// In en, this message translates to:
  /// **'OpenRouter'**
  String get server_type_openrouter_display;

  /// Requesty server type display
  ///
  /// In en, this message translates to:
  /// **'Requesty'**
  String get server_type_requesty_display;

  /// Standard Compute server type display
  ///
  /// In en, this message translates to:
  /// **'Standard Compute'**
  String get server_type_standard_compute_display;

  /// QuickSilver Pro server type display
  ///
  /// In en, this message translates to:
  /// **'QuickSilver Pro'**
  String get server_type_quicksilver_pro_display;

  /// On-device server type display
  ///
  /// In en, this message translates to:
  /// **'On-Device'**
  String get server_type_on_device_display;

  /// OpenRouter default address
  ///
  /// In en, this message translates to:
  /// **'openrouter.ai'**
  String get server_address_openrouter;

  /// Requesty default address
  ///
  /// In en, this message translates to:
  /// **'router.requesty.ai'**
  String get server_address_requesty;

  /// Standard Compute default address
  ///
  /// In en, this message translates to:
  /// **'api.stdcmpt.com'**
  String get server_address_standard_compute;

  /// QuickSilver Pro default address
  ///
  /// In en, this message translates to:
  /// **'api.quicksilverpro.io'**
  String get server_address_quicksilver_pro;

  /// On-device server address
  ///
  /// In en, this message translates to:
  /// **'Local inference'**
  String get server_address_on_device;

  /// Server address display format
  ///
  /// In en, this message translates to:
  /// **'{host}:{port}'**
  String server_address_format(String host, String port);

  /// Default server badge
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get default_badge;

  /// Set as default menu item
  ///
  /// In en, this message translates to:
  /// **'Set as Default'**
  String get set_as_default;

  /// Icon picker sheet title
  ///
  /// In en, this message translates to:
  /// **'Select Icon'**
  String get select_icon;

  /// Icon picker sheet description
  ///
  /// In en, this message translates to:
  /// **'Choose an icon for your server'**
  String get select_icon_desc;

  /// Icon search field placeholder
  ///
  /// In en, this message translates to:
  /// **'Search icons...'**
  String get search_icons_hint;

  /// Server icon name
  ///
  /// In en, this message translates to:
  /// **'Server Stack'**
  String get server_icon_stack;

  /// Server icon name
  ///
  /// In en, this message translates to:
  /// **'Server Stack 02'**
  String get server_icon_stack2;

  /// Server icon name
  ///
  /// In en, this message translates to:
  /// **'Server Stack 03'**
  String get server_icon_stack3;

  /// Server icon name
  ///
  /// In en, this message translates to:
  /// **'Cloud'**
  String get server_icon_cloud;

  /// Server icon name
  ///
  /// In en, this message translates to:
  /// **'Cloud Server'**
  String get server_icon_cloud_server;

  /// Server icon name
  ///
  /// In en, this message translates to:
  /// **'MCP Server'**
  String get server_icon_mcp;

  /// Server icon name
  ///
  /// In en, this message translates to:
  /// **'Database'**
  String get server_icon_database;

  /// Server icon name
  ///
  /// In en, this message translates to:
  /// **'Database 01'**
  String get server_icon_database1;

  /// Server icon name
  ///
  /// In en, this message translates to:
  /// **'Database 02'**
  String get server_icon_database2;

  /// Server icon name
  ///
  /// In en, this message translates to:
  /// **'CPU'**
  String get server_icon_cpu;

  /// Server icon name
  ///
  /// In en, this message translates to:
  /// **'Chip'**
  String get server_icon_chip;

  /// Server icon name
  ///
  /// In en, this message translates to:
  /// **'Chip 02'**
  String get server_icon_chip2;

  /// Server icon name
  ///
  /// In en, this message translates to:
  /// **'Computer'**
  String get server_icon_computer;

  /// Server icon name
  ///
  /// In en, this message translates to:
  /// **'Laptop'**
  String get server_icon_laptop;

  /// Server icon name
  ///
  /// In en, this message translates to:
  /// **'Computer Terminal'**
  String get server_icon_terminal;

  /// Server icon name
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get server_icon_code;

  /// Server icon name
  ///
  /// In en, this message translates to:
  /// **'AI Brain'**
  String get server_icon_ai_brain;

  /// Server icon name
  ///
  /// In en, this message translates to:
  /// **'AI Brain 02'**
  String get server_icon_ai_brain2;

  /// Server icon name
  ///
  /// In en, this message translates to:
  /// **'AI Cloud'**
  String get server_icon_ai_cloud;

  /// Server icon name
  ///
  /// In en, this message translates to:
  /// **'AI Network'**
  String get server_icon_ai_network;

  /// Server icon name
  ///
  /// In en, this message translates to:
  /// **'AI Chat'**
  String get server_icon_ai_chat;

  /// Server icon name
  ///
  /// In en, this message translates to:
  /// **'Cellular Network'**
  String get server_icon_cellular;

  /// Server icon name
  ///
  /// In en, this message translates to:
  /// **'Plug 01'**
  String get server_icon_plug1;

  /// Server icon name
  ///
  /// In en, this message translates to:
  /// **'Plug 02'**
  String get server_icon_plug2;

  /// Server icon name
  ///
  /// In en, this message translates to:
  /// **'Bot'**
  String get server_icon_bot;

  /// Server icon name
  ///
  /// In en, this message translates to:
  /// **'Bot 02'**
  String get server_icon_bot2;

  /// Server icon name
  ///
  /// In en, this message translates to:
  /// **'Robotic'**
  String get server_icon_robotic;

  /// Server icon name
  ///
  /// In en, this message translates to:
  /// **'Rocket'**
  String get server_icon_rocket;

  /// Server icon name
  ///
  /// In en, this message translates to:
  /// **'Star'**
  String get server_icon_star;

  /// Server icon name
  ///
  /// In en, this message translates to:
  /// **'Settings 01'**
  String get server_icon_settings1;

  /// Server icon name
  ///
  /// In en, this message translates to:
  /// **'Settings 02'**
  String get server_icon_settings2;

  /// Server icon name
  ///
  /// In en, this message translates to:
  /// **'Home 01'**
  String get server_icon_home1;

  /// Server icon name
  ///
  /// In en, this message translates to:
  /// **'Home 02'**
  String get server_icon_home2;

  /// Server icon name
  ///
  /// In en, this message translates to:
  /// **'Folder 01'**
  String get server_icon_folder1;

  /// Server icon name
  ///
  /// In en, this message translates to:
  /// **'Folder 02'**
  String get server_icon_folder2;

  /// Server icon name
  ///
  /// In en, this message translates to:
  /// **'File 01'**
  String get server_icon_file1;

  /// Server icon name
  ///
  /// In en, this message translates to:
  /// **'Lock'**
  String get server_icon_lock;

  /// Server icon name
  ///
  /// In en, this message translates to:
  /// **'Key 01'**
  String get server_icon_key;

  /// Server icon name
  ///
  /// In en, this message translates to:
  /// **'Link 01'**
  String get server_icon_link;

  /// Server icon name
  ///
  /// In en, this message translates to:
  /// **'Globe'**
  String get server_icon_globe;

  /// Server icon name
  ///
  /// In en, this message translates to:
  /// **'API'**
  String get server_icon_api;

  /// Server icon name
  ///
  /// In en, this message translates to:
  /// **'Arrow Right 01'**
  String get server_icon_arrow_right;

  /// Server icon name
  ///
  /// In en, this message translates to:
  /// **'Check Circle'**
  String get server_icon_check;

  /// Server icon name
  ///
  /// In en, this message translates to:
  /// **'Alert Circle'**
  String get server_icon_alert;

  /// Server icon name
  ///
  /// In en, this message translates to:
  /// **'Info Circle'**
  String get server_icon_info;

  /// Server icon name
  ///
  /// In en, this message translates to:
  /// **'Zap'**
  String get server_icon_zap;

  /// Server icon name
  ///
  /// In en, this message translates to:
  /// **'Cloud Upload'**
  String get server_icon_cloud_upload;

  /// Server icon name
  ///
  /// In en, this message translates to:
  /// **'Cloud Download'**
  String get server_icon_cloud_download;

  /// Server icon name
  ///
  /// In en, this message translates to:
  /// **'Refresh'**
  String get server_icon_refresh;

  /// Server icon name
  ///
  /// In en, this message translates to:
  /// **'Hard Drive'**
  String get server_icon_hard_drive;

  /// Server icon name
  ///
  /// In en, this message translates to:
  /// **'Drive'**
  String get server_icon_drive;

  /// Persona list screen title
  ///
  /// In en, this message translates to:
  /// **'Personas'**
  String get personas_title;

  /// General persona category
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get persona_category_general;

  /// Coding persona category
  ///
  /// In en, this message translates to:
  /// **'Coding'**
  String get persona_category_coding;

  /// Education persona category
  ///
  /// In en, this message translates to:
  /// **'Education'**
  String get persona_category_education;

  /// Creative persona category
  ///
  /// In en, this message translates to:
  /// **'Creative'**
  String get persona_category_creative;

  /// Built-in personas section label
  ///
  /// In en, this message translates to:
  /// **'BUILT-IN'**
  String get persona_builtin_section;

  /// My personas section label
  ///
  /// In en, this message translates to:
  /// **'MY PERSONAS'**
  String get persona_my_section;

  /// Clone and edit persona action
  ///
  /// In en, this message translates to:
  /// **'Clone & Edit'**
  String get clone_edit;

  /// Built-in persona badge
  ///
  /// In en, this message translates to:
  /// **'Built-in'**
  String get builtin_badge;

  /// Empty persona list title
  ///
  /// In en, this message translates to:
  /// **'No personas found'**
  String get no_personas_found;

  /// Empty persona list subtitle
  ///
  /// In en, this message translates to:
  /// **'Create your first persona to customize AI behavior.'**
  String get no_personas_desc;

  /// Edit persona screen title
  ///
  /// In en, this message translates to:
  /// **'Edit Persona'**
  String get edit_persona;

  /// Create persona screen title
  ///
  /// In en, this message translates to:
  /// **'Create Persona'**
  String get create_persona;

  /// Create persona action button
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create_persona_button;

  /// Emoji selection label
  ///
  /// In en, this message translates to:
  /// **'Emoji'**
  String get emoji_label;

  /// Name field label
  ///
  /// In en, this message translates to:
  /// **'Name'**
  String get name_label;

  /// Persona name hint
  ///
  /// In en, this message translates to:
  /// **'My Persona'**
  String get my_persona_hint;

  /// Category field label
  ///
  /// In en, this message translates to:
  /// **'Category'**
  String get category_label;

  /// Optional description label
  ///
  /// In en, this message translates to:
  /// **'Description (optional)'**
  String get description_optional;

  /// Description field hint
  ///
  /// In en, this message translates to:
  /// **'What this persona does...'**
  String get description_hint;

  /// System prompt section label
  ///
  /// In en, this message translates to:
  /// **'System Prompt'**
  String get system_prompt;

  /// Character counter for system prompt
  ///
  /// In en, this message translates to:
  /// **'{currentLen}/4000'**
  String character_count_max(int currentLen);

  /// Preview placeholder when no prompt
  ///
  /// In en, this message translates to:
  /// **'No prompt yet...'**
  String get no_prompt_placeholder;

  /// System prompt text field hint
  ///
  /// In en, this message translates to:
  /// **'You are a helpful assistant...'**
  String get prompt_hint;

  /// Validation: prompt required
  ///
  /// In en, this message translates to:
  /// **'System prompt is required'**
  String get prompt_required;

  /// Validation: prompt max chars
  ///
  /// In en, this message translates to:
  /// **'Max 4000 characters'**
  String get prompt_max_chars;

  /// Soft warning shown when the persona prompt exceeds the recommended length
  ///
  /// In en, this message translates to:
  /// **'Long prompts ({count} characters) use more of the model\'s context window and can slow replies or cause errors on smaller models.'**
  String prompt_length_warning(int count);

  /// Expandable advanced settings section
  ///
  /// In en, this message translates to:
  /// **'Advanced Settings'**
  String get advanced_settings;

  /// Temperature field label in personas
  ///
  /// In en, this message translates to:
  /// **'Temperature (0.0-2.0)'**
  String get temperature_label;

  /// Top P field label in personas
  ///
  /// In en, this message translates to:
  /// **'Top P (0.0-1.0)'**
  String get top_p_label;

  /// Temperature field hint
  ///
  /// In en, this message translates to:
  /// **'0.7'**
  String get temp_hint;

  /// Top P field hint
  ///
  /// In en, this message translates to:
  /// **'0.9'**
  String get top_p_hint;

  /// Range validation error (temperature)
  ///
  /// In en, this message translates to:
  /// **'0.0-2.0'**
  String get range_0_2;

  /// Range validation error (top P)
  ///
  /// In en, this message translates to:
  /// **'0.0-1.0'**
  String get range_0_1;

  /// Persona update snackbar
  ///
  /// In en, this message translates to:
  /// **'Persona updated'**
  String get persona_updated;

  /// Persona creation snackbar
  ///
  /// In en, this message translates to:
  /// **'Persona created'**
  String get persona_created;

  /// TTS model manager screen title
  ///
  /// In en, this message translates to:
  /// **'Text To Speech Models'**
  String get tts_models_title;

  /// Always available status
  ///
  /// In en, this message translates to:
  /// **'Always available'**
  String get always_available;

  /// System TTS engine description
  ///
  /// In en, this message translates to:
  /// **'Uses your device\'s built-in text-to-speech engine.\nNo downloads required. Voice selection uses your device\'s system settings.'**
  String get tts_system_desc;

  /// Downloading status text
  ///
  /// In en, this message translates to:
  /// **'Downloading...'**
  String get downloading_status;

  /// Kitten TTS engine description
  ///
  /// In en, this message translates to:
  /// **'Lightning-fast neural TTS with 8 expressive voices.\nRequires {size} download.'**
  String tts_kitten_desc(String size);

  /// Piper TTS engine description
  ///
  /// In en, this message translates to:
  /// **'Fast offline Piper voices with 2 expressive voices.\nRequires {size} download per voice.'**
  String tts_piper_desc(String size);

  /// Kokoro TTS engine description
  ///
  /// In en, this message translates to:
  /// **'Most natural offline voices with 11 English voices.\nRequires {size} download.'**
  String tts_kokoro_desc(String size);

  /// Engine specification display
  ///
  /// In en, this message translates to:
  /// **'{sizeMb} MB · {ramMb} MB RAM · {voiceCount} voices'**
  String engine_spec(String sizeMb, String ramMb, int voiceCount);

  /// On-device model manager screen title
  ///
  /// In en, this message translates to:
  /// **'On-Device Models'**
  String get on_device_models_title;

  /// Settings field label for an optional Hugging Face access token
  ///
  /// In en, this message translates to:
  /// **'Hugging Face Token (Optional)'**
  String get settings_huggingface_token;

  /// Description for the Hugging Face token setting
  ///
  /// In en, this message translates to:
  /// **'Required only for gated models (e.g. Gemma). Get a token at huggingface.co/settings/tokens.'**
  String get settings_huggingface_token_desc;

  /// Toast text after a Hugging Face token is saved
  ///
  /// In en, this message translates to:
  /// **'Token saved'**
  String get settings_huggingface_token_set;

  /// Toast text after a Hugging Face token is cleared
  ///
  /// In en, this message translates to:
  /// **'Token cleared'**
  String get settings_huggingface_token_cleared;

  /// Badge on a model that is gated on Hugging Face
  ///
  /// In en, this message translates to:
  /// **'Requires a Hugging Face token'**
  String get model_requires_huggingface_token;

  /// Inline warning shown when a gated model download is attempted without a token
  ///
  /// In en, this message translates to:
  /// **'This model is gated on Hugging Face. Add a token in Settings → On-Device Inference to download it.'**
  String get model_missing_huggingface_token;

  /// Button label to set/edit a Hugging Face token
  ///
  /// In en, this message translates to:
  /// **'Set token'**
  String get set_huggingface_token;

  /// Button label to clear a saved Hugging Face token
  ///
  /// In en, this message translates to:
  /// **'Clear'**
  String get clear_huggingface_token;

  /// Title of the dialog for entering a Hugging Face token
  ///
  /// In en, this message translates to:
  /// **'Hugging Face Access Token'**
  String get edit_huggingface_token_dialog_title;

  /// Placeholder for the Hugging Face token input field
  ///
  /// In en, this message translates to:
  /// **'hf_…'**
  String get huggingface_token_dialog_hint;

  /// Short description for the Ollama server type
  ///
  /// In en, this message translates to:
  /// **'Local AI engine. No API key required.'**
  String get server_type_ollama_desc;

  /// Short description for the On-Device server type
  ///
  /// In en, this message translates to:
  /// **'Runs on your phone. Some models need a Hugging Face token.'**
  String get server_type_on_device_desc;

  /// Short description for the LM Studio server type
  ///
  /// In en, this message translates to:
  /// **'Local API server. No API key required.'**
  String get server_type_lm_studio_desc;

  /// Available models section title
  ///
  /// In en, this message translates to:
  /// **'Available Models'**
  String get available_models;

  /// Device memory card title
  ///
  /// In en, this message translates to:
  /// **'Device Memory'**
  String get device_memory;

  /// RAM usage label
  ///
  /// In en, this message translates to:
  /// **'RAM Usage'**
  String get ram_usage;

  /// Memory status healthy
  ///
  /// In en, this message translates to:
  /// **'Healthy'**
  String get memory_healthy;

  /// Memory status critical
  ///
  /// In en, this message translates to:
  /// **'Critical'**
  String get memory_critical;

  /// Memory status low
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get memory_low;

  /// RAM usage percentage
  ///
  /// In en, this message translates to:
  /// **'{percent}% used'**
  String ram_used(String percent);

  /// Available RAM stat label
  ///
  /// In en, this message translates to:
  /// **'Available RAM'**
  String get available_ram;

  /// Total capacity stat label
  ///
  /// In en, this message translates to:
  /// **'Total Capacity'**
  String get total_capacity;

  /// Model loaded status
  ///
  /// In en, this message translates to:
  /// **'Loaded'**
  String get loaded_status;

  /// Backend selector section title
  ///
  /// In en, this message translates to:
  /// **'Inference Backend'**
  String get inference_backend;

  /// iOS backend limitation notice
  ///
  /// In en, this message translates to:
  /// **'Only CPU backend is available on iOS.'**
  String get backend_ios_notice;

  /// CPU backend description
  ///
  /// In en, this message translates to:
  /// **'Works on all devices. Most compatible.'**
  String get backend_cpu_desc;

  /// GPU backend description
  ///
  /// In en, this message translates to:
  /// **'OpenCL acceleration. Faster on supported devices.'**
  String get backend_gpu_desc;

  /// NPU backend description
  ///
  /// In en, this message translates to:
  /// **'Vendor NPU (Qualcomm/MediaTek). Fastest inference.'**
  String get backend_npu_desc;

  /// Model picker sheet title
  ///
  /// In en, this message translates to:
  /// **'Select model'**
  String get select_model_title;

  /// Refresh models tooltip
  ///
  /// In en, this message translates to:
  /// **'Refresh models'**
  String get refresh_models;

  /// Model search field hint
  ///
  /// In en, this message translates to:
  /// **'Search models...'**
  String get search_models_hint;

  /// Model picker empty state title
  ///
  /// In en, this message translates to:
  /// **'No server connected'**
  String get no_server_connected;

  /// Model picker empty state subtitle
  ///
  /// In en, this message translates to:
  /// **'Add a server first to see available models.'**
  String get add_server_first;

  /// Model load error title
  ///
  /// In en, this message translates to:
  /// **'Failed to load models'**
  String get failed_load_models;

  /// Empty models state
  ///
  /// In en, this message translates to:
  /// **'No models available'**
  String get no_models_available;

  /// No search results for models
  ///
  /// In en, this message translates to:
  /// **'No models match \"{searchQuery}\"'**
  String no_models_match(String searchQuery);

  /// Model load failure snackbar
  ///
  /// In en, this message translates to:
  /// **'Failed to load model: {error}'**
  String model_load_failed(String error);

  /// Ollama model unloaded status
  ///
  /// In en, this message translates to:
  /// **'Unload requested for {name}. If Ollama is reachable, the model is released immediately.'**
  String model_unloaded_ollama(String name);

  /// Model unloaded success snackbar
  ///
  /// In en, this message translates to:
  /// **'{name} unloaded successfully'**
  String model_unloaded_success(String name);

  /// Model unload failure snackbar
  ///
  /// In en, this message translates to:
  /// **'Failed to unload model: {error}'**
  String model_unload_failed(String error);

  /// Unload model tooltip
  ///
  /// In en, this message translates to:
  /// **'Unload from server'**
  String get unload_from_server;

  /// Context length chip
  ///
  /// In en, this message translates to:
  /// **'{ctx} ctx'**
  String context_chip(String ctx);

  /// Button to unload all loaded models
  ///
  /// In en, this message translates to:
  /// **'Unload all'**
  String get unload_all_models;

  /// Count of currently loaded models
  ///
  /// In en, this message translates to:
  /// **'{count} loaded'**
  String loaded_models_count(int count);

  /// Snackbar after unloading all models
  ///
  /// In en, this message translates to:
  /// **'All models unloaded'**
  String get all_models_unloaded;

  /// Branch conversation from a message
  ///
  /// In en, this message translates to:
  /// **'Branch chat'**
  String get branch_chat;

  /// Branch chat option description
  ///
  /// In en, this message translates to:
  /// **'Start a new conversation from this message'**
  String get branch_chat_desc;

  /// Description shown when editing an assistant message
  ///
  /// In en, this message translates to:
  /// **'Edit the assistant response text.'**
  String get edit_assistant_message_desc;

  /// Tooltip for switching to the model used in a message
  ///
  /// In en, this message translates to:
  /// **'Switch to {modelName}'**
  String switch_to_model(String modelName, Object model);

  /// Download notification title
  ///
  /// In en, this message translates to:
  /// **'Downloading {modelName}...'**
  String download_notification_title(String modelName);

  /// Download complete notification title
  ///
  /// In en, this message translates to:
  /// **'Download complete!'**
  String get download_complete_notification;

  /// Download complete notification body
  ///
  /// In en, this message translates to:
  /// **'{modelName} has been downloaded successfully.'**
  String download_complete_body(String modelName);

  /// Download failed notification title
  ///
  /// In en, this message translates to:
  /// **'Download failed: {error}'**
  String download_failed_notification(String error);

  /// Download failed notification body
  ///
  /// In en, this message translates to:
  /// **'Failed to download {modelName}.'**
  String download_failed_body(String modelName);

  /// System TTS engine display name
  ///
  /// In en, this message translates to:
  /// **'System TTS'**
  String get engine_name_system;

  /// System TTS engine tagline
  ///
  /// In en, this message translates to:
  /// **'Built-in device engine'**
  String get engine_tagline_system;

  /// Kitten TTS engine display name
  ///
  /// In en, this message translates to:
  /// **'Kitten TTS'**
  String get engine_name_kitten;

  /// Kitten TTS engine tagline
  ///
  /// In en, this message translates to:
  /// **'High-speed neural TTS'**
  String get engine_tagline_kitten;

  /// Sherpa ONNX engine display name
  ///
  /// In en, this message translates to:
  /// **'Sherpa ONNX VITS'**
  String get engine_name_sherpa;

  /// Sherpa ONNX engine tagline
  ///
  /// In en, this message translates to:
  /// **'Offline Piper voices'**
  String get engine_tagline_sherpa;

  /// Kitten TTS voice name
  ///
  /// In en, this message translates to:
  /// **'Jasper'**
  String get voice_jasper;

  /// Kitten TTS voice name
  ///
  /// In en, this message translates to:
  /// **'Bella'**
  String get voice_bella;

  /// Kitten TTS voice name
  ///
  /// In en, this message translates to:
  /// **'Bruno'**
  String get voice_bruno;

  /// Kitten TTS voice name
  ///
  /// In en, this message translates to:
  /// **'Luna'**
  String get voice_luna;

  /// Kitten TTS voice name
  ///
  /// In en, this message translates to:
  /// **'Hugo'**
  String get voice_hugo;

  /// Kitten TTS voice name
  ///
  /// In en, this message translates to:
  /// **'Rosie'**
  String get voice_rosie;

  /// Kitten TTS voice name
  ///
  /// In en, this message translates to:
  /// **'Leo'**
  String get voice_leo;

  /// Kitten TTS voice name
  ///
  /// In en, this message translates to:
  /// **'Kiki'**
  String get voice_kiki;

  /// Piper voice name
  ///
  /// In en, this message translates to:
  /// **'Lessac (US)'**
  String get voice_lessac;

  /// Piper voice name
  ///
  /// In en, this message translates to:
  /// **'Ryan (US)'**
  String get voice_ryan;

  /// On-device model name
  ///
  /// In en, this message translates to:
  /// **'Qwen 3 0.6B'**
  String get model_qwen_3;

  /// Qwen 3 model description
  ///
  /// In en, this message translates to:
  /// **'Smallest general-purpose chat model. Fast responses, low memory usage.'**
  String get model_qwen_3_desc;

  /// Apache license label
  ///
  /// In en, this message translates to:
  /// **'Apache-2.0'**
  String get model_license_apache;

  /// On-device model name
  ///
  /// In en, this message translates to:
  /// **'Qwen 2.5 1.5B Instruct'**
  String get model_qwen_25;

  /// Qwen 2.5 model description
  ///
  /// In en, this message translates to:
  /// **'Balanced quality and size. Good for general conversation.'**
  String get model_qwen_25_desc;

  /// On-device model name
  ///
  /// In en, this message translates to:
  /// **'DeepSeek R1 Distill Qwen 1.5B'**
  String get model_deepseek;

  /// DeepSeek model description
  ///
  /// In en, this message translates to:
  /// **'Reasoning and chain-of-thought model. Best for logical tasks.'**
  String get model_deepseek_desc;

  /// MIT license label
  ///
  /// In en, this message translates to:
  /// **'MIT'**
  String get model_license_mit;

  /// On-device model name
  ///
  /// In en, this message translates to:
  /// **'Gemma 4 E2B Instruct'**
  String get model_gemma;

  /// Gemma model description
  ///
  /// In en, this message translates to:
  /// **'Google flagship model. Highest quality, requires more RAM.'**
  String get model_gemma_desc;

  /// Markdown export header
  ///
  /// In en, this message translates to:
  /// **'*Exported from LocalMind — {date}*'**
  String export_header(String date);

  /// Markdown export user role label
  ///
  /// In en, this message translates to:
  /// **'## 👤 User'**
  String get export_role_user;

  /// Markdown export assistant role label
  ///
  /// In en, this message translates to:
  /// **'## 🤖 Assistant'**
  String get export_role_assistant;

  /// Markdown export system role label
  ///
  /// In en, this message translates to:
  /// **'## ⚙️ System'**
  String get export_role_system;

  /// Markdown export tool role label
  ///
  /// In en, this message translates to:
  /// **'## 🔧 Tool'**
  String get export_role_tool;

  /// Text export user role prefix
  ///
  /// In en, this message translates to:
  /// **'[USER]'**
  String get export_text_user;

  /// Text export assistant role prefix
  ///
  /// In en, this message translates to:
  /// **'[ASSISTANT]'**
  String get export_text_assistant;

  /// Text export system role prefix
  ///
  /// In en, this message translates to:
  /// **'[SYSTEM]'**
  String get export_text_system;

  /// Text export tool role prefix
  ///
  /// In en, this message translates to:
  /// **'[TOOL]'**
  String get export_text_tool;

  /// Export user role label
  ///
  /// In en, this message translates to:
  /// **'USER'**
  String get export_label_user;

  /// Export assistant role label
  ///
  /// In en, this message translates to:
  /// **'ASSISTANT'**
  String get export_label_assistant;

  /// Export system role label
  ///
  /// In en, this message translates to:
  /// **'SYSTEM'**
  String get export_label_system;

  /// Export tool role label
  ///
  /// In en, this message translates to:
  /// **'TOOL'**
  String get export_label_tool;

  /// Fallback text when no model is selected
  ///
  /// In en, this message translates to:
  /// **'Select a model to start chatting'**
  String get select_model_hint;

  /// Test notification title
  ///
  /// In en, this message translates to:
  /// **'Test notification'**
  String get test_notification_title;

  /// Test notification body
  ///
  /// In en, this message translates to:
  /// **'This is a test notification for model download progress.'**
  String get test_notification_body;

  /// TTS background playback support status
  ///
  /// In en, this message translates to:
  /// **'Supports background playback as native audio'**
  String get tts_supports_background;

  /// TTS background playback support status
  ///
  /// In en, this message translates to:
  /// **'Note: The other TTS services support background playback as native audio.'**
  String get tts_other_services_background_note;

  /// No description provided for @gguf_imported_models_title.
  ///
  /// In en, this message translates to:
  /// **'Imported GGUF models'**
  String get gguf_imported_models_title;

  /// No description provided for @gguf_imported_models_empty_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Import a GGUF from your device or add one from Hugging Face. Imported models run locally with llama.cpp.'**
  String get gguf_imported_models_empty_subtitle;

  /// No description provided for @gguf_imported_models_ready.
  ///
  /// In en, this message translates to:
  /// **'imported models ready for local inference.'**
  String get gguf_imported_models_ready;

  /// No description provided for @gguf_curated_models_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Curated on-device models you can download and manage inside LocalMind.'**
  String get gguf_curated_models_subtitle;

  /// No description provided for @gguf_only_supported.
  ///
  /// In en, this message translates to:
  /// **'Only GGUF models are supported for this import.'**
  String get gguf_only_supported;

  /// No description provided for @gguf_imported_from_local_file.
  ///
  /// In en, this message translates to:
  /// **'imported from local file.'**
  String get gguf_imported_from_local_file;

  /// No description provided for @gguf_import_failed.
  ///
  /// In en, this message translates to:
  /// **'Failed to import GGUF model'**
  String get gguf_import_failed;

  /// No description provided for @gguf_imported_from_huggingface.
  ///
  /// In en, this message translates to:
  /// **'imported from Hugging Face.'**
  String get gguf_imported_from_huggingface;

  /// No description provided for @gguf_import_canceled.
  ///
  /// In en, this message translates to:
  /// **'GGUF import canceled.'**
  String get gguf_import_canceled;

  /// No description provided for @gguf_enter_huggingface_url.
  ///
  /// In en, this message translates to:
  /// **'Enter a Hugging Face GGUF URL.'**
  String get gguf_enter_huggingface_url;

  /// No description provided for @gguf_only_official_huggingface_urls.
  ///
  /// In en, this message translates to:
  /// **'Only official Hugging Face GGUF URLs are supported.'**
  String get gguf_only_official_huggingface_urls;

  /// No description provided for @gguf_use_https_url.
  ///
  /// In en, this message translates to:
  /// **'Use an HTTPS Hugging Face URL for GGUF import.'**
  String get gguf_use_https_url;

  /// No description provided for @gguf_url_must_point_to_file.
  ///
  /// In en, this message translates to:
  /// **'The Hugging Face URL must point directly to a .gguf file.'**
  String get gguf_url_must_point_to_file;

  /// No description provided for @gguf_unable_to_detect_file_name.
  ///
  /// In en, this message translates to:
  /// **'Unable to determine the GGUF file name.'**
  String get gguf_unable_to_detect_file_name;

  /// No description provided for @gguf_download_empty.
  ///
  /// In en, this message translates to:
  /// **'The downloaded GGUF file was empty or missing.'**
  String get gguf_download_empty;

  /// No description provided for @gguf_selected_file_missing.
  ///
  /// In en, this message translates to:
  /// **'Selected model file does not exist.'**
  String get gguf_selected_file_missing;

  /// No description provided for @gguf_import_action.
  ///
  /// In en, this message translates to:
  /// **'Import GGUF'**
  String get gguf_import_action;

  /// No description provided for @gguf_overview_title.
  ///
  /// In en, this message translates to:
  /// **'Add/import your models'**
  String get gguf_overview_title;

  /// No description provided for @gguf_overview_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Import a GGUF or LiteRT model from local storage, from a URL, or search Hugging Face. Imported models stay on this device.'**
  String get gguf_overview_subtitle;

  /// No description provided for @gguf_imported_count_label.
  ///
  /// In en, this message translates to:
  /// **'imported'**
  String get gguf_imported_count_label;

  /// No description provided for @gguf_local_files_label.
  ///
  /// In en, this message translates to:
  /// **'local files'**
  String get gguf_local_files_label;

  /// No description provided for @gguf_huggingface_label.
  ///
  /// In en, this message translates to:
  /// **'Hugging Face'**
  String get gguf_huggingface_label;

  /// No description provided for @gguf_import_local_title.
  ///
  /// In en, this message translates to:
  /// **'Import local GGUF'**
  String get gguf_import_local_title;

  /// No description provided for @gguf_import_local_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Copy a .gguf file from this device'**
  String get gguf_import_local_subtitle;

  /// No description provided for @gguf_import_huggingface_title.
  ///
  /// In en, this message translates to:
  /// **'Import from Hugging Face'**
  String get gguf_import_huggingface_title;

  /// No description provided for @gguf_import_huggingface_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Paste a GGUF URL or repo path'**
  String get gguf_import_huggingface_subtitle;

  /// No description provided for @gguf_no_imported_title.
  ///
  /// In en, this message translates to:
  /// **'No imported GGUF models yet'**
  String get gguf_no_imported_title;

  /// No description provided for @gguf_no_imported_subtitle.
  ///
  /// In en, this message translates to:
  /// **'You can bring your own GGUF file from device storage or paste a Hugging Face URL or repo path that points to a .gguf file.'**
  String get gguf_no_imported_subtitle;

  /// No description provided for @gguf_import_huggingface_dialog_title.
  ///
  /// In en, this message translates to:
  /// **'Import GGUF from Hugging Face'**
  String get gguf_import_huggingface_dialog_title;

  /// No description provided for @gguf_import_huggingface_dialog_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Paste a direct GGUF URL or a Hugging Face repo path like `owner/repo/blob/main/model.gguf`. Blob links are converted automatically.'**
  String get gguf_import_huggingface_dialog_subtitle;

  /// No description provided for @gguf_url_or_repo_path.
  ///
  /// In en, this message translates to:
  /// **'GGUF URL or repo path'**
  String get gguf_url_or_repo_path;

  /// No description provided for @paste.
  ///
  /// In en, this message translates to:
  /// **'Paste'**
  String get paste;

  /// No description provided for @gguf_browse.
  ///
  /// In en, this message translates to:
  /// **'Browse GGUFs'**
  String get gguf_browse;

  /// No description provided for @gguf_huggingface_token_ready.
  ///
  /// In en, this message translates to:
  /// **'Hugging Face token ready'**
  String get gguf_huggingface_token_ready;

  /// No description provided for @gguf_huggingface_token_optional.
  ///
  /// In en, this message translates to:
  /// **'Token optional but recommended'**
  String get gguf_huggingface_token_optional;

  /// No description provided for @gguf_huggingface_token_ready_desc.
  ///
  /// In en, this message translates to:
  /// **'Your saved token will be used automatically for gated or private repositories.'**
  String get gguf_huggingface_token_ready_desc;

  /// No description provided for @gguf_huggingface_token_optional_desc.
  ///
  /// In en, this message translates to:
  /// **'Requires a Hugging Face token. Add one in Settings if this GGUF is gated or private.'**
  String get gguf_huggingface_token_optional_desc;

  /// No description provided for @gguf_downloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading GGUF'**
  String get gguf_downloading;

  /// No description provided for @gguf_preparing.
  ///
  /// In en, this message translates to:
  /// **'Preparing'**
  String get gguf_preparing;

  /// No description provided for @gguf_preparing_download.
  ///
  /// In en, this message translates to:
  /// **'Preparing download...'**
  String get gguf_preparing_download;

  /// No description provided for @gguf_cancel_import.
  ///
  /// In en, this message translates to:
  /// **'Cancel import'**
  String get gguf_cancel_import;

  /// No description provided for @clipboard_empty.
  ///
  /// In en, this message translates to:
  /// **'Clipboard is empty.'**
  String get clipboard_empty;

  /// No description provided for @could_not_open_huggingface.
  ///
  /// In en, this message translates to:
  /// **'Could not open Hugging Face.'**
  String get could_not_open_huggingface;

  /// No description provided for @gguf_paste_url_error.
  ///
  /// In en, this message translates to:
  /// **'Paste a Hugging Face GGUF URL or repo path.'**
  String get gguf_paste_url_error;

  /// No description provided for @gguf_blob_link.
  ///
  /// In en, this message translates to:
  /// **'Blob link'**
  String get gguf_blob_link;

  /// No description provided for @gguf_repository_label.
  ///
  /// In en, this message translates to:
  /// **'Repository'**
  String get gguf_repository_label;

  /// No description provided for @gguf_detected_path_label.
  ///
  /// In en, this message translates to:
  /// **'Detected path'**
  String get gguf_detected_path_label;

  /// No description provided for @gguf_imported_section_label.
  ///
  /// In en, this message translates to:
  /// **'Imported GGUF'**
  String get gguf_imported_section_label;

  /// No description provided for @gguf_already_available.
  ///
  /// In en, this message translates to:
  /// **'Already available on this device'**
  String get gguf_already_available;

  /// No description provided for @gguf_curated_models_short.
  ///
  /// In en, this message translates to:
  /// **'Curated on-device models'**
  String get gguf_curated_models_short;

  /// No description provided for @gguf_vision_projector.
  ///
  /// In en, this message translates to:
  /// **'Vision Projector'**
  String get gguf_vision_projector;

  /// No description provided for @gguf_attach_projector.
  ///
  /// In en, this message translates to:
  /// **'Attach Vision Projector'**
  String get gguf_attach_projector;

  /// No description provided for @gguf_change_projector.
  ///
  /// In en, this message translates to:
  /// **'Change Vision Projector'**
  String get gguf_change_projector;

  /// No description provided for @gguf_remove_projector.
  ///
  /// In en, this message translates to:
  /// **'Remove Projector'**
  String get gguf_remove_projector;

  /// No description provided for @gguf_projector_attached.
  ///
  /// In en, this message translates to:
  /// **'Vision projector attached successfully'**
  String get gguf_projector_attached;

  /// No description provided for @gguf_projector_removed.
  ///
  /// In en, this message translates to:
  /// **'Vision projector removed'**
  String get gguf_projector_removed;

  /// No description provided for @gguf_projector_auto_detected.
  ///
  /// In en, this message translates to:
  /// **'Auto-detected and linked vision projector: {name}'**
  String gguf_projector_auto_detected(String name);

  /// No description provided for @gguf_is_projector_file.
  ///
  /// In en, this message translates to:
  /// **'The selected file is a vision projector (mmproj), not a standalone model.'**
  String get gguf_is_projector_file;

  /// No description provided for @gguf_projector_url_label.
  ///
  /// In en, this message translates to:
  /// **'Vision Projector URL (optional mmproj)'**
  String get gguf_projector_url_label;

  /// No description provided for @gguf_projector_url_hint.
  ///
  /// In en, this message translates to:
  /// **'https://huggingface.co/.../mmproj-...gguf'**
  String get gguf_projector_url_hint;

  /// No description provided for @gguf_vision_not_supported_error.
  ///
  /// In en, this message translates to:
  /// **'The active model does not support image attachments. Please attach a vision projector (mmproj) or select a vision-supported model.'**
  String get gguf_vision_not_supported_error;

  /// No description provided for @execute_tool_title.
  ///
  /// In en, this message translates to:
  /// **'Execute Tool'**
  String get execute_tool_title;

  /// No description provided for @execute_tool_request_desc.
  ///
  /// In en, this message translates to:
  /// **'The model is requesting to execute the following tool:'**
  String get execute_tool_request_desc;

  /// No description provided for @reject.
  ///
  /// In en, this message translates to:
  /// **'Reject'**
  String get reject;

  /// No description provided for @approve.
  ///
  /// In en, this message translates to:
  /// **'Approve'**
  String get approve;

  /// Button in the tool approval dialog that stops the app asking before this tool runs
  ///
  /// In en, this message translates to:
  /// **'Always accept'**
  String get tool_always_accept;

  /// Title of the step that asks where an always-accept choice applies
  ///
  /// In en, this message translates to:
  /// **'Always accept {tool}?'**
  String tool_always_accept_title(String tool);

  /// Explains what always accepting a tool does
  ///
  /// In en, this message translates to:
  /// **'The tool will run without asking, in this conversation or in all of them. You can undo this in the MCP settings.'**
  String get tool_always_accept_desc;

  /// Names the MCP server a tool comes from, in the tool approval dialog and in the lists of always-accepted tools
  ///
  /// In en, this message translates to:
  /// **'From the MCP server {server}'**
  String tool_approval_server(String server);

  /// Added to the always-accept explanation for a tool that comes from an MCP server
  ///
  /// In en, this message translates to:
  /// **'It covers this tool from {server} only.'**
  String tool_always_accept_server_only(String server);

  /// Always accept the tool in the current conversation only
  ///
  /// In en, this message translates to:
  /// **'This conversation'**
  String get tool_always_accept_this_chat;

  /// Always accept the tool in every conversation
  ///
  /// In en, this message translates to:
  /// **'All conversations'**
  String get tool_always_accept_all_chats;

  /// Returns from the always-accept step to the tool approval dialog
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get tool_always_accept_back;

  /// Heading of the list of tools always accepted in every conversation
  ///
  /// In en, this message translates to:
  /// **'Tools that run without asking'**
  String get auto_approved_tools_all_chats;

  /// Heading of the list of tools always accepted in the current conversation
  ///
  /// In en, this message translates to:
  /// **'Tools that run without asking in this conversation'**
  String get auto_approved_tools_this_chat;

  /// Tooltip of the button that removes a tool from an always-accepted list
  ///
  /// In en, this message translates to:
  /// **'Ask again before running {tool}'**
  String auto_approved_tool_remove(String tool);

  /// No description provided for @server_type_help.
  ///
  /// In en, this message translates to:
  /// **'Pick the provider before filling connection details.'**
  String get server_type_help;

  /// No description provided for @server_identity_title.
  ///
  /// In en, this message translates to:
  /// **'Identity'**
  String get server_identity_title;

  /// No description provided for @server_identity_desc.
  ///
  /// In en, this message translates to:
  /// **'Name this server and choose how it appears in the list.'**
  String get server_identity_desc;

  /// No description provided for @server_connection_title.
  ///
  /// In en, this message translates to:
  /// **'Connection'**
  String get server_connection_title;

  /// No description provided for @server_connection_desc.
  ///
  /// In en, this message translates to:
  /// **'Use the address and port exposed by your server.'**
  String get server_connection_desc;

  /// No description provided for @server_authentication_title.
  ///
  /// In en, this message translates to:
  /// **'Authentication'**
  String get server_authentication_title;

  /// No description provided for @server_authentication_required_desc.
  ///
  /// In en, this message translates to:
  /// **'OpenRouter requires an API key before testing.'**
  String get server_authentication_required_desc;

  /// No description provided for @server_authentication_required_desc_requesty.
  ///
  /// In en, this message translates to:
  /// **'Requesty requires an API key before testing.'**
  String get server_authentication_required_desc_requesty;

  /// No description provided for @server_authentication_required_desc_standard_compute.
  ///
  /// In en, this message translates to:
  /// **'Standard Compute requires an API key before testing.'**
  String get server_authentication_required_desc_standard_compute;

  /// No description provided for @server_authentication_required_desc_quicksilver_pro.
  ///
  /// In en, this message translates to:
  /// **'QuickSilver Pro requires an API key before testing.'**
  String get server_authentication_required_desc_quicksilver_pro;

  /// No description provided for @server_authentication_optional_desc.
  ///
  /// In en, this message translates to:
  /// **'Leave the API key empty if this server does not require one.'**
  String get server_authentication_optional_desc;

  /// No description provided for @mcp_tools_title.
  ///
  /// In en, this message translates to:
  /// **'MCP Tools'**
  String get mcp_tools_title;

  /// No description provided for @available_tools.
  ///
  /// In en, this message translates to:
  /// **'Available tools'**
  String get available_tools;

  /// No description provided for @unable_load_tools.
  ///
  /// In en, this message translates to:
  /// **'Unable to load tools'**
  String get unable_load_tools;

  /// No description provided for @no_tools_registered.
  ///
  /// In en, this message translates to:
  /// **'No tools registered'**
  String get no_tools_registered;

  /// No description provided for @no_tools_registered_desc.
  ///
  /// In en, this message translates to:
  /// **'Enable the example MCP server or add MCP integrations from chat settings.'**
  String get no_tools_registered_desc;

  /// No description provided for @example_mcp_server_title.
  ///
  /// In en, this message translates to:
  /// **'Example MCP server'**
  String get example_mcp_server_title;

  /// No description provided for @example_mcp_server_desc.
  ///
  /// In en, this message translates to:
  /// **'Registers example.echo and example.word_count through the same MCP tool provider used by external servers.'**
  String get example_mcp_server_desc;

  /// No description provided for @disable_example_server.
  ///
  /// In en, this message translates to:
  /// **'Disable example server'**
  String get disable_example_server;

  /// No description provided for @enable_example_server.
  ///
  /// In en, this message translates to:
  /// **'Enable example server'**
  String get enable_example_server;

  /// No description provided for @built_in_label.
  ///
  /// In en, this message translates to:
  /// **'Built-in'**
  String get built_in_label;

  /// No description provided for @highlights_label.
  ///
  /// In en, this message translates to:
  /// **'Highlights'**
  String get highlights_label;

  /// No description provided for @built_with_label.
  ///
  /// In en, this message translates to:
  /// **'Built with'**
  String get built_with_label;

  /// No description provided for @local_label.
  ///
  /// In en, this message translates to:
  /// **'Local'**
  String get local_label;

  /// No description provided for @gguf_format_label.
  ///
  /// In en, this message translates to:
  /// **'GGUF'**
  String get gguf_format_label;

  /// No description provided for @tool_status_requested.
  ///
  /// In en, this message translates to:
  /// **'Requested'**
  String get tool_status_requested;

  /// No description provided for @tool_status_approved.
  ///
  /// In en, this message translates to:
  /// **'Approved'**
  String get tool_status_approved;

  /// No description provided for @tool_status_rejected.
  ///
  /// In en, this message translates to:
  /// **'Rejected'**
  String get tool_status_rejected;

  /// No description provided for @tool_status_running.
  ///
  /// In en, this message translates to:
  /// **'Running'**
  String get tool_status_running;

  /// No description provided for @tool_status_done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get tool_status_done;

  /// No description provided for @tool_status_failed.
  ///
  /// In en, this message translates to:
  /// **'Failed'**
  String get tool_status_failed;

  /// Long-press menu option to favorite a model
  ///
  /// In en, this message translates to:
  /// **'Toggle favorite'**
  String get model_favorite_toggle;

  /// Long-press menu option to make a model the default for new chats
  ///
  /// In en, this message translates to:
  /// **'Set as default model'**
  String get model_set_default;

  /// Long-press menu option to clear the default model
  ///
  /// In en, this message translates to:
  /// **'Remove as default model'**
  String get model_clear_default;

  /// Badge shown on a model that is set as the default for new chats
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get model_default_badge;

  /// Label for model note text field
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get model_note_label;

  /// Hint for model note text field
  ///
  /// In en, this message translates to:
  /// **'Add a note about this model…'**
  String get model_note_hint;

  /// Badge shown when a model update is available
  ///
  /// In en, this message translates to:
  /// **'Update available'**
  String get model_update_available;

  /// Button to download a model update
  ///
  /// In en, this message translates to:
  /// **'Update'**
  String get model_update_button;

  /// Setting to unload every loaded model instance before loading another
  ///
  /// In en, this message translates to:
  /// **'Unload all models before loading a new one'**
  String get unload_models_before_load;

  /// Continue downloading models when the app is backgrounded
  ///
  /// In en, this message translates to:
  /// **'Allow background downloads'**
  String get settings_allow_background_downloads;

  /// Description for allow background downloads toggle
  ///
  /// In en, this message translates to:
  /// **'Continue downloading models when you switch apps or lock your screen.'**
  String get settings_allow_background_downloads_desc;

  /// Only download models on WiFi or unmetered connections
  ///
  /// In en, this message translates to:
  /// **'Download over WiFi only'**
  String get settings_download_over_wifi_only;

  /// Description for download over WiFi only toggle
  ///
  /// In en, this message translates to:
  /// **'Only download models when an eligible WiFi or unmetered connection is available.'**
  String get settings_download_over_wifi_only_desc;

  /// Use private/incognito keyboard mode while in a temporary chat
  ///
  /// In en, this message translates to:
  /// **'Incognito keyboard in temporary chat'**
  String get temp_chat_keyboard_incognito;

  /// Description for temporary chat incognito keyboard setting
  ///
  /// In en, this message translates to:
  /// **'Disables keyboard learning and suggestions in temporary chats (e.g. SwiftKey incognito).'**
  String get temp_chat_keyboard_incognito_desc;

  /// Reopen the most recently active conversation when the app starts
  ///
  /// In en, this message translates to:
  /// **'Resume last chat on launch'**
  String get resume_last_chat;

  /// Description for resume last chat setting
  ///
  /// In en, this message translates to:
  /// **'Restore your last open conversation when reopening the app.'**
  String get resume_last_chat_desc;

  /// Export conversations and personas to a JSON file
  ///
  /// In en, this message translates to:
  /// **'Export all data'**
  String get export_all_data;

  /// Import conversations and personas from a JSON backup
  ///
  /// In en, this message translates to:
  /// **'Import all data'**
  String get import_all_data;

  /// Snackbar after exporting backup
  ///
  /// In en, this message translates to:
  /// **'Backup exported successfully'**
  String get export_data_success;

  /// Snackbar after importing backup
  ///
  /// In en, this message translates to:
  /// **'Backup imported successfully'**
  String get import_data_success;

  /// Snackbar when import fails
  ///
  /// In en, this message translates to:
  /// **'Failed to import backup: {error}'**
  String import_data_failed(String error);

  /// No description provided for @import_data_confirm.
  ///
  /// In en, this message translates to:
  /// **'Import conversations and custom personas from this backup? Existing items with the same IDs will be updated.'**
  String get import_data_confirm;

  /// No description provided for @import_settings_confirm.
  ///
  /// In en, this message translates to:
  /// **'Replace current settings with the imported backup?'**
  String get import_settings_confirm;

  /// No description provided for @export_conversations.
  ///
  /// In en, this message translates to:
  /// **'Export conversations'**
  String get export_conversations;

  /// No description provided for @import_conversations.
  ///
  /// In en, this message translates to:
  /// **'Import conversations'**
  String get import_conversations;

  /// No description provided for @export_personas.
  ///
  /// In en, this message translates to:
  /// **'Export personas'**
  String get export_personas;

  /// No description provided for @import_personas.
  ///
  /// In en, this message translates to:
  /// **'Import personas'**
  String get import_personas;

  /// No description provided for @export_settings.
  ///
  /// In en, this message translates to:
  /// **'Export settings'**
  String get export_settings;

  /// No description provided for @import_settings.
  ///
  /// In en, this message translates to:
  /// **'Import settings'**
  String get import_settings;

  /// No description provided for @export_all_zip.
  ///
  /// In en, this message translates to:
  /// **'Export all (ZIP)'**
  String get export_all_zip;

  /// No description provided for @import_all_zip.
  ///
  /// In en, this message translates to:
  /// **'Import all (ZIP)'**
  String get import_all_zip;

  /// No description provided for @duplicate_chat.
  ///
  /// In en, this message translates to:
  /// **'Duplicate chat'**
  String get duplicate_chat;

  /// No description provided for @duplicate_chat_success.
  ///
  /// In en, this message translates to:
  /// **'Chat duplicated'**
  String get duplicate_chat_success;

  /// No description provided for @move_to_folder.
  ///
  /// In en, this message translates to:
  /// **'Move to folder'**
  String get move_to_folder;

  /// No description provided for @remove_from_folder.
  ///
  /// In en, this message translates to:
  /// **'Remove from folder'**
  String get remove_from_folder;

  /// No description provided for @create_folder.
  ///
  /// In en, this message translates to:
  /// **'Create folder'**
  String get create_folder;

  /// No description provided for @new_folder.
  ///
  /// In en, this message translates to:
  /// **'New folder'**
  String get new_folder;

  /// No description provided for @folder_name_hint.
  ///
  /// In en, this message translates to:
  /// **'Folder name'**
  String get folder_name_hint;

  /// No description provided for @all_chats.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get all_chats;

  /// No description provided for @unfiled_chats.
  ///
  /// In en, this message translates to:
  /// **'Unfiled'**
  String get unfiled_chats;

  /// No description provided for @create.
  ///
  /// In en, this message translates to:
  /// **'Create'**
  String get create;

  /// No description provided for @server_path_prefix_label.
  ///
  /// In en, this message translates to:
  /// **'API path prefix'**
  String get server_path_prefix_label;

  /// No description provided for @server_path_prefix_hint.
  ///
  /// In en, this message translates to:
  /// **'/your-secret-token'**
  String get server_path_prefix_hint;

  /// No description provided for @search_message_contents.
  ///
  /// In en, this message translates to:
  /// **'Search message contents'**
  String get search_message_contents;

  /// No description provided for @message_search_results.
  ///
  /// In en, this message translates to:
  /// **'Message matches'**
  String get message_search_results;

  /// No description provided for @saved_messages_title.
  ///
  /// In en, this message translates to:
  /// **'Saved Messages'**
  String get saved_messages_title;

  /// No description provided for @nav_saved_messages.
  ///
  /// In en, this message translates to:
  /// **'Saved Messages'**
  String get nav_saved_messages;

  /// No description provided for @saved_messages_empty.
  ///
  /// In en, this message translates to:
  /// **'No saved messages yet. Bookmark a message from its options menu.'**
  String get saved_messages_empty;

  /// No description provided for @save_message.
  ///
  /// In en, this message translates to:
  /// **'Save message'**
  String get save_message;

  /// No description provided for @message_saved.
  ///
  /// In en, this message translates to:
  /// **'Message saved'**
  String get message_saved;

  /// No description provided for @token_count.
  ///
  /// In en, this message translates to:
  /// **'{count} tokens'**
  String token_count(int count);

  /// No description provided for @estimated_token_count.
  ///
  /// In en, this message translates to:
  /// **'~{count} tokens (estimated)'**
  String estimated_token_count(int count);

  /// No description provided for @test_tts_section_title.
  ///
  /// In en, this message translates to:
  /// **'Test voice'**
  String get test_tts_section_title;

  /// No description provided for @test_tts_hint.
  ///
  /// In en, this message translates to:
  /// **'Enter text to hear the current TTS engine…'**
  String get test_tts_hint;

  /// No description provided for @test_speak_button.
  ///
  /// In en, this message translates to:
  /// **'Speak'**
  String get test_speak_button;

  /// No description provided for @scroll_to_bottom.
  ///
  /// In en, this message translates to:
  /// **'Scroll to bottom'**
  String get scroll_to_bottom;

  /// No description provided for @generate_ai_response.
  ///
  /// In en, this message translates to:
  /// **'Generate AI response'**
  String get generate_ai_response;

  /// No description provided for @no_response.
  ///
  /// In en, this message translates to:
  /// **'No response'**
  String get no_response;

  /// No description provided for @export.
  ///
  /// In en, this message translates to:
  /// **'Export'**
  String get export;

  /// No description provided for @import.
  ///
  /// In en, this message translates to:
  /// **'Import'**
  String get import;

  /// No description provided for @conversations_label.
  ///
  /// In en, this message translates to:
  /// **'Conversations'**
  String get conversations_label;

  /// No description provided for @personas_label.
  ///
  /// In en, this message translates to:
  /// **'Personas'**
  String get personas_label;

  /// No description provided for @settings_label.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings_label;

  /// No description provided for @export_conversation.
  ///
  /// In en, this message translates to:
  /// **'Export conversation'**
  String get export_conversation;

  /// No description provided for @tts_process_markdown.
  ///
  /// In en, this message translates to:
  /// **'Process markdown for speech'**
  String get tts_process_markdown;

  /// No description provided for @tts_process_markdown_desc.
  ///
  /// In en, this message translates to:
  /// **'Strip formatting like **bold** before reading aloud'**
  String get tts_process_markdown_desc;

  /// No description provided for @tts_skip_seconds.
  ///
  /// In en, this message translates to:
  /// **'Skip interval'**
  String get tts_skip_seconds;

  /// No description provided for @tts_skip_seconds_desc.
  ///
  /// In en, this message translates to:
  /// **'Forward and rewind jump size during playback'**
  String get tts_skip_seconds_desc;

  /// No description provided for @tts_skip_seconds_value.
  ///
  /// In en, this message translates to:
  /// **'{seconds}s'**
  String tts_skip_seconds_value(int seconds);

  /// No description provided for @preview_system_prompts.
  ///
  /// In en, this message translates to:
  /// **'Preview system prompts'**
  String get preview_system_prompts;

  /// No description provided for @welcome_message_1.
  ///
  /// In en, this message translates to:
  /// **'What can I help you with today?'**
  String get welcome_message_1;

  /// No description provided for @welcome_message_2.
  ///
  /// In en, this message translates to:
  /// **'Ask me anything — I\'m ready when you are.'**
  String get welcome_message_2;

  /// No description provided for @welcome_message_3.
  ///
  /// In en, this message translates to:
  /// **'Your data is processed locally and never leaves your device.'**
  String get welcome_message_3;

  /// No description provided for @welcome_message_4.
  ///
  /// In en, this message translates to:
  /// **'Need ideas? Try one of the quick prompts.'**
  String get welcome_message_4;

  /// No description provided for @temporary_chat.
  ///
  /// In en, this message translates to:
  /// **'Temporary chat'**
  String get temporary_chat;

  /// No description provided for @temporary_chat_desc.
  ///
  /// In en, this message translates to:
  /// **'Chats aren\'t saved to history.'**
  String get temporary_chat_desc;

  /// No description provided for @temporary_chat_banner.
  ///
  /// In en, this message translates to:
  /// **'Temporary chat — not saved to history'**
  String get temporary_chat_banner;

  /// No description provided for @temporary_chat_save_warning_title.
  ///
  /// In en, this message translates to:
  /// **'Save message in temporary chat?'**
  String get temporary_chat_save_warning_title;

  /// No description provided for @temporary_chat_save_warning_body.
  ///
  /// In en, this message translates to:
  /// **'This chat is temporary and hidden from history. The saved message will still appear in Saved Messages.'**
  String get temporary_chat_save_warning_body;

  /// No description provided for @save_to_history.
  ///
  /// In en, this message translates to:
  /// **'Save to history'**
  String get save_to_history;

  /// No description provided for @share_conversation.
  ///
  /// In en, this message translates to:
  /// **'Share conversation'**
  String get share_conversation;

  /// No description provided for @download_tts_audio.
  ///
  /// In en, this message translates to:
  /// **'Download audio'**
  String get download_tts_audio;

  /// No description provided for @tts_download_unavailable.
  ///
  /// In en, this message translates to:
  /// **'Download is only available for Piper and Kitten TTS'**
  String get tts_download_unavailable;

  /// No description provided for @tts_download_no_audio.
  ///
  /// In en, this message translates to:
  /// **'No audio available to download yet'**
  String get tts_download_no_audio;

  /// No description provided for @tts_download_success.
  ///
  /// In en, this message translates to:
  /// **'Audio saved'**
  String get tts_download_success;

  /// No description provided for @return_to_chat.
  ///
  /// In en, this message translates to:
  /// **'Return to chat'**
  String get return_to_chat;

  /// No description provided for @return_to_temp_chat.
  ///
  /// In en, this message translates to:
  /// **'Return to temporary chat'**
  String get return_to_temp_chat;

  /// No description provided for @insert_saved_message.
  ///
  /// In en, this message translates to:
  /// **'Insert saved message'**
  String get insert_saved_message;

  /// No description provided for @insert_saved_message_desc.
  ///
  /// In en, this message translates to:
  /// **'Choose a saved message to add to your input'**
  String get insert_saved_message_desc;

  /// No description provided for @model_info.
  ///
  /// In en, this message translates to:
  /// **'Model info'**
  String get model_info;

  /// No description provided for @model_name.
  ///
  /// In en, this message translates to:
  /// **'Model name'**
  String get model_name;

  /// No description provided for @model_identifier.
  ///
  /// In en, this message translates to:
  /// **'Identifier'**
  String get model_identifier;

  /// No description provided for @model_capabilities.
  ///
  /// In en, this message translates to:
  /// **'Capabilities'**
  String get model_capabilities;

  /// No description provided for @model_api_pricing.
  ///
  /// In en, this message translates to:
  /// **'API pricing (per 1M tokens)'**
  String get model_api_pricing;

  /// No description provided for @not_available.
  ///
  /// In en, this message translates to:
  /// **'Not available'**
  String get not_available;

  /// No description provided for @save_message_folders.
  ///
  /// In en, this message translates to:
  /// **'Save message'**
  String get save_message_folders;

  /// No description provided for @remove_from_saved.
  ///
  /// In en, this message translates to:
  /// **'Remove from saved'**
  String get remove_from_saved;

  /// No description provided for @message_already_saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get message_already_saved;

  /// No description provided for @stream_ttft.
  ///
  /// In en, this message translates to:
  /// **'Time to first token'**
  String get stream_ttft;

  /// No description provided for @stream_tokens_per_sec.
  ///
  /// In en, this message translates to:
  /// **'Tokens per second'**
  String get stream_tokens_per_sec;

  /// No description provided for @stream_stop_reason.
  ///
  /// In en, this message translates to:
  /// **'Stop reason'**
  String get stream_stop_reason;

  /// No description provided for @stream_input_tokens.
  ///
  /// In en, this message translates to:
  /// **'Input tokens'**
  String get stream_input_tokens;

  /// No description provided for @stream_output_tokens.
  ///
  /// In en, this message translates to:
  /// **'Output tokens'**
  String get stream_output_tokens;

  /// No description provided for @stream_generation_time.
  ///
  /// In en, this message translates to:
  /// **'Generation time'**
  String get stream_generation_time;

  /// Label for the per-reply monetary cost in the message stats footer
  ///
  /// In en, this message translates to:
  /// **'Cost'**
  String get stream_cost;

  /// Tooltip shown on the inline per-reply cost badge
  ///
  /// In en, this message translates to:
  /// **'Estimated cost: {cost}'**
  String reply_cost_tooltip(String cost);

  /// No description provided for @attach_image.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get attach_image;

  /// No description provided for @attach_text_document.
  ///
  /// In en, this message translates to:
  /// **'Documents'**
  String get attach_text_document;

  /// Attach sheet tile that takes a photo with the camera
  ///
  /// In en, this message translates to:
  /// **'Camera'**
  String get attach_shortcut_camera;

  /// No description provided for @attach_shortcut_images.
  ///
  /// In en, this message translates to:
  /// **'Photos'**
  String get attach_shortcut_images;

  /// No description provided for @attach_shortcut_documents.
  ///
  /// In en, this message translates to:
  /// **'Files'**
  String get attach_shortcut_documents;

  /// No description provided for @attach_shortcut_saved.
  ///
  /// In en, this message translates to:
  /// **'Saved'**
  String get attach_shortcut_saved;

  /// No description provided for @add_attachment.
  ///
  /// In en, this message translates to:
  /// **'Add attachment'**
  String get add_attachment;

  /// No description provided for @add_to_chat.
  ///
  /// In en, this message translates to:
  /// **'Add to chat'**
  String get add_to_chat;

  /// No description provided for @choose_what_to_attach.
  ///
  /// In en, this message translates to:
  /// **'What would you like to add?'**
  String get choose_what_to_attach;

  /// No description provided for @choose_attachment_subtitle.
  ///
  /// In en, this message translates to:
  /// **'Pick a source to attach to your message'**
  String get choose_attachment_subtitle;

  /// No description provided for @photo_permission_denied.
  ///
  /// In en, this message translates to:
  /// **'Photo access is required to attach images'**
  String get photo_permission_denied;

  /// No description provided for @select_model_prompt.
  ///
  /// In en, this message translates to:
  /// **'Select model'**
  String get select_model_prompt;

  /// No description provided for @characters_label.
  ///
  /// In en, this message translates to:
  /// **'Characters'**
  String get characters_label;

  /// No description provided for @exit_temporary_chat_title.
  ///
  /// In en, this message translates to:
  /// **'Exit temporary chat?'**
  String get exit_temporary_chat_title;

  /// No description provided for @exit_temporary_chat_body.
  ///
  /// In en, this message translates to:
  /// **'This will discard the current temporary chat and return to a new chat.'**
  String get exit_temporary_chat_body;

  /// No description provided for @saved_message_temp_snap_unavailable.
  ///
  /// In en, this message translates to:
  /// **'This message was saved from a temporary chat and can\'t be opened in its original conversation.'**
  String get saved_message_temp_snap_unavailable;

  /// No description provided for @filter_title.
  ///
  /// In en, this message translates to:
  /// **'Filter'**
  String get filter_title;

  /// No description provided for @filter_pinned.
  ///
  /// In en, this message translates to:
  /// **'Pinned'**
  String get filter_pinned;

  /// No description provided for @filter_archived.
  ///
  /// In en, this message translates to:
  /// **'Archived'**
  String get filter_archived;

  /// No description provided for @filter_temp_chats.
  ///
  /// In en, this message translates to:
  /// **'Temporary chats'**
  String get filter_temp_chats;

  /// No description provided for @filter_user_messages.
  ///
  /// In en, this message translates to:
  /// **'User messages'**
  String get filter_user_messages;

  /// No description provided for @filter_assistant_messages.
  ///
  /// In en, this message translates to:
  /// **'Assistant messages'**
  String get filter_assistant_messages;

  /// No description provided for @archive_chat.
  ///
  /// In en, this message translates to:
  /// **'Archive'**
  String get archive_chat;

  /// No description provided for @unarchive_chat.
  ///
  /// In en, this message translates to:
  /// **'Unarchive'**
  String get unarchive_chat;

  /// No description provided for @conversation_message_count.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, one{1 message} other{{count} messages}}'**
  String conversation_message_count(int count);

  /// No description provided for @conversation_character_count.
  ///
  /// In en, this message translates to:
  /// **'{count} chars'**
  String conversation_character_count(int count);

  /// No description provided for @generate_title_with_ai.
  ///
  /// In en, this message translates to:
  /// **'Generate with AI'**
  String get generate_title_with_ai;

  /// No description provided for @generating_title.
  ///
  /// In en, this message translates to:
  /// **'Generating...'**
  String get generating_title;

  /// No description provided for @generate_title_failed.
  ///
  /// In en, this message translates to:
  /// **'Could not generate a title'**
  String get generate_title_failed;

  /// No description provided for @lm_studio_model_browser_title.
  ///
  /// In en, this message translates to:
  /// **'Browse models'**
  String get lm_studio_model_browser_title;

  /// No description provided for @lm_studio_model_search_hint.
  ///
  /// In en, this message translates to:
  /// **'Search models by name or author…'**
  String get lm_studio_model_search_hint;

  /// No description provided for @lm_studio_staff_picks.
  ///
  /// In en, this message translates to:
  /// **'Staff picks'**
  String get lm_studio_staff_picks;

  /// No description provided for @lm_studio_community_models.
  ///
  /// In en, this message translates to:
  /// **'Community models'**
  String get lm_studio_community_models;

  /// No description provided for @lm_studio_no_models.
  ///
  /// In en, this message translates to:
  /// **'No models found'**
  String get lm_studio_no_models;

  /// No description provided for @lm_studio_models_count.
  ///
  /// In en, this message translates to:
  /// **'{count} models'**
  String lm_studio_models_count(int count);

  /// No description provided for @lm_studio_browse_models.
  ///
  /// In en, this message translates to:
  /// **'Browse & download'**
  String get lm_studio_browse_models;

  /// No description provided for @lm_studio_model_search.
  ///
  /// In en, this message translates to:
  /// **'LMS Model Search'**
  String get lm_studio_model_search;

  /// No description provided for @lm_studio_downloads_title.
  ///
  /// In en, this message translates to:
  /// **'Downloads'**
  String get lm_studio_downloads_title;

  /// No description provided for @lm_studio_choose_quant.
  ///
  /// In en, this message translates to:
  /// **'Choose a download option'**
  String get lm_studio_choose_quant;

  /// No description provided for @lm_studio_use_default_quant.
  ///
  /// In en, this message translates to:
  /// **'Use default'**
  String get lm_studio_use_default_quant;

  /// No description provided for @lm_studio_recommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get lm_studio_recommended;

  /// No description provided for @lm_studio_clear_downloads.
  ///
  /// In en, this message translates to:
  /// **'Clear finished'**
  String get lm_studio_clear_downloads;

  /// No description provided for @lm_studio_no_downloads.
  ///
  /// In en, this message translates to:
  /// **'No downloads yet'**
  String get lm_studio_no_downloads;

  /// No description provided for @lm_studio_downloads_disclaimer.
  ///
  /// In en, this message translates to:
  /// **'Downloads run on the LM Studio host. Pausing, stopping, and deleting models must be done on that computer — not from this app.'**
  String get lm_studio_downloads_disclaimer;

  /// No description provided for @lm_studio_staff_pick.
  ///
  /// In en, this message translates to:
  /// **'Staff pick'**
  String get lm_studio_staff_pick;

  /// No description provided for @lm_studio_params.
  ///
  /// In en, this message translates to:
  /// **'PARAMS'**
  String get lm_studio_params;

  /// No description provided for @lm_studio_arch.
  ///
  /// In en, this message translates to:
  /// **'ARCH'**
  String get lm_studio_arch;

  /// No description provided for @lm_studio_domain.
  ///
  /// In en, this message translates to:
  /// **'DOMAIN'**
  String get lm_studio_domain;

  /// No description provided for @lm_studio_format.
  ///
  /// In en, this message translates to:
  /// **'FORMAT'**
  String get lm_studio_format;

  /// No description provided for @lm_studio_vision.
  ///
  /// In en, this message translates to:
  /// **'Vision'**
  String get lm_studio_vision;

  /// No description provided for @lm_studio_tool_use.
  ///
  /// In en, this message translates to:
  /// **'Tool use'**
  String get lm_studio_tool_use;

  /// No description provided for @lm_studio_reasoning.
  ///
  /// In en, this message translates to:
  /// **'Reasoning'**
  String get lm_studio_reasoning;

  /// Chip label shown for free OpenRouter models
  ///
  /// In en, this message translates to:
  /// **'Free'**
  String get openrouter_pricing_free;

  /// Tooltip showing OpenRouter API pricing per 1M tokens
  ///
  /// In en, this message translates to:
  /// **'Input {input} / Output {output} per 1M tokens'**
  String openrouter_pricing_tooltip(String input, String output);

  /// No description provided for @lm_studio_download_options.
  ///
  /// In en, this message translates to:
  /// **'Download options'**
  String get lm_studio_download_options;

  /// No description provided for @lm_studio_download.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get lm_studio_download;

  /// No description provided for @lm_studio_download_size.
  ///
  /// In en, this message translates to:
  /// **'Download {size}'**
  String lm_studio_download_size(String size);

  /// No description provided for @lm_studio_downloading_percent.
  ///
  /// In en, this message translates to:
  /// **'Downloading {percent}%'**
  String lm_studio_downloading_percent(int percent);

  /// No description provided for @lm_studio_readme_unavailable.
  ///
  /// In en, this message translates to:
  /// **'README not available for this model.'**
  String get lm_studio_readme_unavailable;

  /// No description provided for @lm_studio_full_gpu_offload.
  ///
  /// In en, this message translates to:
  /// **'Full GPU offload possible'**
  String get lm_studio_full_gpu_offload;

  /// No description provided for @lm_studio_partial_gpu_offload.
  ///
  /// In en, this message translates to:
  /// **'Partial GPU offload possible'**
  String get lm_studio_partial_gpu_offload;

  /// No description provided for @lm_studio_likely_too_large.
  ///
  /// In en, this message translates to:
  /// **'Likely too large'**
  String get lm_studio_likely_too_large;

  /// No description provided for @lm_studio_available_ram_gb.
  ///
  /// In en, this message translates to:
  /// **'Available RAM (GB, optional)'**
  String get lm_studio_available_ram_gb;

  /// No description provided for @lm_studio_available_vram_gb.
  ///
  /// In en, this message translates to:
  /// **'Available VRAM (GB, optional)'**
  String get lm_studio_available_vram_gb;

  /// No description provided for @lm_studio_memory_settings_title.
  ///
  /// In en, this message translates to:
  /// **'Memory for recommendations'**
  String get lm_studio_memory_settings_title;

  /// No description provided for @lm_studio_memory_settings_desc.
  ///
  /// In en, this message translates to:
  /// **'Used to estimate whether models fit on your machine in the model browser.'**
  String get lm_studio_memory_settings_desc;

  /// Label for the reasoning-toggle button shown for reasoning-capable models
  ///
  /// In en, this message translates to:
  /// **'Think'**
  String get think_button_label;

  /// Title for the reasoning mode selector shown in the model picker
  ///
  /// In en, this message translates to:
  /// **'Thinking mode'**
  String get thinking_mode_title;

  /// Low reasoning effort level
  ///
  /// In en, this message translates to:
  /// **'Low'**
  String get reasoning_effort_low;

  /// Medium reasoning effort level
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get reasoning_effort_medium;

  /// High reasoning effort level
  ///
  /// In en, this message translates to:
  /// **'High'**
  String get reasoning_effort_high;

  /// Minimal reasoning effort level
  ///
  /// In en, this message translates to:
  /// **'Minimal'**
  String get reasoning_effort_minimal;

  /// Extra-high reasoning effort level
  ///
  /// In en, this message translates to:
  /// **'X-High'**
  String get reasoning_effort_xhigh;

  /// Maximum reasoning effort level
  ///
  /// In en, this message translates to:
  /// **'Max'**
  String get reasoning_effort_max;

  /// Label for disabling reasoning entirely
  ///
  /// In en, this message translates to:
  /// **'Off'**
  String get reasoning_effort_off;

  /// Error message when file cannot be read
  ///
  /// In en, this message translates to:
  /// **'Could not read file'**
  String get could_not_read_file;

  /// Server offline status message
  ///
  /// In en, this message translates to:
  /// **'Server Offline'**
  String get server_offline;

  /// Error message when connection to server fails
  ///
  /// In en, this message translates to:
  /// **'Could not establish a connection to the server. Please check if your server is running and the host/port settings are correct.'**
  String get could_not_establish_connection;

  /// Retry connection button label
  ///
  /// In en, this message translates to:
  /// **'Retry Connection'**
  String get retry_connection;

  /// Tokens input label
  ///
  /// In en, this message translates to:
  /// **'Tokens'**
  String get tokens_label;

  /// Context length input placeholder text
  ///
  /// In en, this message translates to:
  /// **'Enter context length...'**
  String get enter_context_length;

  /// Disclosure shown when connecting to OpenRouter about data being sent to their servers
  ///
  /// In en, this message translates to:
  /// **'By connecting this provider, your chat messages and inputs will be sent to their servers. LocalMind does not track or store your conversations.'**
  String get openrouter_disclosure;

  /// Disclosure shown when connecting to Requesty about data being sent to their servers
  ///
  /// In en, this message translates to:
  /// **'By connecting this provider, your chat messages and inputs will be sent to their servers. LocalMind does not track or store your conversations.'**
  String get requesty_disclosure;

  /// Disclosure shown when connecting to Standard Compute about data being sent to their servers
  ///
  /// In en, this message translates to:
  /// **'By connecting this provider, your chat messages and inputs will be sent to their servers. LocalMind does not track or store your conversations.'**
  String get standard_compute_disclosure;

  /// Disclosure shown when connecting to QuickSilver Pro about data being sent to their servers
  ///
  /// In en, this message translates to:
  /// **'By connecting this provider, your chat messages and inputs will be sent to their servers. LocalMind does not track or store your conversations.'**
  String get quicksilver_pro_disclosure;

  /// Welcome message shown when a cloud provider (e.g. OpenRouter) is active
  ///
  /// In en, this message translates to:
  /// **'Your messages are sent to your connected provider.'**
  String get welcome_message_cloud;

  /// Privacy Policy link label
  ///
  /// In en, this message translates to:
  /// **'Privacy Policy'**
  String get privacy_policy;

  /// No description provided for @cloud_sync.
  ///
  /// In en, this message translates to:
  /// **'S3 Cloud Sync'**
  String get cloud_sync;

  /// No description provided for @cloud_sync_description.
  ///
  /// In en, this message translates to:
  /// **'End-to-end encrypted sync to your own S3-compatible server'**
  String get cloud_sync_description;

  /// No description provided for @cloud_sync_endpoint.
  ///
  /// In en, this message translates to:
  /// **'Endpoint URL'**
  String get cloud_sync_endpoint;

  /// No description provided for @cloud_sync_bucket.
  ///
  /// In en, this message translates to:
  /// **'Bucket'**
  String get cloud_sync_bucket;

  /// No description provided for @cloud_sync_region.
  ///
  /// In en, this message translates to:
  /// **'Region'**
  String get cloud_sync_region;

  /// No description provided for @cloud_sync_prefix.
  ///
  /// In en, this message translates to:
  /// **'Prefix'**
  String get cloud_sync_prefix;

  /// No description provided for @cloud_sync_access_key.
  ///
  /// In en, this message translates to:
  /// **'Access key ID'**
  String get cloud_sync_access_key;

  /// No description provided for @cloud_sync_secret_key.
  ///
  /// In en, this message translates to:
  /// **'Secret access key'**
  String get cloud_sync_secret_key;

  /// No description provided for @cloud_sync_session_token.
  ///
  /// In en, this message translates to:
  /// **'Session token (optional)'**
  String get cloud_sync_session_token;

  /// No description provided for @cloud_sync_passphrase.
  ///
  /// In en, this message translates to:
  /// **'Encryption passphrase'**
  String get cloud_sync_passphrase;

  /// No description provided for @cloud_sync_confirm_passphrase.
  ///
  /// In en, this message translates to:
  /// **'Confirm passphrase'**
  String get cloud_sync_confirm_passphrase;

  /// No description provided for @cloud_sync_path_style.
  ///
  /// In en, this message translates to:
  /// **'Use path-style addressing'**
  String get cloud_sync_path_style;

  /// No description provided for @cloud_sync_allow_http.
  ///
  /// In en, this message translates to:
  /// **'Allow insecure HTTP'**
  String get cloud_sync_allow_http;

  /// No description provided for @cloud_sync_http_warning.
  ///
  /// In en, this message translates to:
  /// **'HTTP exposes request metadata and credentials to the network. Use it only for a trusted local S3 server.'**
  String get cloud_sync_http_warning;

  /// No description provided for @cloud_sync_test.
  ///
  /// In en, this message translates to:
  /// **'Test connection'**
  String get cloud_sync_test;

  /// No description provided for @cloud_sync_enable.
  ///
  /// In en, this message translates to:
  /// **'Enable encrypted sync'**
  String get cloud_sync_enable;

  /// No description provided for @cloud_sync_now.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get cloud_sync_now;

  /// No description provided for @cloud_sync_disconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect this device'**
  String get cloud_sync_disconnect;

  /// No description provided for @cloud_sync_last_synced.
  ///
  /// In en, this message translates to:
  /// **'Last synced'**
  String get cloud_sync_last_synced;

  /// No description provided for @cloud_sync_never.
  ///
  /// In en, this message translates to:
  /// **'Never'**
  String get cloud_sync_never;

  /// No description provided for @cloud_sync_conflicts.
  ///
  /// In en, this message translates to:
  /// **'Conflicts preserved'**
  String get cloud_sync_conflicts;

  /// No description provided for @cloud_sync_passphrase_mismatch.
  ///
  /// In en, this message translates to:
  /// **'Passphrases do not match'**
  String get cloud_sync_passphrase_mismatch;

  /// Title shown on the crash error screen
  ///
  /// In en, this message translates to:
  /// **'Something went wrong'**
  String get crash_report_title;

  /// Label for the expandable stack trace section on the crash screen
  ///
  /// In en, this message translates to:
  /// **'Stack trace'**
  String get crash_report_stack_trace;

  /// Hint telling the user they can expand the stack trace section
  ///
  /// In en, this message translates to:
  /// **'Tap to expand'**
  String get crash_report_tap_to_expand;

  /// Button that opens GitHub to report the captured crash
  ///
  /// In en, this message translates to:
  /// **'Report this crash'**
  String get crash_report_button;

  /// Button that clears the crash and attempts to reload the app
  ///
  /// In en, this message translates to:
  /// **'Try again'**
  String get crash_try_again;

  /// Placeholder shown when a crash stack trace is empty
  ///
  /// In en, this message translates to:
  /// **'<empty>'**
  String get crash_report_empty_stack;

  /// Disclaimer below the crash report buttons explaining that the issue is not submitted automatically
  ///
  /// In en, this message translates to:
  /// **'Reporting opens GitHub with diagnostics prefilled. You stay in control — nothing is submitted automatically. Please review and remove any sensitive content before submitting.'**
  String get crash_report_disclaimer;

  /// Snackbar message shown after the user copies the crash report to the clipboard
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get crash_report_copied;

  /// Settings tile label that opens the generic feedback issue form
  ///
  /// In en, this message translates to:
  /// **'Report a problem'**
  String get report_a_problem;

  /// Menu item and dialog title for renaming a chat history or saved messages folder
  ///
  /// In en, this message translates to:
  /// **'Rename folder'**
  String get rename_folder;

  /// Menu item for deleting a chat history or saved messages folder
  ///
  /// In en, this message translates to:
  /// **'Delete folder'**
  String get delete_folder;

  /// Title of the confirmation dialog for deleting a folder
  ///
  /// In en, this message translates to:
  /// **'Delete folder?'**
  String get delete_folder_title;

  /// Body of the confirmation dialog for deleting a folder. Names the folder and warns that contained items are moved to Unfiled.
  ///
  /// In en, this message translates to:
  /// **'Are you sure you want to delete \"{name}\"? Conversations or saved messages inside will be moved back to \"Unfiled\". This cannot be undone.'**
  String delete_folder_body(String name);

  /// Validation error when a folder name is empty
  ///
  /// In en, this message translates to:
  /// **'Please enter a folder name'**
  String get folder_name_required;

  /// Toast shown when the user tries to send a message but no model is selected
  ///
  /// In en, this message translates to:
  /// **'You need to select a model first'**
  String get model_required_toast;

  /// Label for concise voice responses toggle
  ///
  /// In en, this message translates to:
  /// **'Concise Voice Mode Responses'**
  String get settings_concise_voice_responses;

  /// Description for concise voice responses toggle
  ///
  /// In en, this message translates to:
  /// **'Keep LLM responses brief (1 short paragraph) and ask follow-up questions in voice mode.'**
  String get settings_concise_voice_responses_desc;

  /// Toast message when S3 connection succeeds
  ///
  /// In en, this message translates to:
  /// **'S3 connection succeeded.'**
  String get s3_connection_succeeded;

  /// Error message when opening a URL fails
  ///
  /// In en, this message translates to:
  /// **'Failed to open URL: {error}'**
  String failed_to_open_url(String error);

  /// Error message when copying text fails
  ///
  /// In en, this message translates to:
  /// **'Failed to copy: {error}'**
  String failed_to_copy(String error);

  /// Error message when no file explorer app is found on the device
  ///
  /// In en, this message translates to:
  /// **'No file explorer found. Please make sure a file manager app is installed and enabled on your device.'**
  String get file_explorer_not_found;

  /// Error message shown when data export fails
  ///
  /// In en, this message translates to:
  /// **'Failed to export backup: {error}'**
  String export_data_failed(String error);

  /// Error message shown when selecting a file fails
  ///
  /// In en, this message translates to:
  /// **'Failed to select file: {error}'**
  String file_pick_failed(String error);

  /// Error message shown when selecting an image fails
  ///
  /// In en, this message translates to:
  /// **'Failed to select image: {error}'**
  String image_pick_failed(String error);

  /// Toggle for calendar tools feature
  ///
  /// In en, this message translates to:
  /// **'Calendar Access'**
  String get calendar_access;

  /// Description for calendar tools toggle
  ///
  /// In en, this message translates to:
  /// **'Allow AI to read and create calendar events'**
  String get calendar_access_desc;

  /// Snackbar message when calendar permission is denied
  ///
  /// In en, this message translates to:
  /// **'Calendar permission denied. Please grant calendar access in your device settings.'**
  String get calendar_permission_denied;

  /// Toggle for location tools feature
  ///
  /// In en, this message translates to:
  /// **'Location Access'**
  String get location_access;

  /// Description for location tools toggle
  ///
  /// In en, this message translates to:
  /// **'Allow AI to get your current location with place name'**
  String get location_access_desc;

  /// Snackbar message when location permission is denied
  ///
  /// In en, this message translates to:
  /// **'Location permission denied. Please grant location access in your device settings.'**
  String get location_permission_denied;

  /// Error shown when built-in AI (Gemini Nano / Apple Intelligence) is not supported on the user's hardware or OS
  ///
  /// In en, this message translates to:
  /// **'Built-in AI is not supported on this device.'**
  String get builtin_ai_not_supported;

  /// Explanation shown when built-in AI is unavailable on this device
  ///
  /// In en, this message translates to:
  /// **'Your device hardware or OS does not support on-device system AI (e.g. Gemini Nano / Apple Intelligence). Please choose a downloadable model instead.'**
  String get builtin_ai_unsupported_desc;

  /// Chip or badge indicating the built-in model is not supported on this device
  ///
  /// In en, this message translates to:
  /// **'Not Supported'**
  String get builtin_ai_unsupported_chip;

  /// Button label to enable or initialize built-in on-device AI
  ///
  /// In en, this message translates to:
  /// **'Enable'**
  String get builtin_ai_enable;

  /// No description provided for @model_reasoning_default.
  ///
  /// In en, this message translates to:
  /// **'Model default'**
  String get model_reasoning_default;

  /// No description provided for @model_reasoning_on.
  ///
  /// In en, this message translates to:
  /// **'On'**
  String get model_reasoning_on;

  /// No description provided for @model_reasoning_help.
  ///
  /// In en, this message translates to:
  /// **'Applies to the next response. Off disables thinking when supported by the model’s chat template.'**
  String get model_reasoning_help;

  /// No description provided for @model_reasoning_save_error.
  ///
  /// In en, this message translates to:
  /// **'Could not save thinking mode. Please try again.'**
  String get model_reasoning_save_error;

  /// No description provided for @on_device_engine_failed_error.
  ///
  /// In en, this message translates to:
  /// **'The on-device model stopped responding, usually because the conversation grew past its context window. The model is being reloaded. Try again, start a new chat, or increase the context length in settings.'**
  String get on_device_engine_failed_error;

  /// No description provided for @stt_error_no_match.
  ///
  /// In en, this message translates to:
  /// **'No speech recognized. Tap to try again.'**
  String get stt_error_no_match;

  /// No description provided for @stt_error_speech_timeout.
  ///
  /// In en, this message translates to:
  /// **'No speech detected. Tap to try again.'**
  String get stt_error_speech_timeout;

  /// No description provided for @stt_error_permission.
  ///
  /// In en, this message translates to:
  /// **'Microphone permission denied.'**
  String get stt_error_permission;

  /// No description provided for @stt_error_busy.
  ///
  /// In en, this message translates to:
  /// **'Speech recognition is busy. Please try again.'**
  String get stt_error_busy;

  /// No description provided for @stt_error_network.
  ///
  /// In en, this message translates to:
  /// **'Network error. Please check your connection and try again.'**
  String get stt_error_network;

  /// No description provided for @stt_error_audio.
  ///
  /// In en, this message translates to:
  /// **'Audio recording error. Please check your microphone.'**
  String get stt_error_audio;

  /// No description provided for @stt_error_client.
  ///
  /// In en, this message translates to:
  /// **'The speech recognition service failed to start. Make sure a voice input app is installed and set as the default speech recognizer, then try again.'**
  String get stt_error_client;

  /// No description provided for @stt_error_language.
  ///
  /// In en, this message translates to:
  /// **'The speech recognizer on this device doesn\'t support your language.'**
  String get stt_error_language;

  /// No description provided for @stt_error_unavailable.
  ///
  /// In en, this message translates to:
  /// **'No speech recognition service found on this device. Install a voice input app (for example FUTO Voice Input) and set it as the default speech recognizer.'**
  String get stt_error_unavailable;

  /// Fallback speech recognition error with the platform error name
  ///
  /// In en, this message translates to:
  /// **'Speech recognition error: {code}'**
  String stt_error_generic(String code);

  /// No description provided for @send_temperature_to_api.
  ///
  /// In en, this message translates to:
  /// **'Send temperature'**
  String get send_temperature_to_api;

  /// No description provided for @send_top_p_to_api.
  ///
  /// In en, this message translates to:
  /// **'Send Top P'**
  String get send_top_p_to_api;

  /// No description provided for @send_sampling_params_desc.
  ///
  /// In en, this message translates to:
  /// **'Turn off for providers or models that reject this parameter (for example some reasoning models). Applies to all chats with remote servers.'**
  String get send_sampling_params_desc;

  /// No description provided for @default_system_prompt.
  ///
  /// In en, this message translates to:
  /// **'Default system prompt'**
  String get default_system_prompt;

  /// No description provided for @default_system_prompt_desc.
  ///
  /// In en, this message translates to:
  /// **'Used for chats that have no persona and no chat-specific system prompt.'**
  String get default_system_prompt_desc;

  /// No description provided for @default_system_prompt_hint.
  ///
  /// In en, this message translates to:
  /// **'You are a helpful assistant…'**
  String get default_system_prompt_hint;

  /// Shown under Max Tokens in the chat parameters of a chat that does not exist yet, when the selected model has its own reply limit
  ///
  /// In en, this message translates to:
  /// **'Response limit. This model has its own, and changing it here changes it for the model.'**
  String get max_tokens_model_desc;

  /// Label of the number field for the default reply limit in tokens
  ///
  /// In en, this message translates to:
  /// **'Default Max Tokens'**
  String get default_max_tokens;

  /// Description of the default max tokens field
  ///
  /// In en, this message translates to:
  /// **'The longest reply a model may write, thinking included. A chat or a model can have its own limit.'**
  String get default_max_tokens_desc;

  /// Label of the reply limit field in a model's options
  ///
  /// In en, this message translates to:
  /// **'Max tokens for this model'**
  String get model_max_tokens_label;

  /// Hint in the per-model max tokens field, showing the app default that applies when it is empty
  ///
  /// In en, this message translates to:
  /// **'Default ({count})'**
  String model_max_tokens_hint(int count);

  /// Help text under the per-model max tokens field
  ///
  /// In en, this message translates to:
  /// **'Leave empty to use the default. A chat\'s own limit still wins.'**
  String get model_max_tokens_help;

  /// Notice above the input while another chat's reply generates in the background
  ///
  /// In en, this message translates to:
  /// **'Still replying in \"{title}\". You can send here once it finishes. Tap to open.'**
  String background_generation_notice(String title);

  /// No description provided for @background_generation_notice_untitled.
  ///
  /// In en, this message translates to:
  /// **'Another chat is still replying. You can send here once it finishes. Tap to open.'**
  String get background_generation_notice_untitled;

  /// Non-blocking notice when a remote chat is replying in the background
  ///
  /// In en, this message translates to:
  /// **'Replying in \"{title}\" in the background. Tap to open.'**
  String background_generation_notice_info(String title);

  /// No description provided for @background_generation_notice_info_untitled.
  ///
  /// In en, this message translates to:
  /// **'Another chat is replying in the background. Tap to open.'**
  String get background_generation_notice_info_untitled;

  /// Notice when multiple chats are replying in the background
  ///
  /// In en, this message translates to:
  /// **'{count} chats are replying in the background.'**
  String background_generation_notice_multiple(int count);

  /// No description provided for @background_generation_chat_untitled.
  ///
  /// In en, this message translates to:
  /// **'Untitled chat'**
  String get background_generation_chat_untitled;

  /// Status label on a model card when the model is loaded into the server's memory
  ///
  /// In en, this message translates to:
  /// **'Loaded'**
  String get model_loaded_status;

  /// No description provided for @new_chat_title.
  ///
  /// In en, this message translates to:
  /// **'Ask anything.'**
  String get new_chat_title;

  /// No description provided for @new_chat_on_device_headline.
  ///
  /// In en, this message translates to:
  /// **'It stays on this phone.'**
  String get new_chat_on_device_headline;

  /// No description provided for @new_chat_on_device_detail.
  ///
  /// In en, this message translates to:
  /// **'Replies are generated right here — no upload, no account, works offline.'**
  String get new_chat_on_device_detail;

  /// Second line of the new-chat heading for a self-hosted or OpenAI-compatible server
  ///
  /// In en, this message translates to:
  /// **'Answered by {server}.'**
  String new_chat_self_hosted_headline(String server);

  /// No description provided for @new_chat_self_hosted_detail.
  ///
  /// In en, this message translates to:
  /// **'Messages go to your own server, not to a third party.'**
  String get new_chat_self_hosted_detail;

  /// New-chat note for an OpenAI-compatible server
  ///
  /// In en, this message translates to:
  /// **'Messages are sent to {server}, an OpenAI-compatible endpoint.'**
  String new_chat_endpoint_detail(String server);

  /// No description provided for @new_chat_cloud_headline.
  ///
  /// In en, this message translates to:
  /// **'Answered in the cloud.'**
  String get new_chat_cloud_headline;

  /// New-chat note for a routing cloud provider such as OpenRouter or Requesty
  ///
  /// In en, this message translates to:
  /// **'Messages are sent to {provider} and the model provider it routes to.'**
  String new_chat_router_detail(String provider);

  /// No description provided for @new_chat_ollama_cloud_detail.
  ///
  /// In en, this message translates to:
  /// **'Messages are sent to Ollama\'s cloud service.'**
  String get new_chat_ollama_cloud_detail;

  /// No description provided for @new_chat_no_server_headline.
  ///
  /// In en, this message translates to:
  /// **'Pick a model to begin.'**
  String get new_chat_no_server_headline;

  /// No description provided for @new_chat_no_server_detail.
  ///
  /// In en, this message translates to:
  /// **'Run one on this phone or connect a server.'**
  String get new_chat_no_server_detail;

  /// No description provided for @new_chat_works_offline.
  ///
  /// In en, this message translates to:
  /// **'Works offline'**
  String get new_chat_works_offline;

  /// No description provided for @new_chat_no_model.
  ///
  /// In en, this message translates to:
  /// **'No model selected'**
  String get new_chat_no_model;

  /// No description provided for @new_chat_not_connected.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get new_chat_not_connected;

  /// No description provided for @attach_send_as_assistant.
  ///
  /// In en, this message translates to:
  /// **'Send as assistant'**
  String get attach_send_as_assistant;

  /// No description provided for @attach_send_as_assistant_desc.
  ///
  /// In en, this message translates to:
  /// **'Adds your message as the reply; nothing is generated.'**
  String get attach_send_as_assistant_desc;

  /// No description provided for @chat_input_hint_assistant.
  ///
  /// In en, this message translates to:
  /// **'Write the assistant\'s reply'**
  String get chat_input_hint_assistant;

  /// No description provided for @settings_section_general.
  ///
  /// In en, this message translates to:
  /// **'General'**
  String get settings_section_general;

  /// No description provided for @settings_section_chat.
  ///
  /// In en, this message translates to:
  /// **'Chat'**
  String get settings_section_chat;

  /// No description provided for @settings_section_voice.
  ///
  /// In en, this message translates to:
  /// **'Voice'**
  String get settings_section_voice;

  /// No description provided for @settings_section_models.
  ///
  /// In en, this message translates to:
  /// **'Models'**
  String get settings_section_models;

  /// No description provided for @settings_section_data.
  ///
  /// In en, this message translates to:
  /// **'Privacy & data'**
  String get settings_section_data;

  /// No description provided for @settings_search_hint.
  ///
  /// In en, this message translates to:
  /// **'Search settings'**
  String get settings_search_hint;

  /// No description provided for @settings_more_chat_options.
  ///
  /// In en, this message translates to:
  /// **'More chat options'**
  String get settings_more_chat_options;

  /// No description provided for @settings_group_replies.
  ///
  /// In en, this message translates to:
  /// **'Replies'**
  String get settings_group_replies;

  /// No description provided for @settings_group_prompt.
  ///
  /// In en, this message translates to:
  /// **'System prompt & parameters'**
  String get settings_group_prompt;

  /// No description provided for @settings_group_composer.
  ///
  /// In en, this message translates to:
  /// **'Composer'**
  String get settings_group_composer;

  /// No description provided for @sidebar_section_chats.
  ///
  /// In en, this message translates to:
  /// **'Chats'**
  String get sidebar_section_chats;

  /// No description provided for @sidebar_section_models.
  ///
  /// In en, this message translates to:
  /// **'Models'**
  String get sidebar_section_models;

  /// No description provided for @sidebar_section_app.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get sidebar_section_app;

  /// No description provided for @add_models_button.
  ///
  /// In en, this message translates to:
  /// **'Add models'**
  String get add_models_button;

  /// No description provided for @curated_models_title.
  ///
  /// In en, this message translates to:
  /// **'Curated Models'**
  String get curated_models_title;

  /// No description provided for @curated_models_count.
  ///
  /// In en, this message translates to:
  /// **'{count} models'**
  String curated_models_count(Object count);

  /// No description provided for @your_models_title.
  ///
  /// In en, this message translates to:
  /// **'Your models'**
  String get your_models_title;

  /// No description provided for @your_models_count.
  ///
  /// In en, this message translates to:
  /// **'{count} added'**
  String your_models_count(Object count);

  /// No description provided for @remove_model_from_list.
  ///
  /// In en, this message translates to:
  /// **'Remove from list'**
  String get remove_model_from_list;

  /// No description provided for @delete_model_file_first.
  ///
  /// In en, this message translates to:
  /// **'Delete model file first'**
  String get delete_model_file_first;

  /// No description provided for @add_model_title.
  ///
  /// In en, this message translates to:
  /// **'Add model'**
  String get add_model_title;

  /// No description provided for @add_model_gguf_tab.
  ///
  /// In en, this message translates to:
  /// **'GGUF'**
  String get add_model_gguf_tab;

  /// No description provided for @add_model_litert_tab.
  ///
  /// In en, this message translates to:
  /// **'LiteRT'**
  String get add_model_litert_tab;

  /// No description provided for @add_model_gguf_url_label.
  ///
  /// In en, this message translates to:
  /// **'Hugging Face GGUF URL'**
  String get add_model_gguf_url_label;

  /// No description provided for @add_model_litert_url_label.
  ///
  /// In en, this message translates to:
  /// **'Hugging Face LiteRT URL'**
  String get add_model_litert_url_label;

  /// No description provided for @add_model_add_from_url.
  ///
  /// In en, this message translates to:
  /// **'Add from URL'**
  String get add_model_add_from_url;

  /// No description provided for @add_model_pick_local_file.
  ///
  /// In en, this message translates to:
  /// **'Pick local file'**
  String get add_model_pick_local_file;

  /// No description provided for @add_model_search_gguf.
  ///
  /// In en, this message translates to:
  /// **'Search GGUF models'**
  String get add_model_search_gguf;

  /// No description provided for @add_model_search_litert.
  ///
  /// In en, this message translates to:
  /// **'Search LiteRT models'**
  String get add_model_search_litert;

  /// No description provided for @add_model_searching.
  ///
  /// In en, this message translates to:
  /// **'Searching...'**
  String get add_model_searching;

  /// No description provided for @add_model_search.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get add_model_search;

  /// No description provided for @add_model_loading_files.
  ///
  /// In en, this message translates to:
  /// **'Loading files...'**
  String get add_model_loading_files;

  /// No description provided for @add_model_cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get add_model_cancel;

  /// No description provided for @add_model_files_in.
  ///
  /// In en, this message translates to:
  /// **'Files in {repo}'**
  String add_model_files_in(Object repo);

  /// No description provided for @add_model_no_gguf_files.
  ///
  /// In en, this message translates to:
  /// **'No GGUF files found.'**
  String get add_model_no_gguf_files;

  /// No description provided for @add_model_no_litert_files.
  ///
  /// In en, this message translates to:
  /// **'No LiteRT files found.'**
  String get add_model_no_litert_files;

  /// No description provided for @add_model_added.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get add_model_added;

  /// No description provided for @add_model_add.
  ///
  /// In en, this message translates to:
  /// **'Add'**
  String get add_model_add;

  /// No description provided for @add_model_gguf_added.
  ///
  /// In en, this message translates to:
  /// **'GGUF model added'**
  String get add_model_gguf_added;

  /// No description provided for @add_model_litert_added.
  ///
  /// In en, this message translates to:
  /// **'LiteRT model added'**
  String get add_model_litert_added;

  /// No description provided for @add_model_file_added.
  ///
  /// In en, this message translates to:
  /// **'{name} added'**
  String add_model_file_added(Object name);

  /// No description provided for @add_model_already_added.
  ///
  /// In en, this message translates to:
  /// **'Model already added'**
  String get add_model_already_added;

  /// No description provided for @model_still_stopping.
  ///
  /// In en, this message translates to:
  /// **'The model is still stopping. Please wait before trying again.'**
  String get model_still_stopping;

  /// No description provided for @localApiTitle.
  ///
  /// In en, this message translates to:
  /// **'Local API'**
  String get localApiTitle;

  /// No description provided for @localApiIntro.
  ///
  /// In en, this message translates to:
  /// **'Use your loaded model in other apps with an OpenAI-compatible API. Start the server before switching apps.'**
  String get localApiIntro;

  /// No description provided for @localApiRunning.
  ///
  /// In en, this message translates to:
  /// **'Local API is running'**
  String get localApiRunning;

  /// No description provided for @localApiStopped.
  ///
  /// In en, this message translates to:
  /// **'Server stopped'**
  String get localApiStopped;

  /// No description provided for @localApiStarting.
  ///
  /// In en, this message translates to:
  /// **'Starting server…'**
  String get localApiStarting;

  /// No description provided for @localApiStopping.
  ///
  /// In en, this message translates to:
  /// **'Stopping server…'**
  String get localApiStopping;

  /// No description provided for @localApiRotating.
  ///
  /// In en, this message translates to:
  /// **'Replacing API key…'**
  String get localApiRotating;

  /// No description provided for @localApiModelRequired.
  ///
  /// In en, this message translates to:
  /// **'Load a downloaded LiteRT or imported GGUF model first.'**
  String get localApiModelRequired;

  /// No description provided for @localApiInvalidPort.
  ///
  /// In en, this message translates to:
  /// **'Enter a port from 1024 to 65535.'**
  String get localApiInvalidPort;

  /// No description provided for @localApiStartFailed.
  ///
  /// In en, this message translates to:
  /// **'Android could not start the server. Try again while LocalMind is open.'**
  String get localApiStartFailed;

  /// No description provided for @localApiPortUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Could not listen on this port. Try another port.'**
  String get localApiPortUnavailable;

  /// No description provided for @localApiKeyFailed.
  ///
  /// In en, this message translates to:
  /// **'Could not access the API key.'**
  String get localApiKeyFailed;

  /// No description provided for @localApiModelId.
  ///
  /// In en, this message translates to:
  /// **'Model ID'**
  String get localApiModelId;

  /// No description provided for @localApiTextAndTools.
  ///
  /// In en, this message translates to:
  /// **'Text and tool calls'**
  String get localApiTextAndTools;

  /// No description provided for @localApiTextOnly.
  ///
  /// In en, this message translates to:
  /// **'Text only'**
  String get localApiTextOnly;

  /// No description provided for @localApiPort.
  ///
  /// In en, this message translates to:
  /// **'Port'**
  String get localApiPort;

  /// No description provided for @localApiLan.
  ///
  /// In en, this message translates to:
  /// **'Allow other devices on the local network'**
  String get localApiLan;

  /// No description provided for @localApiLanHint.
  ///
  /// In en, this message translates to:
  /// **'Use this only on a trusted network. HTTP does not encrypt prompts or the API key.'**
  String get localApiLanHint;

  /// No description provided for @localApiStart.
  ///
  /// In en, this message translates to:
  /// **'Start server'**
  String get localApiStart;

  /// No description provided for @localApiStop.
  ///
  /// In en, this message translates to:
  /// **'Stop server'**
  String get localApiStop;

  /// No description provided for @localApiUrl.
  ///
  /// In en, this message translates to:
  /// **'Same-device base URL'**
  String get localApiUrl;

  /// No description provided for @localApiLanUrl.
  ///
  /// In en, this message translates to:
  /// **'Local network base URL'**
  String get localApiLanUrl;

  /// No description provided for @localApiNoLan.
  ///
  /// In en, this message translates to:
  /// **'No local network address is available.'**
  String get localApiNoLan;

  /// No description provided for @localApiKey.
  ///
  /// In en, this message translates to:
  /// **'API key'**
  String get localApiKey;

  /// No description provided for @localApiShowKey.
  ///
  /// In en, this message translates to:
  /// **'Show API key'**
  String get localApiShowKey;

  /// No description provided for @localApiHideKey.
  ///
  /// In en, this message translates to:
  /// **'Hide API key'**
  String get localApiHideKey;

  /// No description provided for @localApiRotateKey.
  ///
  /// In en, this message translates to:
  /// **'Replace API key'**
  String get localApiRotateKey;

  /// No description provided for @localApiRotateHint.
  ///
  /// In en, this message translates to:
  /// **'The current key will stop working. Update your connected apps with the new key.'**
  String get localApiRotateHint;

  /// No description provided for @localApiCopy.
  ///
  /// In en, this message translates to:
  /// **'Copy {label}'**
  String localApiCopy(String label);

  /// No description provided for @localApiCopied.
  ///
  /// In en, this message translates to:
  /// **'Copied to clipboard'**
  String get localApiCopied;

  /// No description provided for @image_generation.
  ///
  /// In en, this message translates to:
  /// **'Image generation'**
  String get image_generation;

  /// No description provided for @image_model_ids.
  ///
  /// In en, this message translates to:
  /// **'Image model IDs'**
  String get image_model_ids;

  /// No description provided for @image_model_ids_hint.
  ///
  /// In en, this message translates to:
  /// **'Enter custom IDs separated by commas or new lines.'**
  String get image_model_ids_hint;

  /// No description provided for @image_generation_prompt.
  ///
  /// In en, this message translates to:
  /// **'Describe the image you want to create'**
  String get image_generation_prompt;

  /// No description provided for @image_generation_temporary.
  ///
  /// In en, this message translates to:
  /// **'Image generation is available in saved chats. Start a saved chat to create an image.'**
  String get image_generation_temporary;

  /// No description provided for @image_generation_remove_attachments.
  ///
  /// In en, this message translates to:
  /// **'Remove attachments before generating an image.'**
  String get image_generation_remove_attachments;

  /// No description provided for @image_generation_unavailable.
  ///
  /// In en, this message translates to:
  /// **'This server or model does not expose a compatible Images API. Check the server URL and model ID.'**
  String get image_generation_unavailable;

  /// No description provided for @image_generation_auth.
  ///
  /// In en, this message translates to:
  /// **'Check the API key and whether it can access this image model.'**
  String get image_generation_auth;

  /// No description provided for @image_generation_quota.
  ///
  /// In en, this message translates to:
  /// **'The provider reached its rate limit or quota. Check your account before retrying.'**
  String get image_generation_quota;

  /// No description provided for @image_generation_rejected.
  ///
  /// In en, this message translates to:
  /// **'The provider rejected the image request. Check the prompt and try again.'**
  String get image_generation_rejected;

  /// No description provided for @image_generation_timeout.
  ///
  /// In en, this message translates to:
  /// **'Image generation timed out. Try again when the provider is available.'**
  String get image_generation_timeout;

  /// No description provided for @image_generation_invalid.
  ///
  /// In en, this message translates to:
  /// **'The provider returned an invalid or unsupported image.'**
  String get image_generation_invalid;

  /// No description provided for @image_generation_failed.
  ///
  /// In en, this message translates to:
  /// **'Could not generate an image. Check the connection and try again.'**
  String get image_generation_failed;

  /// No description provided for @image_generation_save_failed.
  ///
  /// In en, this message translates to:
  /// **'Could not save the generated image. Check available storage and try again.'**
  String get image_generation_save_failed;

  /// No description provided for @image_generation_share.
  ///
  /// In en, this message translates to:
  /// **'Share image'**
  String get image_generation_share;

  /// No description provided for @onDeviceSearchModels.
  ///
  /// In en, this message translates to:
  /// **'Search models'**
  String get onDeviceSearchModels;

  /// No description provided for @onDeviceSearching.
  ///
  /// In en, this message translates to:
  /// **'Searching...'**
  String get onDeviceSearching;

  /// No description provided for @onDeviceSearch.
  ///
  /// In en, this message translates to:
  /// **'Search'**
  String get onDeviceSearch;

  /// No description provided for @onDeviceModelTypeBoth.
  ///
  /// In en, this message translates to:
  /// **'Both'**
  String get onDeviceModelTypeBoth;

  /// No description provided for @onDeviceModelTypeLitert.
  ///
  /// In en, this message translates to:
  /// **'LiteRT'**
  String get onDeviceModelTypeLitert;

  /// No description provided for @onDeviceModelTypeGguf.
  ///
  /// In en, this message translates to:
  /// **'Llama.cpp (GGUF)'**
  String get onDeviceModelTypeGguf;

  /// No description provided for @onDeviceModelTypeNone.
  ///
  /// In en, this message translates to:
  /// **'None'**
  String get onDeviceModelTypeNone;

  /// No description provided for @onDeviceModalityAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get onDeviceModalityAll;

  /// No description provided for @onDeviceModalityText.
  ///
  /// In en, this message translates to:
  /// **'Text'**
  String get onDeviceModalityText;

  /// No description provided for @onDeviceModalityVision.
  ///
  /// In en, this message translates to:
  /// **'Vision'**
  String get onDeviceModalityVision;

  /// No description provided for @onDeviceModalityAudio.
  ///
  /// In en, this message translates to:
  /// **'Audio'**
  String get onDeviceModalityAudio;

  /// No description provided for @onDeviceModalityEmbedding.
  ///
  /// In en, this message translates to:
  /// **'Embedding'**
  String get onDeviceModalityEmbedding;

  /// No description provided for @onDeviceModalityOmni.
  ///
  /// In en, this message translates to:
  /// **'Omni'**
  String get onDeviceModalityOmni;

  /// No description provided for @onDeviceModalityUnknown.
  ///
  /// In en, this message translates to:
  /// **'Unknown'**
  String get onDeviceModalityUnknown;

  /// No description provided for @downloadBackgroundActive.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get downloadBackgroundActive;

  /// No description provided for @downloadBackgroundDescription.
  ///
  /// In en, this message translates to:
  /// **'This download is managed by Android and may continue while LocalMind is closed. Android may pause or defer it depending on system conditions.'**
  String get downloadBackgroundDescription;

  /// No description provided for @downloadQueued.
  ///
  /// In en, this message translates to:
  /// **'Queued'**
  String get downloadQueued;

  /// No description provided for @downloadWaitingToRetry.
  ///
  /// In en, this message translates to:
  /// **'Waiting to retry'**
  String get downloadWaitingToRetry;

  /// No description provided for @onDeviceEnterSearchTerm.
  ///
  /// In en, this message translates to:
  /// **'Enter a search term'**
  String get onDeviceEnterSearchTerm;

  /// No description provided for @onDeviceFilters.
  ///
  /// In en, this message translates to:
  /// **'Filters'**
  String get onDeviceFilters;

  /// No description provided for @onDeviceFramework.
  ///
  /// In en, this message translates to:
  /// **'Framework'**
  String get onDeviceFramework;

  /// No description provided for @onDeviceModality.
  ///
  /// In en, this message translates to:
  /// **'Modality'**
  String get onDeviceModality;

  /// No description provided for @onDeviceParameterSize.
  ///
  /// In en, this message translates to:
  /// **'Parameter size'**
  String get onDeviceParameterSize;

  /// No description provided for @onDeviceMinParam.
  ///
  /// In en, this message translates to:
  /// **'Min B'**
  String get onDeviceMinParam;

  /// No description provided for @onDeviceMaxParam.
  ///
  /// In en, this message translates to:
  /// **'Max B'**
  String get onDeviceMaxParam;

  /// No description provided for @onDeviceIncludeUnknownSizes.
  ///
  /// In en, this message translates to:
  /// **'Include unknown sizes'**
  String get onDeviceIncludeUnknownSizes;

  /// No description provided for @onDeviceSplitModels.
  ///
  /// In en, this message translates to:
  /// **'Split models'**
  String get onDeviceSplitModels;

  /// No description provided for @onDeviceImportFromUrl.
  ///
  /// In en, this message translates to:
  /// **'Import from URL'**
  String get onDeviceImportFromUrl;

  /// No description provided for @onDeviceImportFromDevice.
  ///
  /// In en, this message translates to:
  /// **'Import from device'**
  String get onDeviceImportFromDevice;

  /// No description provided for @onDeviceAddModelFromUrl.
  ///
  /// In en, this message translates to:
  /// **'Add model from URL'**
  String get onDeviceAddModelFromUrl;

  /// No description provided for @onDeviceHuggingFaceUrl.
  ///
  /// In en, this message translates to:
  /// **'Hugging Face URL'**
  String get onDeviceHuggingFaceUrl;

  /// No description provided for @onDeviceUpdateAvailable.
  ///
  /// In en, this message translates to:
  /// **'Update available'**
  String get onDeviceUpdateAvailable;

  /// No description provided for @onDeviceCheckForUpdates.
  ///
  /// In en, this message translates to:
  /// **'Check for updates'**
  String get onDeviceCheckForUpdates;

  /// No description provided for @onDeviceAdded.
  ///
  /// In en, this message translates to:
  /// **'Added'**
  String get onDeviceAdded;

  /// No description provided for @onDeviceSplitModel.
  ///
  /// In en, this message translates to:
  /// **'Split model'**
  String get onDeviceSplitModel;

  /// No description provided for @onDevicePickGguf.
  ///
  /// In en, this message translates to:
  /// **'Pick GGUF'**
  String get onDevicePickGguf;

  /// No description provided for @onDevicePickLitert.
  ///
  /// In en, this message translates to:
  /// **'Pick LiteRT'**
  String get onDevicePickLitert;

  /// No description provided for @onDeviceUnknownSizeHidden.
  ///
  /// In en, this message translates to:
  /// **'{count} models with unknown size hidden'**
  String onDeviceUnknownSizeHidden(int count);

  /// No description provided for @onDeviceSortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get onDeviceSortBy;

  /// No description provided for @onDeviceSortTrending.
  ///
  /// In en, this message translates to:
  /// **'Trending'**
  String get onDeviceSortTrending;

  /// No description provided for @onDeviceSortMostLikes.
  ///
  /// In en, this message translates to:
  /// **'Most likes'**
  String get onDeviceSortMostLikes;

  /// No description provided for @onDeviceSortMostDownloads.
  ///
  /// In en, this message translates to:
  /// **'Most downloads'**
  String get onDeviceSortMostDownloads;

  /// No description provided for @onDeviceSortRecentlyCreated.
  ///
  /// In en, this message translates to:
  /// **'Recently created'**
  String get onDeviceSortRecentlyCreated;

  /// No description provided for @onDeviceSortRecentlyUpdated.
  ///
  /// In en, this message translates to:
  /// **'Recently updated'**
  String get onDeviceSortRecentlyUpdated;

  /// No description provided for @onDeviceSortMostParameters.
  ///
  /// In en, this message translates to:
  /// **'Most parameters'**
  String get onDeviceSortMostParameters;

  /// No description provided for @onDeviceSortLeastParameters.
  ///
  /// In en, this message translates to:
  /// **'Least parameters'**
  String get onDeviceSortLeastParameters;

  /// No description provided for @onDeviceSortParamHint.
  ///
  /// In en, this message translates to:
  /// **'Parameter sort reorders the 100 most downloaded matches'**
  String get onDeviceSortParamHint;

  /// Title of the sheet that edits a chat's tags
  ///
  /// In en, this message translates to:
  /// **'Tags'**
  String get conversation_tags;

  /// Explains what conversation tags are for
  ///
  /// In en, this message translates to:
  /// **'Group chats by topic. A chat can have several tags as well as a folder.'**
  String get conversation_tags_desc;

  /// Hint in the field that adds a tag
  ///
  /// In en, this message translates to:
  /// **'Add a tag, then press Enter'**
  String get conversation_tags_add_hint;

  /// Heading above tags already used on other chats
  ///
  /// In en, this message translates to:
  /// **'Your tags'**
  String get conversation_tags_existing;

  /// Chat action: add tags to a chat with none
  ///
  /// In en, this message translates to:
  /// **'Add tags'**
  String get conversation_tags_add;

  /// Chat action: edit a chat's tags
  ///
  /// In en, this message translates to:
  /// **'Edit tags'**
  String get conversation_tags_edit;

  /// Composer option: an extra instruction for the next reply only
  ///
  /// In en, this message translates to:
  /// **'Instruction for next reply'**
  String get turn_instruction_title;

  /// Explains that the instruction applies to one reply
  ///
  /// In en, this message translates to:
  /// **'Applies to your next message only, on top of the chat\'s prompt.'**
  String get turn_instruction_desc;

  /// Example instruction shown as a hint
  ///
  /// In en, this message translates to:
  /// **'e.g. Answer in three bullet points'**
  String get turn_instruction_hint;

  /// Removes the one-reply instruction
  ///
  /// In en, this message translates to:
  /// **'Remove instruction'**
  String get turn_instruction_remove;

  /// Label before the instruction text in the composer
  ///
  /// In en, this message translates to:
  /// **'Next reply:'**
  String get turn_instruction_chip_label;

  /// Setting: read photos on-device for on-device models without vision
  ///
  /// In en, this message translates to:
  /// **'Read photos for text-only models'**
  String get read_images_on_device;

  /// Explains the read-photos setting
  ///
  /// In en, this message translates to:
  /// **'When an on-device model can\'t see images, read text and objects in your photo on this device and send them as text. Nothing leaves your phone.'**
  String get read_images_on_device_desc;

  /// Web search UI: web_search_title
  ///
  /// In en, this message translates to:
  /// **'Web search'**
  String get web_search_title;

  /// Web search UI: web_search_enable_desc
  ///
  /// In en, this message translates to:
  /// **'Let chats look things up on the web. Your search words go to the provider you choose, and pages are fetched from this device. Off by default.'**
  String get web_search_enable_desc;

  /// Web search UI: web_search_provider
  ///
  /// In en, this message translates to:
  /// **'Search provider'**
  String get web_search_provider;

  /// Web search UI: web_search_searxng_url
  ///
  /// In en, this message translates to:
  /// **'SearXNG address'**
  String get web_search_searxng_url;

  /// Web search UI: web_search_searxng_hint
  ///
  /// In en, this message translates to:
  /// **'https://searx.example.com'**
  String get web_search_searxng_hint;

  /// Web search UI: web_search_searxng_help
  ///
  /// In en, this message translates to:
  /// **'Use your own SearXNG instance. Turn on the JSON format under search → formats in its settings.yml.'**
  String get web_search_searxng_help;

  /// Web search UI: web_search_api_key
  ///
  /// In en, this message translates to:
  /// **'API key'**
  String get web_search_api_key;

  /// Web search UI: web_search_api_key_saved
  ///
  /// In en, this message translates to:
  /// **'A key is saved. Type a new one to replace it.'**
  String get web_search_api_key_saved;

  /// Web search UI: web_search_remove_key
  ///
  /// In en, this message translates to:
  /// **'Remove saved key'**
  String get web_search_remove_key;

  /// Web search UI: web_search_test
  ///
  /// In en, this message translates to:
  /// **'Test search'**
  String get web_search_test;

  /// Result of the test search
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{The search worked but returned no results.} =1{Search works: 1 result.} other{Search works: {count} results.}}'**
  String web_search_test_ok(int count);

  /// Test search error
  ///
  /// In en, this message translates to:
  /// **'Search failed: {error}'**
  String web_search_test_failed(String error);

  /// Web search UI: web_search_tools_note
  ///
  /// In en, this message translates to:
  /// **'Models that use tools can also call web.search and web.fetch when tools are on for a chat. You approve each call.'**
  String get web_search_tools_note;

  /// Web search UI: attach_search_web
  ///
  /// In en, this message translates to:
  /// **'Search the web'**
  String get attach_search_web;

  /// Web search UI: attach_search_web_desc
  ///
  /// In en, this message translates to:
  /// **'Look this message up online before replying'**
  String get attach_search_web_desc;

  /// Web search UI: web_search_next_chip
  ///
  /// In en, this message translates to:
  /// **'Web search on for this message'**
  String get web_search_next_chip;

  /// Web search UI: web_search_next_off
  ///
  /// In en, this message translates to:
  /// **'Turn off web search'**
  String get web_search_next_off;

  /// Error shown when a GGUF file contains only MTP draft layers and cannot run as a model
  ///
  /// In en, this message translates to:
  /// **'This GGUF holds only the multi-token prediction (MTP) draft layers, not the full model, so it cannot run on its own. Download the main model file from the same repository instead.'**
  String get gguf_mtp_only_file;

  /// Snackbar shown when a Google Play update finished downloading in the background
  ///
  /// In en, this message translates to:
  /// **'An update has been downloaded. Restart LocalMind to install it.'**
  String get app_update_ready;

  /// Snackbar action that restarts the app to install a downloaded update
  ///
  /// In en, this message translates to:
  /// **'Restart'**
  String get app_update_restart;

  /// Stable Diffusion (Automatic1111 API) server type card title
  ///
  /// In en, this message translates to:
  /// **'Stable Diffusion'**
  String get server_type_stable_diffusion;

  /// Stable Diffusion server type display
  ///
  /// In en, this message translates to:
  /// **'Stable Diffusion'**
  String get server_type_stable_diffusion_display;

  /// Add server screen subtitle for Stable Diffusion
  ///
  /// In en, this message translates to:
  /// **'Connect to an Automatic1111, Forge or SD.Next server started with --api. Its models draw images in image chats and picture tags.'**
  String get add_server_stable_diffusion_subtitle;

  /// Local Dream server type card title
  ///
  /// In en, this message translates to:
  /// **'Local Dream'**
  String get server_type_local_dream;

  /// Local Dream server type display
  ///
  /// In en, this message translates to:
  /// **'Local Dream'**
  String get server_type_local_dream_display;

  /// Add server screen subtitle for Local Dream
  ///
  /// In en, this message translates to:
  /// **'Connect to Local Dream on this device (127.0.0.1:8808 in Host Mode or :8081) or over LAN for NPU/GPU image generation.'**
  String get add_server_local_dream_subtitle;

  /// Section title for Stable Diffusion steps and size on the add server screen
  ///
  /// In en, this message translates to:
  /// **'Image options'**
  String get stable_diffusion_options;

  /// Label for the Stable Diffusion sampling steps field
  ///
  /// In en, this message translates to:
  /// **'Steps'**
  String get stable_diffusion_steps;

  /// Label for the Stable Diffusion image width field
  ///
  /// In en, this message translates to:
  /// **'Width'**
  String get stable_diffusion_width;

  /// Label for the Stable Diffusion image height field
  ///
  /// In en, this message translates to:
  /// **'Height'**
  String get stable_diffusion_height;

  /// Helper text under the Stable Diffusion image options
  ///
  /// In en, this message translates to:
  /// **'Leave empty to use 25 steps at 512 × 512.'**
  String get stable_diffusion_options_hint;

  /// Settings card title for drawing [picture] tags in chat replies
  ///
  /// In en, this message translates to:
  /// **'Picture tags'**
  String get picture_tags_title;

  /// Settings card description for picture tags
  ///
  /// In en, this message translates to:
  /// **'Let chat models add pictures to replies by writing [picture]a description[/picture]. The image model you choose draws each one.'**
  String get picture_tags_desc;

  /// Switch label that turns picture tags on
  ///
  /// In en, this message translates to:
  /// **'Draw pictures in replies'**
  String get picture_tags_enable;

  /// Label for the picture tag image model picker
  ///
  /// In en, this message translates to:
  /// **'Image model'**
  String get picture_tags_model;

  /// Placeholder when no picture tag image model is chosen
  ///
  /// In en, this message translates to:
  /// **'Choose an image model'**
  String get picture_tags_choose_model;

  /// Shown when no server lists image models
  ///
  /// In en, this message translates to:
  /// **'No image models found. Add a Stable Diffusion server, or an image model ID to an OpenAI-compatible server.'**
  String get picture_tags_no_models;

  /// Warning when the saved picture tag model or its server was removed
  ///
  /// In en, this message translates to:
  /// **'The chosen image model is no longer available. Choose another one.'**
  String get picture_tags_model_missing;

  /// Placeholder shown while a picture tag is being drawn
  ///
  /// In en, this message translates to:
  /// **'Drawing picture…'**
  String get picture_tag_drawing;

  /// Shown in place of a picture tag that failed
  ///
  /// In en, this message translates to:
  /// **'Could not draw this picture.'**
  String get picture_tag_failed;

  /// Shown in place of a picture tag when no image model is set
  ///
  /// In en, this message translates to:
  /// **'Choose an image model in Settings › Picture tags to draw this picture.'**
  String get picture_tag_no_model;

  /// No description provided for @memory_title.
  ///
  /// In en, this message translates to:
  /// **'Memory'**
  String get memory_title;

  /// No description provided for @memory_intro.
  ///
  /// In en, this message translates to:
  /// **'Tell LocalMind about yourself once and every chat will know it. Memory is saved on this device and added to each chat\'s system prompt, so the server you chat with receives it.'**
  String get memory_intro;

  /// No description provided for @memory_enabled.
  ///
  /// In en, this message translates to:
  /// **'Use memory in chats'**
  String get memory_enabled;

  /// No description provided for @memory_enabled_desc.
  ///
  /// In en, this message translates to:
  /// **'Adds your profile and saved memories to every chat, on top of any persona. Temporary chats never use it.'**
  String get memory_enabled_desc;

  /// No description provided for @memory_about_you.
  ///
  /// In en, this message translates to:
  /// **'About you'**
  String get memory_about_you;

  /// No description provided for @memory_about_you_hint.
  ///
  /// In en, this message translates to:
  /// **'Your name, work, interests, how you like replies…'**
  String get memory_about_you_hint;

  /// No description provided for @memory_about_you_empty.
  ///
  /// In en, this message translates to:
  /// **'Nothing yet. Tap to write a few lines about yourself.'**
  String get memory_about_you_empty;

  /// No description provided for @memory_saved.
  ///
  /// In en, this message translates to:
  /// **'Saved memories'**
  String get memory_saved;

  /// No description provided for @memory_empty.
  ///
  /// In en, this message translates to:
  /// **'No saved memories yet. Add facts you want every chat to remember.'**
  String get memory_empty;

  /// No description provided for @memory_add.
  ///
  /// In en, this message translates to:
  /// **'Add memory'**
  String get memory_add;

  /// No description provided for @memory_edit.
  ///
  /// In en, this message translates to:
  /// **'Edit memory'**
  String get memory_edit;

  /// No description provided for @memory_hint.
  ///
  /// In en, this message translates to:
  /// **'For example: I\'m vegetarian'**
  String get memory_hint;

  /// No description provided for @memory_clear_all.
  ///
  /// In en, this message translates to:
  /// **'Forget everything'**
  String get memory_clear_all;

  /// No description provided for @memory_clear_all_confirm.
  ///
  /// In en, this message translates to:
  /// **'Delete your profile and all saved memories? This can\'t be undone.'**
  String get memory_clear_all_confirm;

  /// Sidebar item for the document library
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get nav_library;

  /// No description provided for @library_title.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get library_title;

  /// No description provided for @library_add.
  ///
  /// In en, this message translates to:
  /// **'Add documents'**
  String get library_add;

  /// No description provided for @library_empty_title.
  ///
  /// In en, this message translates to:
  /// **'Your document library'**
  String get library_empty_title;

  /// No description provided for @library_empty_body.
  ///
  /// In en, this message translates to:
  /// **'Add PDFs, notes and text files. LocalMind indexes them on this device so any chat can draw on them.'**
  String get library_empty_body;

  /// No description provided for @library_search_hint.
  ///
  /// In en, this message translates to:
  /// **'Search your library'**
  String get library_search_hint;

  /// No description provided for @library_indexing.
  ///
  /// In en, this message translates to:
  /// **'Indexing documents…'**
  String get library_indexing;

  /// How many searchable passages a document was split into
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 passage} other{{count} passages}}'**
  String library_passages(int count);

  /// Label for one passage of a document
  ///
  /// In en, this message translates to:
  /// **'Part {number}'**
  String library_part(int number);

  /// No description provided for @library_delete_title.
  ///
  /// In en, this message translates to:
  /// **'Remove document?'**
  String get library_delete_title;

  /// No description provided for @library_delete_body.
  ///
  /// In en, this message translates to:
  /// **'\"{name}\" will be removed from your library and deleted from this device.'**
  String library_delete_body(String name);

  /// No description provided for @library_remove.
  ///
  /// In en, this message translates to:
  /// **'Remove'**
  String get library_remove;

  /// No description provided for @library_added.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Added 1 document} other{Added {count} documents}}'**
  String library_added(int count);

  /// File names that could not be added
  ///
  /// In en, this message translates to:
  /// **'Couldn\'t add: {names}'**
  String library_not_added(String names);

  /// Footer on the library screen about where documents and passages go
  ///
  /// In en, this message translates to:
  /// **'Documents are indexed and stored only on this device. When a chat uses your library, the matching passages are sent to that chat\'s model, which may run on a server.'**
  String get library_privacy_note;

  /// No description provided for @library_use_in_chat.
  ///
  /// In en, this message translates to:
  /// **'Use my library'**
  String get library_use_in_chat;

  /// No description provided for @library_use_in_chat_desc.
  ///
  /// In en, this message translates to:
  /// **'Search your documents for every message in this chat'**
  String get library_use_in_chat_desc;

  /// No description provided for @library_chip.
  ///
  /// In en, this message translates to:
  /// **'Library on for this chat'**
  String get library_chip;

  /// No description provided for @library_chip_off.
  ///
  /// In en, this message translates to:
  /// **'Stop using library'**
  String get library_chip_off;

  /// Button on the on-device models screen that copies a GGUF performance report to the clipboard
  ///
  /// In en, this message translates to:
  /// **'Copy GGUF diagnostics'**
  String get gguf_diagnostics_copy;

  /// Explanation under the Copy GGUF diagnostics button
  ///
  /// In en, this message translates to:
  /// **'Share this report if on-device replies become slow. It holds timings and memory figures, not your messages.'**
  String get gguf_diagnostics_copy_hint;

  /// Snackbar after copying the GGUF diagnostics report
  ///
  /// In en, this message translates to:
  /// **'Diagnostics copied to the clipboard'**
  String get gguf_diagnostics_copied;

  /// Single button that saves the typed key or address, then runs a test search
  ///
  /// In en, this message translates to:
  /// **'Save and test'**
  String get web_search_save_and_test;

  /// Hint in the empty API key field
  ///
  /// In en, this message translates to:
  /// **'Paste your API key'**
  String get web_search_api_key_hint;

  /// Hint in the API key field when a key is already saved
  ///
  /// In en, this message translates to:
  /// **'Paste a new key to replace the saved one'**
  String get web_search_replace_key_hint;

  /// Status line shown when a key is stored
  ///
  /// In en, this message translates to:
  /// **'API key saved'**
  String get web_search_key_saved;

  /// Link to the provider's page for getting an API key
  ///
  /// In en, this message translates to:
  /// **'Get a {provider} key'**
  String web_search_get_key(String provider);

  /// Tooltip to reveal the typed key
  ///
  /// In en, this message translates to:
  /// **'Show key'**
  String get web_search_show_key;

  /// Tooltip to hide the typed key
  ///
  /// In en, this message translates to:
  /// **'Hide key'**
  String get web_search_hide_key;

  /// Heading of the system voice picker
  ///
  /// In en, this message translates to:
  /// **'Device voice'**
  String get sys_voice_title;

  /// Option that uses the device default voice
  ///
  /// In en, this message translates to:
  /// **'Default'**
  String get sys_voice_default;

  /// Description of the default voice option
  ///
  /// In en, this message translates to:
  /// **'The voice your device chooses'**
  String get sys_voice_default_desc;

  /// Quality badge on a system voice
  ///
  /// In en, this message translates to:
  /// **'Premium'**
  String get sys_voice_quality_premium;

  /// Quality badge on a system voice
  ///
  /// In en, this message translates to:
  /// **'Enhanced'**
  String get sys_voice_quality_enhanced;

  /// Quality badge on a system voice
  ///
  /// In en, this message translates to:
  /// **'High quality'**
  String get sys_voice_quality_high;

  /// Badge for a system voice that works only online
  ///
  /// In en, this message translates to:
  /// **'Needs internet'**
  String get sys_voice_needs_internet;

  /// Tooltip for reloading the device voice list
  ///
  /// In en, this message translates to:
  /// **'Refresh voices'**
  String get sys_voice_refresh;

  /// Tooltip for the voice preview button
  ///
  /// In en, this message translates to:
  /// **'Preview voice'**
  String get sys_voice_preview;

  /// Expands the voice list to every language
  ///
  /// In en, this message translates to:
  /// **'Show all languages and effects'**
  String get sys_voice_show_all;

  /// Collapses the voice list
  ///
  /// In en, this message translates to:
  /// **'Show fewer'**
  String get sys_voice_show_less;

  /// Shown when the device reports no voices
  ///
  /// In en, this message translates to:
  /// **'No voices found on this device'**
  String get sys_voice_empty;

  /// Title of the get-better-voices hint card
  ///
  /// In en, this message translates to:
  /// **'Want a more natural voice?'**
  String get sys_voice_hint_title;

  /// Body of the get-better-voices hint card
  ///
  /// In en, this message translates to:
  /// **'Your device can download free, higher quality voices.'**
  String get sys_voice_hint_body;

  /// Link/button that helps install higher quality voices
  ///
  /// In en, this message translates to:
  /// **'Get better voices'**
  String get sys_voice_get_better;

  /// Title of the iOS steps sheet
  ///
  /// In en, this message translates to:
  /// **'Download better voices'**
  String get sys_voice_guide_title;

  /// Intro of the iOS steps sheet
  ///
  /// In en, this message translates to:
  /// **'Enhanced and Premium voices sound far more natural than the default. They are free to download.'**
  String get sys_voice_guide_intro;

  /// iOS step 1
  ///
  /// In en, this message translates to:
  /// **'Open the Settings app and tap Accessibility.'**
  String get sys_voice_guide_step1;

  /// iOS step 2
  ///
  /// In en, this message translates to:
  /// **'Tap Spoken Content, then Voices.'**
  String get sys_voice_guide_step2;

  /// iOS step 3
  ///
  /// In en, this message translates to:
  /// **'Choose your language, then a voice.'**
  String get sys_voice_guide_step3;

  /// iOS step 4
  ///
  /// In en, this message translates to:
  /// **'Download an Enhanced or Premium version.'**
  String get sys_voice_guide_step4;

  /// iOS step 5
  ///
  /// In en, this message translates to:
  /// **'Come back here and tap Refresh voices.'**
  String get sys_voice_guide_step5;

  /// Dismiss button of the iOS steps sheet
  ///
  /// In en, this message translates to:
  /// **'Got it'**
  String get sys_voice_guide_done;

  /// Heading of the card showing the active voice
  ///
  /// In en, this message translates to:
  /// **'Now speaking'**
  String get tts_now_speaking;

  /// Name shown when the device picks the voice
  ///
  /// In en, this message translates to:
  /// **'Device default'**
  String get tts_device_default_voice;

  /// Expander title for the custom text preview
  ///
  /// In en, this message translates to:
  /// **'Try your own text'**
  String get tts_try_your_own_text;

  /// Heading above the list of TTS engines
  ///
  /// In en, this message translates to:
  /// **'Voice engines'**
  String get tts_engines_title;

  /// Display name of the System TTS engine
  ///
  /// In en, this message translates to:
  /// **'Device voices'**
  String get tts_engine_device;

  /// Badge on the recommended TTS engine
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get tts_badge_recommended;

  /// Badge on the built-in TTS engine
  ///
  /// In en, this message translates to:
  /// **'Built-in · no download'**
  String get tts_badge_builtin;

  /// Badge on the smallest TTS engine
  ///
  /// In en, this message translates to:
  /// **'Smallest'**
  String get tts_badge_smallest;

  /// Spec line for an engine that needs no download
  ///
  /// In en, this message translates to:
  /// **'Built in'**
  String get tts_engine_built_in;

  /// Compact engine spec line
  ///
  /// In en, this message translates to:
  /// **'{sizeMb} MB · {voiceCount} voices'**
  String tts_engine_spec_compact(String sizeMb, int voiceCount);

  /// Button offered after an engine finishes downloading
  ///
  /// In en, this message translates to:
  /// **'Use {engine} now'**
  String tts_use_engine_now(String engine);

  /// Download progress label
  ///
  /// In en, this message translates to:
  /// **'{percent}% · {received} / {total} MB'**
  String tts_download_progress(String percent, String received, String total);

  /// Overflow menu item that deletes a downloaded model
  ///
  /// In en, this message translates to:
  /// **'Delete {name}'**
  String tts_delete_engine(String name);

  /// Tooltip of the engine overflow menu
  ///
  /// In en, this message translates to:
  /// **'More options'**
  String get tts_more_options;

  /// Tooltip of a voice preview button
  ///
  /// In en, this message translates to:
  /// **'Preview {name}'**
  String tts_preview_voice_tooltip(String name);

  /// Accent label under a US English voice
  ///
  /// In en, this message translates to:
  /// **'US English'**
  String get tts_accent_us;

  /// Accent label under a UK English voice
  ///
  /// In en, this message translates to:
  /// **'UK English'**
  String get tts_accent_uk;

  /// Shown when an on-device inference fails because the prompt exceeds the model context limit
  ///
  /// In en, this message translates to:
  /// **'This message exceeded the on-device model\'s context limit. Try increasing Context Length in model settings (if supported by the model), shortening the message or tool output, or starting a new chat.'**
  String get on_device_context_limit_error;

  /// Helper text under the context length dialog showing the on-device model's maximum context length
  ///
  /// In en, this message translates to:
  /// **'Model maximum: {tokens} tokens'**
  String on_device_context_length_limit(int tokens);

  /// Shown below a thinking block when generation hit max tokens before emitting final answer text
  ///
  /// In en, this message translates to:
  /// **'The model reached the max tokens limit while thinking and did not produce a final answer. Increase Max Tokens in chat settings or continue the reply.'**
  String get thinking_only_max_tokens_notice;

  /// Shown below a thinking block when generation finished with reasoning content and no final answer text
  ///
  /// In en, this message translates to:
  /// **'The model finished thinking without producing a final answer. Try regenerating or increasing Max Tokens.'**
  String get thinking_only_no_answer_notice;

  /// Toggle label controlling whether a per-reply max token limit is sent
  ///
  /// In en, this message translates to:
  /// **'Limit max tokens'**
  String get limit_max_tokens;

  /// Label shown in place of a numeric limit when max tokens limiting is disabled
  ///
  /// In en, this message translates to:
  /// **'Unlimited'**
  String get max_tokens_unlimited;

  /// Description under the Limit max tokens toggle in Chat settings
  ///
  /// In en, this message translates to:
  /// **'Turn off to let the server or model decide when to stop instead of capping each reply.'**
  String get limit_max_tokens_desc;

  /// Title while an on-device model loads into memory
  ///
  /// In en, this message translates to:
  /// **'Mounting {model}'**
  String setup_mounting_title(String model);

  /// Explanation while an on-device model loads into memory
  ///
  /// In en, this message translates to:
  /// **'Loading the model into memory. This can take a moment the first time.'**
  String get setup_mounting_desc;

  /// Title once an on-device model has loaded
  ///
  /// In en, this message translates to:
  /// **'{model} is ready'**
  String setup_mounted_title(String model);

  /// Warning about slow responses on low-end devices
  ///
  /// In en, this message translates to:
  /// **'On low-end devices it may feel a bit unresponsive at first. If it\'s too slow, try another model or use a local server.'**
  String get setup_mounted_note;

  /// Button that opens chat with the loaded model
  ///
  /// In en, this message translates to:
  /// **'Try Chatting'**
  String get setup_try_chatting;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>[
    'ar',
    'bn',
    'de',
    'en',
    'es',
    'fr',
    'hi',
    'it',
    'ja',
    'ko',
    'pl',
    'pt',
    'ro',
    'ru',
    'tr',
    'vi',
    'zh',
  ].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when language+country codes are specified.
  switch (locale.languageCode) {
    case 'zh':
      {
        switch (locale.countryCode) {
          case 'TW':
            return AppLocalizationsZhTw();
        }
        break;
      }
  }

  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'ar':
      return AppLocalizationsAr();
    case 'bn':
      return AppLocalizationsBn();
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'es':
      return AppLocalizationsEs();
    case 'fr':
      return AppLocalizationsFr();
    case 'hi':
      return AppLocalizationsHi();
    case 'it':
      return AppLocalizationsIt();
    case 'ja':
      return AppLocalizationsJa();
    case 'ko':
      return AppLocalizationsKo();
    case 'pl':
      return AppLocalizationsPl();
    case 'pt':
      return AppLocalizationsPt();
    case 'ro':
      return AppLocalizationsRo();
    case 'ru':
      return AppLocalizationsRu();
    case 'tr':
      return AppLocalizationsTr();
    case 'vi':
      return AppLocalizationsVi();
    case 'zh':
      return AppLocalizationsZh();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
