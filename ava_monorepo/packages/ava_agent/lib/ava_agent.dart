import 'package:ava_core/ava_core.dart';

class LocalTaskItem {
  const LocalTaskItem({
    required this.id,
    required this.title,
    this.notes,
    this.dueAt,
    this.priority = 1,
    this.completed = false,
  });

  final String id;
  final String title;
  final String? notes;
  final DateTime? dueAt;
  final int priority;
  final bool completed;
}

class LocalTaskRepository {
  LocalTaskRepository({required this.database});
  final AvaDatabase database;

  Future<void> createTask(LocalTaskItem task) async {
    await database.raw.insert('tasks', {
      'id': task.id,
      'title': task.title,
      'notes': task.notes,
      'due_at': task.dueAt?.millisecondsSinceEpoch,
      'priority': task.priority,
      'completed': task.completed ? 1 : 0,
      'created_at': DateTime.now().millisecondsSinceEpoch,
    });
  }

  Future<void> setCompleted(String id, bool completed) async {
    await database.raw.update(
      'tasks',
      {'completed': completed ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<LocalTaskItem>> listTasks() async {
    final rows = await database.raw.query('tasks', orderBy: 'completed ASC, priority DESC, created_at DESC');
    return rows.map((r) {
      final dueMs = r['due_at'] as int?;
      return LocalTaskItem(
        id: r['id'] as String,
        title: r['title'] as String,
        notes: r['notes'] as String?,
        dueAt: dueMs != null ? DateTime.fromMillisecondsSinceEpoch(dueMs) : null,
        priority: r['priority'] as int,
        completed: (r['completed'] as int) == 1,
      );
    }).toList(growable: false);
  }
}
