/// Shared Cross-Platform Persian Linguistic Preprocessing & G2P Engine.
/// Executes identically on Android and iOS before Piper/VITS or Pocket-TTS Farsi V2 synthesis.
class PronunciationEntry {
  const PronunciationEntry({
    required this.grapheme,
    required this.phonemeIpa,
    this.contextRegex,
    this.forceEzafe = false,
  });

  final String grapheme;
  final String phonemeIpa;
  final String? contextRegex;
  final bool forceEzafe;
}

class LinguisticAnalysisResult {
  const LinguisticAnalysisResult({
    required this.originalText,
    required this.normalizedText,
    required this.expandedText,
    required this.ezafeAnnotatedText,
    required this.phonemesIpa,
    required this.sentences,
    required this.appliedRules,
  });

  final String originalText;
  final String normalizedText;
  final String expandedText;
  final String ezafeAnnotatedText;
  final String phonemesIpa;
  final List<String> sentences;
  final List<String> appliedRules;
}

class PersianLinguisticEngine {
  PersianLinguisticEngine({List<PronunciationEntry>? customDictionary})
      : _dictionary = List.of(customDictionary ?? const []);

  final List<PronunciationEntry> _dictionary;

  static const Map<String, String> _techLexicon = {
    'AVA': 'آوا',
    'AI': 'اِی‌آی',
    'RAG': 'رَگ',
    'LLM': 'اِل‌اِل‌اِم',
    'ONNX': 'آنیکس',
    'PDF': 'پی‌دی‌اِف',
    'GPU': 'جی‌پی‌یو',
    'CPU': 'سی‌پی‌یو',
    'iOS': 'آی‌او‌اِس',
    'Android': 'اندروید',
    'Whisper': 'ویسپر',
    'Qwen3': 'کوئِن سه',
    'Flutter': 'فلاتِر',
    'Metal': 'مِتال',
    'Vulkan': 'وولکان',
  };

  static const Map<String, String> _persianDigitsToAscii = {
    '۰': '0', '۱': '1', '۲': '2', '۳': '3', '۴': '4',
    '۵': '5', '۶': '6', '۷': '7', '۸': '8', '۹': '9',
    '٠': '0', '١': '1', '٢': '2', '٣': '3', '٤': '4',
    '٥': '5', '٦': '6', '٧': '7', '٨': '8', '٩': '9',
  };

  static const List<String> _ones = [
    'صفر', 'یک', 'دو', 'سه', 'چهار', 'پنج', 'شش', 'هفت', 'هشت', 'نه',
  ];
  static const List<String> _teens = [
    'ده', 'یازده', 'دوازده', 'سیزده', 'چهارده',
    'پانزده', 'شانزده', 'هفده', 'هجده', 'نوزده',
  ];
  static const List<String> _tens = [
    '', '', 'بیست', 'سی', 'چهل', 'پنجاه', 'شصت', 'هفتاد', 'هشتاد', 'نود',
  ];
  static const List<String> _hundreds = [
    '', 'صد', 'دویست', 'سیصد', 'چهارصد', 'پانصد',
    'ششصد', 'هفتصد', 'هشتصد', 'نهصد',
  ];

  static const List<String> _jalaliMonths = [
    '', 'فروردین', 'اردیبهشت', 'خرداد', 'تیر', 'مرداد', 'شهریور',
    'مهر', 'آبان', 'آذر', 'دی', 'بهمن', 'اسفند',
  ];

  static const Set<String> _ezafeHeadNouns = {
    'مدل', 'پایگاه', 'دستیار', 'هوش', 'حافظه', 'شبیه‌سازی',
    'صدای', 'گزارش', 'جلسه', 'برنامه', 'یادآوری', 'تنظیمات',
    'پردازش', 'سیستم', 'کاربر', 'پروفایل', 'کیفیت', 'سرعت',
  };

  void upsertRule(PronunciationEntry entry) {
    _dictionary.removeWhere((e) => e.grapheme == entry.grapheme);
    _dictionary.add(entry);
  }

  void removeRule(String grapheme) {
    _dictionary.removeWhere((e) => e.grapheme == grapheme);
  }

  List<PronunciationEntry> get customDictionary => List.unmodifiable(_dictionary);

  /// 1. Normalize Arabic Yeh/Kaf, ZWNJ half-spaces, punctuation, and extra whitespace.
  String normalize(String input) {
    var text = input
        .replaceAll('\u064A', '\u06CC') // Arabic Yeh -> Persian Yeh
        .replaceAll('\u0643', '\u06A9') // Arabic Kaf -> Persian Kaf
        .replaceAll('\u0629', '\u0647') // Teh Marbuta -> Heh
        .replaceAll('\u0640', '') // Kashida removal
        .replaceAll('\u200B', '\u200C')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    // Standardize common Persian prefixes with ZWNJ (می‌، نمی‌)
    text = text.replaceAllMapped(
      RegExp(r'\b(نمی|می)\s+([\u0600-\u06FF]+)'),
      (m) => '${m.group(1)}\u200C${m.group(2)}',
    );
    return text;
  }

