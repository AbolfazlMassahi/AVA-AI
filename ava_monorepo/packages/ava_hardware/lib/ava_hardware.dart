enum AvaPlatformOs { android, ios }

enum AvaExecutionBackend {
  cpuNeon('ARM64 CPU (NEON)'),
  androidVulkan('Android Vulkan GPU'),
  androidQnn('Qualcomm QNN (Allowlisted)'),
  iosMetal('Apple Metal GPU'),
  iosCoreMl('Apple Core ML / ANE (Selective)');

  const AvaExecutionBackend(this.label);
  final String label;
}

class DeviceHardwareSnapshot {
  const DeviceHardwareSnapshot({
    required this.platform,
    required this.modelName,
    required this.socName,
    required this.totalRamMb,
    required this.availableRamMb,
    required this.thermalState,
    required this.supportsVulkan,
    required this.supportsQnn,
    required this.supportsMetal,
    required this.supportsCoreMl,
  });

  final AvaPlatformOs platform;
  final String modelName;
  final String socName;
  final int totalRamMb;
  final int availableRamMb;
  final String thermalState;
  final bool supportsVulkan;
  final bool supportsQnn;
  final bool supportsMetal;
  final bool supportsCoreMl;
}

class RecommendedAiProfile {
  const RecommendedAiProfile({
    required this.profileId,
    required this.llmModelId,
    required this.sttModelId,
    required this.ttsPrimaryId,
    required this.ttsFallbackId,
    required this.embeddingModelId,
    required this.contextWindow,
    required this.activeBackend,
    required this.advancedProfileUnlocked,
  });

  final String profileId;
  final String llmModelId;
  final String sttModelId;
  final String ttsPrimaryId;
  final String ttsFallbackId;
  final String embeddingModelId;
  final int contextWindow;
  final AvaExecutionBackend activeBackend;
  final bool advancedProfileUnlocked;
}

class AvaHardwareProfileSelector {
  /// Selects a conservative, crash-free local AI profile tailored to Galaxy A52s (8GB)
  /// and iPhone 14 Pro Max (6GB), enabling advanced iOS profiles ONLY after verified benchmark passes.
  static RecommendedAiProfile selectProfile(
    DeviceHardwareSnapshot hw, {
    bool advancedBenchmarkPassed = false,
  }) {
    final isThermalSafe = hw.thermalState == 'nominal' || hw.thermalState == 'fair';

    if (hw.platform == AvaPlatformOs.ios) {
      final backend = (hw.supportsMetal && isThermalSafe)
          ? AvaExecutionBackend.iosMetal
          : AvaExecutionBackend.cpuNeon;

      if (advancedBenchmarkPassed && hw.availableRamMb >= 3400 && isThermalSafe) {
        return RecommendedAiProfile(
          profileId: 'iphone_14_pro_max_advanced',
          llmModelId: 'qwen3-4b-q4_k_m',
          sttModelId: 'whisper-small-multilingual-q5_1',
          ttsPrimaryId: 'pocket-tts-farsi-v2-onnx',
          ttsFallbackId: 'piper-vits-fa-ir-medium',
          embeddingModelId: 'multilingual-e5-small-int8-onnx',
          contextWindow: 3072,
          activeBackend: backend,
          advancedProfileUnlocked: true,
        );
      }

      return RecommendedAiProfile(
        profileId: 'iphone_14_pro_max_default',
        llmModelId: hw.availableRamMb < 1600 ? 'qwen3-0.6b-q4_k_m' : 'qwen3-1.7b-q4_k_m',
        sttModelId: 'whisper-base-multilingual-q5_1',
        ttsPrimaryId: 'pocket-tts-farsi-v2-onnx',
        ttsFallbackId: 'piper-vits-fa-ir-medium',
        embeddingModelId: 'multilingual-e5-small-int8-onnx',
        contextWindow: 2048,
        activeBackend: backend,
        advancedProfileUnlocked: false,
      );
    }

    // Android (Samsung Galaxy A52s 5G - Snapdragon 778G / Adreno 642L)
    final backend = (hw.supportsVulkan && isThermalSafe)
        ? AvaExecutionBackend.androidVulkan
        : AvaExecutionBackend.cpuNeon;

    return RecommendedAiProfile(
      profileId: 'samsung_galaxy_a52s_5g_default',
      llmModelId: hw.availableRamMb < 1800 ? 'qwen3-0.6b-q4_k_m' : 'qwen3-1.7b-q4_k_m',
      sttModelId: 'whisper-base-multilingual-q5_1',
      ttsPrimaryId: 'pocket-tts-farsi-v2-onnx',
      ttsFallbackId: 'piper-vits-fa-ir-medium',
      embeddingModelId: 'multilingual-e5-small-int8-onnx',
      contextWindow: 2048,
      activeBackend: backend,
      advancedProfileUnlocked: false,
    );
  }
}
