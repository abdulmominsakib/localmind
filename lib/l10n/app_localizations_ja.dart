// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Japanese (`ja`).
class AppLocalizationsJa extends AppLocalizations {
  AppLocalizationsJa([String locale = 'ja']) : super(locale);

  @override
  String get setup_question => 'AI をどこで実行しますか？';

  @override
  String get setup_phone => 'このデバイス';

  @override
  String get setup_phone_detail => '一度ダウンロードすればオフラインでチャットできます。アカウントは不要です。';

  @override
  String get setup_computer => '自分のパソコン';

  @override
  String get setup_cloud => 'クラウドサービス';

  @override
  String get setup_later => 'まずはアプリを見る';

  @override
  String get setup_start => 'AI を設定';

  @override
  String get setup_browse => 'すべてのモデルを見る';

  @override
  String get setup_download => 'ダウンロードしてチャット';

  @override
  String get setup_chat => 'チャットを始める';

  @override
  String get setup_connect => 'サーバーに接続';

  @override
  String get setup_highlight_offline_title => 'プライベート＆オフライン';

  @override
  String get setup_highlight_offline_desc =>
      'アカウント不要で端末上で直接動作します。機内モードでも利用できます。';

  @override
  String get setup_highlight_servers_title => 'いつでもPCやクラウドに切替';

  @override
  String get setup_highlight_servers_desc =>
      'Ollama、LM Studio、OpenRouter、Requesty、OpenAI互換サーバーに接続できます。';

  @override
  String get setup_highlight_multimodal_title => '音声・画像・ドキュメント';

  @override
  String get setup_highlight_multimodal_desc =>
      'オンデバイス音声でハンズフリー会話でき、写真やPDFもチャットに添付できます。';

  @override
  String get setup_highlight_tools_title => 'ペルソナ・メモリ・ツール';

  @override
  String get setup_highlight_tools_desc =>
      'カスタムアシスタントを作成し、好みを記憶させ、MCPツールを連携できます。';

  @override
  String get setup_highlight_background_title => 'バックグラウンドで続行';

  @override
  String get setup_highlight_background_desc =>
      'ダウンロード中に他のアプリへ切り替えても大丈夫。進捗は通知バーに表示されます。';

  @override
  String get setup_notification_title => 'ダウンロードを継続するために';

  @override
  String get setup_notification_desc =>
      'LocalMindはダウンロードの進捗を表示し、別のアプリへ切り替えてもバックグラウンドで継続するために通知を使用します。';

  @override
  String get app_name => 'LocalMind';

  @override
  String get app_tagline => 'ローカルAI。プライバシーを保護して、あなたのルールで。';

  @override
  String get app_version => '1.0.0';

  @override
  String get cancel => 'キャンセル';

  @override
  String get confirm => '確認';

  @override
  String get delete => '削除';

  @override
  String get save => '保存';

  @override
  String get retry => '再試行';

  @override
  String get close => '閉じる';

  @override
  String get done => '完了';

  @override
  String get continue_action => '続行';

  @override
  String get skip => 'スキップ';

  @override
  String get install => 'インストール';

  @override
  String get download => 'ダウンロード';

  @override
  String get resume => '再開';

  @override
  String get pause => '一時停止';

  @override
  String get stop => '停止';

  @override
  String get edit => '編集';

  @override
  String get preview => 'プレビュー';

  @override
  String get unload => 'アンロード';

  @override
  String get load => 'ロード';

  @override
  String get rename => '名前変更';

  @override
  String get pin => 'ピン留め';

  @override
  String get unpin => 'ピン留め解除';

  @override
  String get share => '共有';

  @override
  String get copy => 'コピー';

  @override
  String get copied => 'コピーしました！';

  @override
  String get copied_to_clipboard => 'クリップボードにコピーしました';

  @override
  String get select => '選択';

  @override
  String get active => 'アクティブ';

  @override
  String get all => 'すべて';

  @override
  String get none => 'なし';

  @override
  String get none_selected => '未選択';

  @override
  String get online => 'オンライン';

  @override
  String get connected => '接続済み';

  @override
  String get checking => '確認中';

  @override
  String get offline => 'オフライン';

  @override
  String get error => 'エラー';

  @override
  String get unknown_error => '不明なエラー';

  @override
  String get not_now => '後で';

  @override
  String get enable => '有効にする';

  @override
  String get proceed_anyway => 'このまま続行';

  @override
  String get test_connection => '接続テスト';

  @override
  String get testing => 'テスト中...';

  @override
  String get connection_successful => '接続に成功しました！';

  @override
  String get connection_failed => '接続に失敗しました。設定を確認してください。';

  @override
  String get connection_failed_unreachable =>
      'サーバーに接続できませんでした。アドレスとポート、サーバーがネットワークからの接続を受け付けているか（localhost のみで待ち受けていないか）、LocalMind にローカルネットワークへのアクセスが許可されているかを確認してください。';

  @override
  String get connection_failed_timeout =>
      'サーバーが時間内に応答しませんでした。デバイスとサーバーが同じネットワークまたは VPN に接続されているか確認してください。';

  @override
  String get connection_failed_tls =>
      '安全な接続に失敗しました。サーバーの証明書を確認するか、HTTPS を使用していない場合は http:// を使ってください。';

  @override
  String connection_failed_unauthorized(int status) {
    return 'サーバーにリクエストを拒否されました（HTTP $status）。API キーを確認してください。';
  }

  @override
  String get connection_failed_not_found =>
      'サーバーから応答がありましたが、想定された API ルートではありません。サーバーの種類、ポート、パスのプレフィックスを確認してください。';

  @override
  String connection_failed_status(int status) {
    return 'サーバーから HTTP $status が返されました。';
  }

  @override
  String get connection_failed_missing_key => 'このプロバイダーには API キーが必要です。';

  @override
  String get connection_warning_lmstudio_native =>
      '接続しましたが、OpenAI 互換の /v1 ルート経由のみです。チャットでは LM Studio のネイティブな /api/v1 ルートを使うため、プロキシがこれらを転送することを確認してください。';

  @override
  String get context_length_server_default => 'サーバーの既定値';

  @override
  String get context_length_use_server_default => 'サーバーの既定値を使う';

  @override
  String get save_continue => '保存して続行';

  @override
  String get save_changes => '変更を保存';

  @override
  String get finish_setup => 'セットアップを完了';

  @override
  String get start_new_chat => '新しいチャットを開始';

  @override
  String get cannot_undo => 'この操作は取り消せません。';

  @override
  String get ram_warning => 'RAM警告';

  @override
  String get recommended => '推奨';

  @override
  String get may_be_large => 'このデバイスには大きすぎる可能性があります';

  @override
  String get calculating => '計算中...';

  @override
  String get download_failed => 'ダウンロード失敗';

  @override
  String get downloaded => 'ダウンロード済み';

  @override
  String get not_downloaded => '未ダウンロード';

  @override
  String get installed => 'インストール済み';

  @override
  String get not_installed => '未インストール';

  @override
  String get loading => '読み込み中...';

  @override
  String get thinking => '思考中';

  @override
  String get processing => '処理中...';

  @override
  String get initializing => '初期化中...';

  @override
  String get ready => '準備完了';

  @override
  String get preparing_app => 'アプリを準備中...';

  @override
  String get initializing_services => 'サービスを初期化中...';

  @override
  String get configuring_server => 'サーバーを構成中...';

  @override
  String get startup_failed => '起動に失敗しました';

  @override
  String get something_went_wrong => '問題が発生しました';

  @override
  String get delete_model_title => 'モデルを削除';

  @override
  String delete_model_body(String name) {
    return '$name を削除してもよろしいですか？';
  }

  @override
  String delete_model_body_with_size(String name, String size) {
    return '$name を削除してもよろしいですか？これにより約 $size の空き容量が増えます。\n\n必要に応じて、このモデルは後で再ダウンロードできます。';
  }

  @override
  String get delete_voice_title => '音声の削除';

  @override
  String delete_voice_body(String name, String size) {
    return '$name を削除してもよろしいですか？これにより約 $size の空き容量が増えます。\n\n必要に応じて、この音声は後で再ダウンロードできます。';
  }

  @override
  String get delete_server_title => 'サーバーの削除';

  @override
  String delete_server_body(String name) {
    return '本当に「$name」を削除しますか？この操作は取り消せません。';
  }

  @override
  String get delete_conversation_title => 'チャットを削除しますか？';

  @override
  String delete_conversation_body(String title) {
    return '本当に「$title」を削除しますか？この操作は取り消せません。';
  }

  @override
  String get delete_message_title => 'メッセージを削除しますか？';

  @override
  String delete_persona_title(String name) {
    return '「$name」を削除しますか？';
  }

  @override
  String get delete_persona_body => 'この操作は取り消せません。';

  @override
  String get delete_builtin_persona_body => 'これは組み込みのペルソナです。後で「設定」から復元できます。';

  @override
  String get restore_builtin_personas => 'デフォルトのペルソナを復元';

  @override
  String get restore_builtin_personas_desc => '削除した組み込みペルソナを再追加する';

  @override
  String get restore_builtin_personas_success => 'デフォルトのペルソナが復元されました';

  @override
  String get clear_personas => 'ペルソナをクリア';

  @override
  String get enable_image_compression => '送信前に画像を圧縮';

  @override
  String get enable_image_compression_desc =>
      '添付画像のサイズ変更と圧縮を行い、送信がサーバー制限内に収まるようにします';

  @override
  String get image_compression_level => '圧縮率の強さ';

  @override
  String get image_compression_level_desc => '圧縮率が高いほど、より低画質で小さいファイルサイズになります';

  @override
  String get image_compression_level_low => '低';

  @override
  String get image_compression_level_medium => '中';

  @override
  String get image_compression_level_high => '高';

  @override
  String get sort_models_tooltip => 'モデルを並べ替え';

  @override
  String get sort_by_favorites => 'お気に入りを優先';

  @override
  String get sort_by_name => '名前順 (A-Z)';

  @override
  String get sort_by_size_smallest => 'サイズ順 (小さい順)';

  @override
  String get sort_by_size_largest => 'サイズ順 (大きい順)';

  @override
  String get sort_by_context_length => 'コンテキスト長順';

  @override
  String bulk_ai_rename_progress(int done, int total) {
    return '名前変更中 $done/$total...';
  }

  @override
  String selected_count(int count) {
    return '$count 件選択中';
  }

  @override
  String get ai_rename_tooltip => 'AIで選択項目の名前を変更';

  @override
  String get new_chat_in_folder_tooltip => 'このフォルダー内に新規チャット';

  @override
  String total_tokens_count(int count) {
    return '$count トークン';
  }

  @override
  String get smart_replies_use_persona => 'スマートリプライにペルソナを使用';

  @override
  String get smart_replies_use_persona_desc =>
      '提案される返信が一般的なアシスタントではなく、有効なペルソナのトーンに沿ったものになります';

  @override
  String get keep_persona_on_new_chat => '新規チャット時にペルソナを維持';

  @override
  String get keep_persona_on_new_chat_desc => '新しいチャットの開始時に選択したペルソナをクリアしない';

  @override
  String get role_swap_button_enabled => 'ロール切替ボタンを表示';

  @override
  String get role_swap_button_enabled_desc =>
      'チャット入力欄に、回答を生成せずにユーザーではなくアシスタントとしてメッセージを送信できるボタンを表示します';

  @override
  String get processing_prompt_label => 'プロンプトを処理中…';

  @override
  String get processing_image_label => '画像を処理中…';

  @override
  String get generating_label => '生成中…';

  @override
  String get prompts_processed_label => '処理済みプロンプト';

  @override
  String get prompt_processing_indicator_enabled => 'プロンプト処理状況を表示';

  @override
  String get prompt_processing_indicator_enabled_desc =>
      'チャット入力欄の上に、プロンプト処理の進行状況とチャットごとの処理済みプロンプト数を表示します。';

  @override
  String get always_show_context_usage => 'Always show context usage';

  @override
  String get always_show_context_usage_desc =>
      'Show how much of the model\'s context a chat has used from the first message. When off, the ring appears once half the context is used.';

  @override
  String get send_as_user_tooltip => 'ユーザーとして送信';

  @override
  String get send_as_assistant_tooltip => 'アシスタントとして送信 (回答なし)';

