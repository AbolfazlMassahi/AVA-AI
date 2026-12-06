import 'package:ava_hardware/ava_hardware.dart';

class BenchmarkResultRow {
  const BenchmarkResultRow({
    required this.deviceModel,
    required this.backend,
    required this.modelId,
    required this.firstTokenMs,
    required this.tokensPerSecond,
    required this.peakRamMb,
    required this.thermalStateAfterRun,
    required this.passedMemoryBudget,
  });

  final String deviceModel;
  final AvaExecutionBackend backend;
  final String modelId;
  final double firstTokenMs;
  final double tokensPerSecond;
  final double peakRamMb;
  final String thermalStateAfterRun;
  final bool passedMemoryBudget;
}

/// Hardware benchmark gatekeeper used on physical Samsung Galaxy A52s and iPhone 14 Pro Max handsets
/// to validate whether optional advanced profiles (e.g., Qwen3 4B Q4 on iOS) can safely be unlocked.
class AvaHardwareBenchmarkGate {
  static bool canUnlockIosAdvancedProfile(BenchmarkResultRow result) {
    return result.passedMemoryBudget &&
        result.peakRamMb <= 3400 &&
        result.tokensPerSecond >= 8.0 &&
        (result.thermalStateAfterRun == 'nominal' || result.thermalStateAfterRun == 'fair');
  }
}
