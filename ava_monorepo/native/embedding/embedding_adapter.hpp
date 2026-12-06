#pragma once
#include <string>
#include <vector>
#include "../ava_inference_core/include/ava_inference_c_api.h"

namespace ava {

class EmbeddingAdapter {
 public:
  EmbeddingAdapter() = default;
  ~EmbeddingAdapter();

  ava_status_t Load(const std::string& model_path,
                    ava_backend_t backend,
                    std::string& err_out);
  void Unload();
  bool IsLoaded() const { return loaded_; }

  ava_status_t Embed(const std::string& utf8_text,
                     std::vector<float>& out_vec,
                     ava_perf_metrics_t* metrics,
                     std::string& err_out);

 private:
  bool loaded_ = false;
  std::string model_path_;
  ava_backend_t backend_ = AVA_BACKEND_CPU_NEON;
};

}  // namespace ava
