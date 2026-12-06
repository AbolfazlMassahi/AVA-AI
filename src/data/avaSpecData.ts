import { AppLang } from './i18n';

export interface LocalizedPair {
  fa: string;
  en: string;
  ar: string;
}

export interface ScreenSpec {
  id: string;
  title: LocalizedPair;
  persianTitle: string;
  filePath: string;
  summary: LocalizedPair;
  capabilities: Record<AppLang, string[]>;
}

export interface BlueprintCorrection {
  screen: LocalizedPair;
  blueprintIssue: LocalizedPair;
  correctedPersian: string;
}

export interface AcceptanceStep {
  id: number;
  title: LocalizedPair;
  detail: LocalizedPair;
}

export const AVA_SCREEN_SPECS: ScreenSpec[] = [
  {
    id: 'voice_home',
    persianTitle: 'صفحه اصلی آوا',
    title: { fa: 'صفحه اصلی آوا', en: 'Voice Assistant Home', ar: 'الشاشة الرئيسية لآوا' },
    filePath: 'apps/ava_mobile/lib/features/voice_home/voice_home_screen.dart',
    summary: {
      fa: 'گوی صوتی متحرک آوا با واکنش زنده به دامنه میکروفون ۱۶ کیلوهرتز، خط وضعیت راست‌به‌چپ، طیف صوتی و نوار کنترل پایین.',
      en: 'Animated glowing AVA Voice Orb driven by live 16kHz PCM RMS amplitude, RTL status line, waveform spectrum, and thumb-zone mic/keyboard/camera dock.',
      ar: 'كرة آوا الصوتية المتوهجة المتفاعلة مع شدة الميكروفون الحقيقية 16 كيلوهرتز، وسطـر الحالة وطيف الموجات وشريط التحكم السفلي.',
    },
    capabilities: {
      fa: [
        'نوسان حلقه صوتی بر اساس دامنه واقعی میکروفون با احترام به تنظیم کاهش حرکت',
        'پوسته تاریک سرمه‌ای-بنفش پیش‌فرض با تغییر فوری به حالت روشن',
        'پشتیبانی سه‌زبانه (فارسی، انگلیسی، عربی) و چیدمان امن برای اندروید و iOS',
      ],
      en: [
        'Real-time RMS ring modulation with reduced-motion fallback',
        'Dark Obsidian-Violet default with instant Light mode toggle',
        'Trilingual (FA/EN/AR) adaptive Material and Cupertino safe-area layout',
      ],
      ar: [
        'تفاعل الحلقة الصوتية مع شدة الصوت الفعلية مع احترام تقليل الحركة',
        'السمة الداكنة الكحلية-البنفسجية افتراضياً مع تبديل فوري للوضع الفاتح',
        'تخطيط متكيف ثلاثي اللغات (فارسية/إنجليزية/عربية) لأندرويد و iOS',
      ],
    },
  },
  {
    id: 'conversation',
    persianTitle: 'گفت‌وگوی صوتی و متنی',
    title: { fa: 'گفت‌وگوی صوتی و متنی', en: 'Streaming Conversation', ar: 'المحادثة الصوتية والنصية' },
    filePath: 'apps/ava_mobile/lib/features/conversation/conversation_screen.dart',
    summary: {
      fa: 'رشته گفت‌وگو با استریم توکن‌به‌توکن از llama.cpp در Isolate پس‌زمینه همراه با توقف آنی و ارجاع به اسناد محلی RAG.',
      en: 'Conversational thread streaming tokens from local llama.cpp on a background Dart Isolate with live cancellation and local RAG source citations.',
      ar: 'سلسلة محادثة تبث الرموز مباشرة من llama.cpp في خيط خلفي مع إلغاء فوري وإشارات لمصادر المعرفة المحلية.',
    },
    capabilities: {
      fa: [
        'عدم مسدودسازی نخ رابط کاربری با استفاده از Dart Isolate و worker بومی C++',
        'نمایش منابع اسناد محلی بازیابی‌شده از جدول SQLite',
        'گزارش صادقانه خطا در نبود فایل وزن GGUF بدون تولید پاسخ جعلی',
      ],
      en: [
        'Zero UI-thread blocking via dedicated Dart Isolate + C++ worker',
        'Inline local document citations retrieved from SQLite chunks',
        'Honest runtime error reporting when GGUF weights are not imported',
      ],
      ar: [
        'تشغيل في خيط خلفي دون تجميد واجهة المستخدم عبر Dart Isolate و C++',
        'استشهاد مباشر بالمستندات المحلية المسترجعة من SQLite',
        'إبلاغ صريح عند غياب ملفات أوزان GGUF دون تلفيق ردود',
      ],
    },
  },
  {
    id: 'voice_cloning',
    persianTitle: 'استودیو شبیه‌سازی صدا',
    title: { fa: 'استودیو شبیه‌سازی صدا', en: 'Voice Cloning Studio', ar: 'استوديو استنساخ الصوت' },
    filePath: 'apps/ava_mobile/lib/features/voice_cloning/voice_studio_screen.dart',
    summary: {
      fa: 'فرآیند مجاز شبیه‌سازی صدای شخصی برای اندروید و iOS با ثبت رضایت، سنجش SNR و بریدگی صدا، و دروازه بررسی Pocket-TTS Farsi V2.',
      en: 'Authorized personal voice cloning workflow for both Android and iOS with consent ledger, DSP SNR/clipping validation, and Pocket-TTS Farsi V2 audit gate.',
      ar: 'مسار استنساخ صوت شخصي مصرح به لأندرويد و iOS مع سجل موافقة، فحص جودة الصوت SNR وبوابة تحقق Pocket-TTS Farsi V2.',
    },
    capabilities: {
      fa: [
        'تأیید رضایت صریح مالک صدا پیش از ضبط یا ورود فایل صوتی',
        'بررسی کامل پایپ‌لاین (توکنایزر، آوانگار، انکودر گوینده، دیکودر، کدک و مجوز تجاری)',
        'مسیریابی صادقانه به Piper/VITS به‌عنوان پشتیبان بدون جایگزینی TTS سیستم‌عامل',
      ],
      en: [
        'Mandatory explicit owner consent checkbox before recording or import',
        'Pipeline completeness check (tokenizer, phonemizer, speaker encoder, decoder, codec, license)',
        'Honest routing to Piper/VITS Persian fallback — never OS TTS masquerading',
      ],
      ar: [
        'تأكيد موافقة صريحة من مالك الصوت قبل التسجيل أو الاستيراد',
        'فحص اكتمال المسار الكامل والترخيص التجاري لـ Pocket-TTS Farsi V2',
        'التحويل الصريح إلى بديل Piper/VITS دون إخفاء صوت النظام كاستنساخ',
      ],
    },
  },
  {
    id: 'pronunciation_lab',
    persianTitle: 'آزمایشگاه تلفظ فارسی',
    title: { fa: 'آزمایشگاه تلفظ فارسی', en: 'Persian Pronunciation Lab', ar: 'مختبر النطق الفارسي' },
    filePath: 'apps/ava_mobile/lib/features/pronunciation_lab/pronunciation_lab_screen.dart',
    summary: {
      fa: 'موتور مشترک زبان‌شناسی فارسی شامل نرمال‌سازی، نیم‌فاصله، بسط تاریخ جلالی و اعداد، کسره اضافه و آوانگاری IPA.',
      en: 'Shared cross-platform Persian linguistic pipeline inspecting normalization, ZWNJ half-space repair, Jalali date/number expansion, Ezafe annotation, and IPA G2P.',
      ar: 'محرك لغوي مشترك للفارسية يعالج التطبيع والمسافة القصيرة وتوسيع الأرقام والتواريخ والإضافة وتحويل النص إلى IPA.',
    },
    capabilities: {
      fa: [
        'خروجی یکسان روی اندروید و iOS با یک موتور Dart مشترک',
        'مدیریت واژگان فنی ترکیبی فارسی-انگلیسی (Qwen3، RAG، ONNX)',
        'فرهنگ تلفظ اختصاصی قابل ویرایش کاربر',
      ],
      en: [
        'Identical Dart preprocessing across Android and iOS',
        'Mixed Persian–English technical lexicon transliteration (Qwen3, RAG, ONNX)',
        'Live custom user pronunciation dictionary CRUD',
      ],
      ar: [
        'معالجة متطابقة تماماً بين أندرويد و iOS عبر حزمة Dart مشتركة',
        'نقل صوتي للمصطلحات التقنية المختلطة (Qwen3 و RAG و ONNX)',
        'قاموس نطق مخصص قابل للتعديل من قبل المستخدم',
      ],
    },
  },
  {
    id: 'rag',
    persianTitle: 'پایگاه دانش محلی (RAG)',
    title: { fa: 'پایگاه دانش محلی (RAG)', en: 'Local Knowledge & RAG', ar: 'قاعدة المعرفة المحلية (RAG)' },
    filePath: 'apps/ava_mobile/lib/features/rag/rag_screen.dart',
    summary: {
      fa: 'ورود اسناد محلی، تکه‌بندی هوشمند، بررسی SHA-256، بردارسازی کوانتیزه چندزبانه و جست‌وجوی شباهت کسینوسی در SQLite.',
      en: 'Offline document ingestion, sentence-aware chunking, SHA-256 deduplication, quantized multilingual embeddings, and cosine similarity search over SQLite.',
      ar: 'استيراد المستندات محلياً وتقسيمها وحساب SHA-256 والتضمين متعدد اللغات والبحث الدلالي داخل SQLite.',
    },
    capabilities: {
      fa: [
        'انتخاب اسناد با Android SAF و iOS Document Picker',
        'ذخیره بردارها به‌صورت BLOB در پایگاه داده محلی SQLite',
        'بدون هیچ پایگاه داده ابری یا سرویس نمایه‌سازی خارجی',
      ],
      en: [
        'Android SAF and iOS Document Picker integration',
        'Binary embedding storage in local SQLite document_chunks table',
        'Zero external vector database or cloud indexing',
      ],
      ar: [
        'تكامل مع Android SAF ومحدد مستندات iOS',
        'تخزين متجهات التضمين ثنائياً داخل جدول SQLite المحلي',
        'دون أي قواعد بيانات متجهة سحابية أو فهرسة خارجية',
      ],
    },
  },
  {
    id: 'memory',
    persianTitle: 'حافظه بلندمدت و پروفایل',
    title: { fa: 'حافظه بلندمدت و پروفایل', en: 'Long-Term Memory & Profile', ar: 'الذاكرة طويلة المدى والملف الشخصي' },
    filePath: 'apps/ava_mobile/lib/features/memory/memory_screen.dart',
    summary: {
      fa: 'حافظه شخصی ماندگار در چهار دسته (درباره من، اهداف، پروژه‌ها، ترجیحات) با امکان ویرایش، پین کردن و حذف توسط کاربر.',
      en: 'Persistent personal memory organized into four categories (About Me, Goals, Projects, Preferences) with user inspection and deletion.',
      ar: 'ذاكرة شخصية دائمة منظمة في أربع فئات (عني، الأهداف، المشاريع، التفضيلات) مع إمكانية التعديل والحذف.',
    },
    capabilities: {
      fa: [
        'ذخیره‌سازی پارامتریک در SQLite با پایداری پس از بستن کامل برنامه',
        'فیلتر دسته‌بندی و اولویت‌بندی موارد پین‌شده',
        'قابل انتقال بین اندروید و آیفون در فایل پشتیبان رمزنگاری‌شده',
      ],
      en: [
        'Parameterized SQLite storage surviving cold restarts',
        'Category filtering and pinned priority ordering',
        'Included in encrypted portable .avabackup cross-OS transfers',
      ],
      ar: [
        'تخزين SQLite مُعاملاتي يحتفظ بالبيانات بعد إعادة تشغيل التطبيق',
        'تصفية حسب الفئة وترتيب العناصر المثبّتة',
        'مشمولة ضمن النسخ الاحتياطي المشفر .avabackup بين أندرويد وآيفون',
      ],
    },
  },
  {
    id: 'tasks',
    persianTitle: 'وظایف، جلسات و دستیار اجرایی',
    title: { fa: 'وظایف و دستیار اجرایی', en: 'Tasks & Executive Copilot', ar: 'المهام والمساعد التنفيذي' },
    filePath: 'apps/ava_mobile/lib/features/tasks/tasks_meetings_screen.dart',
    summary: {
      fa: 'مدیریت وظایف آفلاین (جلسه با تیم، گزارش پروژه، برنامه ورزشی، یادآوری دارو)، اعلان محلی و رونویسی جلسات.',
      en: 'Offline task manager, local notification scheduling, offline Whisper Base meeting transcription storage, and daily executive brief.',
      ar: 'إدارة مهام دون اتصال، إشعارات محلية، تخزين تفريغ الاجتماعات عبر Whisper Base وملخص تنفيذي يومي.',
    },
    capabilities: {
      fa: [
        'ثبت و پیگیری وظایف با اولویت و وضعیت انجام در SQLite محلی',
        'ساختار ذخیره‌سازی رونویسی جلسات با Whisper Base',
        'مستقل از سرویس‌های تقویم ابری',
      ],
      en: [
        'Local SQLite persistence with priority and completion tracking',
        'Offline Whisper Base meeting transcription schema',
        'Zero cloud calendar lock-in',
      ],
      ar: [
        'حفظ محلي في SQLite مع تتبع الأولوية والإنجاز',
        'بنية جاهزة لتفريغ الاجتماعات محلياً عبر Whisper Base',
        'استقلالية كاملة عن تقاويم السحابة',
      ],
    },
  },
  {
    id: 'models',
    persianTitle: 'مدیریت مدل‌های آفلاین',
    title: { fa: 'مدیریت مدل‌های آفلاین', en: 'Offline Model Manager', ar: 'إدارة النماذج دون اتصال' },
    filePath: 'apps/ava_mobile/lib/features/models/model_manager_screen.dart',
    summary: {
      fa: 'اسلات‌های پیشنهادی دستگاه (Qwen3 1.7B Q4، Whisper Base، Pocket-TTS، Piper/VITS، E5 INT8) همراه با بررسی SHA-256 و مجوز.',
      en: 'Device-tailored model slots (Qwen3 1.7B Q4, Whisper Base, Pocket-TTS Farsi V2, Piper/VITS Persian, Multilingual E5 INT8) with streaming SHA-256 and SPDX checks.',
      ar: 'خانات نماذج مخصصة للجهاز (Qwen3 1.7B Q4 و Whisper Base و Pocket-TTS و Piper/VITS و E5 INT8) مع فحص SHA-256 والتراخيص.',
    },
    capabilities: {
      fa: [
        'محاسبه جریانی SHA-256 بدون بارگذاری فایل‌های چندگیگابایتی در رم',
        'دروازه مجوز تجاری SPDX برای جلوگیری از انتشار وزن‌های غیرمجاز',
        'ورود محلی مدل‌ها از حافظه گوشی',
      ],
      en: [
        'Streaming SHA-256 validation without loading multi-GB GGUF files into RAM',
        'Commercial license gate blocking unverified weights',
        'Local user-controlled import via OS file picker',
      ],
      ar: [
        'حساب SHA-256 متدفق دون تحميل ملفات ضخمة بالكامل في الذاكرة',
        'بوابة ترخيص تجاري SPDX لمنع استخدام الأوزان غير المصرح بها',
        'استيراد محلي كامل للملفات عبر منتقي النظام',
      ],
    },
  },
  {
    id: 'hardware',
    persianTitle: 'تشخیص سخت‌افزار و عملکرد',
    title: { fa: 'تشخیص سخت‌افزار و عملکرد', en: 'Hardware & Performance', ar: 'فحص العتاد والأداء' },
    filePath: 'apps/ava_mobile/lib/features/hardware/hardware_diagnostics_screen.dart',
    summary: {
      fa: 'دریافت وضعیت واقعی رم، دما و شتاب‌دهنده‌های Vulkan/Metal/Core ML از پل‌های Kotlin و Swift همراه با پشتیبان CPU NEON.',
      en: 'Real platform channel telemetry from Kotlin (Android) and Swift (iOS) probing RAM headroom, thermal state, Vulkan/Metal/Core ML availability, and CPU fallback.',
      ar: 'قراءة حقيقية للذاكرة والحرارة ومسرّعات Vulkan و Metal و Core ML عبر جسور Kotlin و Swift مع خيار احتياطي لـ CPU NEON.',
    },
    capabilities: {
      fa: [
        'پروفایل‌های اختصاصی گلکسی A52s (اسنپدراگون 778G) و آیفون ۱۴ پرو مکس (A16)',
        'بازگشت خودکار به CPU NEON و آزادسازی حافظه در هشدارهای دما و رم',
        'قفل بنچمارک پیش از فعال‌سازی پروفایل پیشرفته Qwen3 4B روی iOS',
      ],
      en: [
        'Galaxy A52s (Snapdragon 778G / 8 GB) & iPhone 14 Pro Max (A16 / 6 GB) profiles',
        'Automatic CPU NEON fallback and thermal/memory unloading hooks',
        'Benchmark gate before unlocking iOS Qwen3 4B advanced profile',
      ],
      ar: [
        'ملفات تعريف مخصصة لـ Galaxy A52s (8 GB) و iPhone 14 Pro Max (6 GB)',
        'رجوع تلقائي إلى CPU NEON وتفريغ النماذج عند ضغط الذاكرة أو الحرارة',
        'بوابة قياس أداء قبل تفعيل نموذج Qwen3 4B المتقدم على iOS',
      ],
    },
  },
  {
    id: 'privacy',
    persianTitle: 'حریم خصوصی و پشتیبان‌گیری',
    title: { fa: 'حریم خصوصی و پشتیبان‌گیری', en: 'Privacy & Encrypted Backup', ar: 'الخصوصية والنسخ الاحتياطي' },
    filePath: 'apps/ava_mobile/lib/features/privacy/privacy_backup_screen.dart',
    summary: {
      fa: 'ایزوله‌سازی کلیدها در Android Keystore و Apple Keychain، صدور فایل پشتیبان رمزنگاری‌شده .avabackup و پاک‌سازی کامل داده‌ها.',
      en: 'Hardware-backed Android Keystore and Apple Keychain isolation, airplane-mode readiness, AES-256-GCM versioned .avabackup export/import, and local data wipe.',
      ar: 'عزل المفاتيح في Android Keystore و Apple Keychain، ونسخ احتياطي مشفر .avabackup بـ AES-256-GCM مع خيار المسح الكامل.',
    },
    capabilities: {
      fa: [
        'رمزنگاری PBKDF2-HMAC-SHA256 (۲۱۰ هزار دور) + AES-256-GCM برای انتقال بین اندروید و iOS',
        'حذف کامل کلیدهای بومی دستگاه و وزن مدل‌ها از فایل پشتیبان',
        'پاک‌سازی یکپارچه تمام داده‌های شخصی از SQLite با یک کلیک',
      ],
      en: [
        'PBKDF2-HMAC-SHA256 (210k iterations) + AES-256-GCM cross-OS transfer',
        'Strictly excludes platform keys and proprietary model binaries',
        'One-tap complete local SQLite user data erasure',
      ],
      ar: [
        'تشفير PBKDF2-HMAC-SHA256 مع AES-256-GCM للنقل الآمن بين أندرويد وآيفون',
        'استبعاد صارم لمفاتيح الجهاز الأصلية وأوزان النماذج من النسخ الاحتياطي',
        'مسح شامل لجميع بيانات المستخدم المحلية بضغطة واحدة',
      ],
    },
  },
];

