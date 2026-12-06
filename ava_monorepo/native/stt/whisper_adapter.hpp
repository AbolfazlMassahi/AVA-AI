#pragma once
#include <atomic>
#include <cstdint>
#include <string>
#include "../ava_inference_core/include/ava_inference_c_api.h"

namespace ava {

class WhisperAdapter {
 public:
  WhisperAdapter() = default;
  ~WhisperAdapter();

  ava_status_t Load(const std::string& model_path,
                    int32_t threads,
                    ava_backend_t backend,
                    std::string& err_out);
  void Unload();
  bool IsLoaded() const { return loaded_; }

  ava_status_t TranscribePcm16(const int16_t* samples,
                               size_t sample_count,
                               int32_t sample_rate_hz,
                               const std::string& language_code,
                               const std::atomic<bool>& cancel_flag,
                               std::string& transcript_out,
                               ava_perf_metrics_t* metrics,
                               std::string& err_out);

 private:
  bool loaded_ = false;
  std::string model_path_;
  int32_t threads_ = 4;
  ava_backend_t backend_ = AVA_BACKEND_CPU_NEON;
};

}  // namespace ava
