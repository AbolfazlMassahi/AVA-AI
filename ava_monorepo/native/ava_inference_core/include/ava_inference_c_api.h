#ifndef AVA_INFERENCE_C_API_H
#define AVA_INFERENCE_C_API_H

#include <stdbool.h>
#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

#if defined(_WIN32)
  #define AVA_API __declspec(dllexport)
#else
  #define AVA_API __attribute__((visibility("default")))
#endif

#define AVA_ABI_VERSION 2

typedef enum {
  AVA_STATUS_OK = 0,
  AVA_STATUS_INVALID_ARGUMENT = 1,
  AVA_STATUS_MODEL_NOT_FOUND = 2,
  AVA_STATUS_MODEL_INVALID = 3,
  AVA_STATUS_MODEL_NOT_LOADED = 4,
  AVA_STATUS_ENGINE_NOT_LINKED = 5,
  AVA_STATUS_OUT_OF_MEMORY = 6,
  AVA_STATUS_CANCELLED = 7,
  AVA_STATUS_BACKEND_UNAVAILABLE = 8,
  AVA_STATUS_PIPELINE_INCOMPLETE = 9,
  AVA_STATUS_LICENSE_BLOCKED = 10,
  AVA_STATUS_INTERNAL_ERROR = 99
} ava_status_t;

typedef enum {
  AVA_BACKEND_CPU_NEON = 0,
  AVA_BACKEND_ANDROID_VULKAN = 1,
  AVA_BACKEND_ANDROID_QNN = 2,
  AVA_BACKEND_IOS_METAL = 3,
  AVA_BACKEND_IOS_COREML = 4
} ava_backend_t;

typedef enum {
  AVA_ENGINE_LLM = 0,
  AVA_ENGINE_STT = 1,
  AVA_ENGINE_TTS = 2,
  AVA_ENGINE_EMBEDDING = 3,
  AVA_ENGINE_VAD = 4
} ava_engine_kind_t;

typedef struct ava_runtime_handle ava_runtime_handle_t;

typedef struct {
  int32_t max_threads;
  int32_t context_length;
  int32_t memory_budget_mb;
  ava_backend_t preferred_backend;
  bool allow_cpu_fallback;
  bool thermal_throttle_enabled;
} ava_runtime_config_t;

typedef struct {
  double load_time_ms;
  double first_token_ms;
  double total_inference_ms;
  double tokens_per_second;
  double real_time_factor;
  uint64_t peak_rss_bytes;
  ava_backend_t active_backend;
} ava_perf_metrics_t;

typedef struct {
  bool has_tokenizer;
  bool has_phonemizer;
  bool has_speaker_encoder;
  bool has_acoustic_decoder;
  bool has_audio_codec;
  bool all_operators_supported;
  bool commercial_license_verified;
  char diagnostic_message[256];
} ava_voice_pipeline_report_t;

typedef struct {
  float* samples;
  size_t sample_count;
  int32_t sample_rate_hz;
  int32_t channels;
} ava_audio_buffer_t;

typedef struct {
  float* values;
  size_t dimensions;
} ava_embedding_buffer_t;

typedef bool (*ava_token_callback_t)(const char* utf8_token, void* user_data);

AVA_API uint32_t ava_abi_version(void);
AVA_API ava_runtime_handle_t* ava_runtime_create(const ava_runtime_config_t* config);
AVA_API void ava_runtime_destroy(ava_runtime_handle_t* handle);
AVA_API const char* ava_last_error(const ava_runtime_handle_t* handle);

AVA_API ava_backend_t ava_probe_best_backend(ava_backend_t requested, bool* fell_back_to_cpu);
AVA_API ava_status_t ava_notify_memory_pressure(ava_runtime_handle_t* handle, int32_t level);
AVA_API ava_status_t ava_notify_thermal_state(ava_runtime_handle_t* handle, int32_t thermal_level);

AVA_API ava_status_t ava_validate_model_file(
    const char* file_path,
    ava_engine_kind_t kind,
    const char* expected_sha256_hex);

AVA_API ava_status_t ava_load_model(
    ava_runtime_handle_t* handle,
    ava_engine_kind_t kind,
    const char* model_path,
    ava_perf_metrics_t* out_metrics);

AVA_API ava_status_t ava_unload_model(ava_runtime_handle_t* handle, ava_engine_kind_t kind);

AVA_API void ava_cancel_active_inference(ava_runtime_handle_t* handle);
AVA_API void ava_reset_cancellation(ava_runtime_handle_t* handle);

AVA_API ava_status_t ava_llm_generate_stream(
    ava_runtime_handle_t* handle,
    const char* utf8_prompt,
    int32_t max_tokens,
    float temperature,
    ava_token_callback_t callback,
    void* user_data,
    ava_perf_metrics_t* out_metrics);

AVA_API ava_status_t ava_stt_transcribe_pcm16(
    ava_runtime_handle_t* handle,
    const int16_t* pcm_samples,
    size_t sample_count,
    int32_t sample_rate_hz,
    const char* language_code,
    char** out_utf8_transcript,
    ava_perf_metrics_t* out_metrics);

AVA_API ava_status_t ava_vad_analyze_frame(
    ava_runtime_handle_t* handle,
    const int16_t* pcm_samples,
    size_t sample_count,
    float* out_speech_probability,
    float* out_rms_amplitude);

AVA_API ava_status_t ava_voice_verify_pipeline(
    const char* model_dir,
    ava_backend_t target_backend,
    ava_voice_pipeline_report_t* out_report);

AVA_API ava_status_t ava_voice_extract_speaker_embedding(
    ava_runtime_handle_t* handle,
    const float* ref_pcm_samples,
    size_t sample_count,
    int32_t sample_rate_hz,
    ava_embedding_buffer_t* out_speaker_embedding);

AVA_API ava_status_t ava_tts_synthesize(
    ava_runtime_handle_t* handle,
    const char* utf8_phonemized_text,
    const float* optional_speaker_embedding,
    size_t speaker_embedding_dim,
    float speaking_rate,
    float pitch_scale,
    ava_audio_buffer_t* out_audio,
    ava_perf_metrics_t* out_metrics);

AVA_API ava_status_t ava_embed_text(
    ava_runtime_handle_t* handle,
    const char* utf8_text,
    ava_embedding_buffer_t* out_embedding,
    ava_perf_metrics_t* out_metrics);

AVA_API void ava_free_string(char* ptr);
AVA_API void ava_free_audio_buffer(ava_audio_buffer_t* buffer);
AVA_API void ava_free_embedding_buffer(ava_embedding_buffer_t* buffer);

#ifdef __cplusplus
}
#endif

#endif /* AVA_INFERENCE_C_API_H */