export const BLUEPRINT_CORRECTIONS: BlueprintCorrection[] = [
  {
    screen: { fa: 'پیش‌نمایش استودیو صدا', en: 'Voice Studio Thumbnail', ar: 'معاينة استوديو الصوت' },
    blueprintIssue: {
      fa: 'متن ناخوانا به شکل «شبیه‌سازی صنف»',
      en: 'Garbled glyph rendered as «شبیه‌سازی صنف»',
      ar: 'نص مشوّه ظهر بصيغة «شبیه‌سازی صنف»',
    },
    correctedPersian: 'استودیو شبیه‌سازی صدا',
  },
  {
    screen: { fa: 'پیش‌نمایش وظایف و برنامه‌ریزی', en: 'Tasks & Planning Thumbnail', ar: 'معاينة المهام والتخطيط' },
    blueprintIssue: {
      fa: 'غلط املایی «بیداری دارو»',
      en: 'Misspelled label «بیداری دارو»',
      ar: 'خطأ إملائي «بیداری دارو»',
    },
    correctedPersian: 'یادآوری دارو',
  },
  {
    screen: { fa: 'پیش‌نمایش پایگاه دانش و حافظه', en: 'RAG & Memory Thumbnails', ar: 'معاينة المعرفة والذاكرة' },
    blueprintIssue: {
      fa: 'سطرهای فارسی ناخوانای تولیدشده توسط تصویرساز',
      en: 'Distorted AI-generated Persian placeholder lines',
      ar: 'أسطر فارسية غير مقروءة في التصميم المرجعي',
    },
    correctedPersian: 'پایگاه دانش محلی (RAG) · حافظه بلندمدت و پروفایل',
  },
  {
    screen: { fa: 'زیرعنوان صفحه اصلی آوا', en: 'Voice Home Subtitle', ar: 'العنوان الفرعي للشاشة الرئيسية' },
    blueprintIssue: {
      fa: 'ناهماهنگی نیم‌فاصله در افعال فارسی',
      en: 'Inconsistent half-space (ZWNJ) spacing in Persian verbs',
      ar: 'عدم اتساق المسافات القصيرة في الأفعال الفارسية',
    },
    correctedPersian: 'در حال گوش دادن... / سلام، چطور می‌تونم کمکت کنم؟',
  },
];

