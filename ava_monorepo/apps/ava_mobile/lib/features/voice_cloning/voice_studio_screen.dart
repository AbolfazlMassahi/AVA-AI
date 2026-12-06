import 'package:flutter/material.dart';
import 'package:ava_design_system/ava_design_system.dart';
import 'package:ava_tts/ava_tts.dart';
import '../../app/ava_state.dart';

class VoiceStudioScreen extends StatefulWidget {
  const VoiceStudioScreen({super.key, required this.controller});
  final AvaAppController controller;

  @override
  State<VoiceStudioScreen> createState() => _VoiceStudioScreenState();
}

class _VoiceStudioScreenState extends State<VoiceStudioScreen> {
  bool _consentConfirmed = false;
  bool _recording = false;
  PocketTtsPipelineAudit? _audit;

  @override
  void initState() {
    super.initState();
    _runPipelineCheck();
  }

  Future<void> _runPipelineCheck() async {
    final audit = await widget.controller.ttsOrchestrator.auditPocketTtsBundle('/models/pocket-tts-farsi-v2');
    if (mounted) setState(() => _audit = audit);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('استودیو شبیه‌سازی صدا')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('وضعیت پایپ‌لاین Pocket-TTS Farsi V2 (ONNX)', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 8),
                  Text(_audit?.diagnosticFa ?? 'در حال بررسی اجزای مدل...'),
                  const SizedBox(height: 12),
                  const Text(
                    'پشتیبان تاییدشده: Piper / VITS Persian (هرگز صدای پیش‌فرض سیستم‌عامل به‌جای شبیه‌سازی صدا معرفی نمی‌شود).',
                    style: TextStyle(fontSize: 12),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          CheckboxListTile(
            value: _consentConfirmed,
            onChanged: (v) => setState(() => _consentConfirmed = v ?? false),
            title: const Text('تأیید رضایت قانونی مالک صدا'),
            subtitle: const Text('تأیید می‌کنم این صدای مرجع متعلق به خودم است یا مجوز صریح مالک آن را دارم.'),
          ),
          const SizedBox(height: 12),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  AvaWaveformVisualizer(amplitudes: widget.controller.waveformHistory),
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      FilledButton.icon(
                        onPressed: _consentConfirmed ? () => setState(() => _recording = !_recording) : null,
                        icon: Icon(_recording ? Icons.stop : Icons.fiber_manual_record),
                        label: Text(_recording ? 'توقف ضبط مرجع' : 'ضبط صدای مرجع (۱۶ کیلوهرتز)'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}
