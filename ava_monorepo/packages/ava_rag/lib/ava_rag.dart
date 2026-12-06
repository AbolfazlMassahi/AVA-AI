import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'package:ava_core/ava_core.dart';
import 'package:crypto/crypto.dart';

class RagHit {
  const RagHit({
    required this.documentId,
    required this.documentTitle,
    required this.chunkText,
    required this.score,
  });

  final String documentId;
  final String documentTitle;
  final String chunkText;
  final double score;
}

class LocalRagRepository {
  LocalRagRepository({required this.database});

  final AvaDatabase database;

  /// Splits Persian/English text into overlapping semantic chunks for local embedding.
  static List<String> chunkDocument(String text, {int maxChars = 480, int overlap = 80}) {
    final clean = text.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (clean.isEmpty) return const [];
    final chunks = <String>[];
    var start = 0;
    while (start < clean.length) {
      final end = math.min(clean.length, start + maxChars);
      chunks.add(clean.substring(start, end).trim());
      if (end == clean.length) break;
      start = math.max(0, end - overlap);
    }
    return chunks;
  }

  static double cosineSimilarity(Float32List a, Float32List b) {
    final len = math.min(a.length, b.length);
    if (len == 0) return 0.0;
    double dot = 0, normA = 0, normB = 0;
    for (var i = 0; i < len; i++) {
      dot += a[i] * b[i];
      normA += a[i] * a[i];
      normB += b[i] * b[i];
    }
    final denom = math.sqrt(normA) * math.sqrt(normB);
    return denom == 0 ? 0.0 : dot / denom;
  }

  Future<String> ingestTextDocument({
    required String title,
    required String sourceUri,
    required String mimeType,
    required String rawText,
    Future<Float32List> Function(String chunk)? embedder,
  }) async {
    final docId = 'doc_${DateTime.now().microsecondsSinceEpoch}';
    final hash = sha256.convert(utf8.encode(rawText)).toString();
    final chunks = chunkDocument(rawText);
    final now = DateTime.now().millisecondsSinceEpoch;

    await database.raw.transaction((txn) async {
      await txn.insert('documents', {
        'id': docId,
        'title': title,
        'source_uri': sourceUri,
        'mime_type': mimeType,
        'sha256': hash,
        'chunk_count': chunks.length,
        'indexed_at': now,
      });

      for (var i = 0; i < chunks.length; i++) {
        Uint8List? blob;
        var dim = 0;
        if (embedder != null) {
          final vec = await embedder(chunks[i]);
          blob = vec.buffer.asUint8List();
          dim = vec.length;
        }
        await txn.insert('document_chunks', {
          'id': '${docId}_$i',
          'document_id': docId,
          'chunk_index': i,
          'text_content': chunks[i],
          'embedding_blob': blob,
          'embedding_dim': dim,
        });
      }
    });
    return docId;
  }

  /// Retrieves top-K chunks via vector cosine similarity (or lexical fallback when embedding model is not loaded yet).
  Future<List<RagHit>> searchLocal({
    required String query,
    Float32List? queryEmbedding,
    int topK = 4,
  }) async {
    final rows = await database.raw.rawQuery('''
      SELECT c.document_id, d.title, c.text_content, c.embedding_blob
      FROM document_chunks c
      INNER JOIN documents d ON d.id = c.document_id
    ''');

    final queryTerms = query.split(RegExp(r'\s+')).where((t) => t.length > 1).toSet();
    final hits = <RagHit>[];

    for (final row in rows) {
      final text = row['text_content'] as String;
      final blob = row['embedding_blob'] as Uint8List?;
      double score = 0.0;

      if (queryEmbedding != null && blob != null && blob.isNotEmpty) {
        final chunkVec = blob.buffer.asFloat32List();
        score = cosineSimilarity(queryEmbedding, chunkVec);
      } else if (queryTerms.isNotEmpty) {
        final matches = queryTerms.where(text.contains).length;
        score = matches / queryTerms.length;
      }

      if (score > 0.05) {
        hits.add(RagHit(
          documentId: row['document_id'] as String,
          documentTitle: row['title'] as String,
          chunkText: text,
          score: score,
        ));
      }
    }

    hits.sort((a, b) => b.score.compareTo(a.score));
    return hits.take(topK).toList(growable: false);
  }
}
