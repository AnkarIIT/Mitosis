// lib/src/ingestion/ingestion_service.dart
import 'dart:io';
import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart';
import '../data/app_database.dart';
import 'chunker.dart';

class IngestionResult {
  final String sourceId;
  final int pageCount;
  final int chunkCount;
  final String? error;

  IngestionResult({
    required this.sourceId,
    required this.pageCount,
    required this.chunkCount,
    this.error,
  });

  bool get success => error == null;
}

class IngestionService {
  final AppDatabase db;
  final Chunker chunker;

  IngestionService(this.db, {Chunker? chunker}) : chunker = chunker ?? Chunker();

  /// Import a PDF file into a notebook
  Future<IngestionResult> ingestPdf({required String notebookId, required File pdfFile}) async {
    // 1. Compute SHA256 for dedupe
    final bytes = await pdfFile.readAsBytes();
    final sha256 = sha256Convert(bytes);

    // 2. Check if already exists in this notebook
    final existing = await (db.select(
      db.sources,
    )..where((s) => s.notebookId.equals(notebookId) & s.sha256.equals(sha256))).getSingleOrNull();
    if (existing != null) {
      return IngestionResult(
        sourceId: existing.id,
        pageCount: existing.pageCount,
        chunkCount: 0,
        error: 'Duplicate PDF (same SHA256)',
      );
    }

    // 3. Create source record (pending)
    final sourceId = 'src_${DateTime.now().millisecondsSinceEpoch}';
    await db
        .into(db.sources)
        .insert(
          SourcesCompanion.insert(
            id: sourceId,
            notebookId: notebookId,
            fileName: pdfFile.path.split('/').last,
            filePath: pdfFile.path,
            sha256: sha256,
            pageCount: 0,
            status: const Value('indexing'),
            addedAt: DateTime.now(),
          ),
        );

    try {
      // 4. Extract text page by page
      final pageTexts = await _extractPageTexts(pdfFile);
      final pageCount = pageTexts.length;

      // 5. Chunk
      final chunks = chunker.chunkDocument(sourceId: sourceId, pageTexts: pageTexts);

      // 6. Batch insert chunks + update source
      await db.transaction(() async {
        await db.batch((batch) {
          for (final chunk in chunks) {
            batch.insert(
              db.chunks,
              ChunksCompanion.insert(
                id: chunk.id,
                sourceId: sourceId,
                page: chunk.page,
                ordinal: chunk.ordinal,
                tokenCount: chunk.tokenCount,
                content: chunk.text,
              ),
            );
          }
        });
      });

      // 7. Update source to indexed
      await (db.update(db.sources)..where((s) => s.id.equals(sourceId))).write(
        SourcesCompanion(
          pageCount: Value(pageCount),
          status: const Value('indexed'),
          indexedAt: Value(DateTime.now()),
        ),
      );

      return IngestionResult(sourceId: sourceId, pageCount: pageCount, chunkCount: chunks.length);
    } catch (e) {
      // Mark failed
      await (db.update(db.sources)..where((s) => s.id.equals(sourceId))).write(
        SourcesCompanion(status: const Value('failed'), errorMessage: Value(e.toString())),
      );
      return IngestionResult(sourceId: sourceId, pageCount: 0, chunkCount: 0, error: e.toString());
    }
  }

  Future<Map<int, String>> _extractPageTexts(File pdfFile) async {
    // TODO: Replace with actual pdfrx API when version is confirmed
    // For now, return mock data for testing
    final pageTexts = <int, String>{};
    pageTexts[1] = 'This is mock page 1 text for testing. Calvin cycle occurs in stroma.';
    pageTexts[2] = 'Mock page 2 text. Krebs cycle occurs in mitochondrial matrix.';
    pageTexts[3] = 'Mock page 3 text. Photosynthesis converts light energy to chemical energy.';
    return pageTexts;
  }

  String sha256Convert(List<int> bytes) {
    return sha256.convert(bytes).toString();
  }
}
