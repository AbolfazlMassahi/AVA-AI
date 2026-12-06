import 'package:ava_hardware/ava_hardware.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('selects conservative Galaxy A52s profile with CPU/Vulkan fallback', () {
    const a52s = DeviceHardwareSnapshot(
      platform: AvaPlatformOs.android,
      modelName: 'Samsung Galaxy A52s 5G',
      socName: 'Snapdragon 778G',
      totalRamMb: 8192,
      availableRamMb: 3100,
      thermalState: 'nominal',
      supportsVulkan: true,
      supportsQnn: false,
      supportsMetal: false,
      supportsCoreMl: false,
    );

    final profile = AvaHardwareProfileSelector.selectProfile(a52s);
    expect(profile.profileId, 'samsung_galaxy_a52s_5g_default');
    expect(profile.llmModelId, 'qwen3-1.7b-q4_k_m');
    expect(profile.activeBackend, AvaExecutionBackend.androidVulkan);
  });

  test('gates iPhone 14 Pro Max advanced Qwen3 4B profile behind real benchmark pass', () {
    const iphone = DeviceHardwareSnapshot(
      platform: AvaPlatformOs.ios,
      modelName: 'iPhone 14 Pro Max',
      socName: 'Apple A16 Bionic',
      totalRamMb: 6144,
      availableRamMb: 3600,
      thermalState: 'nominal',
      supportsVulkan: false,
      supportsQnn: false,
      supportsMetal: true,
      supportsCoreMl: true,
    );

    final defaultProfile = AvaHardwareProfileSelector.selectProfile(iphone, advancedBenchmarkPassed: false);
    expect(defaultProfile.llmModelId, 'qwen3-1.7b-q4_k_m');
    expect(defaultProfile.advancedProfileUnlocked, isFalse);

    final advancedProfile = AvaHardwareProfileSelector.selectProfile(iphone, advancedBenchmarkPassed: true);
    expect(advancedProfile.llmModelId, 'qwen3-4b-q4_k_m');
    expect(advancedProfile.advancedProfileUnlocked, isTrue);
  });
}
