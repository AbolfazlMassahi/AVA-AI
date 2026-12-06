# Google AI Studio Environment Limitations & Honest Verification Report

## Assessed Host Environment

- **Operating System**: Linux x86_64 sandbox container (`gvisor`)
- **Installed Compilers/Runtimes**: `node`, `npm`, `g++` (C++17)
- **Unavailable Toolchains**: `flutter`, `dart`, `cmake`, `android-ndk`, `gradle`, `xcodebuild` (macOS required)

## What Was Verified Locally in This Container

- **Verified**: Native C++17 inference core ABI (`ava_inference_c_api.h`, `ava_inference_core.cpp`, LLM/STT/TTS/Embedding adapters) compiled cleanly with `g++ -std=c++17 -Wall -Wextra -Werror` and passed `tests/cpp_abi_smoke_test.cpp`.
- **Not Executed Here (Requires Exported ZIP on Workstation)**:
  - `flutter pub get`, `flutter analyze`, `flutter test`
  - Android NDK ARM64 `.so`, APK, and App Bundle compilation
  - macOS Xcode iOS XCFramework, code signing, `.ipa`, and TestFlight upload
  - Physical device acceptance testing on Samsung Galaxy A52s 5G and iPhone 14 Pro Max

## Continuing Development

1. Download `ava-ai-v2-monorepo.zip` from the AVA AI Monorepo Studio.
2. Extract into your Flutter + Android Studio / Xcode workstation.
3. Follow `docs/BUILD_AND_INSTALL.md` to link `llama.cpp`, `whisper.cpp`, and ONNX Runtime, download Vazirmatn `.ttf` fonts into `apps/ava_mobile/assets/fonts/`, and execute the 14-step airplane-mode acceptance checklist on physical hardware.