  @override
  String get insert_without_generating_tooltip => '回答を生成せずに挿入';

  @override
  String get token_usage_title => 'トークン使用量';

  @override
  String get total_tokens_label => '使用トークン';

  @override
  String get usage_percent_label => '使用されたコンテキスト';

  @override
  String get export_choice_title => 'エクスポート';

  @override
  String get export_choice_body => 'どのようにエクスポートしますか？';

  @override
  String get copy_to_clipboard => 'クリップボードにコピー';

  @override
  String bulk_export_conversations_success(int count) {
    return '$count 件の会話をエクスポートしました';
  }

  @override
  String get bulk_ai_rename_confirm_title => 'AIで名前を変更しますか？';

  @override
  String bulk_ai_rename_confirm_body(int count) {
    return 'これにより、AIが選択した $count 件の会話それぞれに対して新しいタイトルを生成し、現在のタイトルを上書きします。処理には時間がかかる場合があり、元に戻すことはできません。';
  }

  @override
  String get sort_by_modified_date => '最終更新日';

  @override
  String get sort_by_created_date => '作成日';

  @override
  String get sort_title => '並べ替え';

  @override
  String get clear_conversation_title => 'チャット履歴をクリアしますか？';

  @override
  String get clear_conversation_body => 'このチャット内のすべてのメッセージが削除されます。';

  @override
  String get clear => 'クリア';

  @override
  String label_completed(String label) {
    return '$label が完了しました';
  }

  @override
  String error_with_message(String error) {
    return 'エラー: $error';
  }

  @override
  String preview_failed(String error) {
    return 'プレビューに失敗しました: $error';
  }

  @override
  String loading_model(String modelId) {
    return '$modelId を読み込み中...';
  }

  @override
  String model_loaded(String modelId, String backend) {
    return 'モデルを読み込みました: $modelId ($backend)';
  }

  @override
  String get no_model_loaded =>
      'モデルが読み込まれていません。「ローカルモデルの管理」をタップしてモデルをダウンロードし、読み込んでください。';

  @override
  String loading_model_error(String error) {
    return 'エラー: $error';
  }

  @override
  String get delete_conversation => 'チャットを削除しますか？';

  @override
  String get nav_history => '履歴';

  @override
  String get nav_servers => 'サーバー';

  @override
  String get nav_local_models => 'ローカルモデル';

  @override
  String get nav_tts => '音声合成';

  @override
  String get nav_personas => 'ペルソナ';

  @override
  String get nav_settings => '設定';

  @override
  String get nav_new_chat => '新しいチャット';

  @override
  String get search_hint => 'チャットを検索...';

  @override
  String get no_server_selected => 'サーバーが選択されていません';

  @override
  String get switch_server => 'サーバー切り替え';

  @override
  String get switch_server_subtitle => '接続するサーバーを選択してください';

  @override
  String get manage_servers => 'サーバーの管理';

  @override
  String get open_source => 'オープンソース';

  @override
  String get open_source_desc =>
      'LocalMind はオープンソースです。GitHub で開発状況の確認や貢献ができます。';

  @override
  String get star_on_github => 'GitHub でスターを付ける';

  @override
  String get add_more => 'さらに追加';

  @override
  String get on_github => 'GitHub で';

  @override
  String get could_not_open_github => 'GitHub を開けませんでした。';

  @override
  String get settings_title => '設定';

  @override
  String get settings_appearance => '外観';

  @override
  String get settings_language => '言語';

  @override
  String get language_system_default => 'システムデフォルト';

  @override
  String get settings_tts => '音声合成';

  @override
  String get settings_android_assistant => 'Android アシスタント';

  @override
  String get assistant_default_title => 'デフォルトの音声アシスタント';

  @override
  String get assistant_default_description =>
      'Localmind を Android のシステムデフォルト音声アシスタントに設定します。';

  @override
  String get assistant_status_active => 'Localmind がデフォルトのアシスタントに設定されています';

  @override
  String get assistant_status_available => 'Localmind をデフォルトのアシスタントに設定できます';

  @override
  String get assistant_status_manual => 'システム設定を開き、Localmind を手動で選択してください';

  @override
  String get assistant_status_unsupported =>
      'デフォルトアシスタントの設定は Android 7.0 以降でのみ利用可能です';

  @override
  String get assistant_status_checking => 'アシスタントのステータスを確認中…';

  @override
  String get assistant_set_default => 'デフォルトアシスタントに設定';

  @override
  String get assistant_open_settings => 'アシスタント設定を開く';

  @override
  String assistant_error(Object error) {
    return 'エラー: $error';
  }

  @override
  String get settings_behavior => '動作';

  @override
  String get settings_on_device => 'ローカル推論';

  @override
  String get settings_default_server => 'デフォルトサーバー';

  @override
  String get settings_default_persona => 'デフォルトペルソナ';

  @override
  String get settings_default_model => 'デフォルトモデル';

  @override
  String get settings_default_model_desc => '新しいチャットを開始するときに自動的に選択されます。';

  @override
  String get settings_privacy => 'プライバシー';

  @override
  String get settings_data_management => 'データ管理';

  @override
  String get settings_about => 'LocalMind について';

  @override
  String get theme => 'テーマ';

  @override
  String get theme_system => 'システム';

  @override
  String get theme_light => 'ライト';

  @override
  String get theme_dark => 'ダーク';

  @override
  String get theme_claude => 'Claude';

  @override
  String get font_size => 'フォントサイズ';

  @override
  String get font_size_desc => 'チャットのテキストサイズを調整します。';

  @override
  String get font_preview => 'これはテキストの表示サイズ確認用のプレビューです。';

  @override
  String get code_theme_dark => 'コードテーマ (ダーク)';

  @override
  String get code_theme_light => 'コードテーマ (ライト)';

  @override
  String get code_theme_desc => 'コードブロックのシンタックスハイライトテーマを選択します。';

  @override
  String get tts_engine => '音声合成エンジン';

  @override
  String get tts_engine_system => 'システム音声合成';

  @override
  String get tts_engine_kitten => 'Kitten TTS';

  @override
  String get voice => '音声';

  @override
  String get voice_female => '女性';

  @override
  String get voice_male => '男性';

  @override
  String get voice_other => 'その他';

  @override
  String get tts_speed => '読み上げ速度';

  @override
  String get tts_speed_desc => '再生速度を調整します。';

  @override
  String get manage_tts_models => '音声合成モデルの管理';

  @override
  String get manage_on_device_models => 'ローカルモデルの管理';

  @override
  String get enable_smart_reply => 'スマートリプライ';

  @override
  String get ai_user_response_enabled => 'AIユーザーメッセージ (送信長押し)';

  @override
  String get ai_user_response_enabled_desc =>
      '送信ボタンを3秒間長押しすると、AIが次のメッセージを執筆して送信します';

  @override
  String get ai_user_response_tooltip => 'AIでユーザーメッセージを生成';

  @override
  String get streaming_responses => 'ストリーミング応答';

  @override
  String get auto_generate_titles => 'タイトルの自動生成';

  @override
  String get send_on_enter => 'Enterキーで送信';

  @override
  String get show_system_messages => 'システムメッセージを表示';

  @override
  String get show_system_messages_desc =>
      'ペルソナが選択されていない場合、リクエストごとに関連するデフォルトのアシスタントシステムプロンプトを送信する';

  @override
  String get show_system_messages_in_chat => 'チャット内にシステムメッセージを表示';

  @override
  String get show_system_messages_in_chat_desc =>
      'インポートされたバックアップなどからのシステムメッセージを、チャット画面上に吹き出しとして表示します';

  @override
  String get auto_collapse_thinking => '思考プロセスを自動で折りたたむ';

  @override
  String get auto_collapse_thinking_desc =>
      'メインの回答が存在する場合、生成完了後に推論プロセスを自動で折りたたみます';

  @override
  String get auto_collapse_tool_calls => 'Collapse Tool Calls';

  @override
  String get auto_collapse_tool_calls_desc =>
      'Show the tool calls of a reply as a short list of steps. Tap a step to see its details.';

  @override
  String get haptic_feedback => '触覚フィードバック';

  @override
  String get enable_mcp => 'MCPを有効化';

  @override
  String get new_chat_mcp_default => '新規チャットでMCPをデフォルトにする';

  @override
  String get mcp_tool_round_limit => 'Tool call limit per reply';

  @override
  String mcp_tool_round_limit_desc(int max) {
    return 'How many rounds of tool calls a model can make in one reply, up to $max. After the last round it has to answer.';
  }

  @override
  String get show_data_indicator => 'データインジケーターを表示';

  @override
  String get privacy_info => '「LocalMindがあなたのデータを閲覧することはありません」';

  @override
  String get delete_all_conversations => 'すべてのチャット履歴を削除';

  @override
  String get reset_settings_defaults => '設定をデフォルトに戻す';

  @override
  String get chat_title => 'LocalMind';

  @override
  String get chat_parameters_tooltip => 'チャットパラメータ';

  @override
  String get change_persona => 'ペルソナを変更';

  @override
  String get set_persona => 'ペルソナを設定';

  @override
  String get remove_persona => 'ペルソナを削除';

  @override
  String get clear_conversation => '履歴をクリア';

  @override
  String get connection_error => '接続エラー。サーバーを確認してください。';

  @override
  String get disconnected => 'サーバーから切断されました。';

  @override
  String get configure => '構成';

  @override
  String get select_model => 'モデルを選択';

  @override
  String get select_persona => 'ペルソナを選択';

  @override
  String get manage_personas => 'ペルソナの管理';

  @override
  String get personas_combine_hint => '選択したペルソナは統合されます';

  @override
  String get start_conversation => 'チャットを開始しましょう';

  @override
  String get recent_chats => '最近のチャット';

  @override
  String get see_all => 'すべて見る';

  @override
  String get quick_write => '関数の作成をサポートして';

  @override
  String get quick_explain => 'このコードを説明して';

  @override
  String get quick_debug => 'デバッグして';

  @override
  String get quick_async => 'async/await はどう使えばいい？';

  @override
  String get history_missing_title => '履歴が見つかりません';

  @override
  String get history_missing_desc => 'このチャットのメッセージが削除されたか、履歴レコードが破損しています。';

  @override
  String get technical_details => '技術的な詳細';

  @override
  String get last_error => '最後のエラー:';

  @override
  String get copy_info => '情報をコピー';

  @override
  String get conversation_id => '会話ID';

  @override
  String get created_at => '作成日時';

  @override
  String get expected_messages => '期待されるメッセージ数';

  @override
  String get debug_dialog_desc => '同期の問題を特定するための診断情報。';

  @override
  String get chat_input_hint => '何でも質問してください';

  @override
  String get send_message_tooltip => 'メッセージを送信';

  @override
  String get stop_generation_tooltip => '生成を停止';

  @override
  String get attach_images_tooltip => '画像を添付';

  @override
  String get start_listening_tooltip => '聞き取りを開始';

  @override
  String get stop_listening_tooltip => '聞き取りを停止';

  @override
  String tool_label(String toolCallId) {
    return 'ツール: $toolCallId';
  }

  @override
  String get tool_unknown => 'ツール: 不明';

  @override
  String get message_options => 'メッセージオプション';

  @override
  String get copy_markdown => 'Markdownとしてコピー';

  @override
  String get copied_markdown => 'Markdownとしてコピーしました';

  @override
  String get read_aloud => '読み上げる';

  @override
  String get stop_reading => '読み上げを停止';

  @override
  String get more => 'その他';

  @override
  String character_count(int length) {
    return '$length 文字';
  }

  @override
  String get edit_message => 'メッセージを編集';

  @override
  String get edit_message_desc => '保存すると、以下の応答が削除され、再生成されます。';

  @override
  String get save_regenerate => '保存して再生成';

  @override
  String get chat_settings_title => 'チャット設定';

  @override
  String get reset_defaults => 'デフォルトに戻す';

  @override
  String get parameters_tab => 'パラメータ';

  @override
  String get mcp_tab => 'MCP';

  @override
  String get temperature => '温度';

  @override
  String get temperature_desc => 'ランダム性を制御：高い＝創造的、低い＝集中';

  @override
  String get top_p => 'Top P';

  @override
  String get top_p_desc => '核サンプリングしきい値';

  @override
  String get max_tokens => '最大トークン数';

  @override
  String get max_tokens_desc => '応答制限';

