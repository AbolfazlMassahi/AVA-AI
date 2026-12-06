cmake_minimum_required(VERSION 3.22)
project(ava_inference_core VERSION 2.0.0 LANGUAGES C CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_CXX_EXTENSIONS OFF)
set(CMAKE_POSITION_INDEPENDENT_CODE ON)

option(AVA_ENABLE_LLAMA_CPP "Link verified llama.cpp engine" OFF)
option(AVA_ENABLE_WHISPER_CPP "Link verified whisper.cpp engine" OFF)
option(AVA_ENABLE_ONNXRUNTIME "Link verified ONNX Runtime engine" OFF)
option(AVA_ENABLE_VULKAN "Enable Android Vulkan GPU backend" OFF)
option(AVA_ENABLE_QNN "Enable Qualcomm QNN backend (verified subset)" OFF)
option(AVA_ENABLE_METAL "Enable Apple Metal backend" OFF)
option(AVA_ENABLE_COREML "Enable Apple Core ML ONNX EP" OFF)

add_library(ava_inference_core SHARED
  src/ava_inference_core.cpp
  ../llm/llama_adapter.cpp
  ../stt/whisper_adapter.cpp
  ../tts/onnx_tts_adapter.cpp
  ../embedding/embedding_adapter.cpp
)

target_include_directories(ava_inference_core
  PUBLIC
    ${CMAKE_CURRENT_SOURCE_DIR}/include
  PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}/../llm
    ${CMAKE_CURRENT_SOURCE_DIR}/../stt
    ${CMAKE_CURRENT_SOURCE_DIR}/../tts
    ${CMAKE_CURRENT_SOURCE_DIR}/../embedding
)

if(ANDROID)
  target_compile_definitions(ava_inference_core PRIVATE AVA_PLATFORM_ANDROID=1)
  if(CMAKE_ANDROID_ARCH_ABI STREQUAL "arm64-v8a")
    target_compile_options(ava_inference_core PRIVATE -O3 -march=armv8.2-a+fp16+dotprod)
  endif()
  find_library(log-lib log)
  target_link_libraries(ava_inference_core PRIVATE ${log-lib})
elseif(APPLE)
  target_compile_definitions(ava_inference_core PRIVATE AVA_PLATFORM_IOS=1)
  target_compile_options(ava_inference_core PRIVATE -O3 -fvisibility=hidden)
  if(AVA_ENABLE_METAL)
    target_compile_definitions(ava_inference_core PRIVATE AVA_HAS_METAL=1)
    target_link_libraries(ava_inference_core PRIVATE "-framework Metal" "-framework Accelerate" "-framework Foundation")
  endif()
  if(AVA_ENABLE_COREML)
    target_compile_definitions(ava_inference_core PRIVATE AVA_HAS_COREML=1)
    target_link_libraries(ava_inference_core PRIVATE "-framework CoreML")
  endif()
endif()

if(AVA_ENABLE_LLAMA_CPP)
  target_compile_definitions(ava_inference_core PRIVATE AVA_USE_LLAMA_CPP=1)
  add_subdirectory(${CMAKE_CURRENT_SOURCE_DIR}/../third_party/llama.cpp llama_build)
  target_link_libraries(ava_inference_core PRIVATE llama)
endif()

if(AVA_ENABLE_WHISPER_CPP)
  target_compile_definitions(ava_inference_core PRIVATE AVA_USE_WHISPER_CPP=1)
  add_subdirectory(${CMAKE_CURRENT_SOURCE_DIR}/../third_party/whisper.cpp whisper_build)
  target_link_libraries(ava_inference_core PRIVATE whisper)
endif()

if(AVA_ENABLE_ONNXRUNTIME)
  target_compile_definitions(ava_inference_core PRIVATE AVA_USE_ONNXRUNTIME=1)
  target_include_directories(ava_inference_core PRIVATE ${ONNXRUNTIME_ROOT_DIR}/include)
  target_link_libraries(ava_inference_core PRIVATE ${ONNXRUNTIME_LIB})
endif()

if(AVA_ENABLE_VULKAN)
  target_compile_definitions(ava_inference_core PRIVATE AVA_HAS_VULKAN=1)
endif()

if(AVA_ENABLE_QNN)
  target_compile_definitions(ava_inference_core PRIVATE AVA_HAS_QNN=1)
endif()
