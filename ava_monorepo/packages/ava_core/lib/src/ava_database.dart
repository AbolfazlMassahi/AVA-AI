import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Shared cross-platform SQLite persistence layer for Android & iOS.
/// All queries strictly use parameterized arguments (never string interpolation).
class AvaDatabase {
  AvaDatabase._(this._db);

  final Database _db;
  static const int schemaVersion = 2;

  Database get raw => _db;

  static Future<AvaDatabase> open({required String directoryPath}) async {
    final dbPath = p.join(directoryPath, 'ava_ai_v2.db');
    final db = await openDatabase(
      dbPath,
      version: schemaVersion,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
        await db.execute('PRAGMA journal_mode = WAL');
      },
      onCreate: (db, version) async {
        await _createSchemaV2(db);
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await _createSchemaV2(db);
        }
      },
    );
    return AvaDatabase._(db);
  }

  static Future<void> _createSchemaV2(Database db) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS conversations (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      );
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS messages (
        id TEXT PRIMARY KEY,
        conversation_id TEXT NOT NULL,
        role TEXT NOT NULL,
        content TEXT NOT NULL,
        rag_citations_json TEXT,
        tokens_per_second REAL,
        audio_path TEXT,
        created_at INTEGER NOT NULL,
        FOREIGN KEY (conversation_id) REFERENCES conversations(id) ON DELETE CASCADE
      );
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS memories (
        id TEXT PRIMARY KEY,
        category TEXT NOT NULL,
        title TEXT NOT NULL,
        content TEXT NOT NULL,
        pinned INTEGER NOT NULL DEFAULT 0,
        confidence REAL NOT NULL DEFAULT 1.0,
        created_at INTEGER NOT NULL,
        updated_at INTEGER NOT NULL
      );
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS documents (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        source_uri TEXT NOT NULL,
        mime_type TEXT NOT NULL,
        sha256 TEXT NOT NULL,
        chunk_count INTEGER NOT NULL DEFAULT 0,
        indexed_at INTEGER NOT NULL
      );
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS document_chunks (
        id TEXT PRIMARY KEY,
        document_id TEXT NOT NULL,
        chunk_index INTEGER NOT NULL,
        text_content TEXT NOT NULL,
        embedding_blob BLOB,
        embedding_dim INTEGER NOT NULL DEFAULT 384,
        FOREIGN KEY (document_id) REFERENCES documents(id) ON DELETE CASCADE
      );
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS tasks (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        notes TEXT,
        due_at INTEGER,
        priority INTEGER NOT NULL DEFAULT 1,
        completed INTEGER NOT NULL DEFAULT 0,
        notification_id INTEGER,
        created_at INTEGER NOT NULL
      );
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS meetings (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        recorded_at INTEGER NOT NULL,
        duration_sec INTEGER NOT NULL,
        transcript_fa TEXT NOT NULL,
        summary_fa TEXT,
        action_items_json TEXT
      );
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS voice_profiles (
        id TEXT PRIMARY KEY,
        display_name TEXT NOT NULL,
        consent_confirmed_at INTEGER NOT NULL,
        target_engine_id TEXT NOT NULL,
        encrypted_embedding_path TEXT NOT NULL,
        snr_db REAL NOT NULL,
        duration_sec REAL NOT NULL,
        created_at INTEGER NOT NULL
      );
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS pronunciation_rules (
        id TEXT PRIMARY KEY,
        grapheme TEXT NOT NULL UNIQUE,
        phoneme_ipa TEXT NOT NULL,
        context_pattern TEXT,
        ezafe_override INTEGER NOT NULL DEFAULT 0,
        enabled INTEGER NOT NULL DEFAULT 1,
        updated_at INTEGER NOT NULL
      );
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS model_registry (
        id TEXT PRIMARY KEY,
        engine_kind TEXT NOT NULL,
        local_path TEXT NOT NULL,
        sha256 TEXT NOT NULL,
        license_spdx TEXT NOT NULL,
        size_bytes INTEGER NOT NULL,
        verified INTEGER NOT NULL DEFAULT 0,
        imported_at INTEGER NOT NULL
      );
    ''');

    await db.execute('''
      CREATE TABLE IF NOT EXISTS benchmark_runs (
        id TEXT PRIMARY KEY,
        device_model TEXT NOT NULL,
        platform TEXT NOT NULL,
        backend TEXT NOT NULL,
        model_id TEXT NOT NULL,
        tokens_per_second REAL,
        first_token_ms REAL,
        peak_ram_mb REAL,
        thermal_state TEXT NOT NULL,
        recorded_at INTEGER NOT NULL
      );
    ''');
  }

  Future<void> wipeAllUserData() async {
    await _db.transaction((txn) async {
      for (final table in const [
        'messages',
        'conversations',
        'memories',
        'document_chunks',
        'documents',
        'tasks',
        'meetings',
        'voice_profiles',
        'pronunciation_rules',
        'benchmark_runs',
      ]) {
        await txn.delete(table);
      }
    });
  }

  Future<void> close() => _db.close();
}
