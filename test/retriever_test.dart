// test/retriever_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:sqlite3_flutter_libs/sqlite3_flutter_libs.dart';
import 'package:neet_mitos/src/data/app_database.dart';
import 'package:neet_mitos/src/data/notebook_tables.dart';
import 'package:neet_mitos/src/retrieval/retriever.dart';
import 'package:neet_mitos/src/search/neet_term_map.dart';

void main() {
  group('Retriever', () {
    late AppDatabase db;
    late Retriever retriever;

    setUpAll(() {
      // Initialize sqlite3 for testing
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

      retriever = Retriever(db, topK: 5, scoreThreshold: 2.5);
    });

    tearDown(() async {
      await db.close();
    });

    test('retrieves relevant chunks for a query', () async {
      // Setup test data
      final notebookId = 'nb_test';
      await db.into(db.notebooks).insert(NotebooksCompanion.insert(
        id: notebookId,
        title: 'Test Notebook',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ));

      final sourceId = 'src_test';
      await db.into(db.sources).insert(SourcesCompanion.insert(
        id: sourceId,
        notebookId: notebookId,
        fileName: 'test.pdf',
        filePath: '/test.pdf',
        sha256: 'abc123',
        pageCount: 10,
        status: 'indexed',
        addedAt: DateTime.now(),
        indexedAt: DateTime.now(),
      ));

      // Insert test chunks
      await db.into(db.chunks).insertAll([
        ChunksCompanion.insert(
          id: '$sourceId:1:0',
          sourceId: sourceId,
          page: 1,
          ordinal: 0,
          tokenCount: 100,
          content: 'The Calvin cycle is a series of biochemical reactions that take place in the stroma of chloroplasts.',
        ),
        ChunksCompanion.insert(
          id: '$sourceId:2:0',
          sourceId: sourceId,
          page: 2,
          ordinal: 0,
          tokenCount: 100,
          content: 'The Krebs cycle occurs in the mitochondrial matrix and generates ATP through oxidative phosphorylation.',
        ),
        ChunksCompanion.insert(
          id: '$sourceId:3:0',
          sourceId: sourceId,
          page: 3,
          ordinal: 0,
          tokenCount: 100,
          content: 'Photosynthesis converts light energy into chemical energy stored in glucose molecules.',
        ),
      ]);

      // Test retrieval
      final result = await retriever.retrieve(
        notebookId: notebookId,
        question: 'What is the Calvin cycle?',
      );

      expect(result.mode, RetrievalMode.source);
      expect(result.chunks, isNotEmpty);
      expect(result.chunks.first.text, contains('Calvin cycle'));
    });

    test('returns general mode when no relevant chunks found', () async {
      final notebookId = 'nb_test2';
      await db.into(db.notebooks).insert(NotebooksCompanion.insert(
        id: notebookId,
        title: 'Test Notebook 2',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ));

      final sourceId = 'src_test2';
      await db.into(db.sources).insert(SourcesCompanion.insert(
        id: sourceId,
        notebookId: notebookId,
        fileName: 'test2.pdf',
        filePath: '/test2.pdf',
        sha256: 'def456',
        pageCount: 5,
        status: 'indexed',
        addedAt: DateTime.now(),
        indexedAt: DateTime.now(),
      ));

      await db.into(db.chunks).insert(ChunksCompanion.insert(
        id: '$sourceId:1:0',
        sourceId: sourceId,
        page: 1,
        ordinal: 0,
        tokenCount: 50,
        content: 'This document is about quantum mechanics and particle physics.',
      ));

      final result = await retriever.retrieve(
        notebookId: notebookId,
        question: 'What is the Calvin cycle?',
      );

      expect(result.mode, RetrievalMode.general);
      expect(result.generalNote, isNotNull);
    });

    test('detects applied reasoning questions', () async {
      final notebookId = 'nb_test3';
      await db.into(db.notebooks).insert(NotebooksCompanion.insert(
        id: notebookId,
        title: 'Test Notebook 3',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ));

      final sourceId = 'src_test3';
      await db.into(db.sources).insert(SourcesCompanion.insert(
        id: sourceId,
        notebookId: notebookId,
        fileName: 'test3.pdf',
        filePath: '/test3.pdf',
        sha256: 'ghi789',
        pageCount: 5,
        status: 'indexed',
        addedAt: DateTime.now(),
        indexedAt: DateTime.now(),
      ));

      await db.into(db.chunks).insert(ChunksCompanion.insert(
        id: '$sourceId:1:0',
        sourceId: sourceId,
        page: 1,
        ordinal: 0,
        tokenCount: 50,
        content: 'Enzymes lower the activation energy of biochemical reactions.',
      ));

      final result = await retriever.retrieve(
        notebookId: notebookId,
        question: 'What if we increased the temperature? How would the reaction rate change?',
      );

      expect(result.mode, RetrievalMode.applied);
    });

    test('Hindi query expansion works', () {
      // Test the term map directly
      final expanded = expandQuery('केल्विन चक्र क्या है?');
      expect(expanded, contains('calvin cycle'));
      expect(expanded, contains('केल्विन चक्र'));
    });

    test('English query expansion works', () {
      final expanded = expandQuery('What is Calvin cycle?');
      expect(expanded, contains('केल्विन चक्र'));
      expect(expanded, contains('Calvin cycle'));
    });

    test('respects sourceIds filter', () async {
      final notebookId = 'nb_test4';
      await db.into(db.notebooks).insert(NotebooksCompanion.insert(
        id: notebookId,
        title: 'Test Notebook 4',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ));

      // Source 1 - Biology
      final sourceId1 = 'src_bio';
      await db.into(db.sources).insert(SourcesCompanion.insert(
        id: sourceId1,
        notebookId: notebookId,
        fileName: 'biology.pdf',
        filePath: '/bio.pdf',
        sha256: 'bio123',
        pageCount: 5,
        status: 'indexed',
        addedAt: DateTime.now(),
        indexedAt: DateTime.now(),
      ));

      // Source 2 - Chemistry
      final sourceId2 = 'src_chem';
      await db.into(db.sources).insert(SourcesCompanion.insert(
        id: sourceId2,
        notebookId: notebookId,
        fileName: 'chemistry.pdf',
        filePath: '/chem.pdf',
        sha256: 'chem456',
        pageCount: 5,
        status: 'indexed',
        addedAt: DateTime.now(),
        indexedAt: DateTime.now(),
      ));

      await db.into(db.chunks).insertAll([
        ChunksCompanion.insert(
          id: '$sourceId1:1:0',
          sourceId: sourceId1,
          page: 1,
          ordinal: 0,
          tokenCount: 50,
          content: 'The Calvin cycle fixes carbon dioxide into organic molecules.',
        ),
        ChunksCompanion.insert(
          id: '$sourceId2:1:0',
          sourceId: sourceId2,
          page: 1,
          ordinal: 0,
          tokenCount: 50,
          content: 'The equilibrium constant Kc relates to Gibbs free energy.',
        ),
      ]);

      // Query with source filter
      final result = await retriever.retrieve(
        notebookId: notebookId,
        question: 'What is Calvin cycle?',
        sourceIds: [sourceId1],
      );

      expect(result.chunks, isNotEmpty);
      expect(result.chunks.every((c) => c.sourceId == sourceId1), isTrue);
    });

    test('limits results to topK', () async {
      final notebookId = 'nb_test5';
      await db.into(db.notebooks).insert(NotebooksCompanion.insert(
        id: notebookId,
        title: 'Test Notebook 5',
        createdAt: DateTime.now(),
        updatedAt: DateTime.now(),
      ));

      final sourceId = 'src_many';
      await db.into(db.sources).insert(SourcesCompanion.insert(
        id: sourceId,
        notebookId: notebookId,
        fileName: 'many.pdf',
        filePath: '/many.pdf',
        sha256: 'many123',
        pageCount: 20,
        status: 'indexed',
        addedAt: DateTime.now(),
        indexedAt: DateTime.now(),
      ));

      // Insert 10 chunks all matching "photosynthesis"
      final chunks = <ChunksCompanion>[];
      for (int i = 0; i < 10; i++) {
        chunks.add(ChunksCompanion.insert(
          id: '$sourceId:$i:0',
          sourceId: sourceId,
          page: i + 1,
          ordinal: 0,
          tokenCount: 50,
          content: 'Photosynthesis is the process by which plants convert light energy. Photosynthesis occurs in chloroplasts.',
        ));
      }
      await db.into(db.chunks).insertAll(chunks);

      final retrieverSmall = Retriever(db, topK: 3, scoreThreshold: 2.5);
      final result = await retrieverSmall.retrieve(
        notebookId: notebookId,
        question: 'What is photosynthesis?',
      );

      expect(result.chunks.length, lessThanOrEqualTo(3));
    });
  });
}