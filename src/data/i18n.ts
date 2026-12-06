export type AppLang = 'fa' | 'en' | 'ar';

export interface LocalizedText {
  fa: string;
  en: string;
  ar: string;
}

export const LANG_META: Record<AppLang, { label: string; dir: 'rtl' | 'ltr'; htmlLang: string }> = {
  fa: { label: 'فارسی', dir: 'rtl', htmlLang: 'fa' },
  en: { label: 'English', dir: 'ltr', htmlLang: 'en' },
  ar: { label: 'العربية', dir: 'rtl', htmlLang: 'ar' },
};

export interface UiDictionary {
  brand: string;
  nav: {
    overview: string;
    explorer: string;
    design: string;
    hardware: string;
  };
  downloadZip: string;
  downloadApk: string;
  toolbarTitle: string;
  toolbarTagline: string;
  switchToLight: string;
  switchToDark: string;
  hero: {
    kicker: string;
    title: string;
    description: string;
    primaryCta: string;
    secondaryCta: string;
    blueprintAlt: string;
    blueprintFallbackTitle: string;
    blueprintFallbackSubtitle: string;
  };
  stats: {
    generatedFiles: string;
    linesOfCode: string;
    scanningDisk: string;
    sharedPackages: string;
    sharedPackagesSub: string;
    mobileScreens: string;
    mobileScreensSub: string;
    cppCheck: string;
    cppPassed: string;
  };
  env: {
    verifiedTitle: string;
    verifiedItems: string[];
    boundaryTitle: string;
    boundaryItems: string[];
    readLimitationsDoc: string;
  };
  explorer: {
    categories: Record<string, string>;
    searchPlaceholder: string;
    filesUnit: string;
    noMatches: string;
    linesUnit: string;
    copySource: string;
    copied: string;
    loadTreeError: string;
    loadFileError: string;
  };
  design: {
    tokensTitle: string;
    tokensSubtitle: string;
    screensTitle: string;
    screensSubtitle: string;
    inspectDart: string;
    implementedCapabilities: string;
    openInExplorer: string;
    correctionsTitle: string;
    correctionsSubtitle: string;
    colScreen: string;
    colIssue: string;
    colCorrected: string;
  };
  hardware: {
    profilesTitle: string;
    profilesSubtitle: string;
    colSpec: string;
    colA52s: string;
    colIphone: string;
    rows: Array<{ spec: string; a52s: string; iphone: string }>;
    buildTitle: string;
    buildSubtitle: string;
    copy: string;
    copied: string;
    acceptanceTitle: string;
    acceptanceSubtitle: string;
    reset: string;
    colRequirement: string;
  };
  footer: {
    copyright: string;
    buildGuide: string;
    voiceAudit: string;
    downloadMonorepo: string;
  };
}

