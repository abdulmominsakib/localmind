import fs from 'node:fs/promises';
import path from 'node:path';
import { fileURLToPath } from 'node:url';

const root = path.resolve(path.dirname(fileURLToPath(import.meta.url)), '../../..');
const directory = path.join(root, 'docs/app-store');
const studio = path.join(root, 'docs/screenshot-studio');
const play = JSON.parse(await fs.readFile(path.join(root, 'docs/google-play/localizations.json'), 'utf8'));
const mapping = {
  'en-GB': 'en-GB', 'en-US': 'en-US', 'es-ES': 'es-ES', 'es-419': 'es-MX',
  'pt-BR': 'pt-BR', 'fr-FR': 'fr-FR', 'de-DE': 'de-DE', 'hi-IN': 'hi',
  'bn-BD': 'bn-BD', ar: 'ar-SA', 'ja-JP': 'ja', 'ko-KR': 'ko',
  'ru-RU': 'ru', 'zh-CN': 'zh-Hans', 'zh-TW': 'zh-Hant', 'it-IT': 'it', 'tr-TR': 'tr',
};
// Each row: subtitle, keywords, promotional text, release notes, iOS platform wording.
const fields = {
  'en-GB': ['Private AI, offline & online', 'llm,openrouter,gguf,mlx,mcp,coding,voice,assistant,deepseek,llama,mistral,gemma', 'Choose where your AI runs. Chat with on-device models, connect your own server, and use voice, personas and optional encrypted S3 sync.', '• Refreshed animated launch screen and clearer startup recovery.\n• Fixed loading of on-device GGUF models on iOS.\n• Improved speech playback stability and model download handling.\n• Refined layouts and navigation spacing.', 'your Android phone', 'your iPhone or iPad'],
  'en-US': ['Private AI, offline & online', 'llm,openrouter,gguf,mlx,mcp,coding,voice,assistant,deepseek,llama,mistral,gemma', 'Choose where your AI runs. Chat with on-device models, connect your own server, and use voice, personas and optional encrypted S3 sync.', '• Refreshed animated launch screen and clearer startup recovery.\n• Fixed loading of on-device GGUF models on iOS.\n• Improved speech playback stability and model download handling.\n• Refined layouts and navigation spacing.', 'your Android phone', 'your iPhone or iPad'],
  'es-ES': ['IA privada, local y conectada', 'asistente,voz,código,modelos,llm,gguf,mlx,mcp,openrouter,sin conexión', 'Elija dónde se ejecuta su IA. Converse con modelos locales, conecte su servidor y utilice voz, perfiles y sincronización S3 cifrada opcional.', '• Inicio animado renovado y recuperación de inicio más clara.\n• Corrección de la carga de modelos GGUF locales en iOS.\n• Mayor estabilidad de la reproducción de voz y mejoras en las descargas de modelos.\n• Ajustes de diseño y espaciado de navegación.'],
  'es-MX': ['IA privada, local y conectada', 'asistente,voz,código,modelos,llm,gguf,mlx,mcp,openrouter,sin conexión', 'Elija dónde se ejecuta su IA. Converse con modelos locales, conecte su servidor y utilice voz, perfiles y sincronización S3 cifrada opcional.', '• Inicio animado renovado y recuperación de inicio más clara.\n• Se corrigió la carga de modelos GGUF locales en iOS.\n• Mayor estabilidad de la reproducción de voz y mejoras en las descargas de modelos.\n• Ajustes de diseño y espaciado de navegación.'],
  'pt-BR': ['IA privada, local e conectada', 'assistente,voz,código,modelos,llm,gguf,mlx,mcp,openrouter,sem internet', 'Escolha onde sua IA roda. Converse com modelos locais, conecte seu servidor e use voz, personas e sincronização S3 com criptografia opcional.', '• Tela inicial animada renovada e recuperação de inicialização mais clara.\n• Correção no carregamento de modelos GGUF locais no iOS.\n• Mais estabilidade na reprodução de voz e melhorias nos downloads de modelos.\n• Ajustes de layout e espaçamento da navegação.', 'seu celular Android', 'seu iPhone ou iPad'],
  'fr-FR': ['IA privée, locale et connectée', 'assistant,voix,code,modèles,llm,gguf,mlx,mcp,openrouter,hors ligne', 'Choisissez où votre IA fonctionne. Utilisez des modèles locaux, votre serveur, la voix, les personnages IA et la synchronisation S3 chiffrée en option.', '• Écran de lancement animé renouvelé et récupération au démarrage plus claire.\n• Correction du chargement des modèles GGUF locaux sur iOS.\n• Lecture vocale plus stable et téléchargements de modèles améliorés.\n• Ajustements de mise en page et d’espacement de la navigation.', 'votre téléphone Android', 'votre iPhone ou iPad'],
  'de-DE': ['Private KI, lokal und vernetzt', 'assistent,sprache,code,modelle,llm,gguf,mlx,mcp,openrouter,offline', 'Wählen Sie, wo Ihre KI läuft. Nutzen Sie lokale Modelle, Ihren Server, Sprachfunktionen, Personas und optional verschlüsselte S3-Synchronisierung.', '• Überarbeiteter animierter Startbildschirm und klarere Starthilfe.\n• Laden lokaler GGUF-Modelle unter iOS korrigiert.\n• Stabilere Sprachausgabe und verbesserte Modelldownloads.\n• Layouts und Abstände in der Navigation verfeinert.'],
  hi: ['निजी AI, ऑफ़लाइन और ऑनलाइन', 'सहायक,आवाज़,मॉडल,कोड,llm,gguf,mlx,mcp,openrouter', 'चुनें कि आपका AI कहाँ चले। स्थानीय मॉडल से चैट करें, अपना सर्वर जोड़ें और वॉइस, पर्सोना व वैकल्पिक एन्क्रिप्टेड S3 सिंक इस्तेमाल करें।', '• नया एनिमेटेड लॉन्च स्क्रीन और स्टार्टअप रिकवरी की अधिक स्पष्ट जानकारी।\n• iOS पर स्थानीय GGUF मॉडल लोड होने की समस्या ठीक की गई।\n• आवाज़ सुनने की स्थिरता और मॉडल डाउनलोड में सुधार।\n• लेआउट और नेविगेशन के अंतराल में सुधार।', 'आपके Android फ़ोन पर', 'आपके iPhone या iPad पर'],
  'bn-BD': ['ব্যক্তিগত AI, অফলাইন ও অনলাইনে', 'সহায়ক,ভয়েস,মডেল,কোড,llm,gguf,mlx,mcp,openrouter', 'আপনার AI কোথায় চলবে বেছে নিন। স্থানীয় মডেলে চ্যাট করুন, নিজের সার্ভার যুক্ত করুন এবং ভয়েস, পারসোনা ও ঐচ্ছিক এনক্রিপ্টেড S3 সিঙ্ক ব্যবহার করুন।', '• নতুন অ্যানিমেটেড লঞ্চ স্ক্রিন এবং শুরুর সমস্যা থেকে পুনরুদ্ধারের আরও স্পষ্ট নির্দেশনা।\n• iOS-এ স্থানীয় GGUF মডেল লোড হওয়ার সমস্যা ঠিক করা হয়েছে।\n• ভয়েস প্লেব্যাকের স্থিতিশীলতা ও মডেল ডাউনলোডে উন্নতি।\n• লেআউট ও নেভিগেশনের ফাঁকা জায়গা পরিমার্জন।', 'আপনার Android ফোনে', 'আপনার iPhone বা iPad-এ'],
  'ar-SA': ['ذكاء خاص، محلي ومتصل', 'مساعد,صوت,نماذج,برمجة,llm,gguf,mlx,mcp,openrouter', 'اختر أين يعمل ذكاؤك الاصطناعي. دردش مع نماذج محلية، واتصل بخادمك، واستخدم الصوت والشخصيات ومزامنة S3 المشفرة الاختيارية.', '• شاشة بدء متحركة مجددة وإرشادات أوضح لاستعادة التشغيل.\n• إصلاح تحميل نماذج GGUF المحلية على iOS.\n• تحسين استقرار تشغيل الصوت وتنزيل النماذج.\n• تحسين التخطيطات والمسافات في التنقل.', 'هاتف Android', 'iPhone أو iPad'],
  ja: ['プライベートAI、オフラインもサーバーも', '音声,アシスタント,コード,モデル,チャット,gguf,mlx,mcp,openrouter', 'AIの実行場所を選べます。端末内モデルとのチャット、自分のサーバーへの接続、音声、ペルソナ、任意の暗号化S3同期に対応しています。', '• アニメーション付き起動画面を刷新し、起動時の復旧案内を改善しました。\n• iOSで端末内のGGUFモデルが読み込めない問題を修正しました。\n• 音声再生の安定性とモデルのダウンロード処理を改善しました。\n• レイアウトとナビゲーションの余白を調整しました。', 'Androidスマートフォン', 'iPhoneやiPad'],
  ko: ['기기와 서버에서 쓰는 나만의 AI', '음성,도우미,코드,모델,채팅,오프라인,gguf,mlx,mcp,openrouter', 'AI를 실행할 위치를 선택하세요. 기기 내 모델로 채팅하고, 나만의 서버에 연결하고, 음성, 페르소나, 선택형 암호화 S3 동기화를 사용하세요.', '• 애니메이션 시작 화면과 시작 문제 복구 안내를 개선했습니다.\n• iOS에서 기기 내 GGUF 모델이 로드되지 않는 문제를 수정했습니다.\n• 음성 재생 안정성과 모델 다운로드 처리를 개선했습니다.\n• 레이아웃과 탐색 간격을 다듬었습니다.', 'Android 휴대폰', 'iPhone 또는 iPad'],
  ru: ['Приватный ИИ: офлайн и онлайн', 'помощник,голос,код,модели,llm,gguf,mlx,mcp,openrouter', 'Выбирайте, где работает ИИ. Общайтесь с локальными моделями, подключайте свой сервер, используйте голос, персоны и необязательную шифрованную синхронизацию S3.', '• Обновлён анимированный экран запуска и улучшены подсказки по восстановлению запуска.\n• Исправлена загрузка локальных моделей GGUF на iOS.\n• Повышена стабильность воспроизведения речи и улучшена загрузка моделей.\n• Уточнены макеты и отступы навигации.', 'вашем Android-смартфоне', 'вашем iPhone или iPad'],
  'zh-Hans': ['私密 AI，离线运行或连接服务器', '语音,助手,代码,模型,聊天,人工智能,gguf,mlx,mcp,openrouter', '选择 AI 的运行位置。与设备端模型聊天，连接自己的服务器，并使用语音、AI 角色和可选的加密 S3 同步。', '• 焕新动画启动画面，改进启动恢复提示。\n• 修复 iOS 上设备端 GGUF 模型的加载问题。\n• 提升语音播放稳定性，改进模型下载处理。\n• 优化布局和导航间距。', 'Android 手机', 'iPhone 和 iPad'],
  'zh-Hant': ['私密 AI，離線執行或連接伺服器', '語音,助理,程式碼,模型,聊天,人工智慧,gguf,mlx,mcp,openrouter', '選擇 AI 的執行位置。與裝置端模型聊天，連接自己的伺服器，並使用語音、AI 角色及選用的加密 S3 同步。', '• 更新動畫啟動畫面，改善啟動復原提示。\n• 修正 iOS 上裝置端 GGUF 模型的載入問題。\n• 提升語音播放穩定性，改善模型下載處理。\n• 最佳化版面配置和導覽間距。', 'Android 手機', 'iPhone 和 iPad'],
  it: ['IA privata, locale e connessa', 'assistente,voce,codice,modelli,llm,gguf,mlx,mcp,openrouter,offline', 'Scelga dove eseguire l’IA. Chatti con modelli locali, colleghi il Suo server e usi voce, personaggi e sincronizzazione S3 crittografata facoltativa.', '• Schermata di avvio animata rinnovata e indicazioni di ripristino più chiare.\n• Corretto il caricamento dei modelli GGUF locali su iOS.\n• Migliorate la stabilità della riproduzione vocale e la gestione dei download dei modelli.\n• Perfezionati layout e spaziatura della navigazione.'],
  tr: ['Gizli AI, çevrimdışı ve bağlı', 'asistan,ses,kod,model,llm,gguf,mlx,mcp,openrouter,yapay zekâ', 'Yapay zekânızın nerede çalışacağını seçin. Cihaz içi modellerle sohbet edin; sunucunuzu, sesi, karakterleri ve isteğe bağlı şifreli S3 eşitlemeyi kullanın.', '• Animasyonlu açılış ekranı yenilendi ve başlatma kurtarma bilgileri netleştirildi.\n• iOS’te cihaz içi GGUF modellerinin yüklenmesi düzeltildi.\n• Ses oynatma kararlılığı ve model indirmeleri iyileştirildi.\n• Düzenler ve gezinme aralıkları iyileştirildi.', 'Android telefonunuza', 'iPhone veya iPad’inize'],
};

