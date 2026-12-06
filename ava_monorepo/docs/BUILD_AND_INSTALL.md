# AVA AI V2.0 — Build, Native Engine Integration & Installation Guide

Product: **AVA AI (آوا)** · Company: **HooshAban (هوش آبان)**  
Targets: **Samsung Galaxy A52s 5G (Android ARM64)** & **Apple iPhone 14 Pro Max (iOS ARM64)**

## 1. Prerequisites

- **Shared**: Flutter SDK `>= 3.24.5`, Dart `>= 3.5.0`, CMake `>= 3.22`, Git.
- **Android**: Android Studio / SDK 35, Android NDK `27.0.12077973`, JDK 17.
- **iOS**: macOS with Xcode `>= 16.0`, CocoaPods, Apple Developer account for device signing & TestFlight.

## 2. Attach Verified Native Inference Submodules

Clone verified releases into `native/third_party/`:

```bash
mkdir -p native/third_party
git clone --depth 1 https://github.com/ggerganov/llama.cpp native/third_party/llama.cpp
git clone --depth 1 https://github.com/ggerganov/whisper.cpp native/third_party/whisper.cpp
# Download prebuilt ONNX Runtime Mobile AAR (Android) & XCFramework (iOS) from official releases
```

## 3. Standard Cross-Platform Commands

```bash
cd apps/ava_mobile
flutter pub get
flutter analyze
flutter test
```

## 4. Android Deliverables (Galaxy A52s 5G — ARM64)

```bash
# Build native core directly (optional standalone check)
ANDROID_NDK_HOME=$HOME/Android/Sdk/ndk/27.0.12077973 bash ../../native/scripts/build_android_arm64.sh

# Build Debug / Release APK and Play Store App Bundle
flutter build apk --debug --target-platform android-arm64
flutter build apk --release --target-platform android-arm64
flutter build appbundle --release --target-platform android-arm64
```

Configure release signing via environment variables (`AVA_ANDROID_KEYSTORE_PATH`, `AVA_ANDROID_KEYSTORE_PASSWORD`, `AVA_ANDROID_KEY_ALIAS`, `AVA_ANDROID_KEY_PASSWORD`) — never commit keystores or passwords.

## 5. iOS Deliverables (iPhone 14 Pro Max — macOS + Xcode Required)

```bash
# Build iOS XCFramework on macOS
bash ../../native/scripts/build_ios_xcframework.sh

# Install CocoaPods & build release / IPA
cd ios && pod install && cd ..
flutter build ios --release
flutter build ipa --release --export-options-plist=ios/ExportOptions.plist
```

Open `apps/ava_mobile/ios/Runner.xcworkspace` in Xcode to assign your Apple Team signing profile, deploy directly to iPhone 14 Pro Max over USB, or upload the signed `.ipa` to TestFlight via Transporter / Xcode Organizer.

## 6. Physical Device Offline Acceptance Test (14-Step Protocol)

Execute independently on both **Samsung Galaxy A52s** and **iPhone 14 Pro Max**:
1. Install signed build on physical handset.
2. Import local `qwen3-1.7b-q4_k_m.gguf`, `whisper-base-multilingual-q5_1.bin`, `piper-vits-fa-ir-medium.onnx` (and verified `pocket-tts-farsi-v2` bundle if commercially licensed), and `multilingual-e5-small-int8.onnx`.
3. Enable **Airplane Mode** (Wi-Fi + Cellular OFF).
4. Speak Persian into the microphone and verify transcription, local RAG retrieval, local LLM streaming response, natural Persian speech playback, authorized voice cloning check, SQLite memory/task persistence across full app restart, and zero network errors.