export const UI_COPY: Record<AppLang, UiDictionary> = {
  fa: {
    brand: 'آوا — AVA AI',
    nav: {
      overview: 'نمای کلی',
      explorer: 'مرورگر سورس',
      design: 'سیستم طراحی',
      hardware: 'سخت‌افزار و بیلد',
    },
    downloadZip: 'دانلود ZIP',
    downloadApk: 'دانلود فایل نصب اندروید (APK)',
    toolbarTitle: 'هوش آبان · استودیو صدور مونو‌ریپوی Flutter + C++',
    toolbarTagline: 'یک هوش، دو پلتفرم، بدون وابستگی ابری اجباری',
    switchToLight: 'پوسته روشن',
    switchToDark: 'پوسته تاریک',
    hero: {
      kicker: 'معماری چندسکویی هوش آبان نسخه ۲.۰ · اندروید و iOS',
      title: 'مونو‌ریپوی قابل‌صدور دستیار هوشمند آفلاین آوا (Flutter، Dart و C++)',
      description:
        'این محیط، مخزن کامل سورس بومی AVA AI V2.0 را برای Samsung Galaxy A52s 5G و Apple iPhone 14 Pro Max بسته‌بندی می‌کند. این صفحه صرفاً ابزار بررسی سورس و صدور فایل ZIP است و جایگزین اپلیکیشن بومی موبایل یا هوش مصنوعی شبیه‌سازی‌شده نیست.',
      primaryCta: 'دانلود ava-ai-v2-monorepo.zip',
      secondaryCta: 'مشاهده فایل‌های مونو‌ریپو',
      blueprintAlt: 'بلوپرینت رسمی طراحی محصول چندسکویی آوا برای سامسونگ گلکسی A52s و آیفون ۱۴ پرو مکس',
      blueprintFallbackTitle: 'آوا — AVA AI V2.0',
      blueprintFallbackSubtitle: 'مرجع بصری رسمی (تاریک سرمه‌ای-بنفش · سه‌زبانه)',
    },
    stats: {
      generatedFiles: 'فایل‌های سورس تولیدشده',
      linesOfCode: 'خط کد',
      scanningDisk: 'در حال اسکن...',
      sharedPackages: 'پکیج‌های مشترک Dart',
      sharedPackagesSub: 'طراحی · زبان‌شناسی · RAG · FFI · امنیت',
      mobileScreens: 'صفحات موبایل Flutter',
      mobileScreensSub: 'سه‌زبانه (فارسی/انگلیسی/عربی) · تاریک و روشن',
      cppCheck: 'بررسی ABI هسته C++17',
      cppPassed: 'تأیید شد',
    },
    env: {
      verifiedTitle: 'تأییدشده در همین محیط لینوکس',
      verifiedItems: [
        'مونو‌ریپوی کامل روی دیسک در تمامی مسیرهای درخواستی (apps، packages، native، models، tests، benchmarks، docs و CI) ایجاد شده است.',
        'هسته استنتاج بومی C++17 (ava_inference_c_api.h و آداپترها) با g++ -std=c++17 -Wall -Wextra -Werror بدون خطا کامپایل و تست دود (Smoke Test) آن با موفقیت اجرا شد.',
        'بسته‌بندی زنده ZIP روی سرور با محدودسازی دقیق مسیر (بدون اجرای شِل و بدون امکان Path Traversal) انجام می‌شود.',
      ],
      boundaryTitle: 'مراحل باقی‌مانده روی سیستم توسعه‌دهنده (محدودیت محیط)',
      boundaryItems: [
        'ابزارهای Flutter SDK، Dart، CMake، Android NDK و Xcode (نیازمند macOS) در این کانتینر لینوکس نصب نیستند؛ بنابراین هیچ APK، IPA یا نتیجه تست دستگاه فیزیکی جعل نشده است.',
        'فایل ZIP را در سیستم مجهز به Flutter و Android Studio / Xcode استخراج کنید، کتابخانه‌های llama.cpp، whisper.cpp و ONNX Runtime را متصل کرده و طبق docs/BUILD_AND_INSTALL.md بیلد بگیرید.',
      ],
      readLimitationsDoc: 'مطالعه docs/ENVIRONMENT_LIMITATIONS.md',
    },
    explorer: {
      categories: {
        all: 'همه فایل‌ها',
        'apps/ava_mobile/lib': 'رابط Flutter',
        packages: 'پکیج‌های Dart',
        native: 'هسته C++',
        'apps/ava_mobile/android': 'اندروید',
        'apps/ava_mobile/ios': 'iOS',
        models: 'مدل‌ها و CI',
      },
      searchPlaceholder: 'فیلتر مسیر فایل (مثلاً .cpp، .swift، .dart)',
      filesUnit: 'فایل',
      noMatches: 'فایلی مطابق جست‌وجو یافت نشد.',
      linesUnit: 'خط',
      copySource: 'کپی سورس',
      copied: 'کپی شد',
      loadTreeError: 'خطا در بارگذاری ساختار مونو‌ریپو.',
      loadFileError: 'امکان خواندن فایل وجود نداشت:',
    },
    design: {
      tokensTitle: 'توکن‌های بصری استخراج‌شده (پوسته تاریک پیش‌فرض + روشن)',
      tokensSubtitle:
        'در Flutter درون پکیج ava_design_system با فونت‌های Vazirmatn و Noto Sans Arabic برای راست‌به‌چپ، Plus Jakarta Sans برای انگلیسی و JetBrains Mono برای داده‌های فنی پیاده‌سازی شده است.',
      screensTitle: 'ده صفحه واکنش‌گرای موبایل Flutter',
      screensSubtitle:
        'هر قابلیت کلیدی در بلوپرینت آوا به‌صورت یک صفحه مستقل Flutter متصل به SQLite محلی و پل‌های بومی اندروید و iOS پیاده‌سازی شده است.',
      inspectDart: 'مشاهده کد Dart',
      implementedCapabilities: 'قابلیت‌های پیاده‌سازی‌شده',
      openInExplorer: 'باز کردن در مرورگر سورس',
      correctionsTitle: 'اصلاحات نگارشی و بصری اعمال‌شده نسبت به تصویر مرجع',
      correctionsSubtitle:
        'تمام خطاهای املایی و حروف ناخوانای تولیدشده در تصویر مفهومی مرجع در رابط Flutter اصلاح شده‌اند.',
      colScreen: 'صفحه / بخش',
      colIssue: 'ایراد موجود در تصویر مرجع',
      colCorrected: 'متن فارسی اصلاح‌شده',
    },
    hardware: {
      profilesTitle: 'پروفایل‌های هوش مصنوعی دستگاه‌های هدف',
      profilesSubtitle:
        'تنظیمات محافظه‌کارانه از کرش حافظه روی گوشی‌های ۶ تا ۸ گیگابایت جلوگیری می‌کند و اجرای CPU ARM64 NEON همیشه به‌عنوان پشتیبان فعال است.',
      colSpec: 'مشخصه',
      colA52s: 'Samsung Galaxy A52s 5G (اندروید)',
      colIphone: 'Apple iPhone 14 Pro Max (iOS)',
      rows: [
        {
          spec: 'تراشه و حافظه',
          a52s: 'Snapdragon 778G · 8 GB RAM · 256 GB · Adreno 642L',
          iphone: 'Apple A16 Bionic · 6 GB RAM · Apple GPU · Neural Engine',
        },
        {
          spec: 'سقف ایمن حافظه اپ',
          a52s: '2,600 MB (مدیریت onTrimMemory)',
          iphone: '2,200 MB (محدودیت Jetsam و پایش thermalState)',
        },
        {
          spec: 'مدل زبانی پیش‌فرض (LLM)',
          a52s: 'Qwen3 1.7B Q4 (2048 ctx) / پشتیبان 0.6B',
          iphone: 'Qwen3 1.7B Q4 (2048 ctx) · نسخه 4B Q4 منوط به بنچمارک',
        },
        {
          spec: 'تشخیص گفتار و بردارسازی',
          a52s: 'Whisper Base Multilingual + E5 Small INT8',
          iphone: 'Whisper Base (Small منوط به بنچمارک) + E5 Small INT8',
        },
        {
          spec: 'تولید گفتار و شبیه‌سازی صدا',
          a52s: 'Pocket-TTS Farsi V2 (دروازه تأیید) + پشتیبان Piper/VITS',
          iphone: 'Pocket-TTS Farsi V2 (دروازه تأیید) + پشتیبان Piper/VITS',
        },
        {
          spec: 'شتاب‌دهنده‌های سخت‌افزاری',
          a52s: 'ARM64 NEON · Vulkan (پروب) · QNN (فقط لیست مجاز)',
          iphone: 'ARM64 NEON · Metal · Core ML EP (انتخابی)',
        },
      ],
      buildTitle: 'دستورات بیلد و کامپایل روی سیستم توسعه‌دهنده',
      buildSubtitle:
        'پس از استخراج ava-ai-v2-monorepo.zip، این دستورات را در محیط Flutter + Android NDK و macOS Xcode اجرا کنید.',
      copy: 'کپی',
      copied: 'کپی شد',
      acceptanceTitle: 'چک‌لیست ۱۴ مرحله‌ای آزمون پذیرش روی دستگاه فیزیکی (بخش ۱۸)',
      acceptanceSubtitle:
        'پیش‌نمایش مرورگر آزمون پذیرش محسوب نمی‌شود. هر مرحله را در حالت پرواز به‌طور مستقل روی هر دو گوشی بررسی کنید.',
      reset: 'بازنشانی',
      colRequirement: 'الزام آزمون پذیرش فیزیکی',
    },
    footer: {
      copyright: 'آوا نسخه ۲.۰ · هوش آبان (HooshAban) · معماری چندسکویی کاملاً آفلاین',
      buildGuide: 'راهنمای بیلد',
      voiceAudit: 'ممیزی شبیه‌سازی صدا',
      downloadMonorepo: 'دانلود ZIP مونو‌ریپو',
    },
  },
  en: {
    brand: 'AVA AI',
    nav: {
      overview: 'Overview',
      explorer: 'Source Explorer',
      design: 'Design System',
      hardware: 'Hardware & Build',
    },
    downloadZip: 'Download ZIP',
    downloadApk: 'Download Android APK',
    toolbarTitle: 'HooshAban · Exportable Flutter + C++ Monorepo Studio',
    toolbarTagline: 'One intelligence. Two platforms. Zero mandatory cloud dependency.',
    switchToLight: 'Light Mode',
    switchToDark: 'Dark Mode',
    hero: {
      kicker: 'HooshAban Cross-Platform Architecture V2.0 · Android & iOS',
      title: 'Exportable Flutter, Dart & C++ Offline Persian AI Monorepo',
      description:
        'This workspace packages the complete native-capability AVA AI V2.0 source repository for Samsung Galaxy A52s 5G and Apple iPhone 14 Pro Max. It is a developer export packager and source inspector—not a web wrapper or simulated mobile assistant.',
      primaryCta: 'Download ava-ai-v2-monorepo.zip',
      secondaryCta: 'Browse Monorepo Files',
      blueprintAlt: 'Official AVA AI V2.0 cross-platform product design blueprint for Samsung Galaxy A52s and iPhone 14 Pro Max',
      blueprintFallbackTitle: 'AVA AI V2.0',
      blueprintFallbackSubtitle: 'Official Blueprint Reference (Dark Obsidian-Violet · Trilingual)',
    },
    stats: {
      generatedFiles: 'Generated Source Files',
      linesOfCode: 'lines of code',
      scanningDisk: 'Scanning disk...',
      sharedPackages: 'Shared Dart Packages',
      sharedPackagesSub: 'UI · Linguistics · RAG · FFI · Security',
      mobileScreens: 'Mobile Feature Screens',
      mobileScreensSub: 'Trilingual (FA/EN/AR) · Dark & Light',
      cppCheck: 'Native C++17 ABI Check',
      cppPassed: 'Passed',
    },
    env: {
      verifiedTitle: 'Verified Directly in This Linux Workspace',
      verifiedItems: [
        'Complete exportable monorepo written on disk across all required directories (apps/, packages/, native/, models/, tests/, benchmarks/, docs/, .github/).',
        'Native C++17 inference core (ava_inference_c_api.h + adapters) compiled cleanly with g++ -std=c++17 -Wall -Wextra -Werror and passed tests/cpp_abi_smoke_test.cpp.',
        'Server-streamed ZIP packager (ava-ai-v2-monorepo.zip) enforces strict path confinement with zero shell execution.',
      ],
      boundaryTitle: 'Remaining Workstation Build Steps (Environment Boundary)',
      boundaryItems: [
        'Flutter SDK, Dart SDK, CMake, Android NDK, and macOS Xcode are not installed in this Linux container—no APK, IPA, or physical handset test result has been fabricated.',
        'Extract the downloaded ZIP into a Flutter + Android Studio / Xcode workstation, attach verified llama.cpp, whisper.cpp, and ONNX Runtime libraries, and follow docs/BUILD_AND_INSTALL.md.',
      ],
      readLimitationsDoc: 'Read docs/ENVIRONMENT_LIMITATIONS.md',
    },
    explorer: {
      categories: {
        all: 'All Files',
        'apps/ava_mobile/lib': 'Flutter UI',
        packages: 'Dart Packages',
        native: 'C++ Core',
        'apps/ava_mobile/android': 'Android',
        'apps/ava_mobile/ios': 'iOS',
        models: 'Models & CI',
      },
      searchPlaceholder: 'Filter file path (e.g. .cpp, .swift, .dart)',
      filesUnit: 'files',
      noMatches: 'No matching monorepo files.',
      linesUnit: 'lines',
      copySource: 'Copy source',
      copied: 'Copied',
      loadTreeError: 'Unable to load monorepo file tree.',
      loadFileError: 'Could not read',
    },
    design: {
      tokensTitle: 'Extracted Visual Design Tokens (Dark Default + Light Mode)',
      tokensSubtitle:
        'Implemented in Flutter inside packages/ava_design_system with Vazirmatn & Noto Sans Arabic RTL typography, Plus Jakarta Sans for English, and JetBrains Mono tabular telemetry.',
      screensTitle: 'Ten Responsive Flutter Mobile Screens',
      screensSubtitle:
        'Every major concept from the AVA AI blueprint is implemented as a dedicated Flutter screen wired to local SQLite and native Android/iOS bridges.',
      inspectDart: 'Inspect Dart source',
      implementedCapabilities: 'Implemented Capabilities',
      openInExplorer: 'Open in Source Explorer',
      correctionsTitle: 'Persian Spelling & Glyph Corrections Applied From Blueprint',
      correctionsSubtitle:
        'All garbled or misspelled Persian strings present in the reference concept artwork have been corrected across the Flutter UI.',
      colScreen: 'Screen / Area',
      colIssue: 'Reference Artwork Issue',
      colCorrected: 'Corrected Persian Copy',
    },
    hardware: {
      profilesTitle: 'Mandatory Target Device AI Profiles',
      profilesSubtitle:
        'Conservative defaults prevent out-of-memory kills on 6–8 GB mobile handsets. CPU ARM64 NEON remains a mandatory fallback on both platforms.',
      colSpec: 'Specification',
      colA52s: 'Samsung Galaxy A52s 5G (Android)',
      colIphone: 'Apple iPhone 14 Pro Max (iOS)',
      rows: [
        {
          spec: 'SoC & Memory',
          a52s: 'Snapdragon 778G · 8 GB RAM · 256 GB · Adreno 642L',
          iphone: 'Apple A16 Bionic · 6 GB RAM · Apple GPU · Neural Engine',
        },
        {
          spec: 'Safe App Memory Budget',
          a52s: '2,600 MB (onTrimMemory unloading)',
          iphone: '2,200 MB (Jetsam & thermalState guard)',
        },
        {
          spec: 'Default Local LLM',
          a52s: 'Qwen3 1.7B Q4 (2048 ctx) / 0.6B fallback',
          iphone: 'Qwen3 1.7B Q4 (2048 ctx) · Optional 4B Q4 (benchmark-gated)',
        },
        {
          spec: 'STT & Embeddings',
          a52s: 'Whisper Base Multilingual + E5 Small INT8',
          iphone: 'Whisper Base (Small gated) + E5 Small INT8',
        },
        {
          spec: 'TTS & Voice Cloning',
          a52s: 'Pocket-TTS Farsi V2 (gated) + Piper/VITS Persian fallback',
          iphone: 'Pocket-TTS Farsi V2 (gated) + Piper/VITS Persian fallback',
        },
        {
          spec: 'Hardware Backends',
          a52s: 'ARM64 NEON · Vulkan (probe) · QNN (allowlisted only)',
          iphone: 'ARM64 NEON · Metal · Core ML EP (selective)',
        },
      ],
      buildTitle: 'Workstation Build & Compilation Commands',
      buildSubtitle:
        'After extracting ava-ai-v2-monorepo.zip, run these commands in your Flutter + Android NDK / macOS Xcode workstation.',
      copy: 'Copy',
      copied: 'Copied',
      acceptanceTitle: '14-Step Physical Device Acceptance Tracker (Section 18)',
      acceptanceSubtitle:
        'A browser preview is never an acceptance test. Track real physical airplane-mode verification independently on both handsets.',
      reset: 'Reset',
      colRequirement: 'Physical Acceptance Requirement',
    },
    footer: {
      copyright: 'AVA AI V2.0 · HooshAban · Offline-First Cross-Platform Architecture',
      buildGuide: 'Build Guide',
      voiceAudit: 'Voice Cloning Audit',
      downloadMonorepo: 'Download Monorepo ZIP',
    },
  },
  ar: {
    brand: 'آوا — AVA AI',
    nav: {
      overview: 'نظرة عامة',
      explorer: 'مستعرض الشيفرة',
      design: 'نظام التصميم',
      hardware: 'العتاد والبناء',
    },
    downloadZip: 'تحميل ZIP',
    downloadApk: 'تحميل ملف تطبيق أندرويد (APK)',
    toolbarTitle: 'هوش آبان · استوديو تصدير مستودع Flutter + C++',
    toolbarTagline: 'ذكاء واحد، منصتان، دون اعتماد إجباري على السحابة',
    switchToLight: 'الوضع الفاتح',
    switchToDark: 'الوضع الداكن',
    hero: {
      kicker: 'معمارية هوش آبان متعددة المنصات الإصدار 2.0 · أندرويد و iOS',
      title: 'مستودع آوا القابل للتصدير للمساعد الذكي دون اتصال (Flutter و Dart و C++)',
      description:
        'تُجمّع مساحة العمل هذه مستودع الشيفرة الأصلي الكامل لـ AVA AI V2.0 لهاتفي Samsung Galaxy A52s 5G و Apple iPhone 14 Pro Max. هذه الواجهة مخصّصة لفحص الشيفرة وتنزيل أرشيف ZIP وليست غلاف ويب أو محاكاة لتطبيق محلي.',
      primaryCta: 'تحميل ava-ai-v2-monorepo.zip',
      secondaryCta: 'استعراض ملفات المستودع',
      blueprintAlt: 'المخطط التصميمي الرسمي متعدد المنصات لتطبيق AVA AI على Samsung Galaxy A52s و iPhone 14 Pro Max',
      blueprintFallbackTitle: 'آوا — AVA AI V2.0',
      blueprintFallbackSubtitle: 'المرجع البصري الرسمي (داكن كحلي-بنفسجي · ثلاثي اللغات)',
    },
    stats: {
      generatedFiles: 'ملفات الشيفرة المُنشأة',
      linesOfCode: 'سطر برمجي',
      scanningDisk: 'جارٍ الفحص...',
      sharedPackages: 'حزم Dart المشتركة',
      sharedPackagesSub: 'التصميم · اللغويات · RAG · FFI · الأمان',
      mobileScreens: 'شاشات Flutter للهاتف',
      mobileScreensSub: 'ثلاثي اللغات (فارسية/إنجليزية/عربية) · داكن وفاتح',
      cppCheck: 'فحص واجهة C++17 ABI',
      cppPassed: 'ناجح',
    },
    env: {
      verifiedTitle: 'تم التحقق مباشرة في بيئة لينكس الحالية',
      verifiedItems: [
        'تم إنشاء المستودع الكامل على القرص بجميع المجلدات المطلوبة (apps و packages و native و models و tests و benchmarks و docs و CI).',
        'تمت ترجمة نواة الاستنتاج الأصلية C++17 (ava_inference_c_api.h والمحوّلات) بنجاح عبر g++ -std=c++17 -Wall -Wextra -Werror واجتياز اختبار الدخان بنجاح.',
        'يُنشئ الخادم أرشيف ZIP مباشر مع حصر صارم لمسارات الملفات دون تنفيذ أوامر Shell.',
      ],
      boundaryTitle: 'خطوات البناء المتبقية على جهاز التطوير (حدود البيئة)',
      boundaryItems: [
        'أدوات Flutter SDK و Dart و CMake و Android NDK و Xcode (يتطلب macOS) غير مثبّتة في هذه الحاوية؛ لذلك لم يتم اختلاق أي ملف APK أو IPA أو نتائج اختبار على أجهزة فعلية.',
        'قم بفك ضغط ملف ZIP في محطة عمل مزوّدة بـ Flutter و Android Studio / Xcode، واربط مكتبات llama.cpp و whisper.cpp و ONNX Runtime وفق docs/BUILD_AND_INSTALL.md.',
      ],
      readLimitationsDoc: 'قراءة docs/ENVIRONMENT_LIMITATIONS.md',
    },
    explorer: {
      categories: {
        all: 'كل الملفات',
        'apps/ava_mobile/lib': 'واجهة Flutter',
        packages: 'حزم Dart',
        native: 'نواة C++',
        'apps/ava_mobile/android': 'أندرويد',
        'apps/ava_mobile/ios': 'iOS',
        models: 'النماذج و CI',
      },
      searchPlaceholder: 'تصفية مسار الملف (مثل .cpp أو .swift أو .dart)',
      filesUnit: 'ملف',
      noMatches: 'لا توجد ملفات مطابقة للبحث.',
      linesUnit: 'سطر',
      copySource: 'نسخ الشيفرة',
      copied: 'تم النسخ',
      loadTreeError: 'تعذّر تحميل شجرة ملفات المستودع.',
      loadFileError: 'تعذّرت قراءة الملف:',
    },
    design: {
      tokensTitle: 'رموز التصميم البصري المستخلصة (داكن افتراضي + وضع فاتح)',
      tokensSubtitle:
        'مُنفّذة في Flutter داخل حزمة ava_design_system مع خطوط Vazirmatn و Noto Sans Arabic للاتجاه من اليمين إلى اليسار، و Plus Jakarta Sans للإنجليزية و JetBrains Mono للبيانات التقنية.',
      screensTitle: 'عشر شاشات Flutter متجاوبة للهواتف',
      screensSubtitle:
        'تم تنفيذ كل ميزة أساسية في مخطط AVA AI كشاشة Flutter مستقلة متصلة بقاعدة SQLite المحلية وجسور أندرويد و iOS.',
      inspectDart: 'فحص شيفرة Dart',
      implementedCapabilities: 'القدرات المُنفّذة',
      openInExplorer: 'فتح في مستعرض الشيفرة',
      correctionsTitle: 'التصحيحات الإملائية والبصرية المطبّقة من المخطط المرجعي',
      correctionsSubtitle:
        'تم تصحيح جميع النصوص الفارسية المشوّهة أو الخاطئة إملائياً في التصميم المرجعي داخل واجهة Flutter.',
      colScreen: 'الشاشة / القسم',
      colIssue: 'الملاحظة في التصميم المرجعي',
      colCorrected: 'النص الفارسي المصحّح',
    },
    hardware: {
      profilesTitle: 'ملفات تعريف الذكاء الاصطناعي للأجهزة المستهدفة',
      profilesSubtitle:
        'الإعدادات المحافظة تمنع انهيار الذاكرة على الهواتف بسعة 6–8 جيجابايت، مع بقاء معالج ARM64 NEON خياراً احتياطياً إلزامياً.',
      colSpec: 'المواصفة',
      colA52s: 'Samsung Galaxy A52s 5G (أندرويد)',
      colIphone: 'Apple iPhone 14 Pro Max (iOS)',
      rows: [
        {
          spec: 'المعالج والذاكرة',
          a52s: 'Snapdragon 778G · 8 GB RAM · 256 GB · Adreno 642L',
          iphone: 'Apple A16 Bionic · 6 GB RAM · Apple GPU · Neural Engine',
        },
        {
          spec: 'حد الذاكرة الآمن للتطبيق',
          a52s: '2,600 MB (تفريغ عبر onTrimMemory)',
          iphone: '2,200 MB (حماية Jetsam ومراقبة thermalState)',
        },
        {
          spec: 'النموذج اللغوي الافتراضي',
          a52s: 'Qwen3 1.7B Q4 (2048 ctx) / احتياطي 0.6B',
          iphone: 'Qwen3 1.7B Q4 (2048 ctx) · خيار 4B Q4 بعد اختبار الأداء',
        },
        {
          spec: 'التعرف على الكلام والتضمين',
          a52s: 'Whisper Base Multilingual + E5 Small INT8',
          iphone: 'Whisper Base (Small مشروط بالقياس) + E5 Small INT8',
        },
        {
          spec: 'توليد الصوت واستنساخه',
          a52s: 'Pocket-TTS Farsi V2 (بوابة تحقق) + بديل Piper/VITS',
          iphone: 'Pocket-TTS Farsi V2 (بوابة تحقق) + بديل Piper/VITS',
        },
        {
          spec: 'المسرّعات العتادية',
          a52s: 'ARM64 NEON · Vulkan (فحص) · QNN (القائمة المعتمدة فقط)',
          iphone: 'ARM64 NEON · Metal · Core ML EP (انتقائي)',
        },
      ],
      buildTitle: 'أوامر البناء والترجمة على محطة التطوير',
      buildSubtitle:
        'بعد فك ضغط ava-ai-v2-monorepo.zip، نفّذ هذه الأوامر في بيئة Flutter + Android NDK و macOS Xcode.',
      copy: 'نسخ',
      copied: 'تم النسخ',
      acceptanceTitle: 'قائمة القبول الميداني من 14 خطوة على الأجهزة الفعلية (القسم 18)',
      acceptanceSubtitle:
        'معاينة المتصفح ليست اختبار قبول. تحقّق من كل خطوة بوضع الطيران بشكل مستقل على كلا الهاتفين.',
      reset: 'إعادة ضبط',
      colRequirement: 'متطلب اختبار القبول الفعلي',
    },
    footer: {
      copyright: 'آوا الإصدار 2.0 · هوش آبان (HooshAban) · معمارية متعددة المنصات دون اتصال',
      buildGuide: 'دليل البناء',
      voiceAudit: 'تدقيق استنساخ الصوت',
      downloadMonorepo: 'تحميل ZIP للمستودع',
    },
  },
};
