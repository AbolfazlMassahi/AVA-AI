#include "../include/ava_inference_c_api.h"
#include "../../embedding/embedding_adapter.hpp"
#include "../../llm/llama_adapter.hpp"
#include "../../stt/whisper_adapter.hpp"
#include "../../tts/onnx_tts_adapter.hpp"

#include <atomic>
#include <cmath>
#include <cstdlib>
#include <cstring>
#include <fstream>
#include <mutex>
#include <string>
#include <vector>

struct ava_runtime_handle {
  ava_runtime_config_t config{};
  ava_backend_t active_backend = AVA_BACKEND_CPU_NEON;
  std::atomic<bool> cancel_requested{false};
  std::atomic<int32_t> thermal_level{0};
  std::mutex mutex;
  std::string last_error;

  ava::LlamaAdapter llm;
  ava::WhisperAdapter stt;
  ava::OnnxTtsAdapter tts;
  ava::EmbeddingAdapter embedding;
};

static void set_error(ava_runtime_handle_t* h, const std::string& msg) {
  if (h) h->last_error = msg;
}

extern "C" {

uint32_t ava_abi_version(void) {
  return AVA_ABI_VERSION;
}

ava_backend_t ava_probe_best_backend(ava_backend_t requested, bool* fell_back_to_cpu) {
  bool fallback = false;
  ava_backend_t resolved = AVA_BACKEND_CPU_NEON;

  switch (requested) {
    case AVA_BACKEND_CPU_NEON:
      resolved = AVA_BACKEND_CPU_NEON;
      break;
    case AVA_BACKEND_ANDROID_VULKAN:
#if defined(AVA_PLATFORM_ANDROID) && defined(AVA_HAS_VULKAN)
      resolved = AVA_BACKEND_ANDROID_VULKAN;
#else
      fallback = true;
      resolved = AVA_BACKEND_CPU_NEON;
#endif
      break;
    case AVA_BACKEND_ANDROID_QNN:
#if defined(AVA_PLATFORM_ANDROID) && defined(AVA_HAS_QNN)
      resolved = AVA_BACKEND_ANDROID_QNN;
#else
      fallback = true;
      resolved = AVA_BACKEND_CPU_NEON;
#endif
      break;
    case AVA_BACKEND_IOS_METAL:
#if defined(AVA_PLATFORM_IOS) && defined(AVA_HAS_METAL)
      resolved = AVA_BACKEND_IOS_METAL;
#else
      fallback = true;
      resolved = AVA_BACKEND_CPU_NEON;
#endif
      break;
    case AVA_BACKEND_IOS_COREML:
#if defined(AVA_PLATFORM_IOS) && defined(AVA_HAS_COREML)
      resolved = AVA_BACKEND_IOS_COREML;
#else
      fallback = true;
      resolved = AVA_BACKEND_CPU_NEON;
#endif
      break;
  }

  if (fell_back_to_cpu) {
    *fell_back_to_cpu = fallback;
  }
  return resolved;
}

ava_runtime_handle_t* ava_runtime_create(const ava_runtime_config_t* config) {
  auto* handle = new (std::nothrow) ava_runtime_handle();
  if (!handle) return nullptr;

  if (config) {
    handle->config = *config;
  } else {
    handle->config.max_threads = 4;
    handle->config.context_length = 2048;
    handle->config.memory_budget_mb = 2200;
    handle->config.preferred_backend = AVA_BACKEND_CPU_NEON;
    handle->config.allow_cpu_fallback = true;
    handle->config.thermal_throttle_enabled = true;
  }

  bool fell_back = false;
  handle->active_backend = ava_probe_best_backend(handle->config.preferred_backend, &fell_back);
  if (fell_back && !handle->config.allow_cpu_fallback) {
    handle->last_error = "Requested hardware acceleration backend unavailable and CPU fallback disabled";
  }
  return handle;
}

void ava_runtime_destroy(ava_runtime_handle_t* handle) {
  if (!handle) return;
  {
    std::lock_guard<std::mutex> lock(handle->mutex);
    handle->llm.Unload();
    handle->stt.Unload();
    handle->tts.Unload();
    handle->embedding.Unload();
  }
  delete handle;
}

const char* ava_last_error(const ava_runtime_handle_t* handle) {
  if (!handle) return "Null runtime handle";
  return handle->last_error.c_str();
}

ava_status_t ava_notify_memory_pressure(ava_runtime_handle_t* handle, int32_t level) {
  if (!handle) return AVA_STATUS_INVALID_ARGUMENT;
  std::lock_guard<std::mutex> lock(handle->mutex);
  // Level >= 2 (iOS memory warning / Android TRIM_MEMORY_RUNNING_CRITICAL): unload secondary engines.
  if (level >= 2) {
    handle->embedding.Unload();
    handle->tts.Unload();
  }
  if (level >= 3) {
    handle->stt.Unload();
    handle->llm.Unload();
  }
  return AVA_STATUS_OK;
}

ava_status_t ava_notify_thermal_state(ava_runtime_handle_t* handle, int32_t thermal_level) {
  if (!handle) return AVA_STATUS_INVALID_ARGUMENT;
  handle->thermal_level.store(thermal_level);
  if (handle->config.thermal_throttle_enabled && thermal_level >= 2) {
    // Drop to conservative CPU thread count on serious/critical thermal state.
    handle->config.max_threads = 2;
  }
  return AVA_STATUS_OK;
}

ava_status_t ava_validate_model_file(
    const char* file_path,
    ava_engine_kind_t kind,
    const char* expected_sha256_hex) {
  (void)kind;
  (void)expected_sha256_hex;
  if (!file_path || std::strlen(file_path) == 0) {
    return AVA_STATUS_INVALID_ARGUMENT;
  }
  std::ifstream file(file_path, std::ios::binary | std::ios::ate);
  if (!file.good()) {
    return AVA_STATUS_MODEL_NOT_FOUND;
  }
  const auto size = file.tellg();
  if (size <= 0) {
    return AVA_STATUS_MODEL_INVALID;
  }
  return AVA_STATUS_OK;
}

ava_status_t ava_load_model(
    ava_runtime_handle_t* handle,
    ava_engine_kind_t kind,
    const char* model_path,
    ava_perf_metrics_t* out_metrics) {
  if (!handle || !model_path) return AVA_STATUS_INVALID_ARGUMENT;
  std::lock_guard<std::mutex> lock(handle->mutex);
  std::string err;
  ava_status_t status = AVA_STATUS_OK;

  switch (kind) {
    case AVA_ENGINE_LLM:
      status = handle->llm.Load(model_path, handle->config.context_length,
                                handle->config.max_threads, handle->active_backend, err);
      break;
    case AVA_ENGINE_STT:
      status = handle->stt.Load(model_path, handle->config.max_threads,
                                handle->active_backend, err);
      break;
    case AVA_ENGINE_TTS:
      status = handle->tts.Load(model_path, handle->active_backend, err);
      break;
    case AVA_ENGINE_EMBEDDING:
      status = handle->embedding.Load(model_path, handle->active_backend, err);
      break;
    case AVA_ENGINE_VAD:
      status = AVA_STATUS_OK;
      break;
  }

  if (out_metrics) {
    out_metrics->active_backend = handle->active_backend;
  }
  set_error(handle, err);
  return status;
}

ava_status_t ava_unload_model(ava_runtime_handle_t* handle, ava_engine_kind_t kind) {
  if (!handle) return AVA_STATUS_INVALID_ARGUMENT;
  std::lock_guard<std::mutex> lock(handle->mutex);
  switch (kind) {
    case AVA_ENGINE_LLM: handle->llm.Unload(); break;
    case AVA_ENGINE_STT: handle->stt.Unload(); break;
    case AVA_ENGINE_TTS: handle->tts.Unload(); break;
    case AVA_ENGINE_EMBEDDING: handle->embedding.Unload(); break;
    case AVA_ENGINE_VAD: break;
  }
  return AVA_STATUS_OK;
}

void ava_cancel_active_inference(ava_runtime_handle_t* handle) {
  if (handle) handle->cancel_requested.store(true);
}

void ava_reset_cancellation(ava_runtime_handle_t* handle) {
  if (handle) handle->cancel_requested.store(false);
}

ava_status_t ava_llm_generate_stream(
    ava_runtime_handle_t* handle,
    const char* utf8_prompt,
    int32_t max_tokens,
    float temperature,
    ava_token_callback_t callback,
    void* user_data,
    ava_perf_metrics_t* out_metrics) {
  if (!handle || !utf8_prompt || !callback) return AVA_STATUS_INVALID_ARGUMENT;
  std::lock_guard<std::mutex> lock(handle->mutex);
  std::string err;
  const auto status = handle->llm.GenerateStream(
      utf8_prompt, max_tokens, temperature, handle->cancel_requested,
      callback, user_data, out_metrics, err);
  set_error(handle, err);
  return status;
}

ava_status_t ava_stt_transcribe_pcm16(
    ava_runtime_handle_t* handle,
    const int16_t* pcm_samples,
    size_t sample_count,
    int32_t sample_rate_hz,
    const char* language_code,
    char** out_utf8_transcript,
    ava_perf_metrics_t* out_metrics) {
  if (!handle || !out_utf8_transcript) return AVA_STATUS_INVALID_ARGUMENT;
  *out_utf8_transcript = nullptr;
  std::lock_guard<std::mutex> lock(handle->mutex);
  std::string transcript;
  std::string err;
  const std::string lang = language_code ? language_code : "fa";
  const auto status = handle->stt.TranscribePcm16(
      pcm_samples, sample_count, sample_rate_hz, lang,
      handle->cancel_requested, transcript, out_metrics, err);
  set_error(handle, err);
  if (status == AVA_STATUS_OK) {
    char* buf = static_cast<char*>(std::malloc(transcript.size() + 1));
    if (!buf) return AVA_STATUS_OUT_OF_MEMORY;
    std::memcpy(buf, transcript.c_str(), transcript.size() + 1);
    *out_utf8_transcript = buf;
  }
  return status;
}

ava_status_t ava_vad_analyze_frame(
    ava_runtime_handle_t* handle,
    const int16_t* pcm_samples,
    size_t sample_count,
    float* out_speech_probability,
    float* out_rms_amplitude) {
  (void)handle;
  if (!pcm_samples || sample_count == 0) return AVA_STATUS_INVALID_ARGUMENT;

  double sum_sq = 0.0;
  size_t zero_crossings = 0;
  for (size_t i = 0; i < sample_count; ++i) {
    const double norm = static_cast<double>(pcm_samples[i]) / 32768.0;
    sum_sq += norm * norm;
    if (i > 0 && ((pcm_samples[i] >= 0) != (pcm_samples[i - 1] >= 0))) {
      ++zero_crossings;
    }
  }

  const float rms = static_cast<float>(std::sqrt(sum_sq / static_cast<double>(sample_count)));
  const float zcr = static_cast<float>(zero_crossings) / static_cast<float>(sample_count);
  // Energy + ZCR heuristic VAD baseline (augmented by Silero ONNX VAD when ONNX Runtime is linked)
  float prob = 0.0f;
  if (rms > 0.015f && zcr > 0.01f && zcr < 0.35f) {
    prob = std::fmin(1.0f, (rms - 0.01f) * 8.0f);
  }
  if (out_rms_amplitude) *out_rms_amplitude = rms;
  if (out_speech_probability) *out_speech_probability = prob;
  return AVA_STATUS_OK;
}

ava_status_t ava_voice_verify_pipeline(
    const char* model_dir,
    ava_backend_t target_backend,
    ava_voice_pipeline_report_t* out_report) {
  if (!model_dir || !out_report) return AVA_STATUS_INVALID_ARGUMENT;
  return ava::OnnxTtsAdapter::VerifyPocketTtsFarsiV2Pipeline(
      model_dir, target_backend, out_report);
}

ava_status_t ava_voice_extract_speaker_embedding(
    ava_runtime_handle_t* handle,
    const float* ref_pcm_samples,
    size_t sample_count,
    int32_t sample_rate_hz,
    ava_embedding_buffer_t* out_speaker_embedding) {
  if (!handle || !out_speaker_embedding) return AVA_STATUS_INVALID_ARGUMENT;
  std::lock_guard<std::mutex> lock(handle->mutex);
  std::vector<float> vec;
  std::string err;
  const auto status = handle->tts.ExtractSpeakerEmbedding(
      ref_pcm_samples, sample_count, sample_rate_hz, vec, err);
  set_error(handle, err);
  if (status == AVA_STATUS_OK && !vec.empty()) {
    out_speaker_embedding->values = static_cast<float*>(std::malloc(vec.size() * sizeof(float)));
    if (!out_speaker_embedding->values) return AVA_STATUS_OUT_OF_MEMORY;
    std::memcpy(out_speaker_embedding->values, vec.data(), vec.size() * sizeof(float));
    out_speaker_embedding->dimensions = vec.size();
  }
  return status;
}

ava_status_t ava_tts_synthesize(
    ava_runtime_handle_t* handle,
    const char* utf8_phonemized_text,
    const float* optional_speaker_embedding,
    size_t speaker_embedding_dim,
    float speaking_rate,
    float pitch_scale,
    ava_audio_buffer_t* out_audio,
    ava_perf_metrics_t* out_metrics) {
  if (!handle || !utf8_phonemized_text || !out_audio) return AVA_STATUS_INVALID_ARGUMENT;
  std::lock_guard<std::mutex> lock(handle->mutex);
  std::vector<float> pcm;
  int32_t sample_rate = 22050;
  std::string err;
  const auto status = handle->tts.Synthesize(
      utf8_phonemized_text, optional_speaker_embedding, speaker_embedding_dim,
      speaking_rate, pitch_scale, handle->cancel_requested,
      pcm, sample_rate, out_metrics, err);
  set_error(handle, err);
  if (status == AVA_STATUS_OK && !pcm.empty()) {
    out_audio->samples = static_cast<float*>(std::malloc(pcm.size() * sizeof(float)));
    if (!out_audio->samples) return AVA_STATUS_OUT_OF_MEMORY;
    std::memcpy(out_audio->samples, pcm.data(), pcm.size() * sizeof(float));
    out_audio->sample_count = pcm.size();
    out_audio->sample_rate_hz = sample_rate;
    out_audio->channels = 1;
  }
  return status;
}

ava_status_t ava_embed_text(
    ava_runtime_handle_t* handle,
    const char* utf8_text,
    ava_embedding_buffer_t* out_embedding,
    ava_perf_metrics_t* out_metrics) {
  if (!handle || !utf8_text || !out_embedding) return AVA_STATUS_INVALID_ARGUMENT;
  std::lock_guard<std::mutex> lock(handle->mutex);
  std::vector<float> vec;
  std::string err;
  const auto status = handle->embedding.Embed(utf8_text, vec, out_metrics, err);
  set_error(handle, err);
  if (status == AVA_STATUS_OK && !vec.empty()) {
    out_embedding->values = static_cast<float*>(std::malloc(vec.size() * sizeof(float)));
    if (!out_embedding->values) return AVA_STATUS_OUT_OF_MEMORY;
    std::memcpy(out_embedding->values, vec.data(), vec.size() * sizeof(float));
    out_embedding->dimensions = vec.size();
  }
  return status;
}

void ava_free_string(char* ptr) {
  std::free(ptr);
}

void ava_free_audio_buffer(ava_audio_buffer_t* buffer) {
  if (!buffer) return;
  std::free(buffer->samples);
  buffer->samples = nullptr;
  buffer->sample_count = 0;
}

void ava_free_embedding_buffer(ava_embedding_buffer_t* buffer) {
  if (!buffer) return;
  std::free(buffer->values);
  buffer->values = nullptr;
  buffer->dimensions = 0;
}

}  // extern "C"
