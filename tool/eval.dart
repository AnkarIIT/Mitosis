// tool/eval.dart
// Run with: dart run tool/eval.dart
//
// Evaluates the RAG pipeline against golden set

import 'dart:io';
import 'dart:convert';
import 'package:drift/drift.dart';
import 'package:mitos/src/data/app_database.dart';
import 'package:mitos/src/data/notebook_tables.dart';
import 'package:mitos/src/retrieval/retriever.dart';
import 'package:mitos/src/ingestion/ingestion_service.dart';
import 'package:mitos/src/ingestion/chunker.dart';
import 'package:mitos/src/search/neet_term_map.dart';

class EvalCase {
  final String question;
  final String expectedMode;
  final List<String> expectedKeywords;
  final String sourceHint;

  EvalCase({
    required this.question,
    required this.expectedMode,
    required this.expectedKeywords,
    required this.sourceHint,
  });

  factory EvalCase.fromCsvLine(String line) {
    final parts = line.split('|');
    if (parts.length != 4) {
      throw FormatException('Invalid CSV line: $line');
    }
    return EvalCase(
      question: parts[0],
      expectedMode: parts[1],
      expectedKeywords: parts[2].split(', '),
      sourceHint: parts[3],
    );
  }
}

class EvalResult {
  final EvalCase testCase;
  final RetrievalMode actualMode;
  final List<RetrievedChunk> chunks;
  final bool modeCorrect;
  final bool keywordsFound;
  final double keywordCoverage;

  EvalResult({
    required this.testCase,
    required this.actualMode,
    required this.chunks,
    required this.modeCorrect,
    required this.keywordsFound,
    required this.keywordCoverage,
  });

  Map<String, dynamic> toJson() => {
    'question': testCase.question,
    'expected_mode': testCase.expectedMode,
    'actual_mode': actualMode.name,
    'mode_correct': modeCorrect,
    'keywords_found': keywordsFound,
    'keyword_coverage': keywordCoverage,
    'chunks_retrieved': chunks.length,
    'top_chunk_score': chunks.isNotEmpty ? chunks.first.score : null,
  };
}

Future<void> main() async {
  print('🔬 NEET Mitos - RAG Evaluation');
  print('===============================\n');

  // Load eval cases
  final csvFile = File('tool/eval_set.csv');
  if (!await csvFile.exists()) {
    print('❌ eval_set.csv not found');
    exit(1);
  }

  final lines = await csvFile.readAsLines();
  final cases = <EvalCase>[];
  for (final line in lines) {
    final trimmed = line.trim();
    if (trimmed.isEmpty || trimmed.startsWith('#')) continue;
    cases.add(EvalCase.fromCsvLine(trimmed));
  }
  print('📋 Loaded ${cases.length} eval cases\n');

  // Setup test database with mock NCERT content
  final db = AppDatabase.connect(NativeDatabase.memory());
  await _setupTestDatabase(db);

  final retriever = Retriever(db, topK: 6, scoreThreshold: 2.5);

  // Run evaluations
  final results = <EvalResult>[];
  int passed = 0;
  int modeCorrect = 0;
  int keywordPassed = 0;

  for (int i = 0; i < cases.length; i++) {
    final testCase = cases[i];
    print('${i + 1}/${cases.length}: ${testCase.question}');

    try {
      final result = await retriever.retrieve(
        notebookId: 'nb_eval',
        question: testCase.question,
      );

      // Check mode
      final expectedMode = RetrievalMode.values.byName(testCase.expectedMode);
      final modeCorrect = result.mode == expectedMode;

      // Check keywords in retrieved chunks
      final allChunkText = result.chunks
          .map((c) => c.text.toLowerCase())
          .join(' ');
      int keywordsMatched = 0;
      for (final kw in testCase.expectedKeywords) {
        if (allChunkText.contains(kw.toLowerCase())) {
          keywordsMatched++;
        }
      }
      final keywordCoverage = testCase.expectedKeywords.isEmpty
          ? 1.0
          : keywordsMatched / testCase.expectedKeywords.length;
      final keywordsFound =
          keywordCoverage >= 0.5; // At least 50% keywords found

      final evalResult = EvalResult(
        testCase: testCase,
        actualMode: result.mode,
        chunks: result.chunks,
        modeCorrect: modeCorrect,
        keywordsFound: keywordsFound,
        keywordCoverage: keywordCoverage,
      );
      results.add(evalResult);

      if (modeCorrect) modeCorrect++;
      if (keywordsFound) keywordPassed++;
      if (modeCorrect && keywordsFound) passed++;

      final status = modeCorrect && keywordsFound ? '✅' : '❌';
      print(
        '   $status Mode: ${result.mode.name} (expected: ${expectedMode.name}) | Keywords: ${keywordsMatched}/${testCase.expectedKeywords.length} (${(keywordCoverage * 100).toStringAsFixed(0)}%)',
      );
      if (result.chunks.isNotEmpty) {
        print(
          '   Top chunk (score: ${result.chunks.first.score.toStringAsFixed(2)}): ${result.chunks.first.text.substring(0, 80)}...',
        );
      }
    } catch (e) {
      print('   ❌ ERROR: $e');
      results.add(
        EvalResult(
          testCase: testCase,
          actualMode: RetrievalMode.general,
          chunks: [],
          modeCorrect: false,
          keywordsFound: false,
          keywordCoverage: 0.0,
        ),
      );
    }
    print('');
  }

  // Summary
  print('===============================');
  print('📊 EVALUATION SUMMARY');
  print('===============================');
  print('Total cases: ${cases.length}');
  print(
    'Mode accuracy: $modeCorrect/${cases.length} (${(modeCorrect / cases.length * 100).toStringAsFixed(1)}%)',
  );
  print(
    'Keyword recall: $keywordPassed/${cases.length} (${(keywordPassed / cases.length * 100).toStringAsFixed(1)}%)',
  );
  print(
    'Overall pass: $passed/${cases.length} (${(passed / cases.length * 100).toStringAsFixed(1)}%)',
  );
  print('');

  // Per-mode breakdown
  for (final mode in RetrievalMode.values) {
    final modeCases = results
        .where((r) => r.testCase.expectedMode == mode.name)
        .toList();
    if (modeCases.isEmpty) continue;
    final modePassed = modeCases
        .where((r) => r.modeCorrect && r.keywordsFound)
        .length;
    print(
      '${mode.name}: $modePassed/${modeCases.length} (${(modePassed / modeCases.length * 100).toStringAsFixed(1)}%)',
    );
  }

  // Save detailed results
  final outputFile = File(
    'tool/eval_results_${DateTime.now().millisecondsSinceEpoch}.json',
  );
  await outputFile.writeAsString(
    JsonEncoder.withIndent(
      '  ',
    ).convert(results.map((r) => r.toJson()).toList()),
  );
  print('\n💾 Detailed results saved to ${outputFile.path}');

  // Exit code based on pass rate
  final passRate = passed / cases.length;
  if (passRate >= 0.8) {
    print('\n🎉 EVAL PASSED (${(passRate * 100).toStringAsFixed(1)}% >= 80%)');
    exit(0);
  } else {
    print(
      '\n⚠️  EVAL BELOW THRESHOLD (${(passRate * 100).toStringAsFixed(1)}% < 80%)',
    );
    exit(1);
  }
}