export const DESIGN_TOKENS = [
  {
    name: { fa: 'بوم تاریک', en: 'Dark Canvas', ar: 'الخلفية الداكنة' },
    token: '--ava-bg (dark)',
    hex: '#070B19',
    role: { fa: '۶۰٪ پس‌زمینه اصلی سرمه‌ای عمیق', en: '60% primary obsidian-navy background', ar: '60% خلفية كحلية عميقة أساسية' },
  },
  {
    name: { fa: 'سطح تاریک', en: 'Dark Surface', ar: 'السطح الداكن' },
    token: '--ava-surface (dark)',
    hex: '#10172E',
    role: { fa: '۳۰٪ کارت‌ها، منو و ناوبری', en: '30% cards, drawers, navigation chrome', ar: '30% البطاقات والقوائم والتنقل' },
  },
  {
    name: { fa: 'مرز تاریک', en: 'Dark Border', ar: 'الحدود الداكنة' },
    token: '--ava-border (dark)',
    hex: '#28345E',
    role: { fa: 'جداکننده‌های ظریف ۱ پیکسلی', en: '1px hairline structural dividers', ar: 'فواصل هيكلية دقيقة بسمك 1px' },
  },
  {
    name: { fa: 'بنفش اصلی', en: 'Primary Violet', ar: 'البنفسجي الأساسي' },
    token: 'AvaColors.primaryViolet',
    hex: '#7C3AED',
    role: { fa: '۱۰٪ دکمه میکروفون و هسته گوی صوتی', en: '10% primary mic CTA & voice orb core', ar: '10% زر الميكروفون ونواة الكرة الصوتية' },
  },
  {
    name: { fa: 'فیروزه‌ای صوتی', en: 'Acoustic Cyan', ar: 'السماوي الصوتي' },
    token: 'AvaColors.accentCyan',
    hex: '#22D3EE',
    role: { fa: 'موج زنده صوتی و حلقه فعال', en: 'Active waveform & focused ring accent', ar: 'الموجة الصوتية النشطة والحلقة المضيئة' },
  },
  {
    name: { fa: 'بوم روشن', en: 'Light Canvas', ar: 'الخلفية الفاتحة' },
    token: '--ava-bg (light)',
    hex: '#F5F7FC',
    role: { fa: 'پس‌زمینه پرفرم و خوانای حالت روز', en: 'High-contrast daylight mode background', ar: 'خلفية عالية التباين للوضع النهاري' },
  },
  {
    name: { fa: 'سطح روشن', en: 'Light Surface', ar: 'السطح الفاتح' },
    token: '--ava-surface (light)',
    hex: '#FFFFFF',
    role: { fa: 'کارت‌ها و پنل‌ها در حالت روشن', en: 'Elevated cards & sheets in light mode', ar: 'البطاقات واللوحات في الوضع الفاتح' },
  },
  {
    name: { fa: 'متن روشن', en: 'Light Ink', ar: 'النص في الوضع الفاتح' },
    token: '--ava-fg (light)',
    hex: '#0F172A',
    role: { fa: 'کنتراست بالای WCAG AA+ برای متون', en: 'WCAG AA+ primary text contrast', ar: 'تباين نصي عالٍ وفق معيار WCAG AA+' },
  },
];

