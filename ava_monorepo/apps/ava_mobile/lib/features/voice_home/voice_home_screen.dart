import 'package:flutter/material.dart';
import 'package:ava_design_system/ava_design_system.dart';
import '../../app/ava_state.dart';

class VoiceHomeScreen extends StatelessWidget {
  const VoiceHomeScreen({
    super.key,
    required this.controller,
    required this.onOpenChat,
  });

  final AvaAppController controller;
  final VoidCallback onOpenChat;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('آوا', style: TextStyle(fontSize: 22, fontWeight: FontWeight.w700)),
        actions: [
          IconButton(
            tooltip: 'تغییر پوسته تاریک و روشن',
            icon: Icon(controller.themeMode == ThemeMode.dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
            onPressed: controller.toggleThemeMode,
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
          child: Column(
            children: [
              const Spacer(),
              AvaVoiceOrb(
                isListening: controller.isListening,
                rmsAmplitude: controller.currentRms,
                onTap: controller.toggleListening,
              ),
              const SizedBox(height: 24),
              Text(
                controller.statusMessageFa,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 18),
              AvaWaveformVisualizer(amplitudes: controller.waveformHistory),
              const SizedBox(height: 12),
              if (controller.nativeRuntimeNoticeFa != null)
                Text(
                  controller.nativeRuntimeNoticeFa!,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              const Spacer(),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: [
                  IconButton.outlined(
                    iconSize: 26,
                    constraints: const BoxConstraints(minWidth: 52, minHeight: 52),
                    tooltip: 'ورودی متنی',
                    icon: const Icon(Icons.keyboard_alt_outlined),
                    onPressed: onOpenChat,
                  ),
                  SizedBox(
                    width: 76,
                    height: 76,
                    child: FloatingActionButton.large(
                      heroTag: 'ava_mic_cta',
                      backgroundColor: AvaColors.primaryViolet,
                      foregroundColor: Colors.white,
                      onPressed: controller.toggleListening,
                      child: Icon(controller.isListening ? Icons.stop_rounded : Icons.mic_rounded, size: 36),
                    ),
                  ),
                  IconButton.outlined(
                    iconSize: 26,
                    constraints: const BoxConstraints(minWidth: 52, minHeight: 52),
                    tooltip: 'ثبت سند با دوربین',
                    icon: const Icon(Icons.photo_camera_outlined),
                    onPressed: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text('اسکن محلی سند پس از اتصال OCR آفلاین فعال می‌شود.')),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
            ],
          ),
        ),
      ),
    );
  }
}
