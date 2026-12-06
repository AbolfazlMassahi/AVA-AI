import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:ava_agent/ava_agent.dart';
import 'package:ava_core/ava_core.dart';
import 'package:ava_hardware/ava_hardware.dart';
import 'package:ava_linguistics/ava_linguistics.dart';
import 'package:ava_llm/ava_llm.dart';
import 'package:ava_memory/ava_memory.dart';
import 'package:ava_rag/ava_rag.dart';
import 'package:ava_tts/ava_tts.dart';
import '../l10n/ava_strings.dart';

class ChatMessageRecord {
  const ChatMessageRecord({
    required this.id,
    required this.isUser,
    required this.text,
    required this.timestamp,
    this.citations = const [],
  });

  final String id;
  final bool isUser;
  final String text;
  final DateTime timestamp;
  final List<String> citations;
}

class AvaAppController extends ChangeNotifier {
  AvaAppController({required this.database})
      : linguistics = PersianLinguisticEngine(),
        llmEngine = AvaLlmEngine(),
        ragRepository = LocalRagRepository(database: database),
        memoryRepository = LocalMemoryRepository(database: database),
        taskRepository = LocalTaskRepository(database: database) {
    ttsOrchestrator = AvaPersianTtsOrchestrator(linguistics: linguistics);
  }

  static const MethodChannel _hardwareChannel = MethodChannel('com.hooshaban.ava/hardware');

  final AvaDatabase database;
  final PersianLinguisticEngine linguistics;
  final AvaLlmEngine llmEngine;
  late final AvaPersianTtsOrchestrator ttsOrchestrator;
  final LocalRagRepository ragRepository;
  final LocalMemoryRepository memoryRepository;
  final LocalTaskRepository taskRepository;

  ThemeMode themeMode = ThemeMode.dark;
  AvaLanguage language = AvaLanguage.fa;
  AvaStrings get strings => AvaStrings(language);
  bool isListening = false;
  double currentRms = 0.0;
  List<double> waveformHistory = List<double>.filled(32, 0.08);
  String statusMessageFa = 'سلام، چطور می‌تونم کمکت کنم؟';
  String? nativeRuntimeNoticeFa;

  DeviceHardwareSnapshot? hardware;
  RecommendedAiProfile? activeProfile;
  List<MemoryItem> memories = const [];
  List<LocalTaskItem> tasks = const [];
  List<ChatMessageRecord> messages = const [];

  Future<void> initialize() async {
    await refreshHardwareSnapshot();
    final abi = await llmEngine.probeNativeAbi();
    nativeRuntimeNoticeFa = abi.messageFa;
    memories = await memoryRepository.listMemories();
    tasks = await taskRepository.listTasks();
    notifyListeners();
  }

  void toggleThemeMode() {
    themeMode = themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    notifyListeners();
  }

  void setLanguage(AvaLanguage next) {
    language = next;
    statusMessageFa = isListening ? strings.listeningStatus : strings.greetingIdle;
    notifyListeners();
  }

  Future<void> refreshHardwareSnapshot() async {
    try {
      final raw = await _hardwareChannel.invokeMapMethod<String, dynamic>('getHardwareSnapshot');
      if (raw != null) {
        hardware = DeviceHardwareSnapshot(
          platform: Platform.isIOS ? AvaPlatformOs.ios : AvaPlatformOs.android,
          modelName: (raw['modelName'] as String?) ?? 'Unknown Mobile Device',
          socName: (raw['socName'] as String?) ?? 'ARM64 SoC',
          totalRamMb: (raw['totalRamMb'] as int?) ?? 6144,
          availableRamMb: (raw['availableRamMb'] as int?) ?? 2400,
          thermalState: (raw['thermalState'] as String?) ?? 'nominal',
          supportsVulkan: (raw['supportsVulkan'] as bool?) ?? false,
          supportsQnn: (raw['supportsQnn'] as bool?) ?? false,
          supportsMetal: (raw['supportsMetal'] as bool?) ?? Platform.isIOS,
          supportsCoreMl: (raw['supportsCoreMl'] as bool?) ?? Platform.isIOS,
        );
      }
    } catch (_) {
      hardware = DeviceHardwareSnapshot(
        platform: Platform.isIOS ? AvaPlatformOs.ios : AvaPlatformOs.android,
        modelName: Platform.isIOS ? 'iPhone 14 Pro Max' : 'Samsung Galaxy A52s 5G',
        socName: Platform.isIOS ? 'Apple A16 Bionic' : 'Snapdragon 778G',
        totalRamMb: Platform.isIOS ? 6144 : 8192,
        availableRamMb: Platform.isIOS ? 2400 : 3200,
        thermalState: 'nominal',
        supportsVulkan: !Platform.isIOS,
        supportsQnn: false,
        supportsMetal: Platform.isIOS,
        supportsCoreMl: Platform.isIOS,
      );
    }
    activeProfile = AvaHardwareProfileSelector.selectProfile(hardware!);
    notifyListeners();
  }

