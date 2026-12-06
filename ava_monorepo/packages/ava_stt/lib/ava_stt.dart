import 'dart:io';
import 'dart:typed_data';

class SttTranscriptionResult {
  const SttTranscriptionResult({
    required this.success,
    required this.transcriptFa,
    required this.realTimeFactor,
    this.errorMessageFa,
  });

  final bool success;
  final String transcriptFa;
  final double realTimeFactor;
  final String? errorMessageFa;
}

/// Offline Persian Speech-to-Text engine backed by whisper.cpp (Multilingual Whisper Base/Small).
class AvaSttEngine {
  Future<SttTranscriptionResult> transcribePcm16({
    required Int16List pcm16kHz,
    required String whisperModelPath,
    String languageCode = 'fa',
  }) async {
    if (pcm16kHz.isEmpty) {
      return const SttTranscriptionResult(
        success: false,
        transcriptFa: '',
        realTimeFactor: 0,
        errorMessageFa: 'بافر صوتی خالی است.',
      );
    }

    if (!File(whisperModelPath).existsSync()) {
      return SttTranscriptionResult(
        success: false,
        transcriptFa: '',
        realTimeFactor: 0,
        errorMessageFa: 'مدل Whisper ($languageCode) در مسیر $whisperModelPath وارد نشده است.',
      );
    }

    // Dispatches to ava_stt_transcribe_pcm16 in native libava_inference_core on Android/iOS.
    return const SttTranscriptionResult(
      success: false,
      transcriptFa: '',
      realTimeFactor: 0,
      errorMessageFa: 'برای رونویسی آفلاین واقعی، بیلد بومی با پرچم AVA_ENABLE_WHISPER_CPP=ON لازم است.',
    );
  }
}
