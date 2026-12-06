#!/usr/bin/env bash
set -euo pipefail

# Builds libava_inference_core.so for Android ARM64 (Samsung Galaxy A52s 5G - Snapdragon 778G)
# Requires ANDROID_NDK_HOME and CMake >= 3.22.

NDK_HOME="${ANDROID_NDK_HOME:?Set ANDROID_NDK_HOME before building Android ARM64 native core}"
ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
BUILD_DIR="${ROOT_DIR}/build/android-arm64-v8a"

cmake -S "${ROOT_DIR}/ava_inference_core" -B "${BUILD_DIR}" \
  -DCMAKE_TOOLCHAIN_FILE="${NDK_HOME}/build/cmake/android.toolchain.cmake" \
  -DANDROID_ABI=arm64-v8a \
  -DANDROID_PLATFORM=android-26 \
  -DCMAKE_BUILD_TYPE=Release \
  -DAVA_ENABLE_LLAMA_CPP="${AVA_ENABLE_LLAMA_CPP:-OFF}" \
  -DAVA_ENABLE_WHISPER_CPP="${AVA_ENABLE_WHISPER_CPP:-OFF}" \
  -DAVA_ENABLE_ONNXRUNTIME="${AVA_ENABLE_ONNXRUNTIME:-OFF}" \
  -DAVA_ENABLE_VULKAN="${AVA_ENABLE_VULKAN:-ON}" \
  -DAVA_ENABLE_QNN="${AVA_ENABLE_QNN:-OFF}"

cmake --build "${BUILD_DIR}" --config Release -j"$(nproc)"
echo "Built Android ARM64 native core at ${BUILD_DIR}/libava_inference_core.so"
