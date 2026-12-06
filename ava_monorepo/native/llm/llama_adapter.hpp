#pragma once
#include <atomic>
#include <string>
#include "../ava_inference_core/include/ava_inference_c_api.h"

namespace ava {

class LlamaAdapter {
 public:
  LlamaAdapter() = default;
  ~LlamaAdapter();

  ava_status_t Load(const std::string& model_path,
                    int32_t context_length,
                    int32_t threads,
                    ava_backend_t backend,
                    std::string& err_out);
  void Unload();
  bool IsLoaded() const { return loaded_; }

  ava_status_t GenerateStream(const std::string& prompt,
                              int32_t max_tokens,
                              float temperature,
                              const std::atomic<bool>& cancel_flag,
                              ava_token_callback_t callback,
                              void* user_data,
                              ava_perf_metrics_t* metrics,
                              std::string& err_out);

 private:
  bool loaded_ = false;
  std::string model_path_;
  int32_t context_length_ = 2048;
  int32_t threads_ = 4;
  ava_backend_t backend_ = AVA_BACKEND_CPU_NEON;
};

}  // namespace ava