const spanishDescription = `Su IA. Usted elige.

LocalMind lleva Ollama, LM Studio y los modelos de IA locales a su iPhone o iPad. Elija dónde se ejecuta su IA y mantenga el control de sus conversaciones.

CONECTE UN SERVIDOR O UTILICE SU DISPOSITIVO
Conecte su servidor de Ollama o LM Studio, utilice OpenRouter, Requesty o un servicio compatible con OpenAI, o descargue un modelo compatible para ejecutarlo en su dispositivo. El chat local funciona sin conexión tras descargar el modelo.

HERRAMIENTAS PARA EL DÍA A DÍA
• Conversaciones por voz, dictado y lectura en voz alta.
• Markdown, código con resaltado de sintaxis, tablas y fórmulas LaTeX.
• Perfiles de IA personalizados y ajustes de generación.
• Chats temporales, mensajes guardados e historial con búsqueda.
• Herramientas MCP opcionales y sincronización con cifrado de extremo a extremo en su propio almacenamiento compatible con S3.

LA PRIVACIDAD BAJO SU CONTROL
El historial se guarda en su dispositivo. LocalMind no incorpora analítica ni rastreadores publicitarios. Al utilizar un servidor remoto o un proveedor en la nube, sus mensajes se envían directamente a ese servicio. La sincronización opcional utiliza almacenamiento bajo su control.

Los modelos disponibles, la velocidad y las funciones dependen del dispositivo y del modelo o servidor elegido. Los servicios en la nube pueden requerir su propia clave API y aplicar sus propias tarifas.

Código abierto: https://github.com/abdulmominsakib/localmind`;
const germanDescription = `Ihre KI. Ihre Wahl.

LocalMind bringt Ollama, LM Studio und lokale KI-Modelle auf Ihr iPhone oder iPad. Entscheiden Sie, wo Ihre KI läuft, und behalten Sie die Kontrolle über Ihre Gespräche.

VERBINDEN ODER LOKAL AUSFÜHREN
Verbinden Sie Ihren Ollama- oder LM-Studio-Server, nutzen Sie OpenRouter, Requesty oder einen OpenAI-kompatiblen Dienst oder laden Sie ein unterstütztes Modell auf Ihr Gerät. Lokale Chats funktionieren nach dem Modelldownload auch offline.

WERKZEUGE FÜR DEN ALLTAG
• Sprachgespräche, Diktieren und Vorlesen.
• Markdown, Code mit Syntaxhervorhebung, Tabellen und LaTeX-Formeln.
• Eigene KI-Personas und anpassbare Generierungseinstellungen.
• Temporäre Chats, gespeicherte Nachrichten und durchsuchbarer Verlauf.
• Optionale MCP-Werkzeuge und Ende-zu-Ende-verschlüsselte Synchronisierung mit Ihrem eigenen S3-kompatiblen Speicher.

DATENSCHUTZ IN IHRER HAND
Der Chatverlauf wird auf Ihrem Gerät gespeichert. LocalMind enthält keine Nutzungsanalyse oder Werbetracker. Bei einem entfernten Server oder Cloud-Anbieter gehen Ihre Nachrichten direkt an diesen Dienst. Die optionale Synchronisierung nutzt einen Speicher, den Sie selbst kontrollieren.

Verfügbare Modelle, Geschwindigkeit und Funktionen hängen von Ihrem Gerät und dem gewählten Modell oder Server ab. Cloud-Dienste können einen eigenen API-Schlüssel erfordern und eigene Gebühren berechnen.

Open Source: https://github.com/abdulmominsakib/localmind`;
const italianDescription = `La Sua IA. La Sua scelta.

LocalMind porta Ollama, LM Studio e i modelli di IA locali sul Suo iPhone o iPad. Scelga dove eseguire l’IA e mantenga il controllo delle Sue conversazioni.

CONNETTA UN SERVER O USI IL DISPOSITIVO
Colleghi il Suo server Ollama o LM Studio, usi OpenRouter, Requesty o un servizio compatibile con OpenAI, oppure scarichi un modello supportato da eseguire sul dispositivo. La chat locale funziona offline dopo aver scaricato il modello.

STRUMENTI PER OGNI GIORNO
• Conversazioni vocali, dettatura e lettura ad alta voce.
• Markdown, evidenziazione del codice, tabelle e formule LaTeX.
• Personaggi IA personalizzati e parametri di generazione regolabili.
• Chat temporanee, messaggi salvati e ricerca nella cronologia.
• Strumenti MCP facoltativi e sincronizzazione con crittografia end-to-end sul Suo spazio di archiviazione compatibile con S3.

LA PRIVACY NELLE SUE MANI
La cronologia viene salvata sul dispositivo. LocalMind non include analisi dell’utilizzo né tracker pubblicitari. Quando usa un server remoto o un servizio cloud, i messaggi vengono inviati direttamente a quel servizio. La sincronizzazione facoltativa usa uno spazio di archiviazione sotto il Suo controllo.

Modelli disponibili, velocità e funzioni dipendono dal dispositivo e dal modello o server scelto. I servizi cloud possono richiedere una Sua chiave API e applicare costi propri.

Codice aperto: https://github.com/abdulmominsakib/localmind`;

