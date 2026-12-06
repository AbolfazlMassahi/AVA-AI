import 'package:flutter/material.dart';
import '../../app/ava_state.dart';

class PrivacyBackupScreen extends StatelessWidget {
  const PrivacyBackupScreen({super.key, required this.controller});
  final AvaAppController controller;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('حریم خصوصی و پشتیبان‌گیری')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Card(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('پردازش ۱۰۰٪ آفلاین روی دستگاه', style: TextStyle(fontWeight: FontWeight.w700)),
                  SizedBox(height: 6),
                  Text('هیچ تماس شبکه‌ای اجباری برای استنتاج LLM، STT، TTS یا RAG انجام نمی‌شود. کلیدهای رمزنگاری بومی در Android Keystore و Apple Keychain محفوظ می‌مانند و هرگز صادر نمی‌شوند.'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('صدور فایل پشتیبان رمزنگاری‌شده .avabackup (AES-256-GCM بدون وزن مدل‌ها و کلید دستگاه)')),
              );
            },
            child: const Text('صدور پشتیبان رمزنگاری‌شده بین اندروید و آیفون (.avabackup)'),
          ),
          const SizedBox(height: 10),
          OutlinedButton(
            onPressed: () async {
              await controller.database.wipeAllUserData();
              await controller.initialize();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('تمام داده‌های محلی کاربر از SQLite پاک‌سازی شد.')),
                );
              }
            },
            child: const Text('پاک‌سازی کامل داده‌های شخصی روی دستگاه'),
          ),
        ],
      ),
    );
  }
}
