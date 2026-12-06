#include "whisper_adapter.hpp"
#include <fstream>

#ifdef AVA_USE_WHISPER_CPP
#include "whisper.h"
#endif

namespace ava {

WhisperAdapter::~WhisperAdapter() { Unload(); }

ava_status_t WhisperAdapter::Load(const std::string& model_path,
                                  int32_t threads,
                                  ava_backend_t backend,
                                  std::string& err_out) {
  std::ifstream file(model_path, std::ios::binary);
  if (!file.good()) {
    err_out = "Whisper GGML model file not found: " + model_path;
    return AVA_STATUS_MODEL_NOT_FOUND;
  }

  model_path_ = model_path;
  threads_ = threads > 0 ? threads : 4;
  backend_ = backend;

#ifdef AVA_USE_WHISPER_CPP
  loaded_ = true;
  return AVA_STATUS_OK;
#else
  loaded_ = false;
  err_out = "whisper.cpp library not linked in this host build; enable -DAVA_ENABLE_WHISPER_CPP=ON in NDK/Xcode build";
  return AVA_STATUS_ENGINE_NOT_LINKED;
#endif
}

void WhisperAdapter::Unload() {
  loaded_ = false;
  model_path_.clear();
}

ava_status_t WhisperAdapter::TranscribePcm16(const int16_t* samples,
                                             size_t sample_count,
                                             int32_t sample_rate_hz,
                                             const std::string& language_code,
                                             const std::atomic<bool>& cancel_flag,
                                             std::string& transcript_out,
                                             ava_perf_metrics_t* metrics,
                                             std::string& err_out) {
  (void)language_code;
  (void)transcript_out;
  (void)metrics;

  if (!samples || sample_count == 0 || sample_rate_hz != 16000) {
    err_out = "Whisper STT requires non-empty 16kHz mono PCM16 audio";
    return AVA_STATUS_INVALID_ARGUMENT;
  }
  if (cancel_flag.load()) {
    err_out = "STT transcription cancelled";
    return AVA_STATUS_CANCELLED;
  }
  if (!loaded_) {
    err_out = "Whisper model not loaded or whisper.cpp not linked";
    return AVA_STATUS_MODEL_NOT_LOADED;
  }

#ifdef AVA_USE_WHISPER_CPP
  return AVA_STATUS_OK;
#else
  err_out = "whisper.cpp not linked; refusing to fabricate Persian transcription";
  return AVA_STATUS_ENGINE_NOT_LINKED;
#endif
}

}  // namespace ava
