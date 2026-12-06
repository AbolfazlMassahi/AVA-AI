#pragma once
#include <atomic>
#include <string>
#include <vector>
#include "../ava_inference_core/include/ava_inference_c_api.h"

namespace ava {

class OnnxTtsAdapter {
 public:
  OnnxTtsAdapter() = default;
  ~OnnxTtsAdapter();

  static ava_status_t VerifyPocketTtsFarsiV2Pipeline(
      const std::string& model_dir,
      ava_backend_t target_backend,
      ava_voice_pipeline_report_t* out_report);

  ava_status_t Load(const std::string& model_path,
                    ava_backend_t backend,
                    std::string& err_out);
  void Unload();
  bool IsLoaded() const { return loaded_; }

  ava_status_t ExtractSpeakerEmbedding(const float* pcm,
                                       size_t sample_count,
                                       int32_t sample_rate_hz,
                                       std::vector<float>& embedding_out,
                                       std::string& err_out);

  ava_status_t Synthesize(const std::string& phonemized_text,
                          const float* speaker_embedding,
                          size_t speaker_dim,
                          float speaking_rate,
                          float pitch_scale,
                          const std::atomic<bool>& cancel_flag,
                          std::vector<float>& pcm_out,
                          int32_t& sample_rate_out,
                          ava_perf_metrics_t* metrics,
                          std::string& err_out);

 private:
  bool loaded_ = false;
  std::string model_path_;
  ava_backend_t backend_ = AVA_BACKEND_CPU_NEON;
};

}  // namespace ava