Future<void> _setupTestDatabase(AppDatabase db) async {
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

  // Insert test notebook
  await db
      .into(db.notebooks)
      .insert(
        NotebooksCompanion.insert(
          id: 'nb_eval',
          title: 'NCERT Biology Test',
          createdAt: DateTime.now(),
          updatedAt: DateTime.now(),
        ),
      );

  // Insert test source
  await db
      .into(db.sources)
      .insert(
        SourcesCompanion.insert(
          id: 'src_ncert_bio',
          notebookId: 'nb_eval',
          fileName: 'ncert_bio_ch13_14.pdf',
          filePath: '/mock/ncert_bio_ch13_14.pdf',
          sha256: 'mock_sha256',
          pageCount: 20,
          status: 'indexed',
          addedAt: DateTime.now(),
          indexedAt: DateTime.now(),
        ),
      );

  // Insert mock NCERT content chunks
  final mockChunks = [
    // Calvin cycle
    'The Calvin cycle is a series of biochemical reactions that take place in the stroma of chloroplasts. It fixes carbon dioxide into organic molecules using ATP and NADPH produced in the light reactions. For every three turns of the Calvin cycle, one glyceraldehyde-3-phosphate molecule is produced. The cycle requires 3 ATP and 2 NADPH per CO2 fixed.',

    'The enzyme Rubisco catalyzes the first step of carbon fixation in the Calvin cycle. It can also bind oxygen, leading to photorespiration. Under high light and low CO2 conditions, photorespiration increases.',

    'The Krebs cycle, also known as the citric acid cycle, occurs in the mitochondrial matrix. It oxidizes acetyl-CoA to CO2, generating NADH, FADH2, and GTP. The cycle produces 3 NADH, 1 FADH2, and 1 GTP per acetyl-CoA.',

    'Glycolysis occurs in the cytoplasm and breaks down glucose into two pyruvate molecules. It produces a net gain of 2 ATP and 2 NADH per glucose molecule. Glycolysis does not require oxygen.',

    'The electron transport chain is located in the inner mitochondrial membrane. It uses electrons from NADH and FADH2 to pump protons into the intermembrane space, creating a proton gradient. This gradient drives ATP synthesis via ATP synthase.',

    'ATP synthase uses the proton gradient across the inner mitochondrial membrane to synthesize ATP from ADP and Pi. The flow of protons through the F0 subunit drives rotation of the F1 subunit, catalyzing ATP formation.',

    'Photosynthesis converts light energy into chemical energy stored in glucose. It occurs in two stages: light reactions (in thylakoids) and Calvin cycle (in stroma). Light reactions produce ATP and NADPH.',

    'NADP+ acts as the final electron acceptor in the light reactions of photosynthesis. It is reduced to NADPH, which carries electrons to the Calvin cycle for carbon fixation.',

    'Mitosis produces two genetically identical daughter cells from one parent cell. It occurs in somatic cells for growth and repair. Meiosis produces four genetically diverse gametes with half the chromosome number.',

    'The Hardy-Weinberg principle states that allele frequencies in a population remain constant from generation to generation in the absence of evolutionary forces. The equation is p² + 2pq + q² = 1.',
  ];

  // Insert chunks
  for (int i = 0; i < mockChunks.length; i++) {
    await db
        .into(db.chunks)
        .insert(
          ChunksCompanion.insert(
            id: 'src_ncert_bio:${(i ~/ 2) + 1}:${i % 2}',
            sourceId: 'src_ncert_bio',
            page: (i ~/ 2) + 1,
            ordinal: i % 2,
            tokenCount: mockChunks[i].split(' ').length,
            content: mockChunks[i],
          ),
        );
  }

  print('✅ Test database populated with ${mockChunks.length} mock chunks\n');
}