// Polite or neutral marketing copy. Keep lines short enough for native canvases.
const headlines = {
  'en-GB': ['Your AI\nstays yours.', 'Talk to\nyour AI.', 'Connect your\nAI server.', 'Run AI\non your device.', 'Build your\nAI team.', 'Chats that\nvanish.', 'Sync to\nyour cloud.'],
  'en-US': ['Your AI\nstays yours.', 'Talk to\nyour AI.', 'Connect your\nAI server.', 'Run AI\non your device.', 'Build your\nAI team.', 'Chats that\nvanish.', 'Sync to\nyour cloud.'],
  'es-ES': ['Su IA\nsigue siendo suya.', 'Hable con\nsu IA.', 'Conecte su\nservidor de IA.', 'Ejecute IA\nen su dispositivo.', 'Cree su\nequipo de IA.', 'Chats que\ndesaparecen.', 'Sincronice con\nsu nube.'],
  'es-MX': ['Su IA\nsigue siendo suya.', 'Hable con\nsu IA.', 'Conecte su\nservidor de IA.', 'Ejecute IA\nen su dispositivo.', 'Cree su\nequipo de IA.', 'Chats que\ndesaparecen.', 'Sincronice con\nsu nube.'],
  'pt-BR': ['Sua IA\ncontinua sua.', 'Converse com\nsua IA.', 'Conecte seu\nservidor de IA.', 'Rode IA\nno seu aparelho.', 'Monte sua\nequipe de IA.', 'Chats que\ndesaparecem.', 'Sincronize com\nsua nuvem.'],
  'fr-FR': ['Votre IA\nreste la vôtre.', 'Parlez avec\nvotre IA.', 'Connectez votre\nserveur d’IA.', 'L’IA sur\nvotre appareil.', 'Créez votre\néquipe d’IA.', 'Des chats qui\ndisparaissent.', 'Synchronisez\nvotre cloud.'],
  'de-DE': ['Ihre KI\nbleibt Ihre.', 'Sprechen Sie\nmit Ihrer KI.', 'Verbinden Sie\nIhren KI-Server.', 'KI auf\nIhrem Gerät.', 'Ihr eigenes\nKI-Team.', 'Chats, die\nverschwinden.', 'Mit Ihrer Cloud\nsynchronisieren.'],
  hi: ['आपका AI,\nसिर्फ़ आपका।', 'अपने AI से\nबात करें।', 'अपने AI\nसर्वर से जुड़ें।', 'अपने डिवाइस पर\nAI चलाएँ।', 'अपनी AI\nटीम बनाएँ।', 'गायब होने\nवाली चैट।', 'अपने क्लाउड से\nसिंक करें।'],
  'bn-BD': ['আপনার AI\nআপনারই থাকে।', 'নিজের AI-এর\nসাথে কথা বলুন।', 'নিজের AI\nসার্ভারে যুক্ত হোন।', 'নিজের ডিভাইসে\nAI চালান।', 'নিজের AI\nটিম তৈরি করুন।', 'চ্যাট, যা\nমুছে যায়।', 'নিজের ক্লাউডে\nসিঙ্ক করুন।'],
  'ar-SA': ['ذكاؤك الاصطناعي\nيبقى ملكك.', 'تحدّث مع\nذكائك الاصطناعي.', 'اتصل بخادم\nالذكاء الاصطناعي.', 'شغّل الذكاء\nعلى جهازك.', 'أنشئ فريقك\nمن نماذج الذكاء.', 'محادثات\nتختفي.', 'زامن مع\nسحابتك.'],
  ja: ['あなたのAIは\nあなたのもの。', 'AIと\n声で会話。', 'AIサーバーに\nつなぐ。', '端末の中で\nAIを実行。', '自分だけの\nAIチーム。', '会話を残さない\n一時チャット。', '自分のクラウド\nと同期。'],
  ko: ['나의 AI는\n나만의 것.', 'AI와\n음성 대화.', '나의 AI\n서버에 연결.', '기기에서\nAI 실행.', '나만의\nAI 팀 만들기.', '기록이 사라지는\n임시 채팅.', '나의 클라우드와\n동기화.'],
  ru: ['Ваш ИИ\nостаётся вашим.', 'Говорите\nсо своим ИИ.', 'Подключите\nсвой ИИ-сервер.', 'ИИ на вашем\nустройстве.', 'Ваша команда\nИИ-помощников.', 'Чаты, которые\nисчезают.', 'Синхронизация\nс вашим облаком.'],
  'zh-Hans': ['您的 AI，\n始终属于您。', '与 AI\n语音畅聊。', '连接自己的\nAI 服务器。', '在设备上\n运行 AI。', '组建专属\nAI 团队。', '聊完即消失的\n临时聊天。', '同步到\n自己的云端。'],
  'zh-Hant': ['您的 AI，\n始終屬於您。', '與 AI\n語音暢聊。', '連接自己的\nAI 伺服器。', '在裝置上\n執行 AI。', '建立專屬\nAI 團隊。', '聊完即消失的\n臨時聊天。', '同步到\n自己的雲端。'],
  it: ['La Sua IA\nresta Sua.', 'Parli con\nla Sua IA.', 'Colleghi il Suo\nserver di IA.', 'L’IA sul\nSuo dispositivo.', 'La Sua squadra\ndi IA.', 'Chat che\nscompaiono.', 'Sincronizzi con\nil Suo cloud.'],
  tr: ['Yapay zekânız\nsize ait kalır.', 'Yapay zekânızla\nkonuşun.', 'Yapay zekâ\nsunucunuza bağlanın.', 'Cihazınızda\nyapay zekâ.', 'Kendi yapay zekâ\nekibinizi kurun.', 'Kaybolan\nsohbetler.', 'Kendi bulutunuzla\neşitleyin.'],
};
const ipadTools = {
  'en-GB': 'Connect AI\nto your tools.', 'en-US': 'Connect AI\nto your tools.',
  'es-ES': 'Su IA con\nsus herramientas.', 'es-MX': 'Su IA con\nsus herramientas.',
  'pt-BR': 'Sua IA com\nsuas ferramentas.', 'fr-FR': 'Votre IA,\nvos outils.',
  'de-DE': 'Ihre KI,\nIhre Werkzeuge.', hi: 'AI को अपने\nटूल से जोड़ें।',
  'bn-BD': 'নিজের টুলে\nAI যুক্ত করুন।', 'ar-SA': 'اربط الذكاء\nبأدواتك.',
  ja: 'AIとツールを\nつなぐ。', ko: 'AI와 도구를\n연결하세요.',
  ru: 'Ваш ИИ\nи инструменты.', 'zh-Hans': '让 AI 连接\n您的工具。',
  'zh-Hant': '讓 AI 連接\n您的工具。', it: 'La Sua IA,\ni Suoi strumenti.',
  tr: 'Yapay zekâyı\naraçlarınıza bağlayın.',
};

