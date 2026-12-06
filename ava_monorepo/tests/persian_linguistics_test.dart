import 'package:ava_linguistics/ava_linguistics.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('PersianLinguisticEngine cross-platform parity tests', () {
    test('normalizes Arabic Yeh/Kaf and applies ZWNJ to Persian prefixes', () {
      final engine = PersianLinguisticEngine();
      final out = engine.normalize('كتاب و مي شود و نمي رود');
      expect(out, contains('کتاب'));
      expect(out, contains('می\u200Cشود'));
      expect(out, contains('نمی\u200Cرود'));
    });

    test('expands Jalali dates, Persian digits, and technical acronyms', () {
      final engine = PersianLinguisticEngine();
      final res = engine.analyze('تاریخ ۱۴۰۵/۰۹/۱۰ مدل Qwen3 با RAG');
      expect(res.expandedText, contains('ده آذر هزار و چهارصد و پنج'));
      expect(res.expandedText, contains('کوئِن سه'));
      expect(res.expandedText, contains('رَگ'));
    });

    test('applies custom pronunciation dictionary consistently', () {
      final engine = PersianLinguisticEngine(customDictionary: const [
        PronunciationEntry(grapheme: 'هوش‌آبان', phonemeIpa: 'huːʃ ɒːbɒːn'),
      ]);
      final res = engine.analyze('شرکت هوش‌آبان');
      expect(res.phonemesIpa, contains('huːʃ ɒːbɒːn'));
    });
  });
}
