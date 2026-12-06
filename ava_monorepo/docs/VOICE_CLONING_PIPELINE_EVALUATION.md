# Pocket-TTS Farsi V2 ONNX — Mobile Feasibility & Voice Cloning Audit

## Engineering Policy (Zero Deception Rule)

1. The presence of an `.onnx` file alone does **not** prove mobile voice-cloning readiness.
2. AVA AI strictly refuses to wrap default Android/iOS operating system TTS and label it as personalized voice cloning.
3. Commercial licensing must be verified (`LICENSE.verified`) before enabling third-party voice cloning weights in production builds.

## Mandatory Pipeline Components Checked by `ava_voice_verify_pipeline()`

| Component | Expected Artifact | Mobile Compatibility Risk |
| :--- | :--- | :--- |
| Text Tokenizer | `tokenizer.json` | Must match shared `ava_linguistics` Persian normalization & ZWNJ rules |
| Persian Phonemizer | `phonemizer_fa.json` | Shared Dart G2P (`PersianLinguisticEngine`) eliminates Android/iOS divergence |
| Speaker Encoder | `speaker_encoder.onnx` | Runs on CPU NEON (safe baseline); verify 16kHz/24kHz mel preprocessing parity |
| Acoustic / Flow Decoder | `acoustic_decoder.onnx` | Recurrent/dynamic shapes frequently fail on iOS Core ML ANE & Android QNN; fallback to ARM64 CPU NEON |
| Neural Audio Codec / Vocoder | `audio_codec_decoder.onnx` | Must keep Real-Time Factor (RTF) < 0.8 on Snapdragon 778G and A16 Bionic |
| Commercial License Proof | `LICENSE.verified` | Blocks commercial release if upstream weights are non-commercial (e.g., CC-BY-NC) |

## Verified Neural Fallback

When Pocket-TTS Farsi V2 fails verification or is not yet imported, AVA routes Persian speech synthesis to **Piper / VITS Persian (`piper-vits-fa-ir-medium`, MIT)** and clearly informs the user in Voice Studio.
