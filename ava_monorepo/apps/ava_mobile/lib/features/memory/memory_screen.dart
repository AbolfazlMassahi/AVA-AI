import 'package:flutter/material.dart';
import 'package:ava_memory/ava_memory.dart';
import '../../app/ava_state.dart';

class MemoryScreen extends StatefulWidget {
  const MemoryScreen({super.key, required this.controller});
  final AvaAppController controller;

  @override
  State<MemoryScreen> createState() => _MemoryScreenState();
}

class _MemoryScreenState extends State<MemoryScreen> {
  MemoryCategory _selected = MemoryCategory.aboutMe;
  final _title = TextEditingController();
  final _content = TextEditingController();

  @override
  void dispose() {
    _title.dispose();
    _content.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final items = widget.controller.memories.where((m) => m.category == _selected).toList();
    return Scaffold(
      appBar: AppBar(title: const Text('حافظه بلندمدت و پروفایل')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          SegmentedButton<MemoryCategory>(
            segments: MemoryCategory.values
                .map((c) => ButtonSegment(value: c, label: Text(c.labelFa)))
                .toList(),
            selected: {_selected},
            onSelectionChanged: (s) => setState(() => _selected = s.first),
          ),
          const SizedBox(height: 16),
          TextField(controller: _title, decoration: const InputDecoration(hintText: 'عنوان حافظه')),
          const SizedBox(height: 8),
          TextField(controller: _content, maxLines: 2, decoration: const InputDecoration(hintText: 'جزئیات برای ذخیره در SQLite محلی...')),
          const SizedBox(height: 10),
          FilledButton(
            onPressed: () async {
              if (_title.text.trim().isEmpty || _content.text.trim().isEmpty) return;
              await widget.controller.addMemory(
                category: _selected,
                title: _title.text.trim(),
                content: _content.text.trim(),
              );
              _title.clear();
              _content.clear();
            },
            child: const Text('ذخیره در حافظه بلندمدت'),
          ),
          const SizedBox(height: 16),
          ...items.map((m) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(m.title),
                  subtitle: Text(m.content),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline),
                    onPressed: () => widget.controller.deleteMemory(m.id),
                  ),
                ),
              )),
        ],
      ),
    );
  }
}
