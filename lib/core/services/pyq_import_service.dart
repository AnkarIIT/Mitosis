import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;

import '../database/question_repository.dart';
import 'question_importer.dart';

/// Outcome of a PYQ bank import.
class PyqImportResult {
  const PyqImportResult({
    required this.inserted,
    required this.skippedNoKey,
    required this.skippedDuplicates,
    required this.errors,
  });

  final int inserted;

  /// Rows dropped because `correctAnswer` was missing. Until official NTA
  /// keys are attached with `tools/enrich_with_keys.py`, that is the whole
  /// bank — importing them ungraded would poison the quiz engine.
  final int skippedNoKey;
  final int skippedDuplicates;
  final List<String> errors;
}

/// Imports the official PYQ bank (`assets/questions/pyq_official.json`) into
/// the local question store.
///
/// The bank's shape ({question, options: {"1": …}, correctAnswer}) differs
/// from the generic importer's, so rows are adapted here: options maps
/// become ordered lists, and rows without an answer key never reach the
/// importer at all.
class PyqImportService {
  PyqImportService(this._repository);

  final QuestionRepository _repository;

  static const String assetPath = 'assets/questions/pyq_official.json';

  Future<PyqImportResult> importFromAsset() async {
    final raw = await rootBundle.loadString(assetPath);
    return importFromJson(raw);
  }

  Future<PyqImportResult> importFromJson(String raw) async {
    final decoded = jsonDecode(raw);
    if (decoded is! Map<String, dynamic> || decoded['questions'] is! List) {
      throw const FormatException('PYQ bank: expected {"questions": [...]}');
    }

    final rows = <Map<String, dynamic>>[];
    var skippedNoKey = 0;
    for (final entry in decoded['questions'] as List) {
      if (entry is! Map) continue;
      final correct = entry['correctAnswer']?.toString().trim() ?? '';
      if (correct.isEmpty) {
        skippedNoKey++;
        continue;
      }
      final options = _optionsOf(entry['options']);
      if (options.length < 2) continue;
      rows.add({
        'questionText':
            (entry['question'] ?? entry['questionText'])?.toString().trim() ??
            '',
        'options': options,
        'correctAnswer': correct,
        'subject': entry['subject']?.toString(),
        'year': entry['year'],
        'type': 'mcq',
        'tags': ['PYQ', if (entry['year'] != null) '${entry['year']}'],
        'ncertReference': entry['source']?.toString(),
      });
    }

    final existingTexts = await _repository.getExistingQuestionTexts();
    final (built, result) = QuestionImporter(
      existingTexts: existingTexts,
    ).buildQuestions(rows);
    final inserted = await _repository.bulkInsertQuestions(built);

    return PyqImportResult(
      inserted: inserted,
      skippedNoKey: skippedNoKey,
      skippedDuplicates: result.skippedDuplicates,
      errors: result.errors,
    );
  }

  /// `{"1": "a", "2": "b"}` → `[a, b]` ordered by numeric key.
  static List<String> _optionsOf(dynamic raw) {
    if (raw is Map) {
      final entries = raw.entries.toList()
        ..sort((a, b) {
          final ai = int.tryParse(a.key.toString()) ?? 0;
          final bi = int.tryParse(b.key.toString()) ?? 0;
          return ai.compareTo(bi);
        });
      return entries
          .map((e) => e.value.toString().trim())
          .where((s) => s.isNotEmpty)
          .toList();
    }
    if (raw is List) {
      return raw
          .map((e) => e.toString().trim())
          .where((s) => s.isNotEmpty)
          .toList();
    }
    return const [];
  }
}