  /// 2. Expand Persian/Jalali dates (YYYY/MM/DD), technical Latin tokens, and cardinal numbers.
  String expandNumbersDatesAndTech(String normalized, List<String> appliedRules) {
    var asciiNum = normalized;
    _persianDigitsToAscii.forEach((fa, en) {
      asciiNum = asciiNum.replaceAll(fa, en);
    });

    // Jalali/Gregorian YYYY/MM/DD date expansion
    asciiNum = asciiNum.replaceAllMapped(
      RegExp(r'\b(13\d{2}|14\d{2}|20\d{2})/(\d{1,2})/(\d{1,2})\b'),
      (m) {
        final year = int.parse(m.group(1)!);
        final month = int.parse(m.group(2)!);
        final day = int.parse(m.group(3)!);
        appliedRules.add('date_expansion:${m.group(0)}');
        if (year < 1600 && month >= 1 && month <= 12) {
          return '${numberToPersianWords(day)} ${_jalaliMonths[month]} ${numberToPersianWords(year)}';
        }
        return '${numberToPersianWords(day)} ماه ${numberToPersianWords(month)} سال ${numberToPersianWords(year)}';
      },
    );

    // Mixed Persian-English technical vocabulary transliteration
    _techLexicon.forEach((en, fa) {
      final regex = RegExp('\\b${RegExp.escape(en)}\\b');
      if (regex.hasMatch(asciiNum)) {
        appliedRules.add('tech_lexicon:$en->$fa');
        asciiNum = asciiNum.replaceAll(regex, fa);
      }
    });

    // Standalone integer expansion
    asciiNum = asciiNum.replaceAllMapped(RegExp(r'\b\d{1,6}\b'), (m) {
      final value = int.tryParse(m.group(0)!);
      if (value == null) return m.group(0)!;
      appliedRules.add('number_expansion:$value');
      return numberToPersianWords(value);
    });

    return asciiNum;
  }

  String numberToPersianWords(int n) {
    if (n < 0) return 'منفی ${numberToPersianWords(-n)}';
    if (n < 10) return _ones[n];
    if (n < 20) return _teens[n - 10];
    if (n < 100) {
      final t = n ~/ 10;
      final r = n % 10;
      return r == 0 ? _tens[t] : '${_tens[t]} و ${_ones[r]}';
    }
    if (n < 1000) {
      final h = n ~/ 100;
      final r = n % 100;
      return r == 0 ? _hundreds[h] : '${_hundreds[h]} و ${numberToPersianWords(r)}';
    }
    final th = n ~/ 1000;
    final r = n % 1000;
    final prefix = th == 1 ? 'هزار' : '${numberToPersianWords(th)} هزار';
    return r == 0 ? prefix : '$prefix و ${numberToPersianWords(r)}';
  }

  /// 3. Heuristic Ezafe detection for natural Persian prosody & noun-phrase phrasing.
  String annotateEzafe(String text, List<String> appliedRules) {
    final tokens = text.split(' ');
    final out = <String>[];
    for (var i = 0; i < tokens.length; i++) {
      final token = tokens[i];
      final hasNext = i + 1 < tokens.length;
      final nextIsConnector = hasNext && const {'و', 'در', 'به', 'از', 'با', 'که', 'است'}.contains(tokens[i + 1]);
      final forced = _dictionary.any((d) => d.grapheme == token && d.forceEzafe);
      if (hasNext && !nextIsConnector && (_ezafeHeadNouns.contains(token) || forced)) {
        final suffix = token.endsWith('ه') || token.endsWith('ا') || token.endsWith('و') ? '‌یِ' : 'ِ';
        out.add('$token$suffix');
        appliedRules.add('ezafe:$token');
      } else {
        out.add(token);
      }
    }
    return out.join(' ');
  }

  /// 4. Rule-based + Custom Dictionary Persian G2P (IPA output for Piper/VITS & Pocket-TTS adapters).
  String phonemize(String ezafeText, List<String> appliedRules) {
    var working = ezafeText;
    for (final entry in _dictionary) {
      if (working.contains(entry.grapheme)) {
        appliedRules.add('custom_dict:${entry.grapheme}');
        working = working.replaceAll(entry.grapheme, '/${entry.phonemeIpa}/');
      }
    }

    const charMap = {
      'آ': 'ɒː', 'ا': 'ɒ', 'ب': 'b', 'پ': 'p', 'ت': 't', 'ث': 's',
      'ج': 'dʒ', 'چ': 'tʃ', 'ح': 'h', 'خ': 'x', 'د': 'd', 'ذ': 'z',
      'ر': 'r', 'ز': 'z', 'ژ': 'ʒ', 'س': 's', 'ش': 'ʃ', 'ص': 's',
      'ض': 'z', 'ط': 't', 'ظ': 'z', 'ع': 'ʔ', 'غ': 'ɢ', 'ف': 'f',
      'ق': 'ɢ', 'ک': 'k', 'گ': 'ɡ', 'ل': 'l', 'م': 'm', 'ن': 'n',
      'و': 'v', 'ه': 'h', 'ی': 'j', 'ِ': 'e', 'َ': 'æ', 'ُ': 'o',
      '\u200C': ' ',
    };

    final buf = StringBuffer();
    var inLiteralIpa = false;
    for (final rune in working.runes) {
      final ch = String.fromCharCode(rune);
      if (ch == '/') {
        inLiteralIpa = !inLiteralIpa;
        continue;
      }
      if (inLiteralIpa) {
        buf.write(ch);
      } else {
        buf.write(charMap[ch] ?? ch);
      }
    }
    return buf.toString().replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  List<String> segmentSentences(String text) {
    return text
        .split(RegExp(r'(?<=[.!?؟])\s+'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toList(growable: false);
  }

  LinguisticAnalysisResult analyze(String input) {
    final rules = <String>[];
    final norm = normalize(input);
    final expanded = expandNumbersDatesAndTech(norm, rules);
    final ezafe = annotateEzafe(expanded, rules);
    final ipa = phonemize(ezafe, rules);
    final sentences = segmentSentences(expanded);
    return LinguisticAnalysisResult(
      originalText: input,
      normalizedText: norm,
      expandedText: expanded,
      ezafeAnnotatedText: ezafe,
      phonemesIpa: ipa,
      sentences: sentences,
      appliedRules: rules,
    );
  }
}
