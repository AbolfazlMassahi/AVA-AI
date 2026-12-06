# AVA AI V2.0 (آوا) — HooshAban Cross-Platform Offline Persian AI Assistant

> **One intelligence. Two platforms. Zero mandatory cloud dependency.**

AVA AI V2.0 is a native-capability cross-platform Flutter, Dart, C++, Android (Kotlin/JNI), and iOS (Swift/Objective-C++) monorepo engineered for **Samsung Galaxy A52s 5G** and **Apple iPhone 14 Pro Max**.

## Monorepo Subsystems

- `apps/ava_mobile/` — Complete Persian RTL Flutter mobile app (10 screens, Dark Obsidian-Violet + Light theme) with Android & iOS native directories.
- `packages/` — 14 cleanly separated Dart packages (`ava_design_system`, `ava_core`, `ava_audio`, `ava_llm`, `ava_stt`, `ava_tts`, `ava_voice_cloning`, `ava_linguistics`, `ava_rag`, `ava_memory`, `ava_agent`, `ava_security`, `ava_hardware`, `ava_model_manager`).
- `native/` — Shared C++17 inference core (`ava_inference_c_api.h`, `llama.cpp`, `whisper.cpp`, ONNX Runtime Persian TTS, quantized embeddings, CMake + Android ARM64 & iOS XCFramework build scripts).
- `models/manifests/` — Device profiles and verified offline model catalog (Qwen3 1.7B Q4, Whisper Base, Pocket-TTS Farsi V2 ONNX research candidate + Piper/VITS Persian fallback, Multilingual E5 INT8).
- `tests/`, `benchmarks/`, `.github/workflows/ava_ci.yml`, `docs/`.

See `docs/BUILD_AND_INSTALL.md` and `docs/ENVIRONMENT_LIMITATIONS.md` for full build and physical acceptance testing steps.