  @override
  String get context_length => 'コンテキスト長';

  @override
  String get context_length_desc => '履歴ウィンドウ';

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
  String get mcp_disabled_warning => 'MCPはグローバルで無効化されています。設定画面から有効化して使用してください。';

  @override
  String get mcp_enable_chat => 'このチャットでMCPを有効化';

  @override
  String mcp_connection_failed(String error) {
    return '接続できませんでした: $error';
  }

  @override
  String get mcp_tools_unsupported_runtime =>
      'このモデルのランタイムはまだツール呼び出しに対応していません。MCP ツールを使うには、Gemma（LiteRT）モデルまたはサーバーモデルに切り替えてください。';

  @override
  String get auto_execute_tools => 'ツールの自動実行';

  @override
  String get beta_label => 'ベータ';

  @override
  String get experimental_label => '実験的';

  @override
  String get add_ephemeral_mcp => '一時的なMCPサーバーを追加';

  @override
  String get mcp_label_placeholder => 'ラベル';

  @override
  String get mcp_url_placeholder => 'URL (https://...)';

  @override
  String get active_integrations => '有効な統合';

  @override
  String get import_mcp_json => 'JSONをインポート';

  @override
  String get import_mcp_json_dialog_title => 'MCP設定JSONをインポート';

  @override
  String get import_mcp_json_instructions =>
      'LM Studio (mcp.json) から mcpServers JSON を直接コピーするか、以下にプラグイン配列を貼り付けてください:';

  @override
  String get import_mcp_json_placeholder =>
      'ここに mcpServers JSON またはプラグインリストを貼り付け...';

  @override
  String mcp_import_success(int count) {
    return '$count 件の統合を正常にインポートしました';
  }

  @override
  String get mcp_import_failed => 'JSON 内に有効な MCP 統合が見つかりませんでした';

  @override
  String get enable_notifications => '通知を有効にする';

  @override
  String get enable_notifications_desc => 'モデルのダウンロード完了時に通知を受け取ります。';

  @override
  String get chat_history_title => 'チャット履歴';

  @override
  String get conversation_just_now => 'たった今';

  @override
  String conversation_minutes_ago(int minutes) {
    return '$minutes分前';
  }

  @override
  String conversation_hours_ago(int hours) {
    return '$hours時間前';
  }

  @override
  String get conversation_yesterday => '昨日';

  @override
  String conversation_days_ago(int days) {
    return '$days日前';
  }

  @override
  String conversation_date(int month, int day, int year) {
    return '$year/$month/$day';
  }

  @override
  String get options_tooltip => 'オプション';

  @override
  String get no_results_found => '結果が見つかりません';

  @override
  String get no_conversations_yet => 'チャット履歴がまだありません';

  @override
  String get try_different_search => '別の検索ワードを試してください';

  @override
  String get start_new_conversation => '新しいチャットを開始する';

  @override
  String get rename_conversation => 'チャットの名前を変更';

  @override
  String get enter_new_title => '新しいタイトルを入力';

  @override
  String get pinned_section => 'ピン留め済み';

  @override
  String get today_section => '今日';

  @override
  String get yesterday_section => '昨日';

  @override
  String get previous_7_days => '過去 7 日間';

  @override
  String get previous_30_days => '過去 30 日間';

  @override
  String get older_section => '過去';

  @override
  String get onboarding_choose_language => '言語の選択';

  @override
  String get onboarding_choose_language_desc =>
      '優先する言語を選択してください。この設定はいつでも変更できます。';

  @override
  String get onboarding_localmind => 'LOCALMIND';

  @override
  String get onboarding_connect_server => 'サーバーへの接続';

  @override
  String get onboarding_connect_desc =>
      'LM Studio、Ollama、またはOpenRouterに接続して、プライベートAI体験を開始しましょう。';

  @override
  String get openai_compatible_api => 'OpenAI 互換 API';

  @override
  String get https_requires_ssl => 'HTTPS には SSL が必要です';

  @override
  String get most_local_setups_use_http => 'ほとんどのローカル設定では http:// を使います';

  @override
  String get onboarding_welcome => 'Welcome to LocalMind';

  @override
  String get server_type_on_device => 'ローカル';

  @override
  String get server_type_lm_studio => 'LM Studio';

  @override
  String get server_type_ollama => 'Ollama';

  @override
  String get server_type_ollama_cloud => 'Ollama Cloud';

  @override
  String get server_type_ollama_cloud_sub => 'クラウド管理';

  @override
  String get server_type_ollama_cloud_display => 'Ollama Cloud';

  @override
  String get server_address_ollama_cloud => 'ollama.com';

  @override
  String get ollama_cloud_disclosure =>
      'Ollama Cloud に接続すると、チャットメッセージと入力は推論のために Ollama の管理サーバーに送信されます。LocalMind は会話を追跡または保存しません。このキーは ollama.com/settings/keys でいつでも取り消すことができます。';

  @override
  String get api_key_required_ollama_cloud => 'Ollama Cloud には API キーが必要です';

  @override
  String get api_key_hint_ollama_cloud => 'Ollama Cloud API キーを貼り付け';

  @override
  String get add_server_ollama_cloud_subtitle =>
      'ollama.com/settings/keys の API キーで Ollama Cloud に接続し、管理対象のクラウドモデルにアクセスします。';

  @override
  String get add_server_openrouter_subtitle =>
      '有効な API キーで OpenRouter 経由で接続し、モデルルーティングの準備を整えます。';

  @override
  String get add_server_requesty_subtitle =>
      '有効な API キーで Requesty 経由で接続し、モデルルーティングの準備を整えます。';

  @override
  String get add_server_standard_compute_subtitle =>
      '有効な API キーで Standard Compute 経由で接続し、モデルルーティングの準備を整えます。';

  @override
  String get add_server_quicksilver_pro_subtitle =>
      '有効な API キーで QuickSilver Pro 経由で接続し、モデルルーティングの準備を整えます。';

  @override
  String get add_server_endpoint_subtitle =>
      'ローカルまたはセルフホストのエンドポイントを設定し、保存前に接続を確認します。';

  @override
  String get server_type_openrouter => 'OpenRouter';

  @override
  String get server_type_requesty => 'Requesty';

  @override
  String get server_type_standard_compute => 'Standard Compute';

  @override
  String get server_type_quicksilver_pro => 'QuickSilver Pro';

  @override
  String get server_type_openrouter_sub => '統合クラウド';

  @override
  String get server_type_requesty_sub => '統合クラウド';

  @override
  String get server_type_standard_compute_sub => '統合クラウド';

  @override
  String get server_type_quicksilver_pro_sub => '統合クラウド';

  @override
  String get ready_continue => '続行可能';

  @override
  String get waiting_selection => '選択待ち';

  @override
  String get setup_connection => '接続のセットアップ';

  @override
  String setup_connection_desc(String server) {
    return 'チャットを開始するには、$server サーバーを構成してください。';
  }

  @override
  String get server_name => 'サーバー名';

  @override
  String get name_required => '名前は必須です';

  @override
  String get name_max_50 => '最大50文字';

  @override
  String get host_label => 'ホスト / IPアドレス';

  @override
  String get host_required => 'ホストは必須です';

  @override
  String get port_label => 'ポート';

  @override
  String get port_required => 'ポートは必須です';

  @override
  String get port_invalid => '数値である必要があります';

  @override
  String get port_range => '有効なポート番号（1-65535）を入力してください';

  @override
  String get api_key_required => 'APIキー *';

  @override
  String get api_key_optional => 'APIキー（オプション）';

  @override
  String get api_key_required_openrouter => 'OpenRouterにはAPIキーが必要です';

  @override
  String get api_key_required_requesty => 'RequestyにはAPIキーが必要です';

  @override
  String get api_key_required_standard_compute =>
      'Standard ComputeにはAPIキーが必要です';

  @override
  String get api_key_required_quicksilver_pro => 'QuickSilver ProにはAPIキーが必要です';

  @override
  String get api_key_format => 'OpenRouterのAPIキーは sk- で始まります';

  @override
  String get my_server_hint => 'マイサーバー';

  @override
  String get name_length_validation => '名前は50文字以内にする必要があります';

  @override
  String get host_valid => '有効なホスト名またはIPアドレスを入力してください';

  @override
  String get api_key_hint_openrouter => 'sk-...';

  @override
  String get api_key_hint_requesty => 'rqsty-...';

  @override
  String get api_key_hint_standard_compute => 'sk_live_...';

  @override
  String get api_key_hint_quicksilver_pro => 'sk-...';

  @override
  String get api_key_hint_generic => '認証が必要なサーバー用';

  @override
  String get update_server => 'サーバーを更新';

  @override
  String get save_server => 'サーバーを保存';

  @override
  String get server_updated => 'サーバーを更新しました';

  @override
  String get server_added => 'サーバーを追加しました';

  @override
  String get download_model_title => 'モデルのダウンロード';

  @override
  String get download_model_desc =>
      'ダウンロードするモデルを選択してください。\nモデルはデバイス上でローカルに実行されます。';

  @override
  String get no_model_downloaded_title => 'モデルがダウンロードされていません';

  @override
  String get no_model_downloaded_desc =>
      'デバイス上の AI を使うには、少なくとも 1 つのモデルをダウンロードするか選択する必要があります。今すぐモデルを選ぶか、スキップして後で設定からダウンロードできます。';

  @override
  String get choose_a_model => 'モデルを選択';

  @override
  String get skip_for_now => '今はスキップ';

  @override
  String get download_in_progress_title => 'ダウンロード中';

  @override
  String get download_in_progress_desc =>
      'モデルをダウンロードしています。完了まで待つか、バックグラウンドで続けながら先に進めます。';

  @override
  String get wait_for_download => '待つ';

  @override
  String get continue_anyway => 'このまま続ける';

  @override
  String get download_model_required_hint =>
      'デバイス上でチャットするには、モデルを 1 つ以上ダウンロードしてください。';

  @override
  String get on_device_android_only => 'ローカル推論は現在Androidのみで利用可能です。';

  @override
  String get total_ram => '合計 RAM';

  @override
  String get available => '利用可能';

  @override
  String ram_min_required(String fileSize) {
    return '最低 $fileSize GB RAM';
  }

  @override
  String download_progress(String percent, String speed) {
    return '$percent% • $speed';
  }

  @override
  String eta_label(String eta) {
    return '残り時間: $eta';
  }

  @override
  String paused_progress(String percent) {
    return '一時停止中 - $percent%';
  }

  @override
  String ram_warning_body_download(String ram, String totalMemory) {
    return 'このモデルは少なくとも $ram GB のRAMを必要としますが、お使いのデバイスのRAMは $totalMemory です。正常に動作しないか、アプリがクラッシュする原因になる可能性があります。';
  }

  @override
  String ram_warning_body_load(String availableRAM, String ram) {
    return 'デバイスの利用可能RAMは $availableRAM ですが、このモデルは少なくとも $ram GB を推奨しています。ロードに失敗するか、不安定になる可能性があります。';
  }

  @override
  String get choose_theme => 'テーマの選択';

  @override
  String get choose_theme_desc => 'アプリの外観をパーソナライズします。この設定は後からいつでも変更できます。';

  @override
  String get theme_card_system => 'システム';

  @override
  String get theme_card_system_sub => 'デバイスの設定に合わせる';

  @override
  String get theme_card_light => 'ライト';

  @override
  String get theme_card_light_sub => 'クリーンで明るい外観';

  @override
  String get theme_card_dark => 'ダーク';

  @override
  String get theme_card_dark_sub => '目に優しい外観';

  @override
  String get theme_card_claude => 'Claude';

  @override
  String get theme_card_claude_sub => '温かみのあるピーチ調のテーマ';

  @override
  String get stay_updated => '最新情報を維持';

  @override
  String get stay_updated_desc => 'AIモデルのダウンロード完了時や、長時間実行タスクの完了時に通知を受け取ります。';

  @override
  String get notification_benefit_downloads => 'モデルのダウンロード進捗';

  @override
  String get notification_benefit_completions => '生成の完了';

  @override
  String get notification_benefit_background => 'バックグラウンドタスクのステータス';

  @override
  String get allow_notifications => '通知を許可する';

  @override
  String get servers_title => 'サーバー';

  @override
  String get no_servers_yet => 'サーバーがありません';

