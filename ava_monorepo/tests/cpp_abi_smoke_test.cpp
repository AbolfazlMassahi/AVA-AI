#include "../native/ava_inference_core/include/ava_inference_c_api.h"
#include <cassert>
#include <cmath>
#include <cstdint>
#include <iostream>
#include <vector>

int main() {
  assert(ava_abi_version() == AVA_ABI_VERSION);

  bool fell_back = false;
  const auto backend = ava_probe_best_backend(AVA_BACKEND_IOS_METAL, &fell_back);
  assert(backend == AVA_BACKEND_CPU_NEON);
  assert(fell_back == true);

  ava_runtime_config_t cfg{};
  cfg.max_threads = 4;
  cfg.context_length = 2048;
  cfg.memory_budget_mb = 2200;
  cfg.preferred_backend = AVA_BACKEND_ANDROID_VULKAN;
  cfg.allow_cpu_fallback = true;
  cfg.thermal_throttle_enabled = true;

  auto* runtime = ava_runtime_create(&cfg);
  assert(runtime != nullptr);

  // Verify VAD RMS & speech energy calculation on a synthetic 440Hz tone frame
  std::vector<int16_t> tone(320);
  for (size_t i = 0; i < tone.size(); ++i) {
    tone[i] = static_cast<int16_t>(12000.0 * std::sin(2.0 * 3.14159265 * 440.0 * i / 16000.0));
  }
  float speech_prob = 0.0f;
  float rms = 0.0f;
  assert(ava_vad_analyze_frame(runtime, tone.data(), tone.size(), &speech_prob, &rms) == AVA_STATUS_OK);
  assert(rms > 0.2f);
  assert(speech_prob > 0.5f);

  // Verify honest refusal when Pocket-TTS Farsi V2 bundle directory does not exist
  ava_voice_pipeline_report_t report{};
  const auto voice_status = ava_voice_verify_pipeline("/nonexistent/pocket_tts_fa_v2", AVA_BACKEND_CPU_NEON, &report);
  assert(voice_status == AVA_STATUS_MODEL_NOT_FOUND);
  assert(!report.commercial_license_verified);

  // Verify thermal and memory pressure hooks
  assert(ava_notify_thermal_state(runtime, 2) == AVA_STATUS_OK);
  assert(ava_notify_memory_pressure(runtime, 2) == AVA_STATUS_OK);

  ava_runtime_destroy(runtime);
  std::cout << "AVA C++17 ABI smoke test passed.\n";
  return 0;
}