// Compact copy keeps larger headings within two lines on both Apple canvases.
const compactHeadlines = {
  'ar-SA': { 0: 'ذكاؤك،\nملكك وحدك.', 1: 'تحدّث مع\nنماذجك.', 2: 'خادمك،\nاختيارك.', 3: 'الذكاء على\nجهازك.', 4: 'فريقك\nالذكي.' },
  'en-GB': { 3: 'Run AI on\nyour device.' },
  'en-US': { 3: 'Run AI on\nyour device.' },
  'es-ES': { 0: 'Su IA,\nsolo suya.', 2: 'Conecte su\nservidor IA.', 3: 'IA en su\ndispositivo.', 6: 'Su nube,\nsincronizada.' },
  'es-MX': { 0: 'Su IA,\nsolo suya.', 2: 'Conecte su\nservidor IA.', 3: 'IA en su\ndispositivo.', 6: 'Su nube,\nsincronizada.' },
  'pt-BR': { 1: 'Fale com\nsua IA.', 2: 'Conecte seu\nservidor IA.', 3: 'IA no seu\naparelho.', 6: 'Sua nuvem,\nem sincronia.' },
  'fr-FR': { 2: 'Votre\nserveur d’IA.', 3: 'Votre IA,\nen local.' },
  'de-DE': { 2: 'Ihr eigener\nKI-Server.', 6: 'Ihre Cloud,\nsynchron.' },
  'bn-BD': { 0: 'আপনার AI,\nআপনারই।', 2: 'নিজের\nAI সার্ভার।' },
  ja: { 0: 'あなたのAI、\nあなた専用。', 5: '消える会話。\n一時チャット', 6: 'クラウドと\n同期。' },
  ru: { 0: 'Ваш ИИ,\nваш выбор.', 2: 'Ваш сервер\nдля ИИ.', 4: 'Команда\nвашего ИИ.', 5: 'Чаты\nисчезают.', 6: 'Ваше\nоблако.' },
  it: { 2: 'Il Suo\nserver di IA.', 3: 'IA sul Suo\ndispositivo.', 4: 'La Sua\nsquadra IA.', 6: 'Sincronizzi\nil Suo cloud.' },
  tr: { 0: 'Yapay zekâ,\nsize ait.', 1: 'Sesli\nsohbet edin.', 2: 'Kendi AI\nsunucunuz.', 4: 'Yapay zekâ\nekibiniz.', 6: 'Bulutunuzla\neşitleyin.' },
};
for (const [locale, replacements] of Object.entries(compactHeadlines)) {
  for (const [index, value] of Object.entries(replacements)) headlines[locale][Number(index)] = value;
}
Object.assign(ipadTools, {
  'es-ES': 'Su IA,\nsus recursos.', 'es-MX': 'Su IA,\nsus recursos.',
  'pt-BR': 'IA com\nferramentas.', 'de-DE': 'Ihre KI,\nIhre Tools.',
  ru: 'ИИ и ваши\nинструменты.', it: 'IA con\nstrumenti.', tr: 'AI ve\naraçlarınız.',
});