  @override
  String get no_servers_desc => 'AIモデルとチャットを開始するには、最初のサーバーを追加してください。';

  @override
  String get add_server => 'サーバーを追加';

  @override
  String switched_to_server(String name) {
    return '$name に切り替えました';
  }

  @override
  String get edit_server => 'サーバーを編集';

  @override
  String get add_server_title => 'サーバーを追加';

  @override
  String get server_type_label => 'サーバータイプ';

  @override
  String get server_icon_label => 'サーバーアイコン';

  @override
  String get default_icon => 'デフォルトアイコン';

  @override
  String get server_type_lm_studio_display => 'LM Studio';

  @override
  String get server_type_openai_display => 'OpenAI 互換';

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
  String get server_type_on_device_display => 'ローカル';

  @override
  String get server_address_openrouter => 'openrouter.ai';

  @override
  String get server_address_requesty => 'router.requesty.ai';

  @override
  String get server_address_standard_compute => 'api.stdcmpt.com';

  @override
  String get server_address_quicksilver_pro => 'api.quicksilverpro.io';

  @override
  String get server_address_on_device => 'ローカル推論';

  @override
  String server_address_format(String host, String port) {
    return '$host:$port';
  }

  @override
  String get default_badge => 'デフォルト';

  @override
  String get set_as_default => 'デフォルトに設定';

  @override
  String get select_icon => 'アイコンを選択';

  @override
  String get select_icon_desc => 'サーバーのアイコンを選択してください';

  @override
  String get search_icons_hint => 'アイコンを検索...';

  @override
  String get server_icon_stack => 'サーバースタック';

  @override
  String get server_icon_stack2 => 'サーバースタック 02';

  @override
  String get server_icon_stack3 => 'サーバースタック 03';

  @override
  String get server_icon_cloud => 'クラウド';

  @override
  String get server_icon_cloud_server => 'クラウドサーバー';

  @override
  String get server_icon_mcp => 'MCP サーバー';

  @override
  String get server_icon_database => 'データベース';

  @override
  String get server_icon_database1 => 'データベース 01';

  @override
  String get server_icon_database2 => 'データベース 02';

  @override
  String get server_icon_cpu => 'CPU';

  @override
  String get server_icon_chip => 'チップ';

  @override
  String get server_icon_chip2 => 'チップ 02';

  @override
  String get server_icon_computer => 'コンピューター';

  @override
  String get server_icon_laptop => 'ノートパソコン';

  @override
  String get server_icon_terminal => 'コンピューターターミナル';

  @override
  String get server_icon_code => 'コード';

  @override
  String get server_icon_ai_brain => 'AI ブレイン';

  @override
  String get server_icon_ai_brain2 => 'AI ブレイン 02';

  @override
  String get server_icon_ai_cloud => 'AI クラウド';

  @override
  String get server_icon_ai_network => 'AI ネットワーク';

  @override
  String get server_icon_ai_chat => 'AI チャット';

  @override
  String get server_icon_cellular => 'モバイルネットワーク';

  @override
  String get server_icon_plug1 => 'プラグ 01';

  @override
  String get server_icon_plug2 => 'プラグ 02';

  @override
  String get server_icon_bot => 'ボット';

  @override
  String get server_icon_bot2 => 'ボット 02';

  @override
  String get server_icon_robotic => 'ロボット';

  @override
  String get server_icon_rocket => 'ロケット';

  @override
  String get server_icon_star => 'スター';

  @override
  String get server_icon_settings1 => '設定 01';

  @override
  String get server_icon_settings2 => '設定 02';

  @override
  String get server_icon_home1 => 'ホーム 01';

  @override
  String get server_icon_home2 => 'ホーム 02';

  @override
  String get server_icon_folder1 => 'フォルダ 01';

  @override
  String get server_icon_folder2 => 'フォルダ 02';

  @override
  String get server_icon_file1 => 'ファイル 01';

  @override
  String get server_icon_lock => 'ロック';

  @override
  String get server_icon_key => 'キー 01';

  @override
  String get server_icon_link => 'リンク 01';

  @override
  String get server_icon_globe => '地球儀';

  @override
  String get server_icon_api => 'API';

  @override
  String get server_icon_arrow_right => '右矢印 01';

  @override
  String get server_icon_check => 'チェックマーク';

  @override
  String get server_icon_alert => '警告マーク';

  @override
  String get server_icon_info => '情報マーク';

  @override
  String get server_icon_zap => '稲妻マーク';

  @override
  String get server_icon_cloud_upload => 'クラウドアップロード';

  @override
  String get server_icon_cloud_download => 'クラウドダウンロード';

  @override
  String get server_icon_refresh => '更新';

  @override
  String get server_icon_hard_drive => 'ハードドライブ';

  @override
  String get server_icon_drive => 'ドライブ';

  @override
  String get personas_title => 'ペルソナ';

  @override
  String get persona_category_general => '全般';

  @override
  String get persona_category_coding => 'コーディング';

  @override
  String get persona_category_education => '教育';

  @override
  String get persona_category_creative => 'クリエイティブ';

  @override
  String get persona_builtin_section => 'プリセット';

  @override
  String get persona_my_section => 'マイペルソナ';

  @override
  String get clone_edit => '複製して編集';

  @override
  String get builtin_badge => 'プリセット';

  @override
  String get no_personas_found => 'ペルソナが見つかりません';

  @override
  String get no_personas_desc => '最初のペルソナを作成して、AIの動作をカスタマイズしましょう。';

  @override
  String get edit_persona => 'ペルソナを編集';

  @override
  String get create_persona => 'ペルソナを作成';

  @override
  String get create_persona_button => '作成';

  @override
  String get emoji_label => '絵文字';

  @override
  String get name_label => '名前';

  @override
  String get my_persona_hint => 'マイペルソナ';

  @override
  String get category_label => 'カテゴリ';

  @override
  String get description_optional => '説明（オプション）';

  @override
  String get description_hint => 'このペルソナの役割について...';

  @override
  String get system_prompt => 'システムプロンプト';

  @override
  String character_count_max(int currentLen) {
    return '$currentLen/4000';
  }

  @override
  String get no_prompt_placeholder => 'プロンプトがまだありません...';

  @override
  String get prompt_hint => 'あなたは親切なアシスタントです...';

  @override
  String get prompt_required => 'システムプロンプトは必須です';

  @override
  String get prompt_max_chars => '最大4000文字';

  @override
  String prompt_length_warning(int count) {
    return '長いプロンプト（$count文字）はモデルのコンテキストウィンドウをより多く消費し、小さいモデルでは応答が遅くなったりエラーが発生したりすることがあります。';
  }

  @override
  String get advanced_settings => '詳細設定';

  @override
  String get temperature_label => '温度（0.0-2.0）';

  @override
  String get top_p_label => 'Top P（0.0-1.0）';

  @override
  String get temp_hint => '0.7';

  @override
  String get top_p_hint => '0.9';

  @override
  String get range_0_2 => '0.0-2.0';

  @override
  String get range_0_1 => '0.0-1.0';

  @override
  String get persona_updated => 'ペルソナを更新しました';

  @override
  String get persona_created => 'ペルソナを作成しました';

  @override
  String get tts_models_title => '音声合成モデル';

  @override
  String get always_available => 'いつでも利用可能';

  @override
  String get tts_system_desc =>
      'デバイスの内蔵音声合成エンジンを使用します。\nダウンロードは不要です。音声の選択はデバイスのシステム設定を使用します。';

  @override
  String get downloading_status => 'ダウンロード中...';

  @override
  String tts_kitten_desc(String size) {
    return '8つの表現力豊かな音声を備えた超高速ニューラル音声合成。\nダウンロードサイズ: $size。';
  }

  @override
  String tts_piper_desc(String size) {
    return '2つの表現力豊かな音声を備えた高速オフラインPiper音声。\n音声ごとに $size のダウンロードが必要です。';
  }

  @override
  String tts_kokoro_desc(String size) {
    return 'Most natural offline voices with 11 English voices.\nRequires $size download.';
  }

  @override
  String engine_spec(String sizeMb, String ramMb, int voiceCount) {
    return '$sizeMb MB · $ramMb MB RAM · $voiceCount 音声';
  }

  @override
  String get on_device_models_title => 'ローカルモデル';

  @override
  String get settings_huggingface_token => 'Hugging Faceトークン（任意）';

  @override
  String get settings_huggingface_token_desc =>
      '制限付きモデル（例: Gemma）でのみ必要です。トークンは huggingface.co/settings/tokens で取得できます。';

  @override
  String get settings_huggingface_token_set => 'トークンを保存しました';

  @override
  String get settings_huggingface_token_cleared => 'トークンを消去しました';

  @override
  String get model_requires_huggingface_token => 'Hugging Faceトークンが必要です';

  @override
  String get model_missing_huggingface_token =>
      'このモデルはHugging Faceで制限されています。ダウンロードするには、設定 → 端末内推論 にトークンを追加してください。';

  @override
  String get set_huggingface_token => 'トークンを設定';

  @override
  String get clear_huggingface_token => 'クリア';

  @override
  String get edit_huggingface_token_dialog_title => 'Hugging Faceアクセストークン';

  @override
  String get huggingface_token_dialog_hint => 'hf_…';

  @override
  String get server_type_ollama_desc => 'ローカルAIエンジン。APIキーは不要です。';

  @override
  String get server_type_on_device_desc =>
      'スマートフォン上で動作します。一部のモデルにはHugging Faceトークンが必要です。';

  @override
  String get server_type_lm_studio_desc => 'ローカルAPIサーバー。APIキーは不要です。';

  @override
  String get available_models => '利用可能なモデル';

  @override
  String get device_memory => 'デバイスのメモリ';

  @override
  String get ram_usage => 'RAM使用量';

  @override
  String get memory_healthy => '正常';

  @override
  String get memory_critical => '致命的';

  @override
  String get memory_low => '警告';

  @override
  String ram_used(String percent) {
    return '$percent% 使用中';
  }

  @override
  String get available_ram => '空き RAM';

  @override
  String get total_capacity => '合計容量';

  @override
  String get loaded_status => 'ロード済み';

  @override
  String get inference_backend => '推論バックエンド';

  @override
  String get backend_ios_notice => 'iOSではCPUバックエンドのみ利用可能です。';

  @override
  String get backend_cpu_desc => 'すべてのデバイスで動作します。互換性が最も高いです。';

  @override
  String get backend_gpu_desc => 'OpenCL アクセラレーション。サポートされているデバイスで高速に動作します。';

  @override
  String get backend_npu_desc => 'ベンダー NPU (Qualcomm/MediaTek)。最も高速な推論。';

  @override
  String get select_model_title => 'モデルを選択';

  @override
  String get refresh_models => 'モデルを更新';

  @override
  String get search_models_hint => 'モデルを検索...';

  @override
  String get no_server_connected => 'サーバーが接続されていません';

  @override
  String get add_server_first => '利用可能なモデルを表示するには、まずサーバーを追加してください。';

  @override
  String get failed_load_models => 'モデルの読み込みに失敗しました';

  @override
  String get no_models_available => '利用可能なモデルはありません';

  @override
  String no_models_match(String searchQuery) {
    return '「$searchQuery」に一致するモデルはありません';
  }

  @override
  String model_load_failed(String error) {
    return 'モデルの読み込みに失敗しました: $error';
  }

  @override
  String model_unloaded_ollama(String name) {
    return 'キープアライブ時間を経過すると $name がアンロードされます';
  }

  @override
  String model_unloaded_success(String name) {
    return '$name を正常にアンロードしました';
  }

  @override
  String model_unload_failed(String error) {
    return 'モデルのアンロードに失敗しました: $error';
  }

  @override
  String get unload_from_server => 'サーバーからアンロード';

  @override
  String context_chip(String ctx) {
    return '$ctx コンテキスト';
  }

  @override
  String get unload_all_models => 'すべてのモデルをアンロード';

  @override
  String loaded_models_count(int count) {
    return '$count 個のモデルがロード済み';
  }

  @override
  String get all_models_unloaded => 'すべてのモデルがアンロードされました';

  @override
  String get branch_chat => 'チャットを分岐';

  @override
  String get branch_chat_desc => 'このメッセージから新しいチャットを作成';

  @override
  String get edit_assistant_message_desc => 'アシスタントメッセージの内容を編集';