export const BUILD_COMMANDS: Array<{ label: LocalizedPair; command: string }> = [
  {
    label: {
      fa: '۱. بررسی ABI هسته بومی C++17 (لینوکس / macOS)',
      en: '1. Verify C++17 Native Core ABI (Linux / macOS)',
      ar: '1. التحقق من واجهة نواة C++17 الأصلية (لينكس / macOS)',
    },
    command:
      'g++ -std=c++17 -Wall -Wextra -Werror native/ava_inference_core/src/ava_inference_core.cpp native/llm/llama_adapter.cpp native/stt/whisper_adapter.cpp native/tts/onnx_tts_adapter.cpp native/embedding/embedding_adapter.cpp tests/cpp_abi_smoke_test.cpp -o /tmp/ava_cpp_smoke && /tmp/ava_cpp_smoke',
  },
  {
    label: {
      fa: '۲. نصب وابستگی‌ها، تحلیل ایستا و تست واحد Flutter',
      en: '2. Install Dependencies, Static Analysis & Unit Tests',
      ar: '2. تثبيت الحزم والتحليل الساكن واختبارات الوحدة في Flutter',
    },
    command: 'cd apps/ava_mobile && flutter pub get && flutter analyze && flutter test',
  },
  {
    label: {
      fa: '۳. خروجی‌های ARM64 اندروید (Samsung Galaxy A52s 5G)',
      en: '3. Android ARM64 Deliverables (Samsung Galaxy A52s 5G)',
      ar: '3. مخرجات أندرويد ARM64 لهاتف Samsung Galaxy A52s 5G',
    },
    command:
      'cd apps/ava_mobile && flutter build apk --release --target-platform android-arm64 && flutter build appbundle --release --target-platform android-arm64',
  },
  {
    label: {
      fa: '۴. ساخت XCFramework و IPA برای iOS (نیازمند macOS و Xcode)',
      en: '4. iOS XCFramework & IPA Deliverables (macOS + Xcode Required)',
      ar: '4. بناء XCFramework و IPA لنظام iOS (يتطلب macOS و Xcode)',
    },
    command:
      'bash native/scripts/build_ios_xcframework.sh && cd apps/ava_mobile && flutter build ios --release && flutter build ipa --release --export-options-plist=ios/ExportOptions.plist',
  },
];

