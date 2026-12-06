import 'package:flutter/material.dart';

enum AvaLanguage {
  fa('fa', 'IR', 'فارسی', TextDirection.rtl),
  en('en', 'US', 'English', TextDirection.ltr),
  ar('ar', 'SA', 'العربية', TextDirection.rtl);

  const AvaLanguage(this.code, this.country, this.nativeLabel, this.direction);
  final String code;
  final String country;
  final String nativeLabel;
  final TextDirection direction;

  Locale get locale => Locale(code, country);
}

class AvaStrings {
  const AvaStrings(this.lang);
  final AvaLanguage lang;

  String get appTitle => switch (lang) {
        AvaLanguage.fa => 'آوا — AVA AI',
        AvaLanguage.en => 'AVA AI — HooshAban',
        AvaLanguage.ar => 'آوا — AVA AI',
      };

  String get shortBrand => switch (lang) {
        AvaLanguage.fa => 'آوا',
        AvaLanguage.en => 'AVA',
        AvaLanguage.ar => 'آوا',
      };

  String get subtitle => switch (lang) {
        AvaLanguage.fa => 'هوش آبان · دستیار هوش مصنوعی شخصی و آفلاین',
        AvaLanguage.en => 'HooshAban · Private Offline AI Assistant',
        AvaLanguage.ar => 'هوش آبان · مساعد الذكاء الاصطناعي الشخصي دون اتصال',
      };

  String get greetingIdle => switch (lang) {
        AvaLanguage.fa => 'سلام، چطور می‌تونم کمکت کنم؟',
        AvaLanguage.en => 'Hello, how can I help you today?',
        AvaLanguage.ar => 'مرحباً، كيف يمكنني مساعدتك اليوم؟',
      };

  String get listeningStatus => switch (lang) {
        AvaLanguage.fa => 'در حال گوش دادن...',
        AvaLanguage.en => 'Listening...',
        AvaLanguage.ar => 'جارٍ الاستماع...',
      };

  String get navVoice => switch (lang) {
        AvaLanguage.fa => 'آوا',
        AvaLanguage.en => 'AVA',
        AvaLanguage.ar => 'آوا',
      };

  String get navChat => switch (lang) {
        AvaLanguage.fa => 'گفت‌وگو',
        AvaLanguage.en => 'Chat',
        AvaLanguage.ar => 'المحادثة',
      };

  String get navVoiceStudio => switch (lang) {
        AvaLanguage.fa => 'شبیه‌سازی صدا',
        AvaLanguage.en => 'Voice Studio',
        AvaLanguage.ar => 'استوديو الصوت',
      };

  String get navTasks => switch (lang) {
        AvaLanguage.fa => 'وظایف',
        AvaLanguage.en => 'Tasks',
        AvaLanguage.ar => 'المهام',
      };

  String get drawerRag => switch (lang) {
        AvaLanguage.fa => 'پایگاه دانش محلی (RAG)',
        AvaLanguage.en => 'Local Knowledge Base (RAG)',
        AvaLanguage.ar => 'قاعدة المعرفة المحلية (RAG)',
      };

  String get drawerMemory => switch (lang) {
        AvaLanguage.fa => 'حافظه بلندمدت و پروفایل',
        AvaLanguage.en => 'Long-Term Memory & Profile',
        AvaLanguage.ar => 'الذاكرة طويلة المدى والملف الشخصي',
      };

  String get drawerPronunciation => switch (lang) {
        AvaLanguage.fa => 'آزمایشگاه تلفظ فارسی (G2P)',
        AvaLanguage.en => 'Persian Pronunciation Lab (G2P)',
        AvaLanguage.ar => 'مختبر النطق الفارسي (G2P)',
      };

  String get drawerModels => switch (lang) {
        AvaLanguage.fa => 'مدیریت مدل‌های آفلاین',
        AvaLanguage.en => 'Offline Model Manager',
        AvaLanguage.ar => 'إدارة النماذج دون اتصال',
      };

  String get drawerHardware => switch (lang) {
        AvaLanguage.fa => 'تشخیص سخت‌افزار و عملکرد',
        AvaLanguage.en => 'Hardware & Performance Monitor',
        AvaLanguage.ar => 'فحص العتاد ومراقبة الأداء',
      };

  String get drawerPrivacy => switch (lang) {
        AvaLanguage.fa => 'حریم خصوصی و پشتیبان‌گیری رمزنگاری‌شده',
        AvaLanguage.en => 'Privacy & Encrypted Backup',
        AvaLanguage.ar => 'الخصوصية والنسخ الاحتياطي المشفر',
      };

  String get darkThemeLabel => switch (lang) {
        AvaLanguage.fa => 'پوسته تاریک (Obsidian-Violet)',
        AvaLanguage.en => 'Dark Theme (Obsidian-Violet)',
        AvaLanguage.ar => 'السمة الداكنة (Obsidian-Violet)',
      };

  String get languageSectionLabel => switch (lang) {
        AvaLanguage.fa => 'زبان برنامه (فارسی / English / العربية)',
        AvaLanguage.en => 'App Language (Persian / English / Arabic)',
        AvaLanguage.ar => 'لغة التطبيق (الفارسية / الإنجليزية / العربية)',
      };
}
