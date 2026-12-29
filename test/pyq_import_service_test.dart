import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neet_mitos/core/database/drift_database.dart';
import 'package:neet_mitos/core/database/question_repository.dart';
import 'package:neet_mitos/core/services/pyq_import_service.dart';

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
}

Future<List<dynamic>> serviceImportAll(AppDatabase db) {
  return QuestionRepository(db).getAllQuestionsFromDb();
}