export const ACCEPTANCE_CHECKLIST: AcceptanceStep[] = [
  {
    id: 1,
    title: { fa: 'نصب آوا روی Samsung Galaxy A52s 5G', en: 'Install AVA on Samsung Galaxy A52s 5G', ar: 'تثبيت آوا على Samsung Galaxy A52s 5G' },
    detail: { fa: 'نصب موفق Release APK معماری ARM64 روی اسنپدراگون 778G با ۸ گیگ رم.', en: 'Verify ARM64 release APK installs cleanly on Snapdragon 778G (8 GB RAM).', ar: 'التحقق من تثبيت APK الإصدار ARM64 على Snapdragon 778G بذاكرة 8 GB.' },
  },
  {
    id: 2,
    title: { fa: 'نصب آوا روی Apple iPhone 14 Pro Max', en: 'Install AVA on Apple iPhone 14 Pro Max', ar: 'تثبيت آوا على Apple iPhone 14 Pro Max' },
    detail: { fa: 'نصب بیلد امضاشده Xcode یا TestFlight روی تراشه A16 Bionic با ۶ گیگ رم.', en: 'Deploy signed Xcode/TestFlight build onto A16 Bionic (6 GB RAM).', ar: 'نشر النسخة الموقّعة عبر Xcode أو TestFlight على A16 Bionic بذاكرة 6 GB.' },
  },
  {
    id: 3,
    title: { fa: 'ورود فایل‌های مدل هوش مصنوعی آفلاین', en: 'Import Offline AI Model Weights', ar: 'استيراد أوزان نماذج الذكاء الاصطناعي المحلية' },
    detail: { fa: 'ورود Qwen3 1.7B Q4، Whisper Base، Piper/VITS (+ Pocket-TTS تاییدشده) و E5 INT8.', en: 'Load Qwen3 1.7B Q4, Whisper Base, Piper/VITS (+ verified Pocket-TTS), and E5 INT8.', ar: 'تحميل Qwen3 1.7B Q4 و Whisper Base و Piper/VITS و E5 INT8.' },
  },
  {
    id: 4,
    title: { fa: 'فعال‌سازی حالت پرواز (Airplane Mode)', en: 'Activate Airplane Mode', ar: 'تفعيل وضع الطيران (Airplane Mode)' },
    detail: { fa: 'قطع کامل Wi-Fi، اینترنت همراه و بلوتوث پیش از اجرای تمام تست‌ها.', en: 'Disable Wi-Fi, Cellular, and Bluetooth prior to running every inference test.', ar: 'تعطيل الواي فاي والبيانات الخلوية والبلوتوث قبل تنفيذ الاختبارات.' },
  },
  {
    id: 5,
    title: { fa: 'صحبت به فارسی در میکروفون', en: 'Speak Persian into Microphone', ar: 'التحدث بالفارسية في الميكروفون' },
    detail: { fa: 'بررسی مجوز پیش‌زمینه میکروفون و واکنش زنده گوی صوتی آوا.', en: 'Confirm foreground-only audio permission and live RMS orb modulation.', ar: 'تأكيد إذن الميكروفون الأمامي وتفاعل الكرة الصوتية مع الصوت.' },
  },
  {
    id: 6,
    title: { fa: 'دریافت رونویسی قابل‌فهم فارسی (STT)', en: 'Verify Persian Transcription (STT)', ar: 'التحقق من التفريغ الفارسي (STT)' },
    detail: { fa: 'تبدیل گفتار به متن فارسی توسط whisper.cpp محلی بدون هیچ تماس شبکه‌ای.', en: 'Receive intelligible Persian text from local whisper.cpp without network calls.', ar: 'استلام نص فارسي مفهوم من whisper.cpp المحلي دون أي اتصال شبكي.' },
  },
  {
    id: 7,
    title: { fa: 'تولید پاسخ با مدل زبانی محلی (LLM)', en: 'Generate Local LLM Response', ar: 'توليد استجابة عبر النموذج اللغوي المحلي' },
    detail: { fa: 'دریافت پاسخ فارسی استریم‌شده از llama.cpp در پنجره ۲۰۴۸ توکنی.', en: 'Stream Persian answer from llama.cpp within conservative 2048-token context.', ar: 'بث إجابة من llama.cpp ضمن سياق محافظ يبلغ 2048 رمزاً.' },
  },
  {
    id: 8,
    title: { fa: 'بازیابی دانش از سند محلی (RAG)', en: 'Retrieve Local Document Knowledge (RAG)', ar: 'استرجاع المعرفة من مستند محلي (RAG)' },
    detail: { fa: 'ورود یک یادداشت یا PDF فارسی و مشاهده ارجاع آن در پاسخ.', en: 'Ingest a local Persian note/PDF and confirm chunk citation in reply.', ar: 'استيراد ملاحظة أو ملف PDF محلي وتأكيد الاستشهاد به في الإجابة.' },
  },
  {
    id: 9,
    title: { fa: 'پخش صدای طبیعی فارسی (Neural TTS)', en: 'Play Natural Persian Spoken Output', ar: 'تشغيل نطق فارسي طبيعي (Neural TTS)' },
    detail: { fa: 'بررسی نرمال‌سازی، کسره اضافه و پخش صوتی با موتور عصبی محلی.', en: 'Verify shared Persian normalization/Ezafe G2P + neural TTS audio playback.', ar: 'التحقق من المعالجة اللغوية وتشغيل الصوت العصبي محلياً.' },
  },
  {
    id: 10,
    title: { fa: 'آزمون شبیه‌سازی مجاز صدای شخصی', en: 'Test Authorized Voice Cloning Gate', ar: 'اختبار بوابة استنساخ الصوت المصرح به' },
    detail: { fa: 'تأیید رضایت‌نامه، سنجش کیفیت SNR و وضعیت صادقانه Pocket-TTS در برابر Piper/VITS.', en: 'Confirm consent prompt, SNR audio check, and honest Pocket-TTS vs Piper/VITS status.', ar: 'التحقق من الموافقة وفحص SNR وحالة Pocket-TTS مقارنة بـ Piper/VITS.' },
  },
  {
    id: 11,
    title: { fa: 'ذخیره و بازیابی حافظه بلندمدت', en: 'Save & Retrieve Long-Term Memory', ar: 'حفظ واسترجاع الذاكرة طويلة المدى' },
    detail: { fa: 'ثبت یک مورد حافظه شخصی و تأیید بازیابی از SQLite.', en: 'Add a personal memory item and verify SQLite retrieval.', ar: 'إضافة عنصر ذاكرة شخصي وتأكيد استرجاعه من SQLite.' },
  },
  {
    id: 12,
    title: { fa: 'ایجاد و بازیابی وظیفه محلی', en: 'Create & Retrieve Local Task', ar: 'إنشاء واسترجاع مهمة محلية' },
    detail: { fa: 'ثبت وظیفه فارسی (مثلاً یادآوری دارو) و بررسی ماندگاری محلی.', en: 'Add a Persian task (e.g. یادآوری دارو) and verify local persistence.', ar: 'إضافة مهمة وتأكيد حفظها محلياً في قاعدة البيانات.' },
  },
  {
    id: 13,
    title: { fa: 'آزمون ماندگاری پس از راه‌اندازی مجدد', en: 'Cold Restart Persistence Test', ar: 'اختبار الثبات بعد إعادة التشغيل الكامل' },
    detail: { fa: 'بستن کامل و باز کردن مجدد برنامه روی هر دو گوشی بدون از دست رفتن داده.', en: 'Force-close and relaunch AVA on both handsets; confirm zero data loss.', ar: 'إغلاق التطبيق وإعادة فتحه على كلا الهاتفين دون فقدان أي بيانات.' },
  },
  {
    id: 14,
    title: { fa: 'تأیید صفر تماس شبکه‌ای در استنتاج آفلاین', en: 'Zero Mandatory Network Audit', ar: 'التحقق من انعدام الاتصال الشبكي أثناء الاستنتاج' },
    detail: { fa: 'اطمینان از عدم ارسال هیچ درخواست اجباری به شبکه در کل جلسه حالت پرواز.', en: 'Confirm zero outbound inference requests during full airplane-mode session.', ar: 'التأكد من عدم إرسال أي طلبات شبكة إجبارية طوال جلسة وضع الطيران.' },
  },
];
