import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'ava_theme.dart';

/// Animated AVA Voice Orb that reacts to actual microphone RMS amplitude [0.0..1.0].
/// Respects MediaQuery.disableAnimations / reduced-motion accessibility settings.
class AvaVoiceOrb extends StatefulWidget {
  const AvaVoiceOrb({
    super.key,
    required this.isListening,
    required this.rmsAmplitude,
    this.avatarImage,
    this.size = 188,
    this.onTap,
  });

  final bool isListening;
  final double rmsAmplitude;
  final ImageProvider? avatarImage;
  final double size;
  final VoidCallback? onTap;

  @override
  State<AvaVoiceOrb> createState() => _AvaVoiceOrbState();
}

class _AvaVoiceOrbState extends State<AvaVoiceOrb>
    with SingleTickerProviderStateMixin {
  late final AnimationController _rotationController;

  @override
  void initState() {
    super.initState();
    _rotationController = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 8),
    )..repeat();
  }

  @override
  void dispose() {
    _rotationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final reducedMotion = MediaQuery.of(context).disableAnimations;
    final clampedRms = widget.rmsAmplitude.clamp(0.0, 1.0);
    final ringScale = reducedMotion ? 1.0 : 1.0 + (clampedRms * 0.12);

    return Semantics(
      button: widget.onTap != null,
      label: widget.isListening ? 'آوا در حال گوش دادن است' : 'شروع گفت‌وگوی صوتی با آوا',
      child: GestureDetector(
        onTap: widget.onTap,
        child: SizedBox(
          width: widget.size + 44,
          height: widget.size + 44,
          child: Center(
            child: AnimatedScale(
              scale: ringScale,
              duration: const Duration(milliseconds: 90),
              curve: Curves.easeOut,
              child: AnimatedBuilder(
                animation: _rotationController,
                builder: (context, child) {
                  final angle = reducedMotion ? 0.0 : _rotationController.value * 2 * math.pi;
                  return CustomPaint(
                    painter: _OrbRingPainter(
                      rotationRadians: angle,
                      intensity: widget.isListening ? 0.65 + clampedRms * 0.35 : 0.35,
                    ),
                    child: child,
                  );
                },
                child: Container(
                  width: widget.size,
                  height: widget.size,
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(shape: BoxShape.circle),
                  child: ClipOval(
                    child: widget.avatarImage != null
                        ? Image(image: widget.avatarImage!, fit: BoxFit.cover)
                        : Container(
                            decoration: const BoxDecoration(
                              gradient: RadialGradient(
                                colors: [
                                  Color(0xFF281D59),
                                  AvaColors.darkSurface,
                                  AvaColors.darkBackground,
                                ],
                              ),
                            ),
                            child: const Center(
                              child: Icon(
                                Icons.graphic_eq_rounded,
                                size: 64,
                                color: AvaColors.accentCyan,
                              ),
                            ),
                          ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _OrbRingPainter extends CustomPainter {
  _OrbRingPainter({required this.rotationRadians, required this.intensity});

  final double rotationRadians;
  final double intensity;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;

    final sweepGradient = SweepGradient(
      transform: GradientRotation(rotationRadians),
      colors: const [
        AvaColors.primaryViolet,
        AvaColors.accentCyan,
        AvaColors.primaryVioletLight,
        AvaColors.primaryViolet,
      ],
    );

    final glowPaint = Paint()
      ..shader = sweepGradient.createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 10
      ..maskFilter = MaskFilter.blur(BlurStyle.normal, 14 * intensity);

    final crispRingPaint = Paint()
      ..shader = sweepGradient.createShader(Rect.fromCircle(center: center, radius: radius))
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3.2;

    canvas.drawCircle(center, radius - 2, glowPaint);
    canvas.drawCircle(center, radius - 2, crispRingPaint);
  }

  @override
  bool shouldRepaint(_OrbRingPainter oldDelegate) =>
      oldDelegate.rotationRadians != rotationRadians || oldDelegate.intensity != intensity;
}

/// Real-time microphone waveform bar strip driven by PCM RMS buffer history.
class AvaWaveformVisualizer extends StatelessWidget {
  const AvaWaveformVisualizer({
    super.key,
    required this.amplitudes,
    this.height = 46,
  });

  final List<double> amplitudes;
  final double height;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: height,
      child: CustomPaint(
        size: Size(double.infinity, height),
        painter: _WaveformPainter(amplitudes: amplitudes),
      ),
    );
  }
}

class _WaveformPainter extends CustomPainter {
  _WaveformPainter({required this.amplitudes});

  final List<double> amplitudes;

  @override
  void paint(Canvas canvas, Size size) {
    final barCount = amplitudes.isEmpty ? 32 : amplitudes.length;
    final spacing = size.width / barCount;
    final midY = size.height / 2;

    final gradient = const LinearGradient(
      colors: [
        AvaColors.primaryViolet,
        AvaColors.accentCyan,
        AvaColors.primaryVioletLight,
      ],
    ).createShader(Offset.zero & size);

    final paint = Paint()
      ..shader = gradient
      ..strokeWidth = (spacing * 0.45).clamp(2.0, 4.0)
      ..strokeCap = StrokeCap.round;

    for (var i = 0; i < barCount; i++) {
      final amp = amplitudes.isEmpty ? 0.08 : amplitudes[i].clamp(0.06, 1.0);
      final halfHeight = (size.height * 0.46) * amp;
      final x = (i + 0.5) * spacing;
      canvas.drawLine(Offset(x, midY - halfHeight), Offset(x, midY + halfHeight), paint);
    }
  }

  @override
  bool shouldRepaint(_WaveformPainter oldDelegate) => true;
}
