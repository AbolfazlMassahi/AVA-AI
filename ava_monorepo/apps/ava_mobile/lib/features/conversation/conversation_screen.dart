import 'package:flutter/material.dart';
import 'package:ava_design_system/ava_design_system.dart';
import '../../app/ava_state.dart';

class ConversationScreen extends StatefulWidget {
  const ConversationScreen({super.key, required this.controller});
  final AvaAppController controller;

  @override
  State<ConversationScreen> createState() => _ConversationScreenState();
}

class _ConversationScreenState extends State<ConversationScreen> {
  final _input = TextEditingController();

  @override
  void dispose() {
    _input.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final msgs = widget.controller.messages;
    return Scaffold(
      appBar: AppBar(
        title: const Text('گفت‌وگوی صوتی و متنی'),
        actions: [
          IconButton(
            tooltip: 'توقف پردازش مدل',
            icon: const Icon(Icons.cancel_outlined),
            onPressed: widget.controller.llmEngine.cancelActiveGeneration,
          ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: msgs.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'گفت‌وگوی کاملاً آفلاین با مدل زبانی محلی (Qwen3 1.7B Q4).\nپیام فارسی خود را بنویسید یا از میکروفون استفاده کنید.',
                        textAlign: TextAlign.center,
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: msgs.length,
                    itemBuilder: (context, idx) {
                      final m = msgs[idx];
                      return Align(
                        alignment: m.isUser ? Alignment.centerRight : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.only(bottom: 12),
                          padding: const EdgeInsets.all(14),
                          constraints: const BoxConstraints(maxWidth: 320),
                          decoration: BoxDecoration(
                            color: m.isUser
                                ? AvaColors.primaryViolet
                                : Theme.of(context).colorScheme.surface,
                            borderRadius: BorderRadius.circular(16),
                            border: m.isUser
                                ? null
                                : Border.all(color: Theme.of(context).dividerColor),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                m.text,
                                style: TextStyle(
                                  color: m.isUser ? Colors.white : null,
                                  height: 1.55,
                                ),
                              ),
                              if (m.citations.isNotEmpty) ...[
                                const SizedBox(height: 8),
                                Text(
                                  'منابع محلی: ${m.citations.join(' · ')}',
                                  style: Theme.of(context).textTheme.bodySmall,
                                ),
                              ],
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 12),
              child: Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _input,
                      textInputAction: TextInputAction.send,
                      decoration: const InputDecoration(hintText: 'پیام خود را به فارسی بنویسید...'),
                      onSubmitted: _submit,
                    ),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: () => _submit(_input.text),
                    child: const Text('ارسال'),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _submit(String text) {
    final modelPath = '/models/${widget.controller.activeProfile?.llmModelId ?? 'qwen3-1.7b-q4_k_m'}.gguf';
    widget.controller.sendLocalMessage(text, localModelPath: modelPath);
    _input.clear();
  }
}
