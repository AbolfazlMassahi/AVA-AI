import 'package:flutter/material.dart';
import 'package:ava_linguistics/ava_linguistics.dart';
import '../../app/ava_state.dart';

class PronunciationLabScreen extends StatefulWidget {
  const PronunciationLabScreen({super.key, required this.controller});
  final AvaAppController controller;

  @override
  State<PronunciationLabScreen> createState() => _PronunciationLabScreenState();
}

class _PronunciationLabScreenState extends State<PronunciationLabScreen> {
  final _sampleInput = TextEditingController(
    text: 'مدل Qwen3 روی تاریخ 1405/09/10 با دقت 98 درصد و پایگاه دانش RAG اجرا می شود.',
  );
  final _graphemeInput = TextEditingController();
  final _phonemeInput = TextEditingController();

  @override
  void dispose() {
    _sampleInput.dispose();
    _graphemeInput.dispose();
    _phonemeInput.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final analysis = widget.controller.linguistics.analyze(_sampleInput.text);
    final dict = widget.controller.linguistics.customDictionary;

    return Scaffold(
      appBar: AppBar(title: const Text('آزمایشگاه تلفظ فارسی (G2P)')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TextField(
            controller: _sampleInput,
            maxLines: 3,
            decoration: const InputDecoration(labelText: 'متن فارسی یا ترکیبی فارسی-انگلیسی'),
            onChanged: (_) => setState(() {}),
          ),
          const SizedBox(height: 16),
          _stageCard('۱. نرمال‌سازی و نیم‌فاصله', analysis.normalizedText),
          _stageCard('۲. بسط اعداد، تاریخ و واژگان فنی', analysis.expandedText),
          _stageCard('۳. تشخیص کسره اضافه (Ezafe)', analysis.ezafeAnnotatedText),
          _stageCard('۴. خروجی آوایی (IPA برای Piper/Pocket-TTS)', analysis.phonemesIpa),
          const SizedBox(height: 16),
          const Text('فرهنگ تلفظ اختصاصی کاربر', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _graphemeInput,
                  decoration: const InputDecoration(hintText: 'واژه (مثلاً هوش‌آبان)'),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: TextField(
                  controller: _phonemeInput,
                  decoration: const InputDecoration(hintText: 'تلفظ IPA (huːʃ ɒːbɒːn)'),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: () {
                  if (_graphemeInput.text.trim().isNotEmpty && _phonemeInput.text.trim().isNotEmpty) {
                    widget.controller.linguistics.upsertRule(PronunciationEntry(
                      grapheme: _graphemeInput.text.trim(),
                      phonemeIpa: _phonemeInput.text.trim(),
                    ));
                    _graphemeInput.clear();
                    _phonemeInput.clear();
                    setState(() {});
                  }
                },
                child: const Text('افزودن'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ...dict.map((e) => ListTile(
                title: Text(e.grapheme),
                subtitle: Text(e.phonemeIpa),
                trailing: IconButton(
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () {
                    widget.controller.linguistics.removeRule(e.grapheme);
                    setState(() {});
                  },
                ),
              )),
        ],
      ),
    );
  }

  Widget _stageCard(String title, String content) {
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
            const SizedBox(height: 6),
            SelectableText(content),
          ],
        ),
      ),
    );
  }
}
