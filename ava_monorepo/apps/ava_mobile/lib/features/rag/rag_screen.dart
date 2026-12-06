import 'package:flutter/material.dart';
import 'package:ava_rag/ava_rag.dart';
import '../../app/ava_state.dart';

class RagScreen extends StatefulWidget {
  const RagScreen({super.key, required this.controller});
  final AvaAppController controller;

  @override
  State<RagScreen> createState() => _RagScreenState();
}

class _RagScreenState extends State<RagScreen> {
  final _titleController = TextEditingController();
  final _bodyController = TextEditingController();
  final _searchController = TextEditingController();
  List<RagHit> _hits = const [];

  @override
  void dispose() {
    _titleController.dispose();
    _bodyController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('پایگاه دانش محلی (RAG)')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('افزودن یادداشت یا سند محلی به پایگاه دانش آفلاین', style: TextStyle(fontWeight: FontWeight.w700)),
                  const SizedBox(height: 10),
                  TextField(controller: _titleController, decoration: const InputDecoration(hintText: 'عنوان سند (مثلاً گزارش پروژه هوش آبان)')),
                  const SizedBox(height: 8),
                  TextField(controller: _bodyController, maxLines: 4, decoration: const InputDecoration(hintText: 'متن سند برای تکه‌بندی و نمایه‌سازی محلی در SQLite...')),
                  const SizedBox(height: 10),
                  FilledButton(
                    onPressed: () async {
                      if (_titleController.text.trim().isEmpty || _bodyController.text.trim().isEmpty) return;
                      await widget.controller.ragRepository.ingestTextDocument(
                        title: _titleController.text.trim(),
                        sourceUri: 'local://note',
                        mimeType: 'text/plain',
                        rawText: _bodyController.text.trim(),
                      );
                      _titleController.clear();
                      _bodyController.clear();
                      if (mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('سند با موفقیت در پایگاه دانش محلی ذخیره و تکه‌بندی شد.')),
                        );
                      }
                    },
                    child: const Text('ذخیره و نمایه‌سازی آفلاین'),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _searchController,
                  decoration: const InputDecoration(hintText: 'جست‌وجو در اسناد محلی...'),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: () async {
                  final res = await widget.controller.ragRepository.searchLocal(query: _searchController.text.trim());
                  if (mounted) setState(() => _hits = res);
                },
                child: const Text('جست‌وجو'),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ..._hits.map((hit) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(hit.documentTitle),
                  subtitle: Text(hit.chunkText),
                  trailing: Text(hit.score.toStringAsFixed(2)),
                ),
              )),
        ],
      ),
    );
  }
}
