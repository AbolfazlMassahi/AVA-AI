import 'dart:typed_data';
import 'package:ava_audio/ava_audio.dart';
import 'package:ava_tts/ava_tts.dart';

class VoiceProfileRecord {
  const VoiceProfileRecord({
    required this.id,
    required this.displayName,
    required this.consentConfirmedAt,
    required this.engineId,
    required this.snrDb,
    required this.durationSec,
    required this.encryptedEmbeddingPath,
  });

  final String id;
  final String displayName;
  final DateTime consentConfirmedAt;
  final String engineId;
  final double snrDb;
  final double durationSec;
  final String encryptedEmbeddingPath;
}

class VoiceEnrollmentCheck {
  const VoiceEnrollmentCheck({
    required this.allowed,
    required this.audioQuality,
    required this.pipelineAudit,
    required this.summaryFa,
  });

  final bool allowed;
  final AudioQualityReport audioQuality;
  final PocketTtsPipelineAudit pipelineAudit;
  final String summaryFa;
}

/// Manages authorized personal voice cloning across both Android and iOS.
/// Requires explicit user consent, real DSP audio quality validation, and a verified neural cloning pipeline.
class AvaVoiceCloningService {
  AvaVoiceCloningService({required this.ttsOrchestrator});

  final AvaPersianTtsOrchestrator ttsOrchestrator;

  Future<VoiceEnrollmentCheck> evaluateReferenceRecording({
    required bool userExplicitlyAuthorized,
    required Int16List pcmSamples,
    required int sampleRateHz,
    required String pocketTtsBundleDir,
  }) async {
    final quality = AvaAudioAnalyzer.validateReferenceVoice(
      pcmSamples,
      sampleRateHz: sampleRateHz,
    );
    final audit = await ttsOrchestrator.auditPocketTtsBundle(pocketTtsBundleDir);

    if (!userExplicitlyAuthorized) {
      return VoiceEnrollmentCheck(
        allowed: false,
        audioQuality: quality,
        pipelineAudit: audit,
        summaryFa: 'تأیید رضایت صریح مالک صدا قبل از استخراج پروفایل صوتی الزامی است.',
      );
    }
    if (!quality.passed) {
      return VoiceEnrollmentCheck(
        allowed: false,
        audioQuality: quality,
        pipelineAudit: audit,
        summaryFa: quality.issuesFa.join(' '),
      );
    }
    if (!audit.isReadyForProduction) {
      return VoiceEnrollmentCheck(
        allowed: false,
        audioQuality: quality,
        pipelineAudit: audit,
        summaryFa: audit.diagnosticFa,
      );
    }

    return VoiceEnrollmentCheck(
      allowed: true,
      audioQuality: quality,
      pipelineAudit: audit,
      summaryFa: 'نمونه صوتی و پایپ‌لاین شبیه‌سازی صدا آماده استخراج بردار گوینده (رمزنگاری‌شده) هستند.',
    );
  }
}
