// test/ingestion_service_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:sqlite3_flutter_libs/sqlite3_flutter_libs.dart';
import 'package:neet_mitos/src/data/app_database.dart';
import 'package:neet_mitos/src/data/notebook_tables.dart';
import 'package:neet_mitos/src/ingestion/ingestion_service.dart';
import 'package:neet_mitos/src/ingestion/chunker.dart';

void main() {
  group('IngestionService', () {
    late AppDatabase db;
    late IngestionService service;

    setUpAll(() {
      sqfliteFfiInit();
    });

    setUp(() async {
      // Create in-memory database
      final executor = NativeDatabase.memory();
      db = AppDatabase(executor);
      
      // Create tables
      await db.customStatement('''
        CREATE TABLE notebooks (
          id TEXT PRIMARY KEY,
          title TEXT NOT NULL,
          description TEXT,
          createdAt INTEGER NOT NULL,
          updatedAt INTEGER NOT NULL
        )
      ''');
      await db.customStatement('''
        CREATE TABLE sources (
          id TEXT PRIMARY KEY,
          notebookId TEXT NOT NULL REFERENCES notebooks(id),
          fileName TEXT NOT NULL,
          filePath TEXT NOT NULL,
          sha256 TEXT NOT NULL,
          pageCount INTEGER NOT NULL,
          status TEXT NOT NULL,
          errorMessage TEXT,
          addedAt INTEGER NOT NULL,
          indexedAt INTEGER
        )
      ''');
      await db.customStatement('''
        CREATE TABLE chunks (
          id TEXT PRIMARY KEY,
          sourceId TEXT NOT NULL REFERENCES sources(id),
          page INTEGER NOT NULL,
          ordinal INTEGER NOT NULL,
          tokenCount INTEGER NOT NULL,
          content TEXT NOT NULL
        )
      ''');
      await db.customStatement('''
        CREATE VIRTUAL TABLE chunks_fts USING fts5(
          content,
          content='chunks',
          content_rowid='rowid',
          tokenize='unicode61'
        )
      ''');
      await db.customStatement('''
        CREATE TRIGGER chunks_fts_insert AFTER INSERT ON chunks BEGIN
          INSERT INTO chunks_fts(rowid, content) VALUES (new.rowid, new.content);
        END
      ''');
      await db.customStatement('''
        CREATE TRIGGER chunks_fts_delete AFTER DELETE ON chunks BEGIN
          INSERT INTO chunks_fts(chunks_fts, rowid, content) VALUES ('delete', old.rowid, old.content);
        END
      ''');
      await db.customStatement('''
        CREATE TRIGGER chunks_fts_update AFTER UPDATE ON chunks BEGIN
          INSERT INTO chunks_fts(chunks_fts, rowid, content) VALUES ('delete', old.rowid, old.content);
          INSERT INTO chunks_fts(rowid, content) VALUES (new.rowid, new.content);
        END
      ''');

      service = IngestionService(db, chunker: Chunker(targetTokens: 100, overlapTokens: 20));
    });

    tearDown(() async {
      await db.close();
    });

    test('ingests PDF and creates source with chunks', () async {
      final notebookId = 'nb_test';
      await db.into(db.notebooks).insert(NotebooksCompanion.insert(
        id: notebookId,
        title: 'Test Notebook',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ));

      // Use mock PDF file - ingestion_service uses mock extraction
      final result = await service.ingestPdf(
        notebookId: notebookId,
        pdfFile: File('/mock/test.pdf'),
      );

      expect(result.success, isTrue);
      expect(result.pageCount, 3);
      expect(result.chunkCount, greaterThan(0));
      expect(result.sourceId, startsWith('src_'));

      // Verify source in database
      final source = await db.select(db.sources)..where((s) => s.id.equals(result.sourceId));
      final sourceData = await source.getSingle();
      expect(sourceData.notebookId, notebookId);
      expect(sourceData.status, 'indexed');
      expect(sourceData.pageCount, 3);

      // Verify chunks in database
      final chunks = await (db.select(db.chunks)..where((c) => c.sourceId.equals(result.sourceId))).get();
      expect(chunks.length, result.chunkCount);
      for (final chunk in chunks) {
        expect(chunk.content, isNotEmpty);
        expect(chunk.page, greaterThanOrEqualTo(1));
        expect(chunk.ordinal, greaterThanOrEqualTo(0));
      }

      // Verify FTS entries exist
      final ftsCount = await db.customSelect('SELECT COUNT(*) as count FROM chunks_fts').get();
      expect(ftsCount.first.read<int>('count'), greaterThan(0));
    });

    test('detects duplicate PDF by SHA256', () async {
      final notebookId = 'nb_test2';
      await db.into(db.notebooks).insert(NotebooksCompanion.insert(
        id: notebookId,
        title: 'Test Notebook 2',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ));

      final pdfFile = File('/mock/duplicate.pdf');

      // First ingestion
      final result1 = await service.ingestPdf(
        notebookId: notebookId,
        pdfFile: pdfFile,
      );
      expect(result1.success, isTrue);

      // Second ingestion with same file
      final result2 = await service.ingestPdf(
        notebookId: notebookId,
        pdfFile: pdfFile,
      );

      expect(result2.success, isFalse);
      expect(result2.error, contains('Duplicate'));
      expect(result2.sourceId, result1.sourceId);

      // Only one source should exist
      final sources = await db.select(db.sources).get();
      expect(sources.length, 1);
    });

    test('handles different notebooks with same PDF', () async {
      final pdfFile = File('/mock/shared.pdf');

      // Ingest in notebook 1
      await db.into(db.notebooks).insert(NotebooksCompanion.insert(
        id: 'nb_1',
        title: 'Notebook 1',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ));
      final result1 = await service.ingestPdf(
        notebookId: 'nb_1',
        pdfFile: pdfFile,
      );
      expect(result1.success, isTrue);

      // Ingest same PDF in notebook 2 - should succeed (different notebook)
      await db.into(db.notebooks).insert(NotebooksCompanion.insert(
        id: 'nb_2',
        title: 'Notebook 2',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ));
      final result2 = await service.ingestPdf(
        notebookId: 'nb_2',
        pdfFile: pdfFile,
      );
      expect(result2.success, isTrue);
      expect(result2.sourceId, isNot(equals(result1.sourceId)));

      // Two sources should exist
      final sources = await db.select(db.sources).get();
      expect(sources.length, 2);
    });

    test('marks source as failed on error', () async {
      final notebookId = 'nb_test3';
      await db.into(db.notebooks).insert(NotebooksCompanion.insert(
        id: notebookId,
        title: 'Test Notebook 3',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ));

      // Create a file that will cause an error (non-existent)
      final pdfFile = File('/mock/nonexistent.pdf');

      final result = await service.ingestPdf(
        notebookId: notebookId,
        pdfFile: pdfFile,
      );

      expect(result.success, isFalse);
      expect(result.error, isNotNull);

      // Source should be marked as failed
      final source = await db.select(db.sources)..where((s) => s.id.equals(result.sourceId));
      final sourceData = await source.getSingle();
      expect(sourceData.status, 'failed');
      expect(sourceData.errorMessage, isNotNull);
    });

    test('chunk IDs are deterministic and follow format', () async {
      final notebookId = 'nb_test4';
      await db.into(db.notebooks).insert(NotebooksCompanion.insert(
        id: notebookId,
        title: 'Test Notebook 4',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ));

      final pdfFile = File('/mock/deterministic.pdf');

      final result = await service.ingestPdf(
        notebookId: notebookId,
        pdfFile: pdfFile,
      );

      expect(result.success, isTrue);

      final chunks = await (db.select(db.chunks)..where((c) => c.sourceId.equals(result.sourceId))).get();
      
      for (final chunk in chunks) {
        // Format: {sourceId}:{page}:{ordinal}
        final parts = chunk.id.split(':');
        expect(parts.length, 3);
        expect(parts[0], result.sourceId);
        expect(int.tryParse(parts[1]), isNotNull);
        expect(int.tryParse(parts[2]), isNotNull);
      }
    });
  });
}