  @override
  String switch_to_model(String modelName, Object model) {
    return 'モデル $model に切り替え';
  }

  @override
  String download_notification_title(String modelName) {
    return '$modelName をダウンロード中...';
  }

  @override
  String get download_complete_notification => 'ダウンロード完了！';

  @override
  String download_complete_body(String modelName) {
    return '$modelName のダウンロードが正常に完了しました。';
  }

  @override
  String download_failed_notification(String error) {
    return 'ダウンロード失敗: $error';
  }

  @override
  String download_failed_body(String modelName) {
    return '$modelName のダウンロードに失敗しました。';
  }

  @override
  String get engine_name_system => 'システム音声合成';

  @override
  String get engine_tagline_system => 'デバイス内蔵エンジン';

  @override
  String get engine_name_kitten => 'Kitten TTS';

  @override
  String get engine_tagline_kitten => '高速ニューラル音声合成';

  @override
  String get engine_name_sherpa => 'Sherpa ONNX VITS';

  @override
  String get engine_tagline_sherpa => 'オフライン Piper 音声';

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
  String get voice_lessac => 'Lessac (米国)';

  @override
  String get voice_ryan => 'Ryan (米国)';

  @override
  String get model_qwen_3 => 'Qwen 3 0.6B';

  @override
  String get model_qwen_3_desc => '最小の汎用チャットモデル。高速な応答と低メモリ使用が特徴です。';

  @override
  String get model_license_apache => 'Apache-2.0';

  @override
  String get model_qwen_25 => 'Qwen 2.5 1.5B Instruct';

  @override
  String get model_qwen_25_desc => '品質とサイズのバランスが取れたモデル。一般的な会話に適しています。';

  @override
  String get model_deepseek => 'DeepSeek R1 Distill Qwen 1.5B';

  @override
  String get model_deepseek_desc => '推論・思考プロセス（CoT）モデル。論理的なタスクに最適です。';

  @override
  String get model_license_mit => 'MIT';

  @override
  String get model_gemma => 'Gemma 4 E2B Instruct';

  @override
  String get model_gemma_desc => 'Googleのフラッグシップモデル。最高品質ですが、より多くのRAMが必要です。';

  @override
  String export_header(String date) {
    return '*LocalMindからエクスポート — $date*';
  }

  @override
  String get export_role_user => '## 👤 ユーザー';

  @override
  String get export_role_assistant => '## 🤖 アシスタント';

  @override
  String get export_role_system => '## ⚙️ システム';

  @override
  String get export_role_tool => '## 🔧 ツール';

  @override
  String get export_text_user => '[ユーザー]';

  @override
  String get export_text_assistant => '[アシスタント]';

  @override
  String get export_text_system => '[システム]';

  @override
  String get export_text_tool => '[ツール]';

  @override
  String get export_label_user => 'ユーザー';

  @override
  String get export_label_assistant => 'アシスタント';

  @override
  String get export_label_system => 'システム';

  @override
  String get export_label_tool => 'ツール';

  @override
  String get select_model_hint => 'モデルを選択してチャットを開始';

  @override
  String get test_notification_title => 'テスト通知';

  @override
  String get test_notification_body => 'これはモデルのダウンロード進捗用のテスト通知です。';

  @override
  String get tts_supports_background => 'ネイティブオーディオとしてバックグラウンド再生をサポート';

  @override
  String get tts_other_services_background_note =>
      '注意: 他のTTSサービスはネイティブオーディオとしてバックグラウンド再生をサポートしています。';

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
  String get gguf_vision_projector => 'ビジョンプロジェクター';

  @override
  String get gguf_attach_projector => 'ビジョンプロジェクターを追加';

  @override
  String get gguf_change_projector => 'ビジョンプロジェクターを変更';

  @override
  String get gguf_remove_projector => 'プロジェクターを削除';

  @override
  String get gguf_projector_attached => 'ビジョンプロジェクターを追加しました';

  @override
  String get gguf_projector_removed => 'ビジョンプロジェクターを削除しました';

  @override
  String gguf_projector_auto_detected(String name) {
    return 'ビジョンプロジェクターを自動検出してリンクしました: $name';
  }

  @override
  String get gguf_is_projector_file =>
      '選択したファイルはビジョンプロジェクター（mmproj）で、単体のモデルではありません。';

  @override
  String get gguf_projector_url_label => 'ビジョンプロジェクターの URL（mmproj、任意）';

  @override
  String get gguf_projector_url_hint =>
      'https://huggingface.co/.../mmproj-...gguf';

  @override
  String get gguf_vision_not_supported_error =>
      '現在のモデルは画像添付に対応していません。ビジョンプロジェクター（mmproj）を追加するか、画像対応モデルを選択してください。';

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
  String get model_favorite_toggle => 'お気に入りの切り替え';

  @override
  String get model_set_default => 'デフォルトモデルに設定';

  @override
  String get model_clear_default => 'デフォルトモデルから解除';

  @override
  String get model_default_badge => 'デフォルト';

  @override
  String get model_note_label => 'メモ';

  @override
  String get model_note_hint => 'このモデル用の非公開メモを追加...';

  @override
  String get model_update_available => 'Update available';

  @override
  String get model_update_button => 'Update';

  @override
  String get unload_models_before_load => 'ロード前にモデルをアンロード';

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
  String get temp_chat_keyboard_incognito => '一時的なチャットでのシークレットキーボード';

  @override
  String get temp_chat_keyboard_incognito_desc =>
      '一時的なチャットの実行中、システムキーボードに入力履歴を保存しないよう要求します';

  @override
  String get resume_last_chat => '前回のチャットを再開';

  @override
  String get resume_last_chat_desc => '起動時に自動的に前回の有効な会話を開く';

  @override
  String get export_all_data => 'すべてのデータをエクスポート';

  @override
  String get import_all_data => 'すべてのデータをインポート';

  @override
  String get export_data_success => 'データのエクスポートに成功しました';

  @override
  String get import_data_success => 'データのインポートに成功しました';

  @override
  String import_data_failed(String error) {
    return 'データのインポートに失敗しました';
  }

  @override
  String get import_data_confirm =>
      'これにより、現在のすべてのデータがインポートされたデータに置き換わります。続行しますか？';

  @override
  String get import_settings_confirm =>
      'これにより、現在の設定がインポートされた設定に置き換わります。続行しますか？';

  @override
  String get export_conversations => '会話をエクスポート';

  @override
  String get import_conversations => '会話をインポート';

  @override
  String get export_personas => 'ペルソナをエクスポート';

  @override
  String get import_personas => 'ペルソナをインポート';

  @override
  String get export_settings => '設定をエクスポート';

  @override
  String get import_settings => '設定をインポート';

  @override
  String get export_all_zip => 'すべてエクスポート (ZIP)';

  @override
  String get import_all_zip => 'すべてインポート (ZIP)';

  @override
  String get duplicate_chat => 'チャットを複製';

  @override
  String get duplicate_chat_success => 'チャットの複製に成功しました';

  @override
  String get move_to_folder => 'フォルダーに移動';

  @override
  String get remove_from_folder => 'フォルダーから削除';

  @override
  String get create_folder => 'フォルダーを作成';

  @override
  String get new_folder => '新規フォルダー';

  @override
  String get folder_name_hint => 'フォルダー名を入力...';

  @override
  String get all_chats => 'すべてのチャット';

  @override
  String get unfiled_chats => '未分類のチャット';

  @override
  String get create => '作成';

  @override
  String get server_path_prefix_label => 'サーバーパス接頭辞';

  @override
  String get server_path_prefix_hint => 'サーバーAPIパスのオプション接頭辞 (例: /v1)';

  @override
  String get search_message_contents => 'メッセージ内容を検索...';

  @override
  String get message_search_results => 'メッセージ検索結果';

  @override
  String get saved_messages_title => '保存されたメッセージ';

  @override
  String get nav_saved_messages => '保存メッセージ';

  @override
  String get saved_messages_empty => '保存されたメッセージはまだありません';

  @override
  String get save_message => 'メッセージを保存';

  @override
  String get message_saved => 'メッセージが保存されました';

  @override
  String token_count(int count) {
    return 'トークン: $count';
  }

  @override
  String estimated_token_count(int count) {
    return '推定トークン: $count';
  }

  @override
  String get test_tts_section_title => '音声合成テスト';

  @override
  String get test_tts_hint => '音声をテストするには何か入力してください...';

  @override
  String get test_speak_button => '発話';

  @override
  String get scroll_to_bottom => '一番下までスクロール';

  @override
  String get generate_ai_response => 'AIの回答を生成';

  @override
  String get no_response => '回答なし';

  @override
  String get export => 'エクスポート';

  @override
  String get import => 'インポート';

  @override
  String get conversations_label => '会話';

  @override
  String get personas_label => 'ペルソナ';

  @override
  String get settings_label => '設定';

  @override
  String get export_conversation => '会話をエクスポート';

  @override
  String get tts_process_markdown => 'Markdown処理';

  @override
  String get tts_process_markdown_desc => '読み上げる前に**太字**などの装飾タグを取り除く';

  @override
  String get tts_skip_seconds => 'スキップ秒数';

  @override
  String get tts_skip_seconds_desc => '音声プレイヤーで前後にスキップする時間';

  @override
  String tts_skip_seconds_value(int seconds) {
    return '$seconds秒';
  }

  @override
  String get preview_system_prompts => 'システムプロンプトのプレビュー';

  @override
  String get welcome_message_1 => 'こんにちは！私はローカルAIアシスタントです。';

  @override
  String get welcome_message_2 => '何でも質問してください。準備はいつでもできています。';

  @override
  String get welcome_message_3 => 'データはローカルで処理され、デバイスの外に出ることはありません。';

  @override
  String get welcome_message_4 =>
      '開始するには、上部のバーからモデルを選択するか、モデル管理セクションで新しいモデルを追加してください。';

  @override
  String get temporary_chat => '一時的なチャット';

  @override
  String get temporary_chat_desc => 'このチャット内のメッセージは履歴に保存されません';

  @override
  String get temporary_chat_banner => '一時的なチャットが有効 — 履歴には保存されません';

  @override
  String get temporary_chat_save_warning_title => '一時的なチャットを保存しますか？';

  @override
  String get temporary_chat_save_warning_body =>
      'このチャットは履歴に保存されていません。今すぐ保存しますか？';

  @override
  String get save_to_history => '履歴に保存';

  @override
  String get share_conversation => '会話を共有';

  @override
  String get download_tts_audio => '音声をダウンロード';

  @override
  String get tts_download_unavailable => '音声ダウンロードは利用できません';

  @override
  String get tts_download_no_audio => 'ダウンロードする音声が生成されていません';

  @override
  String get tts_download_success => '音声が保存されました';

  @override
  String get return_to_chat => 'チャットに戻る';

  @override
  String get return_to_temp_chat => '一時チャットに戻る';

  @override
  String get insert_saved_message => '保存されたメッセージを挿入';

  @override
  String get insert_saved_message_desc => '保存されたメッセージの断片をチャットに追加します';

  @override
  String get model_info => 'モデル情報';

  @override
  String get model_name => 'モデル名';

  @override
  String get model_identifier => 'モデル識別子';

  @override
  String get model_capabilities => '機能';

  @override
  String get model_api_pricing => 'API 価格設定 (100万トークンあたり)';

  @override
  String get not_available => '利用不可';

  @override
  String get save_message_folders => 'フォルダーに保存';

  @override
  String get remove_from_saved => '保存から削除';

  @override
  String get message_already_saved => 'メッセージはすでに保存されています';

  @override
  String get stream_ttft => '初回トークン生成時間';

  @override
  String get stream_tokens_per_sec => 'トークン秒速';

  @override
  String get stream_stop_reason => '終了理由';

  @override
  String get stream_input_tokens => '入力トークン数';

  @override
  String get stream_output_tokens => '出力トークン数';

  @override
  String get stream_generation_time => '生成時間';

  @override
  String get stream_cost => 'Cost';

  @override
  String reply_cost_tooltip(String cost) {
    return 'Estimated cost: $cost';
  }

  @override
  String get attach_image => '画像を添付';

  @override
  String get attach_text_document => 'テキストファイルを添付';

  @override
  String get attach_shortcut_camera => 'カメラ';

  @override
  String get attach_shortcut_images => '写真';

  @override
  String get attach_shortcut_documents => 'ファイル';