const copy = { appId: '6777025480', version: '1.9.1', versionId: '8476afb9-81e1-41e7-9eb1-80d40e677717', appInfoId: '6034d985-5384-4b3a-bced-bc98e90b806e', title: play.title, locales: {} };
for (const [playLocale, locale] of Object.entries(mapping)) {
  const source = play.locales[playLocale];
  const [subtitle, keywords, promotionalText, whatsNew, before, after] = fields[locale];
  let description = source.fullDescription;
  if (before) {
    if (!description.includes(before)) throw new Error(`Missing platform wording: ${locale}`);
    description = description.replace(before, after);
  }
  if (locale.startsWith('es')) description = spanishDescription;
  if (locale === 'de-DE') description = germanDescription;
  if (locale === 'it') description = italianDescription;
  if (locale.startsWith('zh')) description = description.replaceAll('你', '您');
  if (description.includes('Android')) throw new Error(`${locale} still mentions Android`);
  const appInfo = { name: play.title, subtitle, privacyPolicyUrl: 'https://momin.pro/privacy-policy-localmind' };
  const version = { description, keywords, marketingUrl: 'https://github.com/abdulmominsakib/localmind', promotionalText, supportUrl: 'https://momin.pro/#contact', whatsNew };
  const limits = { name: 30, subtitle: 30, description: 4000, keywords: 100, promotionalText: 170, whatsNew: 4000 };
  for (const [key, value] of Object.entries({ ...appInfo, ...version })) if (limits[key] && Array.from(value).length > limits[key]) throw new Error(`${locale}.${key}: ${Array.from(value).length} > ${limits[key]}`);
  if (Buffer.byteLength(keywords) > 100) throw new Error(`${locale}: keywords exceed conservative 100-byte budget`);
  for (const [part, data] of [[`app-info`, appInfo], [`version/${copy.version}`, version]]) {
    const target = path.join(directory, 'metadata', part);
    await fs.mkdir(target, { recursive: true });
    await fs.writeFile(path.join(target, `${locale}.json`), JSON.stringify(data, null, 2) + '\n');
  }
  copy.locales[locale] = { playLocale, name: source.name, appInfo, version, labels: source.labels, headlines: headlines[locale], ipadToolsHeadline: ipadTools[locale] };
}
await fs.writeFile(path.join(directory, 'localizations.json'), JSON.stringify(copy, null, 2) + '\n');

