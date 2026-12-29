import 'dart:convert';
import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neet_mitos/core/database/drift_database.dart';
import 'package:neet_mitos/core/database/question_repository.dart';
import 'package:neet_mitos/core/services/pyq_import_service.dart';
import 'package:neet_mitos/core/utils/answer_normalizer.dart';

const _bank = '''
{
  "questions": [
    {
      "year": 2015, "subject": "Physics", "qnum": 1,
      "question": "What is 2 + 2?",
      "options": {"1": "3", "2": "4", "3": "5", "4": "6"},
      "correctAnswer": "4",
      "source": "NEET_PYQ/NEET_2015.pdf"
    },
    {
      "year": 2015, "subject": "Physics", "qnum": 2,
      "question": "What is 3 + 3?",
      "options": {"1": "5", "2": "6", "3": "7", "4": "8"},
      "correctAnswer": null,
      "source": "NEET_PYQ/NEET_2015.pdf"
    },
    {
      "year": 2016, "subject": "Chemistry", "qnum": 1,
      "question": "What is 2 + 2?",
      "options": {"1": "3", "2": "4", "3": "5", "4": "6"},
      "correctAnswer": "4",
      "source": "NEET_PYQ/NEET_2016.pdf"
    }
  ]
}
''';

void main() {
  late AppDatabase db;
  late PyqImportService service;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    service = PyqImportService(QuestionRepository(db));
  });

  tearDown(() async => db.close());

  test('imports only keyed questions, skips unkeyed and duplicates', () async {
    final result = await service.importFromJson(_bank);

    expect(result.inserted, 1);
    expect(result.skippedNoKey, 1);
    expect(result.skippedDuplicates, 1);

    final questions = await serviceImportAll(db);
    expect(questions, hasLength(1));
    expect(questions.single.correctAnswer, '4');
    expect(questions.single.options, ['3', '4', '5', '6']);
    expect(questions.single.year, 2015);
    expect(questions.single.tags, contains('PYQ'));
  });

  test('a bank with no answer keys imports nothing', () async {
    // Null correctAnswer rows must import nothing: the service never poisons
    // the gradable bank with unkeyed questions. The shipped pyq_official.json
    // is partially keyed (2021/2022); its remaining null rows rely on this
    // same skip.
    const unkeyed = '''
{
  "questions": [
    {"year": 2015, "subject": "Physics", "qnum": 1,
     "question": "What is 2 + 2?",
     "options": {"1": "3", "2": "4", "3": "5", "4": "6"},
     "correctAnswer": null, "source": "NEET_PYQ/NEET_2015.pdf"},
    {"year": 2015, "subject": "Physics", "qnum": 2,
     "question": "What is 3 + 3?",
     "options": {"1": "5", "2": "6", "3": "7", "4": "8"},
     "correctAnswer": null, "source": "NEET_PYQ/NEET_2015.pdf"}
  ]
}
''';
    expect(jsonDecode(unkeyed), isA<Map<String, dynamic>>());
    final result = await service.importFromJson(unkeyed);
    expect(result.inserted, 0);
    expect(result.skippedNoKey, 2);
  });

  test('re-import is a no-op (dedup against existing bank)', () async {
    await service.importFromJson(_bank);
    final second = await service.importFromJson(_bank);
    expect(second.inserted, 0);
  });

  test('malformed bank throws FormatException', () async {
    expect(() => service.importFromJson('{"nope": []}'), throwsFormatException);
  });

  test('ships a real bank whose keyed questions grade end-to-end', () async {
    // Loads the actual assets/questions/pyq_official.json (not a fixture):
    // locks the keyed subset and proves every keyed answer resolves to an
    // option and grades correctly through AnswerNormalizer.
    final raw =
        await File('assets/questions/pyq_official.json').readAsString();
    final result = await service.importFromJson(raw);

    expect(result.errors, isEmpty);
    // Every row is accounted for: keyed rows import, null-key rows skip, and
    // one keyed pair collides (see below).
    expect(
      result.inserted + result.skippedNoKey + result.skippedDuplicates,
      817,
    );
    // Today's keyed state: 2021 (177) + 2022 (78) = 255 keyed rows from
    // official NTA keys; 2015-2018 (562) stay review-only until official
    // CBSE-era keys exist. Of those 255, 2021 Botany q136 and q143 share the
    // generic stem "Which of the following statements is incorrect ?" but are
    // genuinely different questions (photosynthesis vs respiration); the
    // importer's text-only dedup drops one, so 254 import and 1 is skipped.
    // Known limitation — a text+options dedup key would recover it.
    expect(result.inserted, 254);
    expect(result.skippedNoKey, 562);
    expect(result.skippedDuplicates, 1);

    final questions = await serviceImportAll(db);
    expect(questions, hasLength(result.inserted));
    for (final q in questions) {
      final correctIdx = AnswerNormalizer.optionIndex(q.correctAnswer, q);
      expect(correctIdx, isNotNull,
          reason: 'keyed answer must resolve to an option (q: ${q.id})');
      // Selecting the keyed option is correct ...
      expect(AnswerNormalizer.isCorrect(q.options[correctIdx!], q), isTrue);
      // ... and a genuinely different option is not (guards against a
      // trivially-always-correct grader). Skipped for degenerate rows whose
      // options are all identical text.
      for (var i = 0; i < q.options.length; i++) {
        final differs = q.options[i].trim().toLowerCase() !=
            q.correctAnswer.trim().toLowerCase();
        if (i != correctIdx && differs) {
          expect(AnswerNormalizer.isCorrect(q.options[i], q), isFalse,
              reason: 'wrong option must not grade correct (q: ${q.id})');
          break;
        }
      }
    }
  });
}

Future<List<dynamic>> serviceImportAll(AppDatabase db) {
  return QuestionRepository(db).getAllQuestionsFromDb();
}
