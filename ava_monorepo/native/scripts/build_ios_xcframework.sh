#!/usr/bin/env bash
set -euo pipefail

# Builds AvaInferenceCore.xcframework for iOS ARM64 (iPhone 14 Pro Max - A16 Bionic) + Simulator.
# Must be executed on macOS with Xcode Command Line Tools installed.

if [[ "$(uname -s)" != "Darwin" ]]; then
  echo "Error: iOS XCFramework compilation requires macOS and Xcode." >&2
  exit 1
fi

ROOT_DIR="$(cd "$(dirname "$0")/.." && pwd)"
IOS_BUILD="${ROOT_DIR}/build/ios-arm64"
SIM_BUILD="${ROOT_DIR}/build/ios-sim-arm64"
OUT_XCFRAMEWORK="${ROOT_DIR}/build/AvaInferenceCore.xcframework"

cmake -S "${ROOT_DIR}/ava_inference_core" -B "${IOS_BUILD}" \
  -DCMAKE_SYSTEM_NAME=iOS \
  -DCMAKE_OSX_ARCHITECTURES=arm64 \
  -DCMAKE_OSX_DEPLOYMENT_TARGET=16.0 \
  -DCMAKE_BUILD_TYPE=Release \
  -DAVA_ENABLE_METAL=ON \
  -DAVA_ENABLE_COREML=ON

cmake --build "${IOS_BUILD}" --config Release -j"$(sysctl -n hw.ncpu)"

cmake -S "${ROOT_DIR}/ava_inference_core" -B "${SIM_BUILD}" \
  -DCMAKE_SYSTEM_NAME=iOS \
  -DCMAKE_OSX_SYSROOT=iphonesimulator \
  -DCMAKE_OSX_ARCHITECTURES=arm64 \
  -DCMAKE_OSX_DEPLOYMENT_TARGET=16.0 \
  -DCMAKE_BUILD_TYPE=Release \
  -DAVA_ENABLE_METAL=OFF

cmake --build "${SIM_BUILD}" --config Release -j"$(sysctl -n hw.ncpu)"

rm -rf "${OUT_XCFRAMEWORK}"
xcodebuild -create-xcframework \
  -library "${IOS_BUILD}/libava_inference_core.dylib" \
  -headers "${ROOT_DIR}/ava_inference_core/include" \
  -library "${SIM_BUILD}/libava_inference_core.dylib" \
  -headers "${ROOT_DIR}/ava_inference_core/include" \
  -output "${OUT_XCFRAMEWORK}"

echo "Created ${OUT_XCFRAMEWORK}"