const projectFile = path.join(studio, 'app-store-screenshots.json');
const original = await fs.readFile(projectFile, 'utf8');
const backup = path.join(studio, 'exports/before-app-store-localization.json');
await fs.mkdir(path.dirname(backup), { recursive: true });
try { await fs.writeFile(backup, original, { flag: 'wx' }); } catch (error) { if (error.code !== 'EEXIST') throw error; }
const project = JSON.parse(original);
project.locales = Object.keys(copy.locales);
project.locale = 'en-US';
project.device = 'iphone';
const phones = project.slidesByDevice.iphone;
if (phones.length !== 7) throw new Error('Expected seven existing iPhone slides');
phones.forEach((slide, index) => {
  slide.label = Object.fromEntries(Object.entries(copy.locales).map(([locale, value]) => [locale, value.labels[index]]));
  slide.headline = Object.fromEntries(Object.entries(copy.locales).map(([locale, value]) => [locale, value.headlines[index]]));
  slide.typography = { headlineScale: 1.15, labelScale: 1.10 };
  // Keep text and devices separated in every locale. Independent scenes keep
  // each exported screenshot understandable in App Store search results.
  slide.transforms = [2, 4, 6].includes(index) ? {
    caption: { x: 70, y: 1850, width: 1180, height: 650 },
    device: { x: 150, y: -500, width: 1020, height: 2215 },
  } : {
    caption: { x: 70, y: 140, width: 1180, height: 520 },
    device: { x: 150, y: 640, width: 1020, height: 2215 },
  };
});
project.slidesByDevice.ipad = phones.map((slide, index) => {
  const result = structuredClone(slide);
  result.id = `ipad_localized_${index + 1}`;
  result.screenshot = `/screenshots/apple/ipad/en/${String(index === 1 ? 8 : index + 1).padStart(2, '0')}.png`;
  result.typography = { headlineScale: 1.10, labelScale: 1.10 };
  result.transforms = [2, 4, 6].includes(index) ? {
    caption: { x: 110, y: 1900, width: 1844, height: 700 },
    device: { x: 260, y: -220, width: 1544, height: 2005 },
  } : {
    caption: { x: 110, y: 140, width: 1844, height: 690 },
    device: { x: 260, y: 850, width: 1544, height: 2005 },
  };
  if (index === 1) {
    result.label = Object.fromEntries(Object.keys(copy.locales).map(locale => [locale, 'MCP']));
    result.headline = Object.fromEntries(Object.entries(copy.locales).map(([locale, value]) => [locale, value.ipadToolsHeadline]));
  }
  return result;
});
await fs.writeFile(path.join(directory, 'studio-project.json'), JSON.stringify(project, null, 2) + '\n');
await fs.writeFile(projectFile, JSON.stringify(project, null, 2) + '\n');
console.log(`Prepared ${Object.keys(copy.locales).length} Apple locales, native iPhone and iPad decks; backup: ${backup}`);
