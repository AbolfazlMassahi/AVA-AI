import 'package:flutter/material.dart';
import '../../app/ava_state.dart';

class TasksMeetingsScreen extends StatefulWidget {
  const TasksMeetingsScreen({super.key, required this.controller});
  final AvaAppController controller;

  @override
  State<TasksMeetingsScreen> createState() => _TasksMeetingsScreenState();
}

class _TasksMeetingsScreenState extends State<TasksMeetingsScreen> {
  final _taskInput = TextEditingController();

  @override
  void dispose() {
    _taskInput.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tasks = widget.controller.tasks;
    return Scaffold(
      appBar: AppBar(title: const Text('وظایف، جلسات و دستیار اجرایی')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: TextField(
                  controller: _taskInput,
                  decoration: const InputDecoration(
                    hintText: 'افزودن وظیفه (مثلاً: جلسه با تیم، گزارش پروژه، یادآوری دارو)',
                  ),
                ),
              ),
              const SizedBox(width: 8),
              FilledButton(
                onPressed: () {
                  if (_taskInput.text.trim().isNotEmpty) {
                    widget.controller.addTask(_taskInput.text.trim());
                    _taskInput.clear();
                  }
                },
                child: const Text('ثبت'),
              ),
            ],
          ),
          const SizedBox(height: 16),
          if (tasks.isEmpty)
            const Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Text('هنوز وظیفه‌ای ثبت نشده است. اولین وظیفه خود را برای ذخیره آفلاین در SQLite اضافه کنید.'),
              ),
            )
          else
            ...tasks.map((task) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: CheckboxListTile(
                    value: task.completed,
                    onChanged: (_) => widget.controller.toggleTaskCompleted(task),
                    title: Text(
                      task.title,
                      style: TextStyle(
                        decoration: task.completed ? TextDecoration.lineThrough : null,
                      ),
                    ),
                    subtitle: task.notes != null ? Text(task.notes!) : null,
                  ),
                )),
        ],
      ),
    );
  }
}
