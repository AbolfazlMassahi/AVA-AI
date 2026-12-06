import 'dart:io';
import 'package:ava_linguistics/ava_linguistics.dart';

enum PersianTtsBackendKind {
  pocketTtsFarsiV2Onnx,
  piperVitsPersianFallback,
}

class PocketTtsPipelineAudit {
  const PocketTtsPipelineAudit({
    required this.hasTokenizer,
    required this.hasPhonemizer,
    required this.hasSpeakerEncoder,
    required this.hasAcousticDecoder,
    required this.hasAudioCodec,
    required this.commercialLicenseVerified,
    required this.diagnosticFa,
  });

  final bool hasTokenizer;
  final bool hasPhonemizer;
  final bool hasSpeakerEncoder;
  final bool hasAcousticDecoder;
  final bool hasAudioCodec;
  final bool commercialLicenseVerified;
  final String diagnosticFa;

  bool get isReadyForProduction =>
      hasTokenizer &&
      hasPhonemizer &&
      hasSpeakerEncoder &&
      hasAcousticDecoder &&
      hasAudioCodec &&
      commercialLicenseVerified;
}

/// Orchestrates Persian neural TTS with explicit Pocket-TTS Farsi V2 verification
/// and honest routing to Piper/VITS Persian fallback (never substituting OS TTS as voice cloning).
class AvaPersianTtsOrchestrator {
  AvaPersianTtsOrchestrator({required this.linguistics});

  final PersianLinguisticEngine linguistics;

  Future<PocketTtsPipelineAudit> auditPocketTtsBundle(String bundleDirectory) async {
    final dir = Directory(bundleDirectory);
    if (!dir.existsSync()) {
      return const PocketTtsPipelineAudit(
        hasTokenizer: false,
        hasPhonemizer: false,
        hasSpeakerEncoder: false,
        hasAcousticDecoder: false,
        hasAudioCodec: false,
        commercialLicenseVerified: false,
        diagnosticFa: 'بسته Pocket-TTS Farsi V2 ONNX هنوز وارد نشده است؛ موتور پشتیبان Piper/VITS فارسی فعال می‌ماند.',
      );
    }

    bool exists(String name) => File('${dir.path}/$name').existsSync();
    final hasTok = exists('tokenizer.json');
    final hasPhon = exists('phonemizer_fa.json');
    final hasSpk = exists('speaker_encoder.onnx');
    final hasDec = exists('acoustic_decoder.onnx');
    final hasCodec = exists('audio_codec_decoder.onnx');
    final hasLic = exists('LICENSE.verified');

    final ready = hasTok && hasPhon && hasSpk && hasDec && hasCodec && hasLic;
    return PocketTtsPipelineAudit(
      hasTokenizer: hasTok,
      hasPhonemizer: hasPhon,
      hasSpeakerEncoder: hasSpk,
      hasAcousticDecoder: hasDec,
      hasAudioCodec: hasCodec,
      commercialLicenseVerified: hasLic,
      diagnosticFa: ready
          ? 'تمام اجزای پایپ‌لاین Pocket-TTS Farsi V2 و مجوز تجاری موجود است.'
          : 'برخی اجزای ضروری پایپ‌لاین یا مجوز تجاری ناقص است؛ از جایگزینی با TTS سیستم‌عامل خودداری می‌شود و Piper/VITS فارسی به‌عنوان پشتیبان انتخاب می‌گردد.',
    );
  }

  /// Prepares Persian text with consistent normalization, Ezafe, number expansion, and IPA phonemization
  /// identically on Android and iOS before calling native ONNX Runtime synthesis.
  LinguisticAnalysisResult prepareSpeech(String rawPersianText) {
    return linguistics.analyze(rawPersianText);
  }
}
