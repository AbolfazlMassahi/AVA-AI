import 'package:ava_core/ava_core.dart';

enum MemoryCategory {
  aboutMe('about_me', 'درباره من'),
  goals('goals', 'اهداف'),
  projects('projects', 'پروژه‌ها'),
  preferences('preferences', 'ترجیحات');

  const MemoryCategory(this.key, this.labelFa);
  final String key;
  final String labelFa;
}

class MemoryItem {
  const MemoryItem({
    required this.id,
    required this.category,
    required this.title,
    required this.content,
    required this.pinned,
    required this.updatedAt,
  });

  final String id;
  final MemoryCategory category;
  final String title;
  final String content;
  final bool pinned;
  final DateTime updatedAt;
}

class LocalMemoryRepository {
  LocalMemoryRepository({required this.database});
  final AvaDatabase database;

  Future<void> saveMemory(MemoryItem item) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    await database.raw.insert(
      'memories',
      {
        'id': item.id,
        'category': item.category.key,
        'title': item.title,
        'content': item.content,
        'pinned': item.pinned ? 1 : 0,
        'confidence': 1.0,
        'created_at': now,
        'updated_at': now,
      },
    );
  }

  Future<List<MemoryItem>> listMemories({MemoryCategory? category}) async {
    final rows = await database.raw.query(
      'memories',
      where: category != null ? 'category = ?' : null,
      whereArgs: category != null ? [category.key] : null,
      orderBy: 'pinned DESC, updated_at DESC',
    );
    return rows.map((r) {
      final cat = MemoryCategory.values.firstWhere(
        (c) => c.key == r['category'],
        orElse: () => MemoryCategory.aboutMe,
      );
      return MemoryItem(
        id: r['id'] as String,
        category: cat,
        title: r['title'] as String,
        content: r['content'] as String,
        pinned: (r['pinned'] as int) == 1,
        updatedAt: DateTime.fromMillisecondsSinceEpoch(r['updated_at'] as int),
      );
    }).toList(growable: false);
  }

  Future<void> deleteMemory(String id) async {
    await database.raw.delete('memories', where: 'id = ?', whereArgs: [id]);
  }
}