  @override
  String get attach_shortcut_saved => '保存済み';

  @override
  String get add_attachment => '添付ファイルを追加';

  @override
  String get add_to_chat => 'チャットに追加';

  @override
  String get choose_what_to_attach => '何を追加しますか？';

  @override
  String get choose_attachment_subtitle => 'メッセージに添付するソースを選択してください';

  @override
  String get photo_permission_denied => '写真のアクセス許可が拒否されました';

  @override
  String get select_model_prompt => 'モデルを選択';

  @override
  String get characters_label => '文字数';

  @override
  String get exit_temporary_chat_title => '一時チャットを終了しますか？';

  @override
  String get exit_temporary_chat_body => 'これにより、現在の会話が完全に削除されます。続行しますか？';

  @override
  String get saved_message_temp_snap_unavailable =>
      '一時チャットではメッセージのスナップショットは利用できません';

  @override
  String get filter_title => 'チャットを絞り込み';

  @override
  String get filter_pinned => 'ピン留め済み';

  @override
  String get filter_archived => 'アーカイブ済み';

  @override
  String get filter_temp_chats => '一時チャット';

  @override
  String get filter_user_messages => 'ユーザーのメッセージ';

  @override
  String get filter_assistant_messages => 'アシスタントのメッセージ';

  @override
  String get archive_chat => 'チャットをアーカイブ';

  @override
  String get unarchive_chat => 'アーカイブを解除';

  @override
  String conversation_message_count(int count) {
    return '$count 件のメッセージ';
  }

  @override
  String conversation_character_count(int count) {
    return '$count 文字';
  }

  @override
  String get generate_title_with_ai => 'AIでタイトルを自動生成';

  @override
  String get generating_title => 'タイトルを生成中...';

  @override
  String get generate_title_failed => 'タイトルを生成できませんでした';

  @override
  String get lm_studio_model_browser_title => 'モデルブラウザー';

  @override
  String get lm_studio_model_search_hint => 'モデルを検索...';

  @override
  String get lm_studio_staff_picks => 'スタッフのおすすめ';

  @override
  String get lm_studio_community_models => 'コミュニティモデル';

  @override
  String get lm_studio_no_models => 'モデルが見つかりませんでした';

  @override
  String lm_studio_models_count(int count) {
    return '$count 個のモデル';
  }

  @override
  String get lm_studio_browse_models => 'LM Studioでモデルを探す';

  @override
  String get lm_studio_model_search => 'モデル検索';

  @override
  String get lm_studio_downloads_title => 'ダウンロード';

  @override
  String get lm_studio_choose_quant => '量子化を選択';

  @override
  String get lm_studio_use_default_quant => 'デフォルトの量子化を使用';

  @override
  String get lm_studio_recommended => '推奨';

  @override
  String get lm_studio_clear_downloads => '完了したダウンロードをクリア';

  @override
  String get lm_studio_no_downloads => 'アクティブなダウンロードはありません';

  @override
  String get lm_studio_downloads_disclaimer =>
      'モデルのダウンロードはHugging Faceから直接行われます。';

  @override
  String get lm_studio_staff_pick => '注目のモデル';

  @override
  String get lm_studio_params => 'パラメータ';

  @override
  String get lm_studio_arch => 'アーキテクチャ';

  @override
  String get lm_studio_domain => 'ドメイン';

  @override
  String get lm_studio_format => 'フォーマット';

  @override
  String get lm_studio_vision => 'ビジョン';

  @override
  String get lm_studio_tool_use => 'ツール利用';

  @override
  String get lm_studio_reasoning => '推論';

  @override
  String get openrouter_pricing_free => '無料';

  @override
  String openrouter_pricing_tooltip(String input, String output) {
    return '入力 $input / 出力 $output (100万トークンあたり)';
  }

  @override
  String get lm_studio_download_options => 'ダウンロードオプション';

  @override
  String get lm_studio_download => 'ダウンロード';

  @override
  String lm_studio_download_size(String size) {
    return 'ダウンロードサイズ';
  }

  @override
  String lm_studio_downloading_percent(int percent) {
    return 'ダウンロード中: $percent%';
  }

  @override
  String get lm_studio_readme_unavailable => 'このモデルのREADMEは利用できません。';

  @override
  String get lm_studio_full_gpu_offload => 'フルGPUオフロード可能';

  @override
  String get lm_studio_partial_gpu_offload => '部分GPUオフロード可能';

  @override
  String get lm_studio_likely_too_large => 'サイズが大きすぎる可能性があります';

  @override
  String get lm_studio_available_ram_gb => '空きRAM容量 (GB, 任意)';

  @override
  String get lm_studio_available_vram_gb => '空きVRAM容量 (GB, 任意)';

  @override
  String get lm_studio_memory_settings_title => '推奨用メモリ設定';

  @override
  String get lm_studio_memory_settings_desc =>
      'モデルブラウザーでモデルがお使いのデバイスに収まるかどうかを判断するために使用されます。';

  @override
  String get think_button_label => '思考';

  @override
  String get thinking_mode_title => '思考モード';

  @override
  String get reasoning_effort_low => '低';

  @override
  String get reasoning_effort_medium => '中';

  @override
  String get reasoning_effort_high => '高';

  @override
  String get reasoning_effort_minimal => '最小';

  @override
  String get reasoning_effort_xhigh => '極高';

  @override
  String get reasoning_effort_max => '最大';

  @override
  String get reasoning_effort_off => 'オフ';

  @override
  String get could_not_read_file => 'ファイルを読み込めませんでした';

  @override
  String get server_offline => 'サーバーがオフラインです';

  @override
  String get could_not_establish_connection =>
      'サーバーへの接続を確立できませんでした。サーバーが稼働していること、およびホスト/ポートの設定が正しいことを確認してください。';

  @override
  String get retry_connection => '接続を再試行';

  @override
  String get tokens_label => 'トークン';

  @override
  String get enter_context_length => 'コンテキスト長を入力...';

  @override
  String get openrouter_disclosure =>
      'このプロバイダーに接続すると、チャットメッセージと入力がそのサーバーに送信されます。LocalMindはお客様の会話を追跡または保存することはありません。';

  @override
  String get requesty_disclosure =>
      'このプロバイダーに接続すると、チャットメッセージと入力がそのサーバーに送信されます。LocalMindはお客様の会話を追跡または保存することはありません。';

  @override
  String get standard_compute_disclosure =>
      'このプロバイダーに接続すると、チャットメッセージと入力がそのサーバーに送信されます。LocalMindはお客様の会話を追跡または保存することはありません。';

  @override
  String get quicksilver_pro_disclosure =>
      'このプロバイダーに接続すると、チャットメッセージと入力がそのサーバーに送信されます。LocalMindはお客様の会話を追跡または保存することはありません。';

  @override
  String get welcome_message_cloud => 'メッセージは接続されたプロバイダーに送信されます。';

  @override
  String get privacy_policy => 'プライバシーポリシー';

  @override
  String get cloud_sync => 'S3クラウド同期';

  @override
  String get cloud_sync_description => 'お使いのS3互換サーバーへのエンドツーエンド暗号化同期';

  @override
  String get cloud_sync_endpoint => 'エンドポイントURL';

  @override
  String get cloud_sync_bucket => 'バケット';

  @override
  String get cloud_sync_region => 'リージョン';

  @override
  String get cloud_sync_prefix => 'プレフィックス';

  @override
  String get cloud_sync_access_key => 'アクセスキーID';

  @override
  String get cloud_sync_secret_key => 'シークレットアクセスキー';

  @override
  String get cloud_sync_session_token => 'セッショントークン（任意）';

  @override
  String get cloud_sync_passphrase => '暗号化パスフレーズ';

  @override
  String get cloud_sync_confirm_passphrase => 'パスフレーズを確認';

  @override
  String get cloud_sync_path_style => 'パス形式のアドレス指定を使用';

  @override
  String get cloud_sync_allow_http => '安全でないHTTPを許可';

  @override
  String get cloud_sync_http_warning =>
      'HTTPではリクエスト情報と認証情報がネットワークに公開されます。信頼できるローカルS3サーバーでのみ使用してください。';

  @override
  String get cloud_sync_test => '接続をテスト';

  @override
  String get cloud_sync_enable => '暗号化同期を有効化';

  @override
  String get cloud_sync_now => '今すぐ同期';

  @override
  String get cloud_sync_disconnect => 'このデバイスを切断';

  @override
  String get cloud_sync_last_synced => '最終同期';

  @override
  String get cloud_sync_never => '未実行';

  @override
  String get cloud_sync_conflicts => '保持された競合';

  @override
  String get cloud_sync_passphrase_mismatch => 'パスフレーズが一致しません';

  @override
  String get crash_report_title => '問題が発生しました';

  @override
  String get crash_report_stack_trace => 'スタックトレース';

  @override
  String get crash_report_tap_to_expand => 'タップして展開';

  @override
  String get crash_report_button => 'このクラッシュを報告';

  @override
  String get crash_try_again => '再試行';

  @override
  String get crash_report_empty_stack => '<空>';

  @override
  String get crash_report_disclaimer =>
      '報告すると、診断情報があらかじめ入力された状態で GitHub が開きます。自動送信はされません。送信前に機密性の高い内容を削除してください。';

  @override
  String get crash_report_copied => 'クリップボードにコピーしました';

  @override
  String get report_a_problem => '問題を報告';

  @override
  String get rename_folder => 'フォルダ名を変更';

  @override
  String get delete_folder => 'フォルダを削除';

  @override
  String get delete_folder_title => 'フォルダを削除しますか？';

  @override
  String delete_folder_body(String name) {
    return '「$name」を削除してもよろしいですか？フォルダ内の会話や保存済みメッセージは「未分類」に戻されます。この操作は元に戻せません。';
  }

  @override
  String get folder_name_required => 'フォルダ名を入力してください';

  @override
  String get model_required_toast => '最初にモデルを選択する必要があります';

  @override
  String get settings_concise_voice_responses => '簡潔な音声モード応答';

  @override
  String get settings_concise_voice_responses_desc =>
      '音声モードでのLLMの応答を短く（短い1段落）保ち、フォローアップの質問を行います。';

  @override
  String get s3_connection_succeeded => 'S3 接続に成功しました。';

  @override
  String failed_to_open_url(String error) {
    return 'URL を開くことができませんでした: $error';
  }

  @override
  String failed_to_copy(String error) {
    return 'コピーに失敗しました: $error';
  }

  @override
  String get file_explorer_not_found =>
      'ファイルエクスプローラーが見つかりません。デバイスにファイル管理アプリがインストールされ、有効になっていることを確認してください。';

  @override
  String export_data_failed(String error) {
    return 'バックアップのエクスポートに失敗しました: $error';
  }

  @override
  String file_pick_failed(String error) {
    return 'ファイルを選択できませんでした: $error';
  }

  @override
  String image_pick_failed(String error) {
    return '画像を選択できませんでした: $error';
  }

  @override
  String get calendar_access => 'カレンダーへのアクセス';

  @override
  String get calendar_access_desc => 'AI にカレンダーの予定の読み取りと作成を許可する';

  @override
  String get calendar_permission_denied =>
      'カレンダーへのアクセスが許可されていません。デバイスの設定でカレンダーへのアクセスを許可してください。';

  @override
  String get location_access => '位置情報へのアクセス';

  @override
  String get location_access_desc => 'AI に場所の名前を含む現在地の取得を許可する';

  @override
  String get location_permission_denied =>
      '位置情報へのアクセスが許可されていません。デバイスの設定で位置情報へのアクセスを許可してください。';

  @override
  String get builtin_ai_not_supported => 'このデバイスでは内蔵 AI を利用できません。';

  @override
  String get builtin_ai_unsupported_desc =>
      'デバイスのハードウェアまたは OS が、デバイス上で動作するシステム AI（Gemini Nano / Apple Intelligence など）に対応していません。ダウンロード可能なモデルを選択してください。';

  @override
  String get builtin_ai_unsupported_chip => '非対応';

  @override
  String get builtin_ai_enable => '有効にする';

  @override
  String get model_reasoning_default => 'モデルのデフォルト';

  @override
  String get model_reasoning_on => 'オン';

  @override
  String get model_reasoning_help =>
      '次の応答に適用されます。モデルのチャットテンプレートが対応している場合、オフにすると思考を無効にします。';

