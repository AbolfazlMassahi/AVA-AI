import 'package:flutter/material.dart';
import '../../app/ava_state.dart';

class HardwareDiagnosticsScreen extends StatelessWidget {
  const HardwareDiagnosticsScreen({super.key, required this.controller});
  final AvaAppController controller;

  @override
  Widget build(BuildContext context) {
    final hw = controller.hardware;
    final profile = controller.activeProfile;
    return Scaffold(
      appBar: AppBar(title: const Text('تشخیص سخت‌افزار و عملکرد')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(hw?.modelName ?? 'در حال تشخیص...', style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 6),
                  Text('تراشه: ${hw?.socName ?? '-'}'),
                  Text('حافظه کل: ${hw?.totalRamMb ?? 0} MB · در دسترس: ${hw?.availableRamMb ?? 0} MB'),
                  Text('وضعیت حرارتی: ${hw?.thermalState ?? 'nominal'}'),
                  const Divider(height: 24),
                  Text('پروفایل انتخاب‌شده: ${profile?.profileId ?? '-'}'),
                  Text('شتاب‌دهنده فعال: ${profile?.activeBackend.label ?? 'ARM64 CPU (NEON)'}'),
                  Text('پنجره زمینه (Context): ${profile?.contextWindow ?? 2048} توکن'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          FilledButton.icon(
            onPressed: controller.refreshHardwareSnapshot,
            icon: const Icon(Icons.refresh),
            label: const Text('بازبینی سخت‌افزار و وضعیت حرارتی'),
          ),
        ],
      ),
    );
  }
}
