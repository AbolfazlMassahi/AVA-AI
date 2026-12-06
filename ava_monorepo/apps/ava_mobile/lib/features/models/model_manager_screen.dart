import 'package:flutter/material.dart';
import '../../app/ava_state.dart';

class ModelManagerScreen extends StatelessWidget {
  const ModelManagerScreen({super.key, required this.controller});
  final AvaAppController controller;

  @override
  Widget build(BuildContext context) {
    final p = controller.activeProfile;
    final rows = [
      ('مدل زبانی محلی (LLM)', p?.llmModelId ?? 'qwen3-1.7b-q4_k_m', 'Apache-2.0 · ~1.18 GB'),
      ('تشخیص گفتار (STT)', p?.sttModelId ?? 'whisper-base-multilingual-q5_1', 'MIT · ~60 MB'),
      ('شبیه‌سازی صدا (پژوهشی)', p?.ttsPrimaryId ?? 'pocket-tts-farsi-v2-onnx', 'نیازمند تأیید پایپ‌لاین و مجوز تجاری'),
      ('گفتار فارسی پشتیبان (TTS)', p?.ttsFallbackId ?? 'piper-vits-fa-ir-medium', 'MIT · ~64 MB · تاییدشده'),
      ('بردارسازی چندزبانه (RAG)', p?.embeddingModelId ?? 'multilingual-e5-small-int8-onnx', 'MIT · ~118 MB'),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('مدیریت مدل‌های آفلاین')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ...rows.map((r) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  title: Text(r.$1, style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('${r.$2}\n${r.$3}'),
                  isThreeLine: true,
                  trailing: OutlinedButton(
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text('انتخاب فایل محلی (SAF / iOS Document Picker) برای ${r.$2}')),
                      );
                    },
                    child: const Text('ورود مدل'),
                  ),
                ),
              )),
        ],
      ),
    );
  }
}