  @override
  String get model_reasoning_save_error => '思考モードを保存できませんでした。もう一度お試しください。';

  @override
  String get on_device_engine_failed_error =>
      'オンデバイスモデルが応答しなくなりました。通常、会話がコンテキストウィンドウを超えたことが原因です。モデルを再読み込みしています。もう一度試すか、新しいチャットを開始するか、設定でコンテキスト長を増やしてください。';

  @override
  String get stt_error_no_match => '音声を認識できませんでした。タップしてもう一度お試しください。';

  @override
  String get stt_error_speech_timeout => '音声が検出されませんでした。タップしてもう一度お試しください。';

  @override
  String get stt_error_permission => 'マイクへのアクセスが拒否されました。';

  @override
  String get stt_error_busy => '音声認識が使用中です。もう一度お試しください。';

  @override
  String get stt_error_network => 'ネットワークエラーです。接続を確認してもう一度お試しください。';

  @override
  String get stt_error_audio => '録音エラーです。マイクを確認してください。';

  @override
  String get stt_error_client =>
      '音声認識サービスを開始できませんでした。音声入力アプリがインストールされ、既定の音声認識に設定されていることを確認して、もう一度お試しください。';

  @override
  String get stt_error_language => 'このデバイスの音声認識はお使いの言語に対応していません。';

  @override
  String get stt_error_unavailable =>
      'このデバイスに音声認識サービスが見つかりません。音声入力アプリ（例: FUTO Voice Input）をインストールし、既定の音声認識に設定してください。';

  @override
  String stt_error_generic(String code) {
    return '音声認識エラー: $code';
  }

  @override
  String get send_temperature_to_api => 'Temperature を送信';

  @override
  String get send_top_p_to_api => 'Top P を送信';

  @override
  String get send_sampling_params_desc =>
      'このパラメーターを受け付けないプロバイダーやモデル（一部の推論モデルなど）ではオフにしてください。リモートサーバーとのすべてのチャットに適用されます。';

  @override
  String get default_system_prompt => 'デフォルトのシステムプロンプト';

  @override
  String get default_system_prompt_desc =>
      'ペルソナもチャット固有のシステムプロンプトもないチャットで使用されます。';