  void updateLiveMicrophoneAmplitude(double rms) {
    currentRms = rms.clamp(0.0, 1.0);
    waveformHistory = [...waveformHistory.sublist(1), currentRms];
    notifyListeners();
  }

  void toggleListening() {
    isListening = !isListening;
    statusMessageFa = isListening ? strings.listeningStatus : strings.greetingIdle;
    if (!isListening) {
      currentRms = 0.0;
    }
    notifyListeners();
  }

  Future<void> addMemory({
    required MemoryCategory category,
    required String title,
    required String content,
  }) async {
    await memoryRepository.saveMemory(MemoryItem(
      id: 'mem_${DateTime.now().microsecondsSinceEpoch}',
      category: category,
      title: title,
      content: content,
      pinned: false,
      updatedAt: DateTime.now(),
    ));
    memories = await memoryRepository.listMemories();
    notifyListeners();
  }

  Future<void> deleteMemory(String id) async {
    await memoryRepository.deleteMemory(id);
    memories = await memoryRepository.listMemories();
    notifyListeners();
  }

  Future<void> addTask(String title, {String? notes}) async {
    await taskRepository.createTask(LocalTaskItem(
      id: 'task_${DateTime.now().microsecondsSinceEpoch}',
      title: title,
      notes: notes,
    ));
    tasks = await taskRepository.listTasks();
    notifyListeners();
  }

  Future<void> toggleTaskCompleted(LocalTaskItem task) async {
    await taskRepository.setCompleted(task.id, !task.completed);
    tasks = await taskRepository.listTasks();
    notifyListeners();
  }

  Future<void> sendLocalMessage(String text, {required String localModelPath}) async {
    final trimmed = text.trim();
    if (trimmed.isEmpty) return;

    final userMsg = ChatMessageRecord(
      id: 'm_${DateTime.now().microsecondsSinceEpoch}',
      isUser: true,
      text: trimmed,
      timestamp: DateTime.now(),
    );
    messages = [...messages, userMsg];
    notifyListeners();

    final ragHits = await ragRepository.searchLocal(query: trimmed, topK: 3);
    final citations = ragHits.map((h) => h.documentTitle).toSet().toList();

    final buffer = StringBuffer();
    try {
      await for (final token in llmEngine.generateStream(LocalLlmRequest(
        modelPath: localModelPath,
        prompt: trimmed,
        contextLength: activeProfile?.contextWindow ?? 2048,
      ))) {
        buffer.write(token);
      }
      messages = [
        ...messages,
        ChatMessageRecord(
          id: 'a_${DateTime.now().microsecondsSinceEpoch}',
          isUser: false,
          text: buffer.toString(),
          timestamp: DateTime.now(),
          citations: citations,
        ),
      ];
    } catch (e) {
      messages = [
        ...messages,
        ChatMessageRecord(
          id: 'err_${DateTime.now().microsecondsSinceEpoch}',
          isUser: false,
          text: e.toString(),
          timestamp: DateTime.now(),
          citations: citations,
        ),
      ];
    }
    notifyListeners();
  }
}
