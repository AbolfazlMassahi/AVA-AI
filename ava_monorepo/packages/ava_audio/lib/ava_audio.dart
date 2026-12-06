import 'dart:math' as math;
import 'dart:typed_data';

class AudioQualityReport {
  const AudioQualityReport({
    required this.durationSec,
    required this.rmsDb,
    required this.estimatedSnrDb,
    required this.clippingRatio,
    required this.passed,
    required this.issuesFa,
  });

  final double durationSec;
  final double rmsDb;
  final double estimatedSnrDb;
  final double clippingRatio;
  final bool passed;
  final List<String> issuesFa;
}

class AvaAudioAnalyzer {
  /// Calculates normalized RMS amplitude [0.0..1.0] from real PCM16 microphone frames.
  static double computeRmsAmplitude(Int16List samples) {
    if (samples.isEmpty) return 0.0;
    double sumSq = 0;
    for (final s in samples) {
      final norm = s / 32768.0;
      sumSq += norm * norm;
    }
    return math.sqrt(sumSq / samples.length).clamp(0.0, 1.0);
  }

  /// Validates an authorized reference voice sample before speaker conditioning.
  static AudioQualityReport validateReferenceVoice(
    Int16List samples, {
    required int sampleRateHz,
  }) {
    final durationSec = samples.length / sampleRateHz;
    final issues = <String>[];

    if (durationSec < 5.0) {
      issues.add('حداقل ۵ ثانیه گفتار شفاف فارسی برای شبیه‌سازی صدا لازم است.');
    }
    if (durationSec > 60.0) {
      issues.add('طول نمونه مرجع بهتر است کمتر از ۶۰ ثانیه باشد.');
    }

    int clipped = 0;
    double sumSq = 0;
    final frameEnergies = <double>[];
    const frameSize = 320;

    for (var i = 0; i < samples.length; i++) {
      final s = samples[i];
      if (s.abs() >= 32500) clipped++;
      final norm = s / 32768.0;
      sumSq += norm * norm;
    }

    for (var offset = 0; offset + frameSize <= samples.length; offset += frameSize) {
      double frameSum = 0;
      for (var j = 0; j < frameSize; j++) {
        final norm = samples[offset + j] / 32768.0;
        frameSum += norm * norm;
      }
      frameEnergies.add(frameSum / frameSize);
    }

    frameEnergies.sort();
    final noiseFloor = frameEnergies.isNotEmpty
        ? frameEnergies[(frameEnergies.length * 0.15).floor()].clamp(1e-9, 1.0)
        : 1e-9;
    final speechPeak = frameEnergies.isNotEmpty
        ? frameEnergies[(frameEnergies.length * 0.90).floor()].clamp(1e-9, 1.0)
        : 1e-9;

    final snrDb = 10 * (math.log(speechPeak / noiseFloor) / math.ln10);
    final rms = math.sqrt((sumSq / math.max(1, samples.length)).clamp(1e-12, 1.0));
    final rmsDb = 20 * (math.log(rms) / math.ln10);
    final clippingRatio = clipped / math.max(1, samples.length);

    if (clippingRatio > 0.01) {
      issues.add('اعوجاج یا بریدگی صدا (Clipping) بیش از حد مجاز است؛ فاصله از میکروفون را کمی بیشتر کنید.');
    }
    if (snrDb < 14.0) {
      issues.add('نویز محیط بالاست (SNR کمتر از ۱۴ دسی‌بل). در محیط آرام‌تر ضبط کنید.');
    }
    if (rmsDb < -36.0) {
      issues.add('سطح صدای ضبط‌شده بسیار ضعیف است.');
    }

    return AudioQualityReport(
      durationSec: durationSec,
      rmsDb: rmsDb,
      estimatedSnrDb: snrDb,
      clippingRatio: clippingRatio,
      passed: issues.isEmpty,
      issuesFa: issues,
    );
  }
}