  @override
  String get default_system_prompt_hint => 'あなたは親切なアシスタントです…';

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
    return '「$title」でまだ返信を生成中です。完了するとここで送信できます。タップして開く。';
  }

  @override
  String get background_generation_notice_untitled =>
      '別のチャットでまだ返信を生成中です。完了するとここで送信できます。タップして開く。';

  @override
  String background_generation_notice_info(String title) {
    return 'バックグラウンドで「$title」に返信中です。タップして開く。';
  }

  @override
  String get background_generation_notice_info_untitled =>
      'バックグラウンドで別のチャットが返信中です。タップして開く。';

  @override
  String background_generation_notice_multiple(int count) {
    return '$count件のチャットがバックグラウンドで返信中です。';
  }

  @override
  String get background_generation_chat_untitled => '無題のチャット';

  @override
  String get model_loaded_status => '読み込み済み';

  @override
  String get new_chat_title => '何でも聞いてください。';

  @override
  String get new_chat_on_device_headline => 'すべてこのスマホの中で完結します。';

  @override
  String get new_chat_on_device_detail =>
      '応答はこの端末上で生成されます。アップロードもアカウントも不要で、オフラインでも動きます。';

  @override
  String new_chat_self_hosted_headline(String server) {
    return '$server が応答します。';
  }

  @override
  String get new_chat_self_hosted_detail => 'メッセージは第三者ではなく、あなた自身のサーバーに送られます。';

  @override
  String new_chat_endpoint_detail(String server) {
    return 'メッセージは OpenAI 互換エンドポイントの $server に送信されます。';
  }

  @override
  String get new_chat_cloud_headline => 'クラウドで応答します。';

  @override
  String new_chat_router_detail(String provider) {
    return 'メッセージは $provider と、そこから振り分けられるモデル提供元に送信されます。';
  }

  @override
  String get new_chat_ollama_cloud_detail => 'メッセージは Ollama のクラウドサービスに送信されます。';

  @override
  String get new_chat_no_server_headline => 'モデルを選んで始めましょう。';

  @override
  String get new_chat_no_server_detail => 'このスマホで実行するか、サーバーに接続してください。';

  @override
  String get new_chat_works_offline => 'オフラインで動作';

  @override
  String get new_chat_no_model => 'モデルが選択されていません';

  @override
  String get new_chat_not_connected => '未接続';

  @override
  String get attach_send_as_assistant => 'アシスタントとして送信';

  @override
  String get attach_send_as_assistant_desc => 'メッセージを応答として追加します。生成は行いません。';

  @override
  String get chat_input_hint_assistant => 'アシスタントの返信を入力';

  @override
  String get settings_section_general => '一般';

  @override
  String get settings_section_chat => 'チャット';

  @override
  String get settings_section_voice => '音声';

  @override
  String get settings_section_models => 'モデル';

  @override
  String get settings_section_data => 'プライバシーとデータ';

  @override
  String get settings_search_hint => '設定を検索';

  @override
  String get settings_more_chat_options => 'その他のチャットオプション';

  @override
  String get settings_group_replies => '応答';

  @override
  String get settings_group_prompt => 'システムプロンプトとパラメータ';

  @override
  String get settings_group_composer => '入力欄';

  @override
  String get sidebar_section_chats => 'チャット';

  @override
  String get sidebar_section_models => 'モデル';

  @override
  String get sidebar_section_app => 'アプリ';

  @override
  String get add_models_button => 'モデルを追加';

  @override
  String get curated_models_title => 'おすすめモデル';

  @override
  String curated_models_count(Object count) {
    return '$count 個のモデル';
  }

  @override
  String get your_models_title => '自分のモデル';

  @override
  String your_models_count(Object count) {
    return '$count 個追加済み';
  }

  @override
  String get remove_model_from_list => 'リストから削除';

  @override
  String get delete_model_file_first => '先にモデルファイルを削除';

  @override
  String get add_model_title => 'モデルを追加';

  @override
  String get add_model_gguf_tab => 'GGUF';

  @override
  String get add_model_litert_tab => 'LiteRT';

  @override
  String get add_model_gguf_url_label => 'Hugging Face GGUF URL';

  @override
  String get add_model_litert_url_label => 'Hugging Face LiteRT URL';

  @override
  String get add_model_add_from_url => 'URL から追加';

  @override
  String get add_model_pick_local_file => 'ローカルファイルを選択';

  @override
  String get add_model_search_gguf => 'GGUF モデルを検索';

  @override
  String get add_model_search_litert => 'LiteRT モデルを検索';

  @override
  String get add_model_searching => '検索中...';

  @override
  String get add_model_search => '検索';

  @override
  String get add_model_loading_files => 'ファイルを読み込み中...';

  @override
  String get add_model_cancel => 'キャンセル';

  @override
  String add_model_files_in(Object repo) {
    return '$repo 内のファイル';
  }

  @override
  String get add_model_no_gguf_files => 'GGUF ファイルが見つかりません。';

  @override
  String get add_model_no_litert_files => 'LiteRT ファイルが見つかりません。';

  @override
  String get add_model_added => '追加済み';

  @override
  String get add_model_add => '追加';

  @override
  String get add_model_gguf_added => 'GGUF モデルを追加しました';

  @override
  String get add_model_litert_added => 'LiteRT モデルを追加しました';

  @override
  String add_model_file_added(Object name) {
    return '$name を追加しました';
  }

  @override
  String get add_model_already_added => 'モデルはすでに追加されています';

  @override
  String get model_still_stopping => 'モデルを停止しています。しばらく待ってからもう一度お試しください。';

  @override
  String get localApiTitle => 'ローカル API';

  @override
  String get localApiIntro =>
      '読み込み済みモデルを OpenAI 互換 API で他のアプリから使えます。アプリを切り替える前にサーバーを起動してください。';

  @override
  String get localApiRunning => 'ローカル API は起動中です';

  @override
  String get localApiStopped => 'サーバーは停止中です';

  @override
  String get localApiStarting => 'サーバーを起動中…';

  @override
  String get localApiStopping => 'サーバーを停止中…';

  @override
  String get localApiRotating => 'API キーを更新中…';

  @override
  String get localApiModelRequired =>
      '先にダウンロード済みの LiteRT モデルまたはインポート済みの GGUF モデルを読み込んでください。';

  @override
  String get localApiInvalidPort => '1024〜65535 のポート番号を入力してください。';

  @override
  String get localApiStartFailed =>
      'Android でサーバーを起動できませんでした。LocalMind を開いた状態でもう一度お試しください。';

  @override
  String get localApiPortUnavailable => 'このポートで待ち受けできませんでした。別のポートをお試しください。';

  @override
  String get localApiKeyFailed => 'API キーにアクセスできませんでした。';

  @override
  String get localApiModelId => 'モデル ID';

  @override
  String get localApiTextAndTools => 'テキストとツール呼び出し';

  @override
  String get localApiTextOnly => 'テキストのみ';

  @override
  String get localApiPort => 'ポート';

  @override
  String get localApiLan => 'ローカルネットワーク上の他のデバイスにアクセスを許可';

  @override
  String get localApiLanHint =>
      '信頼できるネットワークでのみ使用してください。HTTP ではプロンプトや API キーは暗号化されません。';

  @override
  String get localApiStart => 'サーバーを起動';

  @override
  String get localApiStop => 'サーバーを停止';

  @override
  String get localApiUrl => '同じデバイスで使うベース URL';

  @override
  String get localApiLanUrl => 'ローカルネットワーク用ベース URL';

  @override
  String get localApiNoLan => '利用可能なローカルネットワークアドレスがありません。';

  @override
  String get localApiKey => 'API キー';

  @override
  String get localApiShowKey => 'API キーを表示';

  @override
  String get localApiHideKey => 'API キーを隠す';

  @override
  String get localApiRotateKey => 'API キーを更新';

  @override
  String get localApiRotateHint => '現在のキーは使えなくなります。接続済みのアプリで新しいキーに更新してください。';

  @override
  String localApiCopy(String label) {
    return '$label をコピー';
  }

  @override
  String get localApiCopied => 'クリップボードにコピーしました';

  @override
  String get image_generation => '画像生成';

  @override
  String get image_model_ids => '画像モデルID';

  @override
  String get image_model_ids_hint => 'カスタムIDをカンマまたは改行で区切って入力してください。';

  @override
  String get image_generation_prompt => '作成したい画像を説明してください';

  @override
  String get image_generation_temporary =>
      '画像生成は履歴に保存されるチャットで利用できます。画像を作成するには、保存されるチャットを開始してください。';

  @override
  String get image_generation_remove_attachments => '画像を生成する前に添付ファイルを削除してください。';

  @override
  String get image_generation_unavailable =>
      'このサーバーまたはモデルは互換性のある Images API を提供していません。サーバー URL とモデル ID を確認してください。';

  @override
  String get image_generation_auth => 'API キーと、このキーで画像モデルにアクセスできるかを確認してください。';

  @override
  String get image_generation_quota =>
      'プロバイダーのレート制限または利用上限に達しました。再試行する前にアカウントを確認してください。';

  @override
  String get image_generation_rejected =>
      'プロバイダーが画像リクエストを拒否しました。プロンプトを確認して、もう一度お試しください。';

  @override
  String get image_generation_timeout =>
      '画像生成がタイムアウトしました。プロバイダーが利用可能になってからもう一度お試しください。';

  @override
  String get image_generation_invalid => 'プロバイダーから無効または未対応の画像が返されました。';

  @override
  String get image_generation_failed => '画像を生成できませんでした。接続を確認して、もう一度お試しください。';

  @override
  String get image_generation_save_failed =>
      '生成した画像を保存できませんでした。空き容量を確認して、もう一度お試しください。';

  @override
  String get image_generation_share => '画像を共有';

  @override
  String get onDeviceSearchModels => 'モデルを検索';

  @override
  String get onDeviceSearching => '検索中...';

  @override
  String get onDeviceSearch => '検索';

  @override
  String get onDeviceModelTypeBoth => '両方';

  @override
  String get onDeviceModelTypeLitert => 'LiteRT';

  @override
  String get onDeviceModelTypeGguf => 'llama.cpp（GGUF）';

  @override
  String get onDeviceModelTypeNone => 'なし';

  @override
  String get onDeviceModalityAll => 'すべて';

  @override
  String get onDeviceModalityText => 'テキスト';

  @override
  String get onDeviceModalityVision => '画像';

  @override
  String get onDeviceModalityAudio => '音声';

  @override
  String get onDeviceModalityEmbedding => '埋め込み';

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
  String get onDeviceMinParam => '最小 B';

  @override
  String get onDeviceMaxParam => '最大 B';

  @override
  String get onDeviceIncludeUnknownSizes => 'サイズ不明のモデルを含める';

  @override
  String get onDeviceSplitModels => '分割モデル';

  @override
  String get onDeviceImportFromUrl => 'URL からインポート';

  @override
  String get onDeviceImportFromDevice => 'Import from device';

  @override
  String get onDeviceAddModelFromUrl => 'URL からモデルを追加';

  @override
  String get onDeviceHuggingFaceUrl => 'Hugging Face URL';

  @override
  String get onDeviceUpdateAvailable => 'アップデートがあります';

  @override
  String get onDeviceCheckForUpdates => 'アップデートを確認';

  @override
  String get onDeviceAdded => '追加済み';

  @override
  String get onDeviceSplitModel => 'モデルを分割';

  @override
  String get onDevicePickGguf => 'GGUF を選択';

  @override
  String get onDevicePickLitert => 'LiteRT を選択';

  @override
  String onDeviceUnknownSizeHidden(int count) {
    return 'サイズ不明のモデル $count 個を非表示';
  }

  @override
  String get onDeviceSortBy => '並べ替え';

  @override
  String get onDeviceSortTrending => 'トレンド';

  @override
  String get onDeviceSortMostLikes => 'いいねが多い順';

  @override
  String get onDeviceSortMostDownloads => 'ダウンロード数が多い順';

  @override
  String get onDeviceSortRecentlyCreated => '新しく作成された順';

  @override
  String get onDeviceSortRecentlyUpdated => '最近更新された順';

  @override
  String get onDeviceSortMostParameters => 'パラメータが多い順';

  @override
  String get onDeviceSortLeastParameters => 'パラメータが少ない順';

  @override
  String get onDeviceSortParamHint => 'パラメータの並べ替えは、最もダウンロードされた100件の一致を並べ替えます';

  @override
  String get conversation_tags => 'タグ';

  @override
  String get conversation_tags_desc =>
      'チャットをトピックごとにまとめます。フォルダーに加えて、1つのチャットに複数のタグを付けられます。';

  @override
  String get conversation_tags_add_hint => 'タグを入力して Enter を押す';

  @override
  String get conversation_tags_existing => 'あなたのタグ';

  @override
  String get conversation_tags_add => 'タグを追加';

  @override
  String get conversation_tags_edit => 'タグを編集';

  @override
  String get turn_instruction_title => '次の返信への指示';

  @override
  String get turn_instruction_desc => '次のメッセージにだけ適用され、チャットのプロンプトに追加されます。';

  @override
  String get turn_instruction_hint => '例: 3つの箇条書きで答えて';

  @override
  String get turn_instruction_remove => '指示を削除';

  @override
  String get turn_instruction_chip_label => '次の返信:';

  @override
  String get read_images_on_device => 'テキスト専用モデル向けに写真を読み取る';

  @override
  String get read_images_on_device_desc =>
      '端末上のモデルが画像を扱えない場合、写真内の文字や物体をこの端末で読み取り、テキストとして送ります。データは端末の外に出ません。';

  @override
  String get web_search_title => 'ウェブ検索';

  @override
  String get web_search_enable_desc =>
      'チャットでウェブを調べられるようにします。検索語は選んだプロバイダーに送られ、ページはこの端末から取得されます。初期設定はオフです。';

  @override
  String get web_search_provider => '検索プロバイダー';

  @override
  String get web_search_searxng_url => 'SearXNG のアドレス';

  @override
  String get web_search_searxng_hint => 'https://searx.example.com';

  @override
  String get web_search_searxng_help =>
      'ご自身の SearXNG インスタンスを使います。settings.yml の search → formats で JSON 形式を有効にしてください。';

  @override
  String get web_search_api_key => 'API キー';

  @override
  String get web_search_api_key_saved => 'キーは保存済みです。置き換えるには新しいキーを入力してください。';

  @override
  String get web_search_remove_key => '保存したキーを削除';

  @override
  String get web_search_test => '検索をテスト';

  @override
  String web_search_test_ok(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '検索できました: $count 件の結果。',
      zero: '検索は成功しましたが、結果はありませんでした。',
    );
    return '$_temp0';
  }

  @override
  String web_search_test_failed(String error) {
    return '検索に失敗しました: $error';
  }

  @override
  String get web_search_tools_note =>
      'ツールを使えるモデルは、チャットでツールがオンのときに web.search と web.fetch も呼び出せます。呼び出しは毎回あなたが承認します。';

  @override
  String get attach_search_web => 'ウェブを検索';

  @override
  String get attach_search_web_desc => '返信する前にこのメッセージをオンラインで調べる';

  @override
  String get web_search_next_chip => 'このメッセージはウェブ検索オン';

  @override
  String get web_search_next_off => 'ウェブ検索をオフにする';

  @override
  String get gguf_mtp_only_file =>
      'この GGUF にはマルチトークン予測（MTP）のドラフト層しか含まれておらず、モデル本体がないため単独では実行できません。同じリポジトリからメインのモデルファイルをダウンロードしてください。';

  @override
  String get app_update_ready =>
      'アップデートをダウンロードしました。インストールするには LocalMind を再起動してください。';

  @override
  String get app_update_restart => '再起動';

  @override
  String get server_type_stable_diffusion => 'Stable Diffusion';

  @override
  String get server_type_stable_diffusion_display => 'Stable Diffusion';

  @override
  String get add_server_stable_diffusion_subtitle =>
      '--api を付けて起動した Automatic1111、Forge、または SD.Next サーバーに接続します。これらのモデルは画像チャットや画像タグで画像を生成します。';

  @override
  String get server_type_local_dream => 'Local Dream';

  @override
  String get server_type_local_dream_display => 'Local Dream';

  @override
  String get add_server_local_dream_subtitle =>
      'Connect to Local Dream on this device (127.0.0.1:8808 in Host Mode or :8081) or over LAN for NPU/GPU image generation.';

  @override
  String get stable_diffusion_options => '画像オプション';

  @override
  String get stable_diffusion_steps => 'ステップ数';

  @override
  String get stable_diffusion_width => '幅';

  @override
  String get stable_diffusion_height => '高さ';

  @override
  String get stable_diffusion_options_hint =>
      '空欄の場合は 25 ステップ、512 × 512 を使用します。';

  @override
  String get picture_tags_title => '画像タグ';

  @override
  String get picture_tags_desc =>
      'チャットモデルが [picture]説明[/picture] と書くことで返信に画像を追加できるようにします。選択した画像モデルが画像を生成します。';

  @override
  String get picture_tags_enable => '返信内の画像を生成';

  @override
  String get picture_tags_model => '画像モデル';

  @override
  String get picture_tags_choose_model => '画像モデルを選択';

  @override
  String get picture_tags_no_models =>
      '画像モデルが見つかりません。Stable Diffusion サーバーを追加するか、OpenAI 互換サーバーに画像モデル ID を追加してください。';

  @override
  String get picture_tags_model_missing =>
      '選択した画像モデルは利用できなくなりました。別のモデルを選択してください。';

  @override
  String get picture_tag_drawing => '画像を生成中…';

  @override
  String get picture_tag_failed => 'この画像を生成できませんでした。';

  @override
  String get picture_tag_no_model => 'この画像を生成するには、設定 › 画像タグで画像モデルを選択してください。';

  @override
  String get memory_title => 'メモリー';

  @override
  String get memory_intro =>
      '一度 LocalMind に自分のことを伝えれば、すべてのチャットがそれを把握します。メモリーはこの端末に保存され、各チャットのシステムプロンプトに追加されるため、チャット相手のサーバーにも送信されます。';

  @override
  String get memory_enabled => 'チャットでメモリーを使う';

  @override
  String get memory_enabled_desc =>
      'ペルソナに加えて、プロフィールと保存したメモリーをすべてのチャットに追加します。一時チャットでは使われません。';

  @override
  String get memory_about_you => 'あなたについて';

  @override
  String get memory_about_you_hint => '名前、仕事、興味、好みの返答スタイルなど…';

  @override
  String get memory_about_you_empty => 'まだ何もありません。タップして自己紹介を書きましょう。';

  @override
  String get memory_saved => '保存したメモリー';

  @override
  String get memory_empty => 'まだメモリーはありません。すべてのチャットに覚えてほしいことを追加しましょう。';

  @override
  String get memory_add => 'メモリーを追加';

  @override
  String get memory_edit => 'メモリーを編集';

  @override
  String get memory_hint => '例：私はベジタリアンです';

  @override
  String get memory_clear_all => 'すべて忘れる';

  @override
  String get memory_clear_all_confirm => 'プロフィールと保存したすべてのメモリーを削除しますか？元に戻せません。';

  @override
  String get nav_library => 'ライブラリ';

  @override
  String get library_title => 'ライブラリ';

  @override
  String get library_add => 'ドキュメントを追加';

  @override
  String get library_empty_title => 'ドキュメントライブラリ';

  @override
  String get library_empty_body =>
      'PDF、メモ、テキストファイルを追加しましょう。LocalMind がこの端末上でインデックスを作成し、どのチャットからも活用できます。';

  @override
  String get library_search_hint => 'ライブラリを検索';

  @override
  String get library_indexing => 'ドキュメントをインデックス中…';

  @override
  String library_passages(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件の段落',
    );
    return '$_temp0';
  }

  @override
  String library_part(int number) {
    return 'パート $number';
  }

  @override
  String get library_delete_title => 'ドキュメントを削除しますか？';

  @override
  String library_delete_body(String name) {
    return '「$name」をライブラリから外し、この端末から削除します。';
  }

  @override
  String get library_remove => '削除';

  @override
  String library_added(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count 件のドキュメントを追加しました',
    );
    return '$_temp0';
  }

  @override
  String library_not_added(String names) {
    return '追加できませんでした: $names';
  }

  @override
  String get library_privacy_note =>
      'ドキュメントはこの端末上でのみインデックス化・保存されます。チャットでライブラリを使うと、一致した段落がそのチャットのモデル（サーバー上で動作する場合があります）に送信されます。';

  @override
  String get library_use_in_chat => 'ライブラリを使う';

  @override
  String get library_use_in_chat_desc => 'このチャットのメッセージごとにドキュメントを検索します';

  @override
  String get library_chip => 'このチャットでライブラリを使用中';

  @override
  String get library_chip_off => 'ライブラリの使用をやめる';

  @override
  String get gguf_diagnostics_copy => 'Copy GGUF diagnostics';

  @override
  String get gguf_diagnostics_copy_hint =>
      'Share this report if on-device replies become slow. It holds timings and memory figures, not your messages.';

  @override
  String get gguf_diagnostics_copied => 'Diagnostics copied to the clipboard';

  @override
  String get web_search_save_and_test => '保存してテスト';

  @override
  String get web_search_api_key_hint => 'API キーを貼り付け';

  @override
  String get web_search_replace_key_hint => '保存済みのキーを置き換えるには新しいキーを貼り付け';

  @override
  String get web_search_key_saved => 'API キーを保存しました';

  @override
  String web_search_get_key(String provider) {
    return '$provider のキーを取得';
  }

  @override
  String get web_search_show_key => 'キーを表示';

  @override
  String get web_search_hide_key => 'キーを隠す';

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
  String get tts_accent_us => '英語(米)';

  @override
  String get tts_accent_uk => '英語(英)';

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
    return '$model をマウント中';
  }

  @override
  String get setup_mounting_desc => 'モデルをメモリに読み込んでいます。初回は少し時間がかかることがあります。';

  @override
  String setup_mounted_title(String model) {
    return '$model の準備ができました';
  }

  @override
  String get setup_mounted_note =>
      '性能の低い端末では、最初は反応が鈍く感じることがあります。遅すぎる場合は、別のモデルを試すか、ローカルサーバーを使ってください。';

  @override
  String get setup_try_chatting => 'チャットを試す';
}
