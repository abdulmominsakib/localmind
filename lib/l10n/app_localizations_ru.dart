// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get setup_question => 'Где запускать ИИ?';

  @override
  String get setup_phone => 'На этом устройстве';

  @override
  String get setup_phone_detail =>
      'Скачайте модель один раз и общайтесь офлайн. Аккаунт не нужен.';

  @override
  String get setup_computer => 'На моём компьютере';

  @override
  String get setup_cloud => 'У облачного провайдера';

  @override
  String get setup_later => 'Сначала осмотреться';

  @override
  String get setup_start => 'Настроить ИИ';

  @override
  String get setup_browse => 'Все модели';

  @override
  String get setup_download => 'Скачать и начать чат';

  @override
  String get setup_chat => 'Начать чат';

  @override
  String get setup_connect => 'Подключить сервер';

  @override
  String get setup_highlight_offline_title => 'Приватно и офлайн';

  @override
  String get setup_highlight_offline_desc =>
      'Работает прямо на устройстве без аккаунта — даже в авиарежиме.';

  @override
  String get setup_highlight_servers_title =>
      'Компьютер или облако в любой момент';

  @override
  String get setup_highlight_servers_desc =>
      'Подключайте Ollama, LM Studio, OpenRouter, Requesty или любой OpenAI-совместимый сервер.';

  @override
  String get setup_highlight_multimodal_title => 'Голос, фото и документы';

  @override
  String get setup_highlight_multimodal_desc =>
      'Общайтесь голосом на устройстве или прикрепляйте фотографии и PDF прямо в чат.';

  @override
  String get setup_highlight_tools_title => 'Персоны, память и инструменты';

  @override
  String get setup_highlight_tools_desc =>
      'Создавайте своих ассистентов, сохраняйте предпочтения между чатами и подключайте MCP.';

  @override
  String get setup_highlight_background_title => 'Продолжается в фоне';

  @override
  String get setup_highlight_background_desc =>
      'Можно переключиться на другие приложения — прогресс останется в шторке уведомлений.';

  @override
  String get setup_notification_title => 'Не прерывать загрузку';

  @override
  String get setup_notification_desc =>
      'LocalMind использует уведомление, чтобы показывать прогресс и продолжать загрузку модели в фоне при переключении приложений.';

  @override
  String get app_name => 'LocalMind';

  @override
  String get app_tagline => 'Ваш ИИ. Ваше устройство. Ваши правила.';

  @override
  String get app_version => '1.0.0';

  @override
  String get cancel => 'Отмена';

  @override
  String get confirm => 'Подтверждать';

  @override
  String get delete => 'Удалить';

  @override
  String get save => 'Сохранять';

  @override
  String get retry => 'Повторить попытку';

  @override
  String get close => 'Закрывать';

  @override
  String get done => 'Сделанный';

  @override
  String get continue_action => 'Продолжать';

  @override
  String get skip => 'Пропускать';

  @override
  String get install => 'Установить';

  @override
  String get download => 'Скачать';

  @override
  String get resume => 'Продолжить';

  @override
  String get pause => 'Пауза';

  @override
  String get stop => 'Останавливаться';

  @override
  String get edit => 'Редактировать';

  @override
  String get preview => 'Предварительный просмотр';

  @override
  String get unload => 'Разгрузить';

  @override
  String get load => 'Нагрузка';

  @override
  String get rename => 'Переименовать';

  @override
  String get pin => 'Приколоть';

  @override
  String get unpin => 'Открепить';

  @override
  String get share => 'Делиться';

  @override
  String get copy => 'Копировать';

  @override
  String get copied => 'Скопировано!';

  @override
  String get copied_to_clipboard => 'Скопировано в буфер обмена';

  @override
  String get select => 'Выбирать';

  @override
  String get active => 'Активный';

  @override
  String get all => 'Все';

  @override
  String get none => 'Никто';

  @override
  String get none_selected => 'Ничего не выбрано';

  @override
  String get online => 'Онлайн';

  @override
  String get connected => 'Подключено';

  @override
  String get checking => 'Проверка';

  @override
  String get offline => 'Оффлайн';

  @override
  String get error => 'Ошибка';

  @override
  String get unknown_error => 'Неизвестная ошибка';

  @override
  String get not_now => 'Не сейчас';

  @override
  String get enable => 'Давать возможность';

  @override
  String get proceed_anyway => 'Продолжить в любом случае';

  @override
  String get test_connection => 'Тестовое соединение';

  @override
  String get testing => 'Тестирование...';

  @override
  String get connection_successful => 'Подключение успешно!';

  @override
  String get connection_failed =>
      'Соединение не удалось. Проверьте свои настройки.';

  @override
  String get connection_failed_unreachable =>
      'Не удалось подключиться к серверу. Проверьте адрес и порт, доступен ли сервер в вашей сети (а не только на localhost) и разрешён ли LocalMind доступ к локальной сети.';

  @override
  String get connection_failed_timeout =>
      'Сервер не ответил вовремя. Убедитесь, что устройство и сервер подключены к одной сети или VPN.';

  @override
  String get connection_failed_tls =>
      'Не удалось установить защищённое соединение. Проверьте сертификат сервера или используйте http://, если сервер не поддерживает HTTPS.';

  @override
  String connection_failed_unauthorized(int status) {
    return 'Сервер отклонил запрос (HTTP $status). Проверьте API-ключ.';
  }

  @override
  String get connection_failed_not_found =>
      'Сервер ответил, но ожидаемые маршруты API не найдены. Проверьте тип сервера, порт и префикс пути.';

  @override
  String connection_failed_status(int status) {
    return 'Сервер ответил с кодом HTTP $status.';
  }

  @override
  String get connection_failed_missing_key =>
      'Для этого провайдера нужен API-ключ.';

  @override
  String get connection_warning_lmstudio_native =>
      'Подключение установлено, но доступны только совместимые с OpenAI маршруты /v1. Для чата используются собственные маршруты LM Studio /api/v1 — убедитесь, что прокси перенаправляет запросы и по ним.';

  @override
  String get context_length_server_default => 'По умолчанию на сервере';

  @override
  String get context_length_use_server_default =>
      'Использовать значение сервера по умолчанию';

  @override
  String get save_continue => 'Сохранить и продолжить';

  @override
  String get save_changes => 'Сохранить изменения';

  @override
  String get finish_setup => 'Завершить настройку';

  @override
  String get start_new_chat => 'Начать новый чат';

  @override
  String get cannot_undo => 'Это действие невозможно отменить.';

  @override
  String get ram_warning => 'Предупреждение об оперативной памяти';

  @override
  String get recommended => 'РЕКОМЕНДУЕТСЯ';

  @override
  String get may_be_large => 'Может быть слишком большим для этого устройства';

  @override
  String get calculating => 'Расчет...';

  @override
  String get download_failed => 'Загрузка не удалась';

  @override
  String get downloaded => 'Скачано';

  @override
  String get not_downloaded => 'Не загружено';

  @override
  String get installed => 'Установлено';

  @override
  String get not_installed => 'Не установлено';

  @override
  String get loading => 'Загрузка...';

  @override
  String get thinking => 'мышление';

  @override
  String get processing => 'Обработка...';

  @override
  String get initializing => 'Инициализация...';

  @override
  String get ready => 'Готовый';

  @override
  String get preparing_app => 'Подготовка приложения...';

  @override
  String get initializing_services => 'Инициализация служб...';

  @override
  String get configuring_server => 'Настройка сервера...';

  @override
  String get startup_failed => 'Запуск не удался';

  @override
  String get something_went_wrong => 'Что-то пошло не так';

  @override
  String get delete_model_title => 'Удалить модель';

  @override
  String delete_model_body(String name) {
    return 'Вы уверены, что хотите удалить $name?';
  }

  @override
  String delete_model_body_with_size(String name, String size) {
    return 'Вы уверены, что хотите удалить $name? Это освободит примерно $size места.\n\nПри необходимости вы сможете загрузить эту модель позже.';
  }

  @override
  String get delete_voice_title => 'Удалить голос';

  @override
  String delete_voice_body(String name, String size) {
    return 'Вы уверены, что хотите удалить $name? Это освободит примерно $size места.\n\nПри необходимости вы сможете скачать этот голос позже.';
  }

  @override
  String get delete_server_title => 'Удалить сервер';

  @override
  String delete_server_body(String name) {
    return 'Вы уверены, что хотите удалить \"$name\"? Это невозможно отменить.';
  }

  @override
  String get delete_conversation_title => 'Удалить разговор?';

  @override
  String delete_conversation_body(String title) {
    return 'Вы уверены, что хотите удалить \"$title\"? Это невозможно отменить.';
  }

  @override
  String get delete_message_title => 'Удалить сообщение?';

  @override
  String delete_persona_title(String name) {
    return 'Удалить \"$name\"?';
  }

  @override
  String get delete_persona_body => 'Это невозможно отменить.';

  @override
  String get delete_builtin_persona_body =>
      'Это встроенный персонаж. Вы можете восстановить его позже в Настройках.';

  @override
  String get restore_builtin_personas => 'Восстановить стандартных персонажей';

  @override
  String get restore_builtin_personas_desc =>
      'Заново добавить всех удаленных встроенных персонажей';

  @override
  String get restore_builtin_personas_success =>
      'Персонажи по умолчанию восстановлены';

  @override
  String get clear_personas => 'Сбросить персонажей';

  @override
  String get enable_image_compression => 'Сжимать изображения перед отправкой';

  @override
  String get enable_image_compression_desc =>
      'Изменять размер и сжимать прикрепленные изображения, чтобы размер загрузки оставался в пределах лимитов сервера';

  @override
  String get image_compression_level => 'Агрессивность сжатия';

  @override
  String get image_compression_level_desc =>
      'Более высокая агрессивность дает файлы меньшего размера при более низком качестве';

  @override
  String get image_compression_level_low => 'Низкая';

  @override
  String get image_compression_level_medium => 'Средняя';

  @override
  String get image_compression_level_high => 'Высокая';

  @override
  String get sort_models_tooltip => 'Сортировка моделей';

  @override
  String get sort_by_favorites => 'Сначала избранные';

  @override
  String get sort_by_name => 'По имени (А-Я)';

  @override
  String get sort_by_size_smallest => 'Размер (сначала меньшие)';

  @override
  String get sort_by_size_largest => 'Размер (сначала большие)';

  @override
  String get sort_by_context_length => 'Длина контекста';

  @override
  String bulk_ai_rename_progress(int done, int total) {
    return 'Переименование $done/$total...';
  }

  @override
  String selected_count(int count) {
    return 'Выбрано: $count';
  }

  @override
  String get ai_rename_tooltip => 'Переименовать выбранные с помощью ИИ';

  @override
  String get new_chat_in_folder_tooltip => 'Новый чат в этой папке';

  @override
  String total_tokens_count(int count) {
    return 'Токенов: $count';
  }

  @override
  String get smart_replies_use_persona =>
      'Использовать персонаж в умных ответах';

  @override
  String get smart_replies_use_persona_desc =>
      'Предлагаемые ответы будут соответствовать тону активного персонажа, а не общего ассистента';

  @override
  String get keep_persona_on_new_chat => 'Сохранять персонаж при новом чате';

  @override
  String get keep_persona_on_new_chat_desc =>
      'Не сбрасывать выбранных персонажей при создании нового чата';

  @override
  String get role_swap_button_enabled => 'Показывать кнопку смены ролей';

  @override
  String get role_swap_button_enabled_desc =>
      'Показывать кнопку в поле ввода чата для отправки сообщения от лица ассистента, а не пользователя (без генерации ответа)';

  @override
  String get processing_prompt_label => 'Обработка запроса…';

  @override
  String get processing_image_label => 'Обработка изображения…';

  @override
  String get generating_label => 'Генерация…';

  @override
  String get prompts_processed_label => 'Обработано промптов';

  @override
  String get prompt_processing_indicator_enabled =>
      'Показывать индикатор обработки запроса';

  @override
  String get prompt_processing_indicator_enabled_desc =>
      'Показывать ход обработки запроса и число обработанных промптов для чата над полем ввода.';

  @override
  String get always_show_context_usage => 'Always show context usage';

  @override
  String get always_show_context_usage_desc =>
      'Show how much of the model\'s context a chat has used from the first message. When off, the ring appears once half the context is used.';

  @override
  String get send_as_user_tooltip => 'Отправить от пользователя';

  @override
  String get send_as_assistant_tooltip =>
      'Отправить от ассистента (без ответа)';

  @override
  String get insert_without_generating_tooltip => 'Вставить без генерации';

  @override
  String get token_usage_title => 'Использование токенов';

  @override
  String get total_tokens_label => 'Использовано токенов';

  @override
  String get usage_percent_label => 'Использовано контекста';

  @override
  String get export_choice_title => 'Экспорт';

  @override
  String get export_choice_body => 'Как вы хотите это экспортировать?';

  @override
  String get copy_to_clipboard => 'Копировать в буфер обмена';

  @override
  String bulk_export_conversations_success(int count) {
    return 'Экспортировано чатов: $count';
  }

  @override
  String get bulk_ai_rename_confirm_title => 'Переименовать с помощью ИИ?';

  @override
  String bulk_ai_rename_confirm_body(int count) {
    return 'ИИ сгенерирует новые заголовки для $count выбранных чатов, заменив текущие. Это может занять некоторое время и действие нельзя отменить.';
  }

  @override
  String get sort_by_modified_date => 'Последнее изменение';

  @override
  String get sort_by_created_date => 'Дата создания';

  @override
  String get sort_title => 'Сортировка';

  @override
  String get clear_conversation_title => 'Ясный разговор?';

  @override
  String get clear_conversation_body =>
      'Это приведет к удалению всех сообщений в этом разговоре.';

  @override
  String get clear => 'Прозрачный';

  @override
  String label_completed(String label) {
    return '$label завершено';
  }

  @override
  String error_with_message(String error) {
    return 'Ошибка: $error';
  }

  @override
  String preview_failed(String error) {
    return 'Не удалось выполнить предварительный просмотр: $error';
  }

  @override
  String loading_model(String modelId) {
    return 'Загрузка $modelId...';
  }

  @override
  String model_loaded(String modelId, String backend) {
    return 'Модель загружена: $modelId ($backend)';
  }

  @override
  String get no_model_loaded =>
      'Ни одна модель не загружена. Нажмите «Управление моделями на устройстве», чтобы скачать и загрузить модель.';

  @override
  String loading_model_error(String error) {
    return 'Ошибка: $error';
  }

  @override
  String get delete_conversation => 'Удалить разговор?';

  @override
  String get nav_history => 'История';

  @override
  String get nav_servers => 'Серверы';

  @override
  String get nav_local_models => 'Локальные модели';

  @override
  String get nav_tts => 'Текст в речь';

  @override
  String get nav_personas => 'Персоны';

  @override
  String get nav_settings => 'Настройки';

  @override
  String get nav_new_chat => 'Новый чат';

  @override
  String get search_hint => 'Поиск разговоров...';

  @override
  String get no_server_selected => 'Сервер не выбран';

  @override
  String get switch_server => 'Переключить сервер';

  @override
  String get switch_server_subtitle => 'Выберите сервер для подключения';

  @override
  String get manage_servers => 'Управление серверами';

  @override
  String get open_source => 'Открытый исходный код';

  @override
  String get open_source_desc =>
      'LocalMind имеет открытый исходный код. Следите за нашим прогрессом или вносите свой вклад на GitHub.';

  @override
  String get star_on_github => 'Звезда на GitHub';

  @override
  String get add_more => 'Добавить еще';

  @override
  String get on_github => 'на GitHub';

  @override
  String get could_not_open_github => 'Не удалось открыть GitHub.';

  @override
  String get settings_title => 'Настройки';

  @override
  String get settings_appearance => 'Появление';

  @override
  String get settings_language => 'Язык';

  @override
  String get language_system_default => 'Системные настройки по умолчанию';

  @override
  String get settings_tts => 'Преобразование текста в речь';

  @override
  String get settings_android_assistant => 'Помощник Android';

  @override
  String get assistant_default_title => 'Голосовой помощник по умолчанию';

  @override
  String get assistant_default_description =>
      'Установите Localmind в качестве голосового помощника по умолчанию на Android.';

  @override
  String get assistant_status_active =>
      'Localmind установлен в качестве помощника по умолчанию';

  @override
  String get assistant_status_available =>
      'Localmind можно установить в качестве помощника по умолчанию';

  @override
  String get assistant_status_manual =>
      'Откройте системные настройки и выберите Localmind вручную';

  @override
  String get assistant_status_unsupported =>
      'Настройка помощника по умолчанию доступна только на Android 7.0+';

  @override
  String get assistant_status_checking => 'Проверка статуса помощника…';

  @override
  String get assistant_set_default => 'Установить помощник по умолчанию';

  @override
  String get assistant_open_settings => 'Открыть настройки помощника';

  @override
  String assistant_error(Object error) {
    return 'Ошибка: $error';
  }

  @override
  String get settings_behavior => 'Поведение';

  @override
  String get settings_on_device => 'Вывод на устройстве';

  @override
  String get settings_default_server => 'Сервер по умолчанию';

  @override
  String get settings_default_persona => 'Персона по умолчанию';

  @override
  String get settings_default_model => 'Модель по умолчанию';

  @override
  String get settings_default_model_desc =>
      'Автоматически выбирается при начале нового чата.';

  @override
  String get settings_privacy => 'Конфиденциальность';

  @override
  String get settings_data_management => 'Управление данными';

  @override
  String get settings_about => 'О';

  @override
  String get theme => 'Тема';

  @override
  String get theme_system => 'Система';

  @override
  String get theme_light => 'Свет';

  @override
  String get theme_dark => 'Темный';

  @override
  String get theme_claude => 'Клод';

  @override
  String get font_size => 'Размер шрифта';

  @override
  String get font_size_desc => 'Настройте размер текста в чате.';

  @override
  String get font_preview =>
      'Быстрая бурая лиса перепрыгивает через ленивую собаку.';

  @override
  String get code_theme_dark => 'Кодовая тема (темная)';

  @override
  String get code_theme_light => 'Тема кода (светлая)';

  @override
  String get code_theme_desc =>
      'Выберите тему подсветки синтаксиса для блоков кода.';

  @override
  String get tts_engine => 'Двигатель ТТС';

  @override
  String get tts_engine_system => 'Система ТТС';

  @override
  String get tts_engine_kitten => 'Котенок ТТС';

  @override
  String get voice => 'Голос';

  @override
  String get voice_female => 'Женский';

  @override
  String get voice_male => 'Мужской';

  @override
  String get voice_other => 'Другой';

  @override
  String get tts_speed => 'Скорость TTS';

  @override
  String get tts_speed_desc => 'Отрегулируйте скорость воспроизведения.';

  @override
  String get manage_tts_models => 'Управление моделями TTS';

  @override
  String get manage_on_device_models => 'Управление моделями на устройстве';

  @override
  String get enable_smart_reply => 'Умные ответы';

  @override
  String get ai_user_response_enabled =>
      'Сообщение пользователя через ИИ (зажать кнопку)';

  @override
  String get ai_user_response_enabled_desc =>
      'Зажмите кнопку отправки на 3 секунды, чтобы ИИ написал и отправил следующее сообщение за вас';

  @override
  String get ai_user_response_tooltip =>
      'Сгенерировать сообщение пользователя с помощью ИИ';

  @override
  String get streaming_responses => 'Потоковая передача ответов';

  @override
  String get auto_generate_titles => 'Автоматическое создание заголовков';

  @override
  String get send_on_enter => 'Отправить при вводе';

  @override
  String get show_system_messages => 'Показать системные сообщения';

  @override
  String get show_system_messages_desc =>
      'Если персонаж не выбран, отправлять стандартный системный промпт ассистента с каждым запросом';

  @override
  String get show_system_messages_in_chat =>
      'Показывать системные сообщения в чате';

  @override
  String get show_system_messages_in_chat_desc =>
      'Отображать системные сообщения (например, из импортированной резервной копии) в виде облачков сообщений в чате';

  @override
  String get auto_collapse_thinking => 'Автосворачивание рассуждений';

  @override
  String get auto_collapse_thinking_desc =>
      'Автоматически сворачивать блок рассуждений после завершения генерации, если присутствует основной ответ';

  @override
  String get auto_collapse_tool_calls => 'Collapse Tool Calls';

  @override
  String get auto_collapse_tool_calls_desc =>
      'Show the tool calls of a reply as a short list of steps. Tap a step to see its details.';

  @override
  String get haptic_feedback => 'Тактильная обратная связь';

  @override
  String get enable_mcp => 'Включить MCP';

  @override
  String get new_chat_mcp_default => 'Новый чат MCP по умолчанию';

  @override
  String get mcp_tool_round_limit => 'Tool call limit per reply';

  @override
  String mcp_tool_round_limit_desc(int max) {
    return 'How many rounds of tool calls a model can make in one reply, up to $max. After the last round it has to answer.';
  }

  @override
  String get show_data_indicator => 'Показать индикатор данных';

  @override
  String get privacy_info => '«LocalMind никогда не видит ваши данные»';

  @override
  String get delete_all_conversations => 'Удалить все разговоры';

  @override
  String get reset_settings_defaults =>
      'Сброс настроек к значениям по умолчанию';

  @override
  String get chat_title => 'LocalMind';

  @override
  String get chat_parameters_tooltip => 'Параметры чата';

  @override
  String get change_persona => 'Изменить личность';

  @override
  String get set_persona => 'Установить Персону';

  @override
  String get remove_persona => 'Удалить персону';

  @override
  String get clear_conversation => 'Чистый разговор';

  @override
  String get connection_error => 'Ошибка подключения. Проверьте свой сервер.';

  @override
  String get disconnected => 'Отключился от сервера.';

  @override
  String get configure => 'Настроить';

  @override
  String get select_model => 'Выберите модель';

  @override
  String get select_persona => 'Выберите Персону';

  @override
  String get manage_personas => 'Управление персонажами';

  @override
  String get personas_combine_hint => 'Выбранные персонажи будут объединены';

  @override
  String get start_conversation => 'Начать разговор';

  @override
  String get recent_chats => 'Недавние чаты';

  @override
  String get see_all => 'Посмотреть все';

  @override
  String get quick_write => 'Помогите мне написать функцию';

  @override
  String get quick_explain => 'Объясните этот код';

  @override
  String get quick_debug => 'Отладьте это для меня';

  @override
  String get quick_async => 'Как использовать async/await?';

  @override
  String get history_missing_title => 'История отсутствует';

  @override
  String get history_missing_desc =>
      'Либо сообщения в этом чате были удалены, либо запись истории повреждена.';

  @override
  String get technical_details => 'Технические детали';

  @override
  String get last_error => 'Последняя ошибка:';

  @override
  String get copy_info => 'Копировать информацию';

  @override
  String get conversation_id => 'Идентификатор беседы';

  @override
  String get created_at => 'Создано в';

  @override
  String get expected_messages => 'Ожидаемые сообщения';

  @override
  String get debug_dialog_desc =>
      'Диагностическая информация, помогающая выявить проблемы синхронизации.';

  @override
  String get chat_input_hint => 'Спроси что-нибудь';

  @override
  String get send_message_tooltip => 'Отправить сообщение';

  @override
  String get stop_generation_tooltip => 'Остановить генерацию';

  @override
  String get attach_images_tooltip => 'Прикрепите изображения или текст';

  @override
  String get start_listening_tooltip => 'Начать слушать';

  @override
  String get stop_listening_tooltip => 'Хватит слушать';

  @override
  String tool_label(String toolCallId) {
    return 'Инструмент: $toolCallId';
  }

  @override
  String get tool_unknown => 'Инструмент: Неизвестно';

  @override
  String get message_options => 'Параметры сообщения';

  @override
  String get copy_markdown => 'Скопировать как Markdown';

  @override
  String get copied_markdown => 'Скопировано как Markdown';

  @override
  String get read_aloud => 'Читать вслух';

  @override
  String get stop_reading => 'Хватит читать';

  @override
  String get more => 'Более';

  @override
  String character_count(int length) {
    return '$length символов';
  }

  @override
  String get edit_message => 'Редактировать сообщение';

  @override
  String get edit_message_desc =>
      'При сохранении ответ помощника ниже будет удален и восстановлен.';

  @override
  String get save_regenerate => 'Сохранить и восстановить';

  @override
  String get chat_settings_title => 'Настройки чата';

  @override
  String get reset_defaults => 'Сбросить настройки по умолчанию';

  @override
  String get parameters_tab => 'Параметры';

  @override
  String get mcp_tab => 'МКП';

  @override
  String get temperature => 'Температура';

  @override
  String get temperature_desc =>
      'Управляет случайностью: выше = креативно, ниже = сосредоточено.';

  @override
  String get top_p => 'Топ П';

  @override
  String get top_p_desc => 'Порог выборки ядра';

  @override
  String get max_tokens => 'Макс. жетонов';

  @override
  String get max_tokens_desc => 'Предел ответа';

  @override
  String get context_length => 'Длина контекста';

  @override
  String get context_length_desc => 'Окно истории';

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
      'MCP отключен глобально. Включите его в настройках, чтобы использовать эти функции.';

  @override
  String get mcp_enable_chat => 'Включите MCP для этого чата';

  @override
  String mcp_connection_failed(String error) {
    return 'Не удалось подключиться: $error';
  }

  @override
  String get mcp_tools_unsupported_runtime =>
      'Среда выполнения этой модели пока не поддерживает вызов инструментов. Переключитесь на модель Gemma (LiteRT) или серверную модель, чтобы использовать инструменты MCP.';

  @override
  String get auto_execute_tools => 'Инструменты автоматического выполнения';

  @override
  String get beta_label => 'Бета';

  @override
  String get experimental_label => 'Экспериментальный';

  @override
  String get add_ephemeral_mcp => 'Добавить эфемерный сервер MCP';

  @override
  String get mcp_label_placeholder => 'Этикетка';

  @override
  String get mcp_url_placeholder => 'URL-адрес (https://...)';

  @override
  String get active_integrations => 'Активная интеграция';

  @override
  String get import_mcp_json => 'Импортировать JSON';

  @override
  String get import_mcp_json_dialog_title => 'Импорт JSON конфигурации MCP';

  @override
  String get import_mcp_json_instructions =>
      'Скопируйте ваш mcpServers JSON напрямую из LM Studio (mcp.json) или вставьте массив плагинов ниже:';

  @override
  String get import_mcp_json_placeholder =>
      'Вставьте сюда mcpServers JSON или список плагинов...';

  @override
  String mcp_import_success(int count) {
    return 'Успешно импортировано интеграций: $count';
  }

  @override
  String get mcp_import_failed =>
      'В JSON не найдено действительных интеграций MCP';

  @override
  String get enable_notifications => 'Включить уведомления';

  @override
  String get enable_notifications_desc =>
      'Получайте уведомления, когда модели завершают загрузку.';

  @override
  String get chat_history_title => 'История чата';

  @override
  String get conversation_just_now => 'Прямо сейчас';

  @override
  String conversation_minutes_ago(int minutes) {
    return '$minutes мин назад';
  }

  @override
  String conversation_hours_ago(int hours) {
    return '$hoursч назад';
  }

  @override
  String get conversation_yesterday => 'Вчера';

  @override
  String conversation_days_ago(int days) {
    return '$daysд назад';
  }

  @override
  String conversation_date(int month, int day, int year) {
    return '$month/$day/$year';
  }

  @override
  String get options_tooltip => 'Параметры';

  @override
  String get no_results_found => 'Результаты не найдены';

  @override
  String get no_conversations_yet => 'Пока нет разговоров';

  @override
  String get try_different_search => 'Попробуйте другой поисковый запрос';

  @override
  String get start_new_conversation => 'Начать новый разговор';

  @override
  String get rename_conversation => 'Переименовать беседу';

  @override
  String get enter_new_title => 'Введите новое название';

  @override
  String get pinned_section => 'ПРИКРЕПЛЕНО';

  @override
  String get today_section => 'СЕГОДНЯ';

  @override
  String get yesterday_section => 'ВЧЕРА';

  @override
  String get previous_7_days => 'ПРЕДЫДУЩИЕ 7 ДНЕЙ';

  @override
  String get previous_30_days => 'ПРЕДЫДУЩИЕ 30 ДНЕЙ';

  @override
  String get older_section => 'СТАРШЕ';

  @override
  String get onboarding_choose_language => 'Выберите язык';

  @override
  String get onboarding_choose_language_desc =>
      'Выберите предпочитаемый язык. Вы можете изменить это в любое время в настройках.';

  @override
  String get onboarding_localmind => 'МЕСТНЫЙ РАЗУМ';

  @override
  String get onboarding_connect_server => 'Подключите свой\nСервер';

  @override
  String get onboarding_connect_desc =>
      'Подключитесь к LM Studio, Ollama или\nOpenRouter для запуска вашего частного ИИ\nопыт.';

  @override
  String get openai_compatible_api => 'OpenAI-совместимый API';

  @override
  String get https_requires_ssl => 'HTTPS требует SSL';

  @override
  String get most_local_setups_use_http =>
      'Большинство локальных установок используют http://';

  @override
  String get onboarding_welcome => 'Добро пожаловать в LocalMind';

  @override
  String get server_type_on_device => 'На устройстве';

  @override
  String get server_type_lm_studio => 'ЛМ Студия';

  @override
  String get server_type_ollama => 'Оллама';

  @override
  String get server_type_ollama_cloud => 'Ollama Cloud';

  @override
  String get server_type_ollama_cloud_sub => 'УПРАВЛЯЕМОЕ ОБЛАКО';

  @override
  String get server_type_ollama_cloud_display => 'Ollama Cloud';

  @override
  String get server_address_ollama_cloud => 'ollama.com';

  @override
  String get ollama_cloud_disclosure =>
      'При подключении к Ollama Cloud ваши сообщения чата и ввод отправляются на управляемые серверы Ollama для генерации. LocalMind не отслеживает и не сохраняет ваши разговоры. Вы можете отозвать этот ключ в любое время на странице ollama.com/settings/keys.';

  @override
  String get api_key_required_ollama_cloud =>
      'Требуется API-ключ для Ollama Cloud';

  @override
  String get api_key_hint_ollama_cloud => 'Вставьте ваш API-ключ Ollama Cloud';

  @override
  String get add_server_ollama_cloud_subtitle =>
      'Подключитесь к Ollama Cloud с помощью API-ключа с сайта ollama.com/settings/keys для доступа к управляемым облачным моделям.';

  @override
  String get add_server_openrouter_subtitle =>
      'Подключитесь через OpenRouter с помощью действительного API-ключа и держите этот профиль готовым для маршрутизации моделей.';

  @override
  String get add_server_requesty_subtitle =>
      'Подключитесь через Requesty с помощью действительного API-ключа и держите этот профиль готовым для маршрутизации моделей.';

  @override
  String get add_server_standard_compute_subtitle =>
      'Подключитесь через Standard Compute с помощью действительного API-ключа и держите этот профиль готовым для маршрутизации моделей.';

  @override
  String get add_server_quicksilver_pro_subtitle =>
      'Подключитесь через QuickSilver Pro с помощью действительного API-ключа и держите этот профиль готовым для маршрутизации моделей.';

  @override
  String get add_server_endpoint_subtitle =>
      'Настройте локальную или собственную конечную точку, затем проверьте соединение перед сохранением.';

  @override
  String get server_type_openrouter => 'OpenRouter';

  @override
  String get server_type_requesty => 'Requesty';

  @override
  String get server_type_standard_compute => 'Standard Compute';

  @override
  String get server_type_quicksilver_pro => 'QuickSilver Pro';

  @override
  String get server_type_openrouter_sub => 'ЕДИНОЕ ОБЛАКО';

  @override
  String get server_type_requesty_sub => 'ЕДИНОЕ ОБЛАКО';

  @override
  String get server_type_standard_compute_sub => 'ЕДИНОЕ ОБЛАКО';

  @override
  String get server_type_quicksilver_pro_sub => 'ЕДИНОЕ ОБЛАКО';

  @override
  String get ready_continue => 'ГОТОВЫ ПРОДОЛЖИТЬ';

  @override
  String get waiting_selection => 'ОЖИДАНИЕ ВЫБОРА';

  @override
  String get setup_connection => 'Настройка соединения';

  @override
  String setup_connection_desc(String server) {
    return 'Настройте свой сервер $server, чтобы начать общение.';
  }

  @override
  String get server_name => 'Имя сервера';

  @override
  String get name_required => 'Требуется имя';

  @override
  String get name_max_50 => 'Макс. 50 символов.';

  @override
  String get host_label => 'Хост/IP-адрес';

  @override
  String get host_required => 'Требуется хост';

  @override
  String get port_label => 'Порт';

  @override
  String get port_required => 'Требуется порт';

  @override
  String get port_invalid => 'Должно быть число';

  @override
  String get port_range => 'Введите действительный порт (1-65535).';

  @override
  String get api_key_required => 'API-ключ *';

  @override
  String get api_key_optional => 'Ключ API (необязательно)';

  @override
  String get api_key_required_openrouter =>
      'Ключ API, необходимый для OpenRouter';

  @override
  String get api_key_required_requesty => 'Ключ API, необходимый для Requesty';

  @override
  String get api_key_required_standard_compute =>
      'Ключ API, необходимый для Standard Compute';

  @override
  String get api_key_required_quicksilver_pro =>
      'Ключ API, необходимый для QuickSilver Pro';

  @override
  String get api_key_format => 'Ключи API OpenRouter начинаются с sk-';

  @override
  String get my_server_hint => 'Мой сервер';

  @override
  String get name_length_validation =>
      'Имя должно содержать не более 50 символов.';

  @override
  String get host_valid => 'Введите действительное имя хоста или IP-адрес.';

  @override
  String get api_key_hint_openrouter => 'ск-...';

  @override
  String get api_key_hint_requesty => 'rqsty-...';

  @override
  String get api_key_hint_standard_compute => 'sk_live_...';

  @override
  String get api_key_hint_quicksilver_pro => 'sk-...';

  @override
  String get api_key_hint_generic => 'Для аутентифицированных серверов';

  @override
  String get update_server => 'Обновление сервера';

  @override
  String get save_server => 'Сохранить сервер';

  @override
  String get server_updated => 'Сервер обновлен';

  @override
  String get server_added => 'Сервер добавлен';

  @override
  String get download_model_title => 'Скачать модель';

  @override
  String get download_model_desc =>
      'Выберите модель для загрузки.\nОн будет работать локально на вашем устройстве.';

  @override
  String get no_model_downloaded_title => 'Модель не загружена';

  @override
  String get no_model_downloaded_desc =>
      'Чтобы использовать ИИ на устройстве, загрузите или выберите хотя бы одну модель. Вы можете выбрать модель сейчас или пропустить этот шаг и загрузить её позже в настройках.';

  @override
  String get choose_a_model => 'Выбрать модель';

  @override
  String get skip_for_now => 'Пока пропустить';

  @override
  String get download_in_progress_title => 'Идёт загрузка';

  @override
  String get download_in_progress_desc =>
      'Сейчас загружается модель. Дождитесь завершения загрузки или продолжите работу в фоновом режиме.';

  @override
  String get wait_for_download => 'Подождать';

  @override
  String get continue_anyway => 'Всё равно продолжить';

  @override
  String get download_model_required_hint =>
      'Для чата на устройстве нужно загрузить хотя бы одну модель.';

  @override
  String get on_device_android_only =>
      'Вывод на устройстве в настоящее время доступен только на Android.';

  @override
  String get total_ram => 'Общий объем оперативной памяти';

  @override
  String get available => 'Доступный';

  @override
  String ram_min_required(String fileSize) {
    return '$fileSize ГБ ОЗУ мин.';
  }

  @override
  String download_progress(String percent, String speed) {
    return '$percent% • $speed';
  }

  @override
  String eta_label(String eta) {
    return 'Оставшееся время: $eta';
  }

  @override
  String paused_progress(String percent) {
    return 'Приостановлено – $percent %';
  }

  @override
  String ram_warning_body_download(String ram, String totalMemory) {
    return 'Для этой модели требуется не менее $ram ГБ ОЗУ, но на вашем устройстве имеется $totalMemory. Оно может работать неправильно или привести к сбою приложения.';
  }

  @override
  String ram_warning_body_load(String availableRAM, String ram) {
    return 'На вашем устройстве доступно ОЗУ $availableRAM, но для этой модели рекомендуется не менее $ram ГБ. Загрузка может привести к сбою или вызвать нестабильность.';
  }

  @override
  String get choose_theme => 'Выбрать тему';

  @override
  String get choose_theme_desc =>
      'Персонализируйте внешний вид приложения. Вы всегда можете изменить это позже в настройках.';

  @override
  String get theme_card_system => 'Система';

  @override
  String get theme_card_system_sub =>
      'Соответствует настройкам вашего устройства';

  @override
  String get theme_card_light => 'Свет';

  @override
  String get theme_card_light_sub => 'Чистый и светлый';

  @override
  String get theme_card_dark => 'Темный';

  @override
  String get theme_card_dark_sub => 'Легко для глаз';

  @override
  String get theme_card_claude => 'Клод';

  @override
  String get theme_card_claude_sub => 'Теплая тема персикового оттенка.';

  @override
  String get stay_updated => 'Оставайтесь в курсе';

  @override
  String get stay_updated_desc =>
      'Получайте уведомления, когда ваши модели ИИ завершают загрузку или завершаются длительные задачи.';

  @override
  String get notification_benefit_downloads => 'Ход загрузки модели';

  @override
  String get notification_benefit_completions => 'Завершения генерации';

  @override
  String get notification_benefit_background => 'Статус фоновых задач';

  @override
  String get allow_notifications => 'Разрешить уведомления';

  @override
  String get servers_title => 'Серверы';

  @override
  String get no_servers_yet => 'Серверов пока нет';

  @override
  String get no_servers_desc =>
      'Добавьте свой первый сервер, чтобы начать общаться с моделями ИИ.';

  @override
  String get add_server => 'Добавить сервер';

  @override
  String switched_to_server(String name) {
    return 'Переключено на $name';
  }

  @override
  String get edit_server => 'Редактировать сервер';

  @override
  String get add_server_title => 'Добавить сервер';

  @override
  String get server_type_label => 'Тип сервера';

  @override
  String get server_icon_label => 'Значок сервера';

  @override
  String get default_icon => 'Значок по умолчанию';

  @override
  String get server_type_lm_studio_display => 'ЛМ Студия';

  @override
  String get server_type_openai_display => 'Совместимость с OpenAI';

  @override
  String get server_type_ollama_display => 'Оллама';

  @override
  String get server_type_openrouter_display => 'OpenRouter';

  @override
  String get server_type_requesty_display => 'Requesty';

  @override
  String get server_type_standard_compute_display => 'Standard Compute';

  @override
  String get server_type_quicksilver_pro_display => 'QuickSilver Pro';

  @override
  String get server_type_on_device_display => 'На устройстве';

  @override
  String get server_address_openrouter => 'openrouter.ai';

  @override
  String get server_address_requesty => 'router.requesty.ai';

  @override
  String get server_address_standard_compute => 'api.stdcmpt.com';

  @override
  String get server_address_quicksilver_pro => 'api.quicksilverpro.io';

  @override
  String get server_address_on_device => 'Локальный вывод';

  @override
  String server_address_format(String host, String port) {
    return '$host:$port';
  }

  @override
  String get default_badge => 'По умолчанию';

  @override
  String get set_as_default => 'Установить по умолчанию';

  @override
  String get select_icon => 'Выберите значок';

  @override
  String get select_icon_desc => 'Выберите значок для своего сервера';

  @override
  String get search_icons_hint => 'Иконки поиска...';

  @override
  String get server_icon_stack => 'Серверный стек';

  @override
  String get server_icon_stack2 => 'Серверный стек 02';

  @override
  String get server_icon_stack3 => 'Серверный стек 03';

  @override
  String get server_icon_cloud => 'Облако';

  @override
  String get server_icon_cloud_server => 'Облачный сервер';

  @override
  String get server_icon_mcp => 'MCP-сервер';

  @override
  String get server_icon_database => 'База данных';

  @override
  String get server_icon_database1 => 'База данных 01';

  @override
  String get server_icon_database2 => 'База данных 02';

  @override
  String get server_icon_cpu => 'Процессор';

  @override
  String get server_icon_chip => 'Чип';

  @override
  String get server_icon_chip2 => 'Чип 02';

  @override
  String get server_icon_computer => 'Компьютер';

  @override
  String get server_icon_laptop => 'Ноутбук';

  @override
  String get server_icon_terminal => 'Компьютерный терминал';

  @override
  String get server_icon_code => 'Код';

  @override
  String get server_icon_ai_brain => 'ИИ Мозг';

  @override
  String get server_icon_ai_brain2 => 'ИИ Мозг 02';

  @override
  String get server_icon_ai_cloud => 'Облако ИИ';

  @override
  String get server_icon_ai_network => 'Сеть искусственного интеллекта';

  @override
  String get server_icon_ai_chat => 'AI-чат';

  @override
  String get server_icon_cellular => 'Сотовая сеть';

  @override
  String get server_icon_plug1 => 'Вилка 01';

  @override
  String get server_icon_plug2 => 'Вилка 02';

  @override
  String get server_icon_bot => 'Бот';

  @override
  String get server_icon_bot2 => 'Бот 02';

  @override
  String get server_icon_robotic => 'Роботизированный';

  @override
  String get server_icon_rocket => 'Ракета';

  @override
  String get server_icon_star => 'Звезда';

  @override
  String get server_icon_settings1 => 'Настройки 01';

  @override
  String get server_icon_settings2 => 'Настройки 02';

  @override
  String get server_icon_home1 => 'Дом 01';

  @override
  String get server_icon_home2 => 'Дом 02';

  @override
  String get server_icon_folder1 => 'Папка 01';

  @override
  String get server_icon_folder2 => 'Папка 02';

  @override
  String get server_icon_file1 => 'Файл 01';

  @override
  String get server_icon_lock => 'Замок';

  @override
  String get server_icon_key => 'Ключ 01';

  @override
  String get server_icon_link => 'Ссылка 01';

  @override
  String get server_icon_globe => 'Глобус';

  @override
  String get server_icon_api => 'API';

  @override
  String get server_icon_arrow_right => 'Стрелка вправо 01';

  @override
  String get server_icon_check => 'Проверить круг';

  @override
  String get server_icon_alert => 'Круг оповещения';

  @override
  String get server_icon_info => 'Информационный круг';

  @override
  String get server_icon_zap => 'Зап';

  @override
  String get server_icon_cloud_upload => 'Загрузка в облако';

  @override
  String get server_icon_cloud_download => 'Облачная загрузка';

  @override
  String get server_icon_refresh => 'Обновить';

  @override
  String get server_icon_hard_drive => 'Жесткий диск';

  @override
  String get server_icon_drive => 'Водить машину';

  @override
  String get personas_title => 'Персоны';

  @override
  String get persona_category_general => 'Общий';

  @override
  String get persona_category_coding => 'Кодирование';

  @override
  String get persona_category_education => 'Образование';

  @override
  String get persona_category_creative => 'Креатив';

  @override
  String get persona_builtin_section => 'ВСТРОЕННЫЙ';

  @override
  String get persona_my_section => 'МОИ ПЕРСОНАЛЫ';

  @override
  String get clone_edit => 'Клонировать и редактировать';

  @override
  String get builtin_badge => 'Встроенный';

  @override
  String get no_personas_found => 'Персоны не найдены';

  @override
  String get no_personas_desc =>
      'Создайте свою первую личность, чтобы настроить поведение ИИ.';

  @override
  String get edit_persona => 'Изменить личность';

  @override
  String get create_persona => 'Создать Персону';

  @override
  String get create_persona_button => 'Создавать';

  @override
  String get emoji_label => 'Эмодзи';

  @override
  String get name_label => 'Имя';

  @override
  String get my_persona_hint => 'Моя Персона';

  @override
  String get category_label => 'Категория';

  @override
  String get description_optional => 'Описание (необязательно)';

  @override
  String get description_hint => 'Что делает эта личность...';

  @override
  String get system_prompt => 'Системная подсказка';

  @override
  String character_count_max(int currentLen) {
    return '$currentLen/4000';
  }

  @override
  String get no_prompt_placeholder => 'Пока нет подсказки...';

  @override
  String get prompt_hint => 'Вы полезный помощник...';

  @override
  String get prompt_required => 'Требуется системное приглашение';

  @override
  String get prompt_max_chars => 'Макс. 4000 символов.';

  @override
  String prompt_length_warning(int count) {
    return 'Длинные промпты ($count симв.) занимают больше контекстного окна модели и могут замедлять ответы или вызывать ошибки на небольших моделях.';
  }

  @override
  String get advanced_settings => 'Расширенные настройки';

  @override
  String get temperature_label => 'Температура (0,0-2,0)';

  @override
  String get top_p_label => 'Топ П (0,0-1,0)';

  @override
  String get temp_hint => '0,7';

  @override
  String get top_p_hint => '0,9';

  @override
  String get range_0_2 => '0,0-2,0';

  @override
  String get range_0_1 => '0,0-1,0';

  @override
  String get persona_updated => 'Персона обновлена';

  @override
  String get persona_created => 'Персона создана';

  @override
  String get tts_models_title => 'Модели преобразования текста в речь';

  @override
  String get always_available => 'Всегда доступен';

  @override
  String get tts_system_desc =>
      'Использует встроенный в ваше устройство механизм преобразования текста в речь.\nНикаких загрузок не требуется. Выбор голоса использует системные настройки вашего устройства.';

  @override
  String get downloading_status => 'Загрузка...';

  @override
  String tts_kitten_desc(String size) {
    return 'Молниеносный нейронный TTS с 8 выразительными голосами.\nТребуется загрузка $size.';
  }

  @override
  String tts_piper_desc(String size) {
    return 'Быстрые офлайн-голоса Пайпер с двумя выразительными голосами.\nТребуется загрузка $size на голос.';
  }

  @override
  String tts_kokoro_desc(String size) {
    return 'Most natural offline voices with 11 English voices.\nRequires $size download.';
  }

  @override
  String engine_spec(String sizeMb, String ramMb, int voiceCount) {
    return '$sizeMb МБ · $ramMb МБ ОЗУ · $voiceCount голосов';
  }

  @override
  String get on_device_models_title => 'Модели на устройстве';

  @override
  String get settings_huggingface_token =>
      'Жетон «Обнимающее лицо» (необязательно)';

  @override
  String get settings_huggingface_token_desc =>
      'Требуется только для закрытых моделей (например, Gemma). Получите токен на сайтеhuggingface.co/settings/tokens.';

  @override
  String get settings_huggingface_token_set => 'Токен сохранен.';

  @override
  String get settings_huggingface_token_cleared => 'Токен очищен';

  @override
  String get model_requires_huggingface_token =>
      'Требуется жетон «Обнимающее лицо».';

  @override
  String get model_missing_huggingface_token =>
      'Данная модель изготовлена ​​на Hugging Face. Добавьте токен в «Настройки» → «Вывод на устройстве», чтобы загрузить его.';

  @override
  String get set_huggingface_token => 'Установить токен';

  @override
  String get clear_huggingface_token => 'Прозрачный';

  @override
  String get edit_huggingface_token_dialog_title =>
      'Токен доступа «Обнимающее лицо»';

  @override
  String get huggingface_token_dialog_hint => 'хф_…';

  @override
  String get server_type_ollama_desc =>
      'Локальный ИИ-движок. Ключ API не требуется.';

  @override
  String get server_type_on_device_desc =>
      'Работает на вашем телефоне. Некоторым моделям нужен жетон «Обнимающее лицо».';

  @override
  String get server_type_lm_studio_desc =>
      'Локальный API-сервер. Ключ API не требуется.';

  @override
  String get available_models => 'Доступные модели';

  @override
  String get device_memory => 'Память устройства';

  @override
  String get ram_usage => 'Использование оперативной памяти';

  @override
  String get memory_healthy => 'Здоровый';

  @override
  String get memory_critical => 'Критический';

  @override
  String get memory_low => 'Низкий';

  @override
  String ram_used(String percent) {
    return '$percent % использовано';
  }

  @override
  String get available_ram => 'Доступная оперативная память';

  @override
  String get total_capacity => 'Общая емкость';

  @override
  String get loaded_status => 'Загружено';

  @override
  String get inference_backend => 'Серверная часть вывода';

  @override
  String get backend_ios_notice => 'В iOS доступен только серверный процессор.';

  @override
  String get backend_cpu_desc =>
      'Работает на всех устройствах. Наиболее совместим.';

  @override
  String get backend_gpu_desc =>
      'Ускорение OpenCL. Быстрее на поддерживаемых устройствах.';

  @override
  String get backend_npu_desc =>
      'Поставщик НПУ (Qualcomm/MediaTek). Самый быстрый вывод.';

  @override
  String get select_model_title => 'Выберите модель';

  @override
  String get refresh_models => 'Обновить модели';

  @override
  String get search_models_hint => 'Поиск моделей...';

  @override
  String get no_server_connected => 'Сервер не подключен';

  @override
  String get add_server_first =>
      'Сначала добавьте сервер, чтобы увидеть доступные модели.';

  @override
  String get failed_load_models => 'Не удалось загрузить модели.';

  @override
  String get no_models_available => 'Нет доступных моделей';

  @override
  String no_models_match(String searchQuery) {
    return 'Нет моделей, соответствующих запросу \"$searchQuery\".';
  }

  @override
  String model_load_failed(String error) {
    return 'Не удалось загрузить модель: $error';
  }

  @override
  String model_unloaded_ollama(String name) {
    return 'Выгрузка запрошена для $name. Если Оллама доступен, модель выпускается немедленно.';
  }

  @override
  String model_unloaded_success(String name) {
    return '$name успешно выгружено';
  }

  @override
  String model_unload_failed(String error) {
    return 'Не удалось выгрузить модель: $error';
  }

  @override
  String get unload_from_server => 'Выгрузить с сервера';

  @override
  String context_chip(String ctx) {
    return '$ctx ctx';
  }

  @override
  String get unload_all_models => 'Выгрузить все модели';

  @override
  String loaded_models_count(int count) {
    return 'Загружено моделей: $count';
  }

  @override
  String get all_models_unloaded => 'Все модели выгружены';

  @override
  String get branch_chat => 'Создать ветку чата';

  @override
  String get branch_chat_desc => 'Создать новый чат на основе этого сообщения';

  @override
  String get edit_assistant_message_desc =>
      'Редактировать текст сообщения ассистента';

  @override
  String switch_to_model(String modelName, Object model) {
    return 'Переключить на модель $model';
  }

  @override
  String download_notification_title(String modelName) {
    return 'Загрузка $modelName...';
  }

  @override
  String get download_complete_notification => 'Загрузка завершена!';

  @override
  String download_complete_body(String modelName) {
    return 'Модель $modelName успешно загружена.';
  }

  @override
  String download_failed_notification(String error) {
    return 'Загрузка не удалась: $error';
  }

  @override
  String download_failed_body(String modelName) {
    return 'Не удалось загрузить $modelName.';
  }

  @override
  String get engine_name_system => 'Система ТТС';

  @override
  String get engine_tagline_system => 'Встроенный движок устройства';

  @override
  String get engine_name_kitten => 'Котенок ТТС';

  @override
  String get engine_tagline_kitten => 'Высокоскоростная нейронная TTS';

  @override
  String get engine_name_sherpa => 'Шерпа ОННКС ВИТС';

  @override
  String get engine_tagline_sherpa => 'Оффлайн голоса Пайпер';

  @override
  String get voice_jasper => 'Джаспер';

  @override
  String get voice_bella => 'Белла';

  @override
  String get voice_bruno => 'Бруно';

  @override
  String get voice_luna => 'Луна';

  @override
  String get voice_hugo => 'Хьюго';

  @override
  String get voice_rosie => 'Рози';

  @override
  String get voice_leo => 'Лео';

  @override
  String get voice_kiki => 'Кики';

  @override
  String get voice_lessac => 'Лессак (США)';

  @override
  String get voice_ryan => 'Райан (США)';

  @override
  String get model_qwen_3 => 'Квен 3 0.6Б';

  @override
  String get model_qwen_3_desc =>
      'Самая маленькая модель чата общего назначения. Быстрые ответы, низкое использование памяти.';

  @override
  String get model_license_apache => 'Апач-2.0';

  @override
  String get model_qwen_25 => 'Квен 2.5 1.5B Инструктировать';

  @override
  String get model_qwen_25_desc =>
      'Сбалансированное качество и размер. Подходит для общего разговора.';

  @override
  String get model_deepseek => 'DeepSeek R1 Дистилл Qwen 1.5B';

  @override
  String get model_deepseek_desc =>
      'Модель рассуждения и цепочки мыслей. Лучше всего подходит для логических задач.';

  @override
  String get model_license_mit => 'Массачусетский технологический институт';

  @override
  String get model_gemma => 'Джемма 4 E2B Инструктирует';

  @override
  String get model_gemma_desc =>
      'Флагманская модель Google. Высочайшее качество, требует больше оперативной памяти.';

  @override
  String export_header(String date) {
    return '*Экспортировано из LocalMind — $date*';
  }

  @override
  String get export_role_user => '## 👤 Пользователь';

  @override
  String get export_role_assistant => '## 🤖 Помощник';

  @override
  String get export_role_system => '## ⚙️ Система';

  @override
  String get export_role_tool => '## 🔧 Инструмент';

  @override
  String get export_text_user => '[ПОЛЬЗОВАТЕЛЬ]';

  @override
  String get export_text_assistant => '[ПОМОЩНИК]';

  @override
  String get export_text_system => '[СИСТЕМА]';

  @override
  String get export_text_tool => '[ИНСТРУМЕНТ]';

  @override
  String get export_label_user => 'ПОЛЬЗОВАТЕЛЬ';

  @override
  String get export_label_assistant => 'ПОМОЩНИК';

  @override
  String get export_label_system => 'СИСТЕМА';

  @override
  String get export_label_tool => 'ИНСТРУМЕНТ';

  @override
  String get select_model_hint => 'Выберите модель, чтобы начать общение';

  @override
  String get test_notification_title => 'Уведомление о тестировании';

  @override
  String get test_notification_body =>
      'Это тестовое уведомление о ходе загрузки модели.';

  @override
  String get tts_supports_background =>
      'Поддерживает фоновое воспроизведение как собственный звук';

  @override
  String get tts_other_services_background_note =>
      'Примечание. Другие службы TTS поддерживают фоновое воспроизведение как собственный звук.';

  @override
  String get gguf_imported_models_title => 'Импортированные модели GGUF';

  @override
  String get gguf_imported_models_empty_subtitle =>
      'Импортируйте GGUF со своего устройства или добавьте его из Hugging Face. Импортированные модели запускаются локально с помощью llama.cpp.';

  @override
  String get gguf_imported_models_ready =>
      'импортированные модели готовы для локального вывода.';

  @override
  String get gguf_curated_models_subtitle =>
      'Рекомендуемые модели на устройстве, которые вы можете загружать и управлять ими внутри LocalMind.';

  @override
  String get gguf_only_supported =>
      'Для этого импорта поддерживаются только модели GGUF.';

  @override
  String get gguf_imported_from_local_file =>
      'импортировано из локального файла.';

  @override
  String get gguf_import_failed => 'Не удалось импортировать модель GGUF.';

  @override
  String get gguf_imported_from_huggingface => 'импортировано из Hugging Face.';

  @override
  String get gguf_import_canceled => 'Импорт GGUF отменен.';

  @override
  String get gguf_enter_huggingface_url =>
      'Введите URL-адрес GGUF «Обнимающее лицо».';

  @override
  String get gguf_only_official_huggingface_urls =>
      'Поддерживаются только официальные URL-адреса Hugging Face GGUF.';

  @override
  String get gguf_use_https_url =>
      'Используйте URL-адрес обнимающего лица HTTPS для импорта GGUF.';

  @override
  String get gguf_url_must_point_to_file =>
      'URL-адрес «Обнимающего лица» должен указывать непосредственно на файл .gguf.';

  @override
  String get gguf_unable_to_detect_file_name =>
      'Невозможно определить имя файла GGUF.';

  @override
  String get gguf_download_empty =>
      'Загруженный файл GGUF был пуст или отсутствовал.';

  @override
  String get gguf_selected_file_missing =>
      'Выбранный файл модели не существует.';

  @override
  String get gguf_import_action => 'Импортировать GGUF';

  @override
  String get gguf_overview_title => 'Add/import your models';

  @override
  String get gguf_overview_subtitle =>
      'Import a GGUF or LiteRT model from local storage, from a URL, or search Hugging Face. Imported models stay on this device.';

  @override
  String get gguf_imported_count_label => 'импортированный';

  @override
  String get gguf_local_files_label => 'локальные файлы';

  @override
  String get gguf_huggingface_label => 'Обнимающее лицо';

  @override
  String get gguf_import_local_title => 'Импортировать локальный GGUF';

  @override
  String get gguf_import_local_subtitle =>
      'Скопируйте файл .gguf с этого устройства.';

  @override
  String get gguf_import_huggingface_title => 'Импорт из «Обнимающего лица»';

  @override
  String get gguf_import_huggingface_subtitle =>
      'Вставьте URL-адрес GGUF или путь к репозиторию.';

  @override
  String get gguf_no_imported_title => 'Импортированных моделей GGUF пока нет.';

  @override
  String get gguf_no_imported_subtitle =>
      'Вы можете перенести свой собственный файл GGUF из хранилища устройства или вставить URL-адрес Hugging Face или путь к репозиторию, указывающий на файл .gguf.';

  @override
  String get gguf_import_huggingface_dialog_title =>
      'Импортировать GGUF из Hugging Face';

  @override
  String get gguf_import_huggingface_dialog_subtitle =>
      'Вставьте прямой URL-адрес GGUF или путь репозитория Hugging Face, например `owner/repo/blob/main/model.gguf`. Ссылки на большие двоичные объекты преобразуются автоматически.';

  @override
  String get gguf_url_or_repo_path => 'URL-адрес GGUF или путь к репозиторию';

  @override
  String get paste => 'Вставить';

  @override
  String get gguf_browse => 'Просмотр GGUF';

  @override
  String get gguf_huggingface_token_ready => 'Жетон «Обнимающее лицо» готов.';

  @override
  String get gguf_huggingface_token_optional =>
      'Токен необязателен, но рекомендуется';

  @override
  String get gguf_huggingface_token_ready_desc =>
      'Ваш сохраненный токен будет автоматически использоваться для закрытых или частных репозиториев.';

  @override
  String get gguf_huggingface_token_optional_desc =>
      'Требуется жетон «Обнимающее лицо». Добавьте его в настройках, если этот GGUF является закрытым или частным.';

  @override
  String get gguf_downloading => 'Загрузка GGUF';

  @override
  String get gguf_preparing => 'Подготовка';

  @override
  String get gguf_preparing_download => 'Подготовка загрузки...';

  @override
  String get gguf_cancel_import => 'Отменить импорт';

  @override
  String get clipboard_empty => 'Буфер обмена пуст.';

  @override
  String get could_not_open_huggingface =>
      'Не удалось открыть «Обнимающее лицо».';

  @override
  String get gguf_paste_url_error =>
      'Вставьте URL-адрес GGUF Hugging Face или путь к репозиторию.';

  @override
  String get gguf_blob_link => 'Ссылка на BLOB-объект';

  @override
  String get gguf_repository_label => 'Репозиторий';

  @override
  String get gguf_detected_path_label => 'Обнаруженный путь';

  @override
  String get gguf_imported_section_label => 'Импортированный GGUF';

  @override
  String get gguf_already_available => 'Уже доступно на этом устройстве';

  @override
  String get gguf_curated_models_short => 'Кураторские модели на устройстве';

  @override
  String get gguf_vision_projector => 'Проектор для обработки изображений';

  @override
  String get gguf_attach_projector =>
      'Добавить проектор для обработки изображений';

  @override
  String get gguf_change_projector =>
      'Изменить проектор для обработки изображений';

  @override
  String get gguf_remove_projector => 'Удалить проектор';

  @override
  String get gguf_projector_attached =>
      'Проектор для обработки изображений успешно добавлен';

  @override
  String get gguf_projector_removed =>
      'Проектор для обработки изображений удалён';

  @override
  String gguf_projector_auto_detected(String name) {
    return 'Автоматически обнаружен и подключён проектор для обработки изображений: $name';
  }

  @override
  String get gguf_is_projector_file =>
      'Выбранный файл — проектор для обработки изображений (mmproj), а не самостоятельная модель.';

  @override
  String get gguf_projector_url_label =>
      'URL проектора для обработки изображений (необязательный mmproj)';

  @override
  String get gguf_projector_url_hint =>
      'https://huggingface.co/.../mmproj-...gguf';

  @override
  String get gguf_vision_not_supported_error =>
      'Активная модель не поддерживает вложения изображений. Добавьте проектор для обработки изображений (mmproj) или выберите модель с поддержкой изображений.';

  @override
  String get execute_tool_title => 'Выполнить инструмент';

  @override
  String get execute_tool_request_desc =>
      'Модель запрашивает выполнение следующего инструмента:';

  @override
  String get reject => 'Отклонять';

  @override
  String get approve => 'Утвердить';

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
      'Прежде чем заполнять данные подключения, выберите провайдера.';

  @override
  String get server_identity_title => 'Личность';

  @override
  String get server_identity_desc =>
      'Назовите этот сервер и выберите, как он будет отображаться в списке.';

  @override
  String get server_connection_title => 'Связь';

  @override
  String get server_connection_desc =>
      'Используйте адрес и порт, предоставленные вашим сервером.';

  @override
  String get server_authentication_title => 'Аутентификация';

  @override
  String get server_authentication_required_desc =>
      'OpenRouter требует ключ API перед тестированием.';

  @override
  String get server_authentication_required_desc_requesty =>
      'Requesty требует ключ API перед тестированием.';

  @override
  String get server_authentication_required_desc_standard_compute =>
      'Standard Compute требует ключ API перед тестированием.';

  @override
  String get server_authentication_required_desc_quicksilver_pro =>
      'QuickSilver Pro требует ключ API перед тестированием.';

  @override
  String get server_authentication_optional_desc =>
      'Оставьте ключ API пустым, если этот сервер не требует его.';

  @override
  String get mcp_tools_title => 'Инструменты MCP';

  @override
  String get available_tools => 'Доступные инструменты';

  @override
  String get unable_load_tools => 'Невозможно загрузить инструменты';

  @override
  String get no_tools_registered => 'Инструменты не зарегистрированы';

  @override
  String get no_tools_registered_desc =>
      'Включите пример сервера MCP или добавьте интеграцию MCP из настроек чата.';

  @override
  String get example_mcp_server_title => 'Пример MCP-сервера';

  @override
  String get example_mcp_server_desc =>
      'Регистрирует example.echo и example.word_count через того же поставщика инструментов MCP, который используется внешними серверами.';

  @override
  String get disable_example_server => 'Отключить пример сервера';

  @override
  String get enable_example_server => 'Включить пример сервера';

  @override
  String get built_in_label => 'Встроенный';

  @override
  String get highlights_label => 'Основные моменты';

  @override
  String get built_with_label => 'Построен с';

  @override
  String get local_label => 'Местный';

  @override
  String get gguf_format_label => 'ГГУФ';

  @override
  String get tool_status_requested => 'Запрошено';

  @override
  String get tool_status_approved => 'Одобренный';

  @override
  String get tool_status_rejected => 'Отклоненный';

  @override
  String get tool_status_running => 'Бег';

  @override
  String get tool_status_done => 'Сделанный';

  @override
  String get tool_status_failed => 'Неуспешный';

  @override
  String get model_favorite_toggle => 'Добавить в избранное';

  @override
  String get model_set_default => 'Сделать модель по умолчанию';

  @override
  String get model_clear_default => 'Убрать из моделей по умолчанию';

  @override
  String get model_default_badge => 'По умолчанию';

  @override
  String get model_note_label => 'Заметка';

  @override
  String get model_note_hint => 'Добавить личную заметку для этой модели...';

  @override
  String get model_update_available => 'Update available';

  @override
  String get model_update_button => 'Update';

  @override
  String get unload_models_before_load => 'Выгружать модели перед загрузкой';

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
      'Режим инкогнито клавиатуры во временном чате';

  @override
  String get temp_chat_keyboard_incognito_desc =>
      'Запрашивать у клавиатуры системы не сохранять историю ввода во временных чатах';

  @override
  String get resume_last_chat => 'Возобновить последний чат';

  @override
  String get resume_last_chat_desc =>
      'Автоматически открывать последний активный чат при запуске';

  @override
  String get export_all_data => 'Экспортировать все данные';

  @override
  String get import_all_data => 'Импортировать все данные';

  @override
  String get export_data_success => 'Данные успешно экспортированы';

  @override
  String get import_data_success => 'Данные успешно импортированы';

  @override
  String import_data_failed(String error) {
    return 'Не удалось импортировать данные';
  }

  @override
  String get import_data_confirm =>
      'Это заменит все ваши текущие данные импортированными. Продолжить?';

  @override
  String get import_settings_confirm =>
      'Это заменит ваши текущие настройки импортированными. Продолжить?';

  @override
  String get export_conversations => 'Экспорт чатов';

  @override
  String get import_conversations => 'Импорт чатов';

  @override
  String get export_personas => 'Экспорт персонажей';

  @override
  String get import_personas => 'Импорт персонажей';

  @override
  String get export_settings => 'Экспорт настроек';

  @override
  String get import_settings => 'Импорт настроек';

  @override
  String get export_all_zip => 'Экспортировать все (ZIP)';

  @override
  String get import_all_zip => 'Импортировать все (ZIP)';

  @override
  String get duplicate_chat => 'Дублировать чат';

  @override
  String get duplicate_chat_success => 'Чат успешно продублирован';

  @override
  String get move_to_folder => 'Переместить в папку';

  @override
  String get remove_from_folder => 'Удалить из папки';

  @override
  String get create_folder => 'Создать папку';

  @override
  String get new_folder => 'Новая папка';

  @override
  String get folder_name_hint => 'Введите имя папки...';

  @override
  String get all_chats => 'Все чаты';

  @override
  String get unfiled_chats => 'Чаты без папки';

  @override
  String get create => 'Создать';

  @override
  String get server_path_prefix_label => 'Префикс пути сервера';

  @override
  String get server_path_prefix_hint =>
      'Необязательный префикс для путей API сервера (например, /v1)';

  @override
  String get search_message_contents => 'Поиск по тексту сообщений...';

  @override
  String get message_search_results => 'Результаты поиска сообщений';

  @override
  String get saved_messages_title => 'Сохраненные сообщения';

  @override
  String get nav_saved_messages => 'Сохраненные сообщения';

  @override
  String get saved_messages_empty => 'Нет сохраненных сообщений';

  @override
  String get save_message => 'Сохранить сообщение';

  @override
  String get message_saved => 'Сообщение сохранено';

  @override
  String token_count(int count) {
    return 'Токенов: $count';
  }

  @override
  String estimated_token_count(int count) {
    return 'Оценка токенов: $count';
  }

  @override
  String get test_tts_section_title => 'Проверка озвучки текста';

  @override
  String get test_tts_hint => 'Введите текст для проверки голоса...';

  @override
  String get test_speak_button => 'Озвучить';

  @override
  String get scroll_to_bottom => 'Прокрутить вниз';

  @override
  String get generate_ai_response => 'Сгенерировать ответ ИИ';

  @override
  String get no_response => 'Нет ответа';

  @override
  String get export => 'Экспорт';

  @override
  String get import => 'Импорт';

  @override
  String get conversations_label => 'Чаты';

  @override
  String get personas_label => 'Персонажи';

  @override
  String get settings_label => 'Настройки';

  @override
  String get export_conversation => 'Экспортировать чат';

  @override
  String get tts_process_markdown => 'Обрабатывать Markdown';

  @override
  String get tts_process_markdown_desc =>
      'Удалять форматирование вроде **жирного** перед озвучкой';

  @override
  String get tts_skip_seconds => 'Секунды перемотки';

  @override
  String get tts_skip_seconds_desc =>
      'Время для перемотки вперед/назад в аудиоплеере';

  @override
  String tts_skip_seconds_value(int seconds) {
    return '$secondsс';
  }

  @override
  String get preview_system_prompts => 'Предпросмотр системных промптов';

  @override
  String get welcome_message_1 => 'Привет! Я твой локальный ИИ-ассистент.';

  @override
  String get welcome_message_2 => 'Спрашивай о чем угодно — я готов к работе.';

  @override
  String get welcome_message_3 =>
      'Твои данные обрабатываются локально и никогда не покидают устройство.';

  @override
  String get welcome_message_4 =>
      'Для начала выбери модель на верхней панели или добавь новую в разделе управления моделями.';

  @override
  String get temporary_chat => 'Временный чат';

  @override
  String get temporary_chat_desc =>
      'Сообщения из этого чата не будут сохранены в истории';

  @override
  String get temporary_chat_banner =>
      'Активен временный чат — история не сохраняется';

  @override
  String get temporary_chat_save_warning_title => 'Сохранить временный чат?';

  @override
  String get temporary_chat_save_warning_body =>
      'Этот чат не сохранен в истории. Хотите сохранить его сейчас?';

  @override
  String get save_to_history => 'Сохранить в историю';

  @override
  String get share_conversation => 'Поделиться чатом';

  @override
  String get download_tts_audio => 'Скачать аудио';

  @override
  String get tts_download_unavailable => 'Скачивание аудио недоступно';

  @override
  String get tts_download_no_audio =>
      'Нет сгенерированного аудио для скачивания';

  @override
  String get tts_download_success => 'Аудиофайл успешно сохранен';

  @override
  String get return_to_chat => 'Вернуться в чат';

  @override
  String get return_to_temp_chat => 'Вернуться во временный чат';

  @override
  String get insert_saved_message => 'Вставить сохраненное сообщение';

  @override
  String get insert_saved_message_desc =>
      'Добавить фрагмент из сохраненных сообщений в чат';

  @override
  String get model_info => 'Информация о модели';

  @override
  String get model_name => 'Имя модели';

  @override
  String get model_identifier => 'Идентификатор модели';

  @override
  String get model_capabilities => 'Возможности';

  @override
  String get model_api_pricing => 'Цены на API (за 1 млн токенов)';

  @override
  String get not_available => 'Недоступно';

  @override
  String get save_message_folders => 'Сохранить в папки';

  @override
  String get remove_from_saved => 'Удалить из сохраненных';

  @override
  String get message_already_saved => 'Сообщение уже сохранено';

  @override
  String get stream_ttft => 'Время до первого токена';

  @override
  String get stream_tokens_per_sec => 'Токенов в секунду';

  @override
  String get stream_stop_reason => 'Причина остановки';

  @override
  String get stream_input_tokens => 'Входные токены';

  @override
  String get stream_output_tokens => 'Выходные токены';

  @override
  String get stream_generation_time => 'Время генерации';

  @override
  String get stream_cost => 'Cost';

  @override
  String reply_cost_tooltip(String cost) {
    return 'Estimated cost: $cost';
  }

  @override
  String get attach_image => 'Прикрепить изображение';

  @override
  String get attach_text_document => 'Прикрепить текстовый документ';

  @override
  String get attach_shortcut_camera => 'Камера';

  @override
  String get attach_shortcut_images => 'Фото';

  @override
  String get attach_shortcut_documents => 'Файлы';

  @override
  String get attach_shortcut_saved => 'Сохраненные';

  @override
  String get add_attachment => 'Добавить вложение';

  @override
  String get add_to_chat => 'Добавить в чат';

  @override
  String get choose_what_to_attach => 'Что вы хотите добавить?';

  @override
  String get choose_attachment_subtitle =>
      'Выберите источник, чтобы прикрепить к сообщению';

  @override
  String get photo_permission_denied => 'Доступ к фото отклонен';

  @override
  String get select_model_prompt => 'Выбрать модель';

  @override
  String get characters_label => 'Символы';

  @override
  String get exit_temporary_chat_title => 'Выйти из временного чата?';

  @override
  String get exit_temporary_chat_body =>
      'Это навсегда удалит текущий чат. Продолжить?';

  @override
  String get saved_message_temp_snap_unavailable =>
      'Снимки сообщений недоступны во временных чатах';

  @override
  String get filter_title => 'Фильтр чатов';

  @override
  String get filter_pinned => 'Закрепленные';

  @override
  String get filter_archived => 'Архивные';

  @override
  String get filter_temp_chats => 'Временные чаты';

  @override
  String get filter_user_messages => 'Сообщения пользователя';

  @override
  String get filter_assistant_messages => 'Сообщения ассистента';

  @override
  String get archive_chat => 'Архивировать чат';

  @override
  String get unarchive_chat => 'Разархивировать чат';

  @override
  String conversation_message_count(int count) {
    return 'Сообщений: $count';
  }

  @override
  String conversation_character_count(int count) {
    return 'Символов: $count';
  }

  @override
  String get generate_title_with_ai => 'Создать заголовок с помощью ИИ';

  @override
  String get generating_title => 'Создание заголовка...';

  @override
  String get generate_title_failed => 'Не удалось создать заголовок';

  @override
  String get lm_studio_model_browser_title => 'Обзор моделей';

  @override
  String get lm_studio_model_search_hint => 'Поиск моделей...';

  @override
  String get lm_studio_staff_picks => 'Выбор редакции';

  @override
  String get lm_studio_community_models => 'Модели сообщества';

  @override
  String get lm_studio_no_models => 'Модели не найдены';

  @override
  String lm_studio_models_count(int count) {
    return 'Моделей: $count';
  }

  @override
  String get lm_studio_browse_models => 'Найти модели в LM Studio';

  @override
  String get lm_studio_model_search => 'Поиск моделей';

  @override
  String get lm_studio_downloads_title => 'Загрузки';

  @override
  String get lm_studio_choose_quant => 'Выбрать квантование';

  @override
  String get lm_studio_use_default_quant =>
      'Использовать стандартное квантование';

  @override
  String get lm_studio_recommended => 'Рекомендуется';

  @override
  String get lm_studio_clear_downloads => 'Очистить завершенные загрузки';

  @override
  String get lm_studio_no_downloads => 'Нет активных загрузок';

  @override
  String get lm_studio_downloads_disclaimer =>
      'Загрузка моделей производится напрямую с Hugging Face.';

  @override
  String get lm_studio_staff_pick => 'Рекомендуемая модель';

  @override
  String get lm_studio_params => 'Параметры';

  @override
  String get lm_studio_arch => 'Архитектура';

  @override
  String get lm_studio_domain => 'Область применения';

  @override
  String get lm_studio_format => 'Формат';

  @override
  String get lm_studio_vision => 'Зрение';

  @override
  String get lm_studio_tool_use => 'Вызов инструментов';

  @override
  String get lm_studio_reasoning => 'Рассуждение';

  @override
  String get openrouter_pricing_free => 'Бесплатно';

  @override
  String openrouter_pricing_tooltip(String input, String output) {
    return 'Вход $input / Выход $output за 1 млн токенов';
  }

  @override
  String get lm_studio_download_options => 'Параметры загрузки';

  @override
  String get lm_studio_download => 'Скачать';

  @override
  String lm_studio_download_size(String size) {
    return 'Размер файла';
  }

  @override
  String lm_studio_downloading_percent(int percent) {
    return 'Загрузка: $percent%';
  }

  @override
  String get lm_studio_readme_unavailable =>
      'README недоступен для этой модели.';

  @override
  String get lm_studio_full_gpu_offload => 'Возможен полный перенос на GPU';

  @override
  String get lm_studio_partial_gpu_offload =>
      'Возможен частичный перенос на GPU';

  @override
  String get lm_studio_likely_too_large => 'Возможно, слишком велика';

  @override
  String get lm_studio_available_ram_gb => 'Доступная ОЗУ (ГБ, необязательно)';

  @override
  String get lm_studio_available_vram_gb =>
      'Доступная видеопамять (ГБ, необязательно)';

  @override
  String get lm_studio_memory_settings_title => 'Память для рекомендаций';

  @override
  String get lm_studio_memory_settings_desc =>
      'Используется для оценки того, подходят ли модели для вашего устройства.';

  @override
  String get think_button_label => 'Мыслить';

  @override
  String get thinking_mode_title => 'Режим мышления';

  @override
  String get reasoning_effort_low => 'Низкая';

  @override
  String get reasoning_effort_medium => 'Средняя';

  @override
  String get reasoning_effort_high => 'Высокая';

  @override
  String get reasoning_effort_minimal => 'Минимальный';

  @override
  String get reasoning_effort_xhigh => 'Очень высокий';

  @override
  String get reasoning_effort_max => 'Максимальный';

  @override
  String get reasoning_effort_off => 'Выкл';

  @override
  String get could_not_read_file => 'Не удалось прочитать файл';

  @override
  String get server_offline => 'Сервер офлайн';

  @override
  String get could_not_establish_connection =>
      'Не удалось подключиться к серверу. Убедитесь, что сервер запущен, а настройки хоста и порта указаны верно.';

  @override
  String get retry_connection => 'Повторить подключение';

  @override
  String get tokens_label => 'Токены';

  @override
  String get enter_context_length => 'Введите длину контекста...';

  @override
  String get openrouter_disclosure =>
      'Подключая этого поставщика, ваши сообщения чата и вводные данные будут отправлены на их серверы. LocalMind не отслеживает и не хранит ваши разговоры.';

  @override
  String get requesty_disclosure =>
      'Подключая этого поставщика, ваши сообщения чата и вводные данные будут отправлены на их серверы. LocalMind не отслеживает и не хранит ваши разговоры.';

  @override
  String get standard_compute_disclosure =>
      'Подключая этого поставщика, ваши сообщения чата и вводные данные будут отправлены на их серверы. LocalMind не отслеживает и не хранит ваши разговоры.';

  @override
  String get quicksilver_pro_disclosure =>
      'Подключая этого поставщика, ваши сообщения чата и вводные данные будут отправлены на их серверы. LocalMind не отслеживает и не хранит ваши разговоры.';

  @override
  String get welcome_message_cloud =>
      'Ваши сообщения отправляются вашему подключенному поставщику.';

  @override
  String get privacy_policy => 'Политика конфиденциальности';

  @override
  String get cloud_sync => 'Синхронизация S3';

  @override
  String get cloud_sync_description =>
      'Сквозное шифрование и синхронизация с вашим S3-совместимым сервером';

  @override
  String get cloud_sync_endpoint => 'URL-адрес сервера';

  @override
  String get cloud_sync_bucket => 'Бакет';

  @override
  String get cloud_sync_region => 'Регион';

  @override
  String get cloud_sync_prefix => 'Префикс';

  @override
  String get cloud_sync_access_key => 'ID ключа доступа';

  @override
  String get cloud_sync_secret_key => 'Секретный ключ доступа';

  @override
  String get cloud_sync_session_token => 'Токен сеанса (необязательно)';

  @override
  String get cloud_sync_passphrase => 'Пароль шифрования';

  @override
  String get cloud_sync_confirm_passphrase => 'Подтвердите пароль';

  @override
  String get cloud_sync_path_style => 'Использовать адресацию по пути';

  @override
  String get cloud_sync_allow_http => 'Разрешить небезопасный HTTP';

  @override
  String get cloud_sync_http_warning =>
      'HTTP раскрывает сетевые метаданные и учётные данные. Используйте его только для доверенного локального S3-сервера.';

  @override
  String get cloud_sync_test => 'Проверить подключение';

  @override
  String get cloud_sync_enable => 'Включить зашифрованную синхронизацию';

  @override
  String get cloud_sync_now => 'Синхронизировать сейчас';

  @override
  String get cloud_sync_disconnect => 'Отключить это устройство';

  @override
  String get cloud_sync_last_synced => 'Последняя синхронизация';

  @override
  String get cloud_sync_never => 'Никогда';

  @override
  String get cloud_sync_conflicts => 'Сохранённые конфликты';

  @override
  String get cloud_sync_passphrase_mismatch => 'Пароли не совпадают';

  @override
  String get crash_report_title => 'Что-то пошло не так';

  @override
  String get crash_report_stack_trace => 'Трассировка стека';

  @override
  String get crash_report_tap_to_expand => 'Нажмите, чтобы развернуть';

  @override
  String get crash_report_button => 'Сообщить об этом сбое';

  @override
  String get crash_try_again => 'Попробовать снова';

  @override
  String get crash_report_empty_stack => '<пусто>';

  @override
  String get crash_report_disclaimer =>
      'Отчёт откроет GitHub с уже заполненной диагностикой. Контроль остаётся за вами — ничего не отправляется автоматически. Перед отправкой проверьте и удалите конфиденциальные данные.';

  @override
  String get crash_report_copied => 'Скопировано в буфер обмена';

  @override
  String get report_a_problem => 'Сообщить о проблеме';

  @override
  String get rename_folder => 'Переименовать папку';

  @override
  String get delete_folder => 'Удалить папку';

  @override
  String get delete_folder_title => 'Удалить папку?';

  @override
  String delete_folder_body(String name) {
    return 'Удалить папку «$name»? Содержащиеся в ней беседы и сохранённые сообщения будут перенесены в «Без папки». Это действие нельзя отменить.';
  }

  @override
  String get folder_name_required => 'Введите название папки';

  @override
  String get model_required_toast => 'Сначала выберите модель';

  @override
  String get settings_concise_voice_responses =>
      'Краткие ответы в голосовом режиме';

  @override
  String get settings_concise_voice_responses_desc =>
      'Делайте ответы LLM короткими (1 короткий абзац) и задавайте уточняющие вопросы в голосовом режиме.';

  @override
  String get s3_connection_succeeded => 'Подключение к S3 успешно.';

  @override
  String failed_to_open_url(String error) {
    return 'Не удалось открыть URL: $error';
  }

  @override
  String failed_to_copy(String error) {
    return 'Не удалось скопировать: $error';
  }

  @override
  String get file_explorer_not_found =>
      'Проводник не найден. Убедитесь, что на устройстве установлено и включено приложение для работы с файлами.';

  @override
  String export_data_failed(String error) {
    return 'Не удалось экспортировать резервную копию: $error';
  }

  @override
  String file_pick_failed(String error) {
    return 'Не удалось выбрать файл: $error';
  }

  @override
  String image_pick_failed(String error) {
    return 'Не удалось выбрать изображение: $error';
  }

  @override
  String get calendar_access => 'Доступ к календарю';

  @override
  String get calendar_access_desc =>
      'Разрешить ИИ читать календарь и создавать события';

  @override
  String get calendar_permission_denied =>
      'Нет разрешения на доступ к календарю. Разрешите доступ в настройках устройства.';

  @override
  String get location_access => 'Доступ к местоположению';

  @override
  String get location_access_desc =>
      'Разрешить ИИ определять ваше текущее местоположение и название места';

  @override
  String get location_permission_denied =>
      'Нет разрешения на доступ к местоположению. Разрешите доступ в настройках устройства.';

  @override
  String get builtin_ai_not_supported =>
      'Встроенный ИИ не поддерживается на этом устройстве.';

  @override
  String get builtin_ai_unsupported_desc =>
      'Аппаратное обеспечение или ОС вашего устройства не поддерживает системный ИИ на устройстве (например, Gemini Nano или Apple Intelligence). Выберите модель для загрузки.';

  @override
  String get builtin_ai_unsupported_chip => 'Не поддерживается';

  @override
  String get builtin_ai_enable => 'Включить';

  @override
  String get model_reasoning_default => 'По умолчанию для модели';

  @override
  String get model_reasoning_on => 'Вкл.';

  @override
  String get model_reasoning_help =>
      'Применяется к следующему ответу. Выключение отключает рассуждения, если это поддерживается шаблоном чата модели.';

  @override
  String get model_reasoning_save_error =>
      'Не удалось сохранить режим рассуждений. Попробуйте ещё раз.';

  @override
  String get on_device_engine_failed_error =>
      'Локальная модель перестала отвечать — обычно потому, что диалог превысил окно контекста. Модель перезагружается. Попробуйте снова, начните новый чат или увеличьте длину контекста в настройках.';

  @override
  String get stt_error_no_match =>
      'Речь не распознана. Нажмите, чтобы попробовать снова.';

  @override
  String get stt_error_speech_timeout =>
      'Речь не обнаружена. Нажмите, чтобы попробовать снова.';

  @override
  String get stt_error_permission => 'Доступ к микрофону запрещён.';

  @override
  String get stt_error_busy => 'Распознавание речи занято. Попробуйте снова.';

  @override
  String get stt_error_network =>
      'Ошибка сети. Проверьте подключение и попробуйте снова.';

  @override
  String get stt_error_audio => 'Ошибка записи звука. Проверьте микрофон.';

  @override
  String get stt_error_client =>
      'Не удалось запустить службу распознавания речи. Убедитесь, что установлено приложение голосового ввода и оно выбрано распознавателем речи по умолчанию, затем попробуйте снова.';

  @override
  String get stt_error_language =>
      'Распознаватель речи на этом устройстве не поддерживает ваш язык.';

  @override
  String get stt_error_unavailable =>
      'На устройстве не найдена служба распознавания речи. Установите приложение голосового ввода (например, FUTO Voice Input) и выберите его распознавателем речи по умолчанию.';

  @override
  String stt_error_generic(String code) {
    return 'Ошибка распознавания речи: $code';
  }

  @override
  String get send_temperature_to_api => 'Отправлять температуру';

  @override
  String get send_top_p_to_api => 'Отправлять Top P';

  @override
  String get send_sampling_params_desc =>
      'Отключите для провайдеров или моделей, которые не принимают этот параметр (например, некоторых моделей рассуждения). Действует для всех чатов с удалёнными серверами.';

  @override
  String get default_system_prompt => 'Системный промпт по умолчанию';

  @override
  String get default_system_prompt_desc =>
      'Используется в чатах без персоны и без собственного системного промпта.';

  @override
  String get default_system_prompt_hint => 'Ты полезный ассистент…';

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
    return 'Ответ в «$title» ещё генерируется. Отправить здесь можно будет после завершения. Нажмите, чтобы открыть.';
  }

  @override
  String get background_generation_notice_untitled =>
      'Другой чат ещё генерирует ответ. Отправить здесь можно будет после завершения. Нажмите, чтобы открыть.';

  @override
  String background_generation_notice_info(String title) {
    return 'Ответ в «$title» генерируется в фоне. Нажмите, чтобы открыть.';
  }

  @override
  String get background_generation_notice_info_untitled =>
      'Другой чат отвечает в фоне. Нажмите, чтобы открыть.';

  @override
  String background_generation_notice_multiple(int count) {
    return '$count чатов отвечают в фоне.';
  }

  @override
  String get background_generation_chat_untitled => 'Чат без названия';

  @override
  String get model_loaded_status => 'Загружена';

  @override
  String get new_chat_title => 'Спросите что угодно.';

  @override
  String get new_chat_on_device_headline => 'Всё остаётся на этом телефоне.';

  @override
  String get new_chat_on_device_detail =>
      'Ответы создаются прямо здесь — без загрузки, без аккаунта, работает офлайн.';

  @override
  String new_chat_self_hosted_headline(String server) {
    return 'Отвечает $server.';
  }

  @override
  String get new_chat_self_hosted_detail =>
      'Сообщения идут на ваш собственный сервер, а не третьим лицам.';

  @override
  String new_chat_endpoint_detail(String server) {
    return 'Сообщения отправляются на $server — OpenAI-совместимый эндпоинт.';
  }

  @override
  String get new_chat_cloud_headline => 'Ответы из облака.';

  @override
  String new_chat_router_detail(String provider) {
    return 'Сообщения отправляются в $provider и провайдеру модели, к которому он их направляет.';
  }

  @override
  String get new_chat_ollama_cloud_detail =>
      'Сообщения отправляются в облачный сервис Ollama.';

  @override
  String get new_chat_no_server_headline => 'Выберите модель, чтобы начать.';

  @override
  String get new_chat_no_server_detail =>
      'Запустите её на этом телефоне или подключите сервер.';

  @override
  String get new_chat_works_offline => 'Работает офлайн';

  @override
  String get new_chat_no_model => 'Модель не выбрана';

  @override
  String get new_chat_not_connected => 'Нет подключения';

  @override
  String get attach_send_as_assistant => 'Отправить как ассистент';

  @override
  String get attach_send_as_assistant_desc =>
      'Сообщение добавляется как ответ; ничего не генерируется.';

  @override
  String get chat_input_hint_assistant => 'Напишите ответ ассистента';

  @override
  String get settings_section_general => 'Основные';

  @override
  String get settings_section_chat => 'Чат';

  @override
  String get settings_section_voice => 'Голос';

  @override
  String get settings_section_models => 'Модели';

  @override
  String get settings_section_data => 'Конфиденциальность и данные';

  @override
  String get settings_search_hint => 'Поиск по настройкам';

  @override
  String get settings_more_chat_options => 'Другие настройки чата';

  @override
  String get settings_group_replies => 'Ответы';

  @override
  String get settings_group_prompt => 'Системный промпт и параметры';

  @override
  String get settings_group_composer => 'Поле ввода';

  @override
  String get sidebar_section_chats => 'Чаты';

  @override
  String get sidebar_section_models => 'Модели';

  @override
  String get sidebar_section_app => 'Приложение';

  @override
  String get add_models_button => 'Добавить модели';

  @override
  String get curated_models_title => 'Подборка моделей';

  @override
  String curated_models_count(Object count) {
    return 'Моделей: $count';
  }

  @override
  String get your_models_title => 'Ваши модели';

  @override
  String your_models_count(Object count) {
    return 'Добавлено: $count';
  }

  @override
  String get remove_model_from_list => 'Убрать из списка';

  @override
  String get delete_model_file_first => 'Сначала удалите файл модели';

  @override
  String get add_model_title => 'Добавить модель';

  @override
  String get add_model_gguf_tab => 'GGUF';

  @override
  String get add_model_litert_tab => 'LiteRT';

  @override
  String get add_model_gguf_url_label => 'URL GGUF на Hugging Face';

  @override
  String get add_model_litert_url_label => 'URL LiteRT на Hugging Face';

  @override
  String get add_model_add_from_url => 'Добавить по URL';

  @override
  String get add_model_pick_local_file => 'Выбрать локальный файл';

  @override
  String get add_model_search_gguf => 'Поиск моделей GGUF';

  @override
  String get add_model_search_litert => 'Поиск моделей LiteRT';

  @override
  String get add_model_searching => 'Поиск...';

  @override
  String get add_model_search => 'Поиск';

  @override
  String get add_model_loading_files => 'Загрузка файлов...';

  @override
  String get add_model_cancel => 'Отмена';

  @override
  String add_model_files_in(Object repo) {
    return 'Файлы в $repo';
  }

  @override
  String get add_model_no_gguf_files => 'Файлы GGUF не найдены.';

  @override
  String get add_model_no_litert_files => 'Файлы LiteRT не найдены.';

  @override
  String get add_model_added => 'Добавлено';

  @override
  String get add_model_add => 'Добавить';

  @override
  String get add_model_gguf_added => 'Модель GGUF добавлена';

  @override
  String get add_model_litert_added => 'Модель LiteRT добавлена';

  @override
  String add_model_file_added(Object name) {
    return 'Добавлено: $name';
  }

  @override
  String get add_model_already_added => 'Модель уже добавлена';

  @override
  String get model_still_stopping =>
      'Модель ещё останавливается. Подождите, прежде чем повторить попытку.';

  @override
  String get localApiTitle => 'Локальный API';

  @override
  String get localApiIntro =>
      'Используйте загруженную модель в других приложениях через API, совместимый с OpenAI. Запустите сервер, прежде чем переключаться между приложениями.';

  @override
  String get localApiRunning => 'Локальный API работает';

  @override
  String get localApiStopped => 'Сервер остановлен';

  @override
  String get localApiStarting => 'Запуск сервера…';

  @override
  String get localApiStopping => 'Остановка сервера…';

  @override
  String get localApiRotating => 'Замена API-ключа…';

  @override
  String get localApiModelRequired =>
      'Сначала загрузите LiteRT-модель или импортируйте модель GGUF.';

  @override
  String get localApiInvalidPort => 'Укажите порт от 1024 до 65535.';

  @override
  String get localApiStartFailed =>
      'Android не удалось запустить сервер. Повторите попытку, пока LocalMind открыт.';

  @override
  String get localApiPortUnavailable =>
      'Не удалось запустить прослушивание на этом порту. Попробуйте другой порт.';

  @override
  String get localApiKeyFailed => 'Не удалось получить доступ к API-ключу.';

  @override
  String get localApiModelId => 'ID модели';

  @override
  String get localApiTextAndTools => 'Текст и вызовы инструментов';

  @override
  String get localApiTextOnly => 'Только текст';

  @override
  String get localApiPort => 'Порт';

  @override
  String get localApiLan =>
      'Разрешить доступ другим устройствам в локальной сети';

  @override
  String get localApiLanHint =>
      'Используйте только в доверенной сети. HTTP не шифрует запросы и API-ключ.';

  @override
  String get localApiStart => 'Запустить сервер';

  @override
  String get localApiStop => 'Остановить сервер';

  @override
  String get localApiUrl => 'Базовый URL на этом устройстве';

  @override
  String get localApiLanUrl => 'Базовый URL локальной сети';

  @override
  String get localApiNoLan => 'Адрес локальной сети недоступен.';

  @override
  String get localApiKey => 'API-ключ';

  @override
  String get localApiShowKey => 'Показать API-ключ';

  @override
  String get localApiHideKey => 'Скрыть API-ключ';

  @override
  String get localApiRotateKey => 'Заменить API-ключ';

  @override
  String get localApiRotateHint =>
      'Текущий ключ перестанет работать. Обновите ключ в подключённых приложениях.';

  @override
  String localApiCopy(String label) {
    return 'Скопировать: $label';
  }

  @override
  String get localApiCopied => 'Скопировано в буфер обмена';

  @override
  String get image_generation => 'Генерация изображений';

  @override
  String get image_model_ids => 'Идентификаторы моделей для изображений';

  @override
  String get image_model_ids_hint =>
      'Разделяйте идентификаторы запятыми или переносами строк.';

  @override
  String get image_generation_prompt =>
      'Опишите изображение, которое хотите создать';

  @override
  String get image_generation_temporary =>
      'Генерация изображений доступна в сохраняемых чатах. Чтобы создать изображение, начните сохраняемый чат.';

  @override
  String get image_generation_remove_attachments =>
      'Удалите вложения перед генерацией изображения.';

  @override
  String get image_generation_unavailable =>
      'Этот сервер или модель не предоставляет совместимый API изображений. Проверьте URL сервера и ID модели.';

  @override
  String get image_generation_auth =>
      'Проверьте API-ключ и доступ к этой модели изображений.';

  @override
  String get image_generation_quota =>
      'Провайдер достиг лимита запросов или квоты. Проверьте свой аккаунт и повторите попытку.';

  @override
  String get image_generation_rejected =>
      'Провайдер отклонил запрос на создание изображения. Проверьте запрос и повторите попытку.';

  @override
  String get image_generation_timeout =>
      'Истекло время ожидания при создании изображения. Повторите попытку, когда провайдер будет доступен.';

  @override
  String get image_generation_invalid =>
      'Провайдер вернул недопустимое изображение или изображение неподдерживаемого формата.';

  @override
  String get image_generation_failed =>
      'Не удалось создать изображение. Проверьте подключение и повторите попытку.';

  @override
  String get image_generation_save_failed =>
      'Не удалось сохранить созданное изображение. Проверьте, достаточно ли свободного места, и повторите попытку.';

  @override
  String get image_generation_share => 'Поделиться изображением';

  @override
  String get onDeviceSearchModels => 'Поиск моделей';

  @override
  String get onDeviceSearching => 'Поиск...';

  @override
  String get onDeviceSearch => 'Поиск';

  @override
  String get onDeviceModelTypeBoth => 'Оба типа';

  @override
  String get onDeviceModelTypeLitert => 'LiteRT';

  @override
  String get onDeviceModelTypeGguf => 'Llama.cpp (GGUF)';

  @override
  String get onDeviceModelTypeNone => 'Нет';

  @override
  String get onDeviceModalityAll => 'Все';

  @override
  String get onDeviceModalityText => 'Текст';

  @override
  String get onDeviceModalityVision => 'Изображения';

  @override
  String get onDeviceModalityAudio => 'Аудио';

  @override
  String get onDeviceModalityEmbedding => 'Эмбеддинги';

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
  String get onDeviceMinParam => 'Мин. млрд';

  @override
  String get onDeviceMaxParam => 'Макс. млрд';

  @override
  String get onDeviceIncludeUnknownSizes =>
      'Показывать модели неизвестного размера';

  @override
  String get onDeviceSplitModels => 'Разбитые модели';

  @override
  String get onDeviceImportFromUrl => 'Импортировать по URL';

  @override
  String get onDeviceImportFromDevice => 'Import from device';

  @override
  String get onDeviceAddModelFromUrl => 'Добавить модель по URL';

  @override
  String get onDeviceHuggingFaceUrl => 'URL Hugging Face';

  @override
  String get onDeviceUpdateAvailable => 'Доступно обновление';

  @override
  String get onDeviceCheckForUpdates => 'Проверить обновления';

  @override
  String get onDeviceAdded => 'Добавлено';

  @override
  String get onDeviceSplitModel => 'Разбить модель';

  @override
  String get onDevicePickGguf => 'Выбрать GGUF';

  @override
  String get onDevicePickLitert => 'Выбрать LiteRT';

  @override
  String onDeviceUnknownSizeHidden(int count) {
    return 'Скрыто моделей неизвестного размера: $count';
  }

  @override
  String get onDeviceSortBy => 'Сортировать по';

  @override
  String get onDeviceSortTrending => 'В тренде';

  @override
  String get onDeviceSortMostLikes => 'Больше всего лайков';

  @override
  String get onDeviceSortMostDownloads => 'Больше всего загрузок';

  @override
  String get onDeviceSortRecentlyCreated => 'Недавно созданные';

  @override
  String get onDeviceSortRecentlyUpdated => 'Недавно обновлённые';

  @override
  String get onDeviceSortMostParameters => 'Больше всего параметров';

  @override
  String get onDeviceSortLeastParameters => 'Меньше всего параметров';

  @override
  String get onDeviceSortParamHint =>
      'Сортировка по параметрам переупорядочивает 100 самых скачиваемых совпадений';

  @override
  String get conversation_tags => 'Теги';

  @override
  String get conversation_tags_desc =>
      'Группируйте чаты по темам. У чата может быть несколько тегов и папка.';

  @override
  String get conversation_tags_add_hint => 'Введите тег и нажмите Enter';

  @override
  String get conversation_tags_existing => 'Ваши теги';

  @override
  String get conversation_tags_add => 'Добавить теги';

  @override
  String get conversation_tags_edit => 'Изменить теги';

  @override
  String get turn_instruction_title => 'Указание для следующего ответа';

  @override
  String get turn_instruction_desc =>
      'Действует только для следующего сообщения, в дополнение к промпту чата.';

  @override
  String get turn_instruction_hint => 'например: Ответь тремя пунктами';

  @override
  String get turn_instruction_remove => 'Убрать указание';

  @override
  String get turn_instruction_chip_label => 'Следующий ответ:';

  @override
  String get read_images_on_device => 'Читать фото для текстовых моделей';

  @override
  String get read_images_on_device_desc =>
      'Если модель на устройстве не видит изображения, текст и объекты на фото распознаются на этом устройстве и отправляются текстом. Ничего не покидает телефон.';

  @override
  String get web_search_title => 'Поиск в интернете';

  @override
  String get web_search_enable_desc =>
      'Разрешает чатам искать в интернете. Поисковые запросы уходят выбранному провайдеру, страницы загружаются с этого устройства. По умолчанию выключено.';

  @override
  String get web_search_provider => 'Поисковый провайдер';

  @override
  String get web_search_searxng_url => 'Адрес SearXNG';

  @override
  String get web_search_searxng_hint => 'https://searx.example.com';

  @override
  String get web_search_searxng_help =>
      'Используйте свой экземпляр SearXNG. Включите формат JSON в разделе search → formats файла settings.yml.';

  @override
  String get web_search_api_key => 'Ключ API';

  @override
  String get web_search_api_key_saved =>
      'Ключ сохранён. Введите новый, чтобы заменить его.';

  @override
  String get web_search_remove_key => 'Удалить сохранённый ключ';

  @override
  String get web_search_test => 'Проверить поиск';

  @override
  String web_search_test_ok(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Поиск работает: $count результатов.',
      few: 'Поиск работает: $count результата.',
      one: 'Поиск работает: $count результат.',
      zero: 'Поиск сработал, но ничего не нашёл.',
    );
    return '$_temp0';
  }

  @override
  String web_search_test_failed(String error) {
    return 'Ошибка поиска: $error';
  }

  @override
  String get web_search_tools_note =>
      'Модели с инструментами также могут вызывать web.search и web.fetch, когда в чате включены инструменты. Каждый вызов вы подтверждаете.';

  @override
  String get attach_search_web => 'Искать в интернете';

  @override
  String get attach_search_web_desc =>
      'Поискать по этому сообщению в интернете перед ответом';

  @override
  String get web_search_next_chip =>
      'Поиск в интернете включён для этого сообщения';

  @override
  String get web_search_next_off => 'Выключить поиск в интернете';

  @override
  String get gguf_mtp_only_file =>
      'Этот GGUF содержит только черновые слои многотокенного предсказания (MTP), а не полную модель, поэтому сам по себе он работать не может. Вместо него скачайте основной файл модели из того же репозитория.';

  @override
  String get app_update_ready =>
      'Обновление загружено. Перезапустите LocalMind, чтобы установить его.';

  @override
  String get app_update_restart => 'Перезапустить';

  @override
  String get server_type_stable_diffusion => 'Stable Diffusion';

  @override
  String get server_type_stable_diffusion_display => 'Stable Diffusion';

  @override
  String get add_server_stable_diffusion_subtitle =>
      'Подключитесь к серверу Automatic1111, Forge или SD.Next, запущенному с флагом --api. Его модели создают изображения в чатах с изображениями и по тегам.';

  @override
  String get server_type_local_dream => 'Local Dream';

  @override
  String get server_type_local_dream_display => 'Local Dream';

  @override
  String get add_server_local_dream_subtitle =>
      'Connect to Local Dream on this device (127.0.0.1:8808 in Host Mode or :8081) or over LAN for NPU/GPU image generation.';

  @override
  String get stable_diffusion_options => 'Параметры изображения';

  @override
  String get stable_diffusion_steps => 'Шаги';

  @override
  String get stable_diffusion_width => 'Ширина';

  @override
  String get stable_diffusion_height => 'Высота';

  @override
  String get stable_diffusion_options_hint =>
      'Оставьте пустым, чтобы использовать 25 шагов и размер 512 × 512.';

  @override
  String get picture_tags_title => 'Теги для изображений';

  @override
  String get picture_tags_desc =>
      'Разрешить моделям для чата добавлять изображения в ответы с помощью записи [picture]описание[/picture]. Выбранная модель изображений создаст каждое из них.';

  @override
  String get picture_tags_enable => 'Создавать изображения в ответах';

  @override
  String get picture_tags_model => 'Модель изображений';

  @override
  String get picture_tags_choose_model => 'Выберите модель изображений';

  @override
  String get picture_tags_no_models =>
      'Модели изображений не найдены. Добавьте сервер Stable Diffusion или ID модели изображений на сервер, совместимый с OpenAI.';

  @override
  String get picture_tags_model_missing =>
      'Выбранная модель изображений больше недоступна. Выберите другую.';

  @override
  String get picture_tag_drawing => 'Создание изображения…';

  @override
  String get picture_tag_failed => 'Не удалось создать это изображение.';

  @override
  String get picture_tag_no_model =>
      'Чтобы создать изображение, выберите модель изображений в разделе «Настройки › Теги для изображений».';

  @override
  String get memory_title => 'Память';

  @override
  String get memory_intro =>
      'Расскажите LocalMind о себе один раз, и это будет известно в каждом чате. Память хранится на этом устройстве и добавляется в системный промпт каждого чата, поэтому её получает сервер, с которым вы общаетесь.';

  @override
  String get memory_enabled => 'Использовать память в чатах';

  @override
  String get memory_enabled_desc =>
      'Добавляет ваш профиль и сохранённые воспоминания в каждый чат, вместе с любой персоной. Временные чаты её не используют.';

  @override
  String get memory_about_you => 'О вас';

  @override
  String get memory_about_you_hint =>
      'Ваше имя, работа, интересы, какие ответы вам нравятся…';

  @override
  String get memory_about_you_empty =>
      'Пока ничего. Нажмите, чтобы написать пару строк о себе.';

  @override
  String get memory_saved => 'Сохранённые воспоминания';

  @override
  String get memory_empty =>
      'Воспоминаний пока нет. Добавьте факты, которые должен помнить каждый чат.';

  @override
  String get memory_add => 'Добавить воспоминание';

  @override
  String get memory_edit => 'Изменить воспоминание';

  @override
  String get memory_hint => 'Например: я вегетарианец';

  @override
  String get memory_clear_all => 'Забыть всё';

  @override
  String get memory_clear_all_confirm =>
      'Удалить профиль и все сохранённые воспоминания? Это действие нельзя отменить.';

  @override
  String get nav_library => 'Библиотека';

  @override
  String get library_title => 'Библиотека';

  @override
  String get library_add => 'Добавить документы';

  @override
  String get library_empty_title => 'Ваша библиотека документов';

  @override
  String get library_empty_body =>
      'Добавляйте PDF, заметки и текстовые файлы. LocalMind индексирует их на этом устройстве, чтобы любой чат мог ими пользоваться.';

  @override
  String get library_search_hint => 'Поиск по библиотеке';

  @override
  String get library_indexing => 'Индексация документов…';

  @override
  String library_passages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count фрагмента',
      many: '$count фрагментов',
      few: '$count фрагмента',
      one: '$count фрагмент',
    );
    return '$_temp0';
  }

  @override
  String library_part(int number) {
    return 'Часть $number';
  }

  @override
  String get library_delete_title => 'Удалить документ?';

  @override
  String library_delete_body(String name) {
    return '«$name» будет удалён из библиотеки и с этого устройства.';
  }

  @override
  String get library_remove => 'Удалить';

  @override
  String library_added(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Добавлено $count документа',
      many: 'Добавлено $count документов',
      few: 'Добавлено $count документа',
      one: 'Добавлен $count документ',
    );
    return '$_temp0';
  }

  @override
  String library_not_added(String names) {
    return 'Не удалось добавить: $names';
  }

  @override
  String get library_privacy_note =>
      'Документы индексируются и хранятся только на этом устройстве. Когда чат использует библиотеку, подходящие фрагменты отправляются модели этого чата, которая может работать на сервере.';

  @override
  String get library_use_in_chat => 'Использовать мою библиотеку';

  @override
  String get library_use_in_chat_desc =>
      'Искать в документах при каждом сообщении в этом чате';

  @override
  String get library_chip => 'Библиотека включена для этого чата';

  @override
  String get library_chip_off => 'Не использовать библиотеку';

  @override
  String get gguf_diagnostics_copy => 'Copy GGUF diagnostics';

  @override
  String get gguf_diagnostics_copy_hint =>
      'Share this report if on-device replies become slow. It holds timings and memory figures, not your messages.';

  @override
  String get gguf_diagnostics_copied => 'Diagnostics copied to the clipboard';

  @override
  String get web_search_save_and_test => 'Сохранить и проверить';

  @override
  String get web_search_api_key_hint => 'Вставьте ключ API';

  @override
  String get web_search_replace_key_hint =>
      'Вставьте новый ключ, чтобы заменить сохранённый';

  @override
  String get web_search_key_saved => 'Ключ API сохранён';

  @override
  String web_search_get_key(String provider) {
    return 'Получить ключ $provider';
  }

  @override
  String get web_search_show_key => 'Показать ключ';

  @override
  String get web_search_hide_key => 'Скрыть ключ';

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
  String get tts_accent_us => 'Английский (США)';

  @override
  String get tts_accent_uk => 'Английский (Великобритания)';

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
    return 'Загрузка $model в память';
  }

  @override
  String get setup_mounting_desc =>
      'Модель загружается в память. В первый раз это может занять некоторое время.';

  @override
  String setup_mounted_title(String model) {
    return '$model готова';
  }

  @override
  String get setup_mounted_note =>
      'На слабых устройствах поначалу возможны задержки. Если работает слишком медленно, попробуйте другую модель или локальный сервер.';

  @override
  String get setup_try_chatting => 'Попробовать чат';
}
