#include "embedding_adapter.hpp"
#include <fstream>

namespace ava {

EmbeddingAdapter::~EmbeddingAdapter() { Unload(); }

ava_status_t EmbeddingAdapter::Load(const std::string& model_path,
                                    ava_backend_t backend,
                                    std::string& err_out) {
  std::ifstream file(model_path, std::ios::binary);
  if (!file.good()) {
    err_out = "Embedding model not found: " + model_path;
    return AVA_STATUS_MODEL_NOT_FOUND;
  }
  model_path_ = model_path;
  backend_ = backend;

#ifdef AVA_USE_ONNXRUNTIME
  loaded_ = true;
  return AVA_STATUS_OK;
#else
  loaded_ = false;
  err_out = "ONNX Runtime not linked for quantized multilingual embeddings";
  return AVA_STATUS_ENGINE_NOT_LINKED;
#endif
}

void EmbeddingAdapter::Unload() {
  loaded_ = false;
  model_path_.clear();
}

ava_status_t EmbeddingAdapter::Embed(const std::string& utf8_text,
                                     std::vector<float>& out_vec,
                                     ava_perf_metrics_t* metrics,
                                     std::string& err_out) {
  (void)out_vec;
  (void)metrics;
  if (utf8_text.empty()) {
    err_out = "Input text for embedding cannot be empty";
    return AVA_STATUS_INVALID_ARGUMENT;
  }
  if (!loaded_) {
    err_out = "Embedding model not loaded or ONNX Runtime not linked";
    return AVA_STATUS_MODEL_NOT_LOADED;
  }
#ifdef AVA_USE_ONNXRUNTIME
  return AVA_STATUS_OK;
#else
  err_out = "Embedding engine not linked";
  return AVA_STATUS_ENGINE_NOT_LINKED;
#endif
}

}  // namespace ava
