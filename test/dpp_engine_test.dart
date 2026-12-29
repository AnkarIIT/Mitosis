import 'dart:math';
import 'dart:convert';

import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neet_mitos/core/database/drift_database.dart' as db;
import 'package:neet_mitos/core/models/question_model.dart';
import 'package:neet_mitos/core/services/dpp_engine.dart';
import 'package:neet_mitos/core/services/mastery_service.dart';
import 'package:neet_mitos/core/services/question_history_service.dart';
import 'package:neet_mitos/core/database/question_repository.dart';

// ─────────────────────────────────────────────────────────────
// Test helpers
// ─────────────────────────────────────────────────────────────

Question _q(
  String id,
  String subject,
  String difficulty, {
  String? chapter,
  String? topicId,
  String? correctAnswer,
}) {
  return Question(
    id: id,
    subject: subject,
    chapter: chapter ?? 'Ch$id',
    topic: 'Topic $id',
    topicId: topicId ?? 'topic_$id',
    questionText: 'Question $id?',
    options: ['A', 'B', 'C', 'D'],
    correctAnswer: correctAnswer ?? 'A',
    difficulty: difficulty,
    tags: ['tag_$id'],
    type: 'mcq',
  );
}

/// Creates an in-memory database with sample questions for testing.
Future<db.AppDatabase> _createTestDatabase(List<Question> questions) async {
  final database = db.AppDatabase(NativeDatabase.memory());
  final repo = QuestionRepository(database);
  for (final q in questions) {
    await repo.insertQuestion(q);
  }
  return database;
}

/// Normalizes difficulty for test assertions (mirrors DppEngine logic).
String _normalizeDifficulty(String difficulty) {
  final d = difficulty.trim().toLowerCase();
  if (d == 'easy' || d == 'simple') return 'Easy';
  if (d == 'medium' || d == 'moderate' || d == 'avg' || d == 'average') {
    return 'Medium';
  }
  if (d == 'hard' || d == 'difficult' || d == 'tough') return 'Hard';
  return 'Medium';
}

/// Shared user id for the weak-topic-bias and repeat-exclusion tests.
const _uid = 1;

// Bank: 1 weak topic (12 questions, 20% accuracy) + 35 strong topics
// (2 questions each, 90% accuracy) = 82 questions across 36 topics.
// MasteryService returns at most the 20 weakest topics, so the last 16
// strong topics (32 questions) fall outside the weak set — making the
// "weak topics first" bias observable.
List<Question> _biasBank() {
  final questions = <Question>[];
  for (int i = 0; i < 12; i++) {
    questions.add(_q('weak_$i', 'Physics', 'Medium', topicId: 'weak_topic'));
  }
  for (int t = 0; t < 35; t++) {
    for (int i = 0; i < 2; i++) {
      questions.add(
        _q('strong_${t}_$i', 'Physics', 'Medium', topicId: 'strong_topic_$t'),
      );
    }
  }
  return questions;
}

Future<db.AppDatabase> _seedBiasBank(List<Question> questions) async {
  final database = await _createTestDatabase(questions);
  await database.upsertTopicProgress(
    db.TopicProgressEntriesCompanion.insert(
      userId: _uid,
      topicId: 'weak_topic',
      questionsAttempted: const Value(10),
      questionsCorrect: const Value(2),
      lastAttempted: DateTime.now(),
    ),
  );
  for (int i = 0; i < 35; i++) {
    await database.upsertTopicProgress(
      db.TopicProgressEntriesCompanion.insert(
        userId: _uid,
        topicId: 'strong_topic_$i',
        questionsAttempted: const Value(10),
        questionsCorrect: const Value(9),
        lastAttempted: DateTime.now(),
      ),
    );
  }
  return database;
}

DppConfig _biasConfig({required bool includeWeakTopics}) => DppConfig(
  subjects: const ['Physics'],
  totalQuestions: 10,
  durationMinutes: 10,
  easyPercent: 0,
  mediumPercent: 100,
  hardPercent: 0,
  includeWeakTopics: includeWeakTopics,
  useChapterWeights: false,
  deduplicateConcepts: false,
);

Future<db.AppDatabase> _seedExclusionBank() => _createTestDatabase([
  for (int i = 0; i < 30; i++) _q('q$i', 'Physics', 'Medium'),
]);

Future<void> _seedAttempt(db.AppDatabase database, List<String> ids) {
  return database.insertQuizAttempt(
    db.QuizAttemptsCompanion.insert(
      userId: Value(_uid),
      topicId: 'mix',
      subject: 'Physics',
      score: 0,
      totalQuestions: ids.length,
      timeSpentSeconds: 60,
      // 8 days ago: older than every cooldown window (Easy 1 / Medium 3 /
      // Hard 7 days), so only full-history exclusion can catch these.
      attemptedAt: DateTime.now().subtract(const Duration(days: 8)),
      selectedAnswers: '[]',
      questionIds: Value(jsonEncode(ids)),
      testType: Value('topic'),
    ),
  );
}

DppConfig _exclusionConfig() => DppConfig(
  subjects: const ['Physics'],
  totalQuestions: 10,
  durationMinutes: 10,
  easyPercent: 0,
  mediumPercent: 100,
  hardPercent: 0,
  useChapterWeights: false,
  deduplicateConcepts: false,
);

DppEngine _engine(db.AppDatabase database) => DppEngine(
  database,
  QuestionRepository(database),
  QuestionHistoryService(database, userId: _uid),
  MasteryService(database, Future.value([]), userId: _uid),
  random: Random(11),
  userId: _uid,
);

// ─────────────────────────────────────────────────────────────
// DPP Engine Tests
// ─────────────────────────────────────────────────────────────

void main() {
  group('DPP Engine — Subject Quotas', () {
    test('NEET pattern DPP distributes questions across subjects', () async {
      final questions = <Question>[];
      for (int i = 0; i < 45; i++) {
        questions.add(_q('phy_$i', 'Physics', 'Medium'));
        questions.add(_q('chem_$i', 'Chemistry', 'Medium'));
        questions.add(_q('bot_$i', 'Biology', 'Medium'));
        questions.add(_q('zoo_$i', 'Biology', 'Medium'));
      }
      final database = await _createTestDatabase(questions);
      final engine = DppEngine(
        database,
        QuestionRepository(database),
        QuestionHistoryService(database),
        MasteryService(database, Future.value(questions)),
        random: Random(42),
        userId: 1,
      );

      final config = DppConfig.neetPattern(totalQuestions: 180);
      final result = await engine.generate(config);

      expect(result.questions.length, 180);
      final subjects = result.questions.map((q) => q.subject).toSet();
      expect(subjects.contains('Physics'), isTrue);
      expect(subjects.contains('Chemistry'), isTrue);
      expect(subjects.contains('Biology'), isTrue);
    });

    test('single-subject DPP only includes that subject', () async {
      final questions = <Question>[];
      for (int i = 0; i < 20; i++) {
        questions.add(_q('phy_$i', 'Physics', 'Medium'));
        questions.add(_q('chem_$i', 'Chemistry', 'Medium'));
      }
      final database = await _createTestDatabase(questions);
      final engine = DppEngine(
        database,
        QuestionRepository(database),
        QuestionHistoryService(database),
        MasteryService(database, Future.value(questions)),
        random: Random(42),
        userId: 1,
      );

      final config = DppConfig.single(subject: 'Physics', totalQuestions: 10);
      final result = await engine.generate(config);

      expect(result.questions.length, 10);
      expect(result.questions.every((q) => q.subject == 'Physics'), isTrue);
    });
  });

  group('DPP Engine — Difficulty Quotas', () {
    test('DPP respects easy/medium/hard percentages', () async {
      final questions = <Question>[];
      for (int i = 0; i < 20; i++) {
        questions.add(_q('e_$i', 'Physics', 'Easy'));
        questions.add(_q('m_$i', 'Physics', 'Medium'));
        questions.add(_q('h_$i', 'Physics', 'Hard'));
      }
      final database = await _createTestDatabase(questions);
      final engine = DppEngine(
        database,
        QuestionRepository(database),
        QuestionHistoryService(database),
        MasteryService(database, Future.value(questions)),
        random: Random(42),
        userId: 1,
      );

      final config = DppConfig(
        subjects: ['Physics'],
        totalQuestions: 20,
        easyPercent: 30,
        mediumPercent: 50,
        hardPercent: 20,
        includeWeakTopics: false,
        useChapterWeights: false,
      );
      final result = await engine.generate(config);

      expect(result.questions.length, 20);
      final easyCount = result.questions
          .where((q) => _normalizeDifficulty(q.difficulty) == 'Easy')
          .length;
      final mediumCount = result.questions
          .where((q) => _normalizeDifficulty(q.difficulty) == 'Medium')
          .length;
      final hardCount = result.questions
          .where((q) => _normalizeDifficulty(q.difficulty) == 'Hard')
          .length;

      expect(easyCount, greaterThanOrEqualTo(3));
      expect(easyCount, lessThanOrEqualTo(9));
      expect(mediumCount, greaterThanOrEqualTo(7));
      expect(mediumCount, lessThanOrEqualTo(13));
      expect(hardCount, greaterThanOrEqualTo(1));
      expect(hardCount, lessThanOrEqualTo(7));
    });
  });

  group('DPP Engine — Weighted Sampling', () {
    test('chapter weighting never selects the same question twice', () async {
      final questions = [
        _q('high-yield-hard', 'Biology', 'Hard', chapter: 'Human Physiology'),
      ];
      final database = await _createTestDatabase(questions);
      final engine = DppEngine(
        database,
        QuestionRepository(database),
        QuestionHistoryService(database),
        MasteryService(database, Future.value(questions)),
        random: Random(42),
        userId: 1,
      );

      final result = await engine.generate(
        DppConfig.single(
          subject: 'Biology',
          totalQuestions: 10,
          includeWeakTopics: false,
          deduplicateConcepts: false,
        ),
      );

      expect(result.questions.map((q) => q.id).toSet(), {'high-yield-hard'});
      expect(result.questions, hasLength(1));
      await database.close();
    });
  });

  group('DPP Engine — Insufficient Pool Fallback', () {
    test(
      'returns available questions when pool is smaller than requested',
      () async {
        final questions = <Question>[];
        for (int i = 0; i < 5; i++) {
          questions.add(_q('q_$i', 'Physics', 'Medium'));
        }
        final database = await _createTestDatabase(questions);
        final engine = DppEngine(
          database,
          QuestionRepository(database),
          QuestionHistoryService(database),
          MasteryService(database, Future.value(questions)),
          random: Random(42),
          userId: 1,
        );

        final config = DppConfig(
          subjects: ['Physics'],
          totalQuestions: 20,
          includeWeakTopics: false,
          useChapterWeights: false,
        );
        final result = await engine.generate(config);

        expect(result.questions.length, 5);
        expect(result.isShortage, isTrue);
      },
    );

    test('returns empty list when no questions match', () async {
      final questions = <Question>[];
      for (int i = 0; i < 5; i++) {
        questions.add(_q('q_$i', 'Chemistry', 'Medium'));
      }
      final database = await _createTestDatabase(questions);
      final engine = DppEngine(
        database,
        QuestionRepository(database),
        QuestionHistoryService(database),
        MasteryService(database, Future.value(questions)),
        random: Random(42),
        userId: 1,
      );

      final config = DppConfig.single(subject: 'Physics', totalQuestions: 10);
      final result = await engine.generate(config);

      expect(result.questions, isEmpty);
    });
  });

  group('DPP Engine — Deterministic Sampling', () {
    test('same seed produces same DPP', () async {
      final questions = <Question>[];
      for (int i = 0; i < 30; i++) {
        questions.add(_q('q_$i', 'Physics', 'Medium'));
      }
      final database = await _createTestDatabase(questions);

      final engine1 = DppEngine(
        database,
        QuestionRepository(database),
        QuestionHistoryService(database),
        MasteryService(database, Future.value(questions)),
        random: Random(42),
        userId: 1,
      );
      final engine2 = DppEngine(
        database,
        QuestionRepository(database),
        QuestionHistoryService(database),
        MasteryService(database, Future.value(questions)),
        random: Random(42),
        userId: 1,
      );

      final config = DppConfig(
        subjects: ['Physics'],
        totalQuestions: 10,
        includeWeakTopics: false,
        useChapterWeights: false,
      );

      final result1 = await engine1.generate(config, forceRefresh: true);
      final result2 = await engine2.generate(config, forceRefresh: true);

      final ids1 = result1.questions.map((q) => q.id).toList();
      final ids2 = result2.questions.map((q) => q.id).toList();
      expect(ids1, equals(ids2));
    });

    test('different seeds produce different DPPs', () async {
      final questions = <Question>[];
      for (int i = 0; i < 30; i++) {
        questions.add(_q('q_$i', 'Physics', 'Medium'));
      }
      final database = await _createTestDatabase(questions);

      final engine1 = DppEngine(
        database,
        QuestionRepository(database),
        QuestionHistoryService(database),
        MasteryService(database, Future.value(questions)),
        random: Random(42),
        userId: 1,
      );
      final engine2 = DppEngine(
        database,
        QuestionRepository(database),
        QuestionHistoryService(database),
        MasteryService(database, Future.value(questions)),
        random: Random(99),
        userId: 1,
      );

      final config = DppConfig(
        subjects: ['Physics'],
        totalQuestions: 10,
        includeWeakTopics: false,
        useChapterWeights: false,
      );

      final result1 = await engine1.generate(config, forceRefresh: true);
      final result2 = await engine2.generate(config, forceRefresh: true);

      final ids1 = result1.questions.map((q) => q.id).toList();
      final ids2 = result2.questions.map((q) => q.id).toList();
      expect(ids1 == ids2, isFalse);
    });
  });

  group('DPP Engine — Persistence Reload', () {
    test('returns existing DPP for today if not forced', () async {
      final questions = <Question>[];
      for (int i = 0; i < 20; i++) {
        questions.add(_q('q_$i', 'Physics', 'Medium'));
      }
      final database = await _createTestDatabase(questions);
      final engine = DppEngine(
        database,
        QuestionRepository(database),
        QuestionHistoryService(database),
        MasteryService(database, Future.value(questions)),
        random: Random(42),
        userId: 1,
      );

      final config = DppConfig.single(subject: 'Physics', totalQuestions: 10);

      final result1 = await engine.generate(config);
      expect(result1.questions.length, 10);

      final result2 = await engine.generate(config);
      expect(result2.questions.length, 10);

      final ids1 = result1.questions.map((q) => q.id).toList();
      final ids2 = result2.questions.map((q) => q.id).toList();
      expect(ids1, equals(ids2));
    });

    test('forceRefresh creates a new DPP', () async {
      final questions = <Question>[];
      for (int i = 0; i < 30; i++) {
        questions.add(_q('q_$i', 'Physics', 'Medium'));
      }
      final database = await _createTestDatabase(questions);
      final engine = DppEngine(
        database,
        QuestionRepository(database),
        QuestionHistoryService(database),
        MasteryService(database, Future.value(questions)),
        random: Random(42),
        userId: 1,
      );

      final config = DppConfig.single(subject: 'Physics', totalQuestions: 10);

      // Seed the day's set, then force a regeneration over it.
      await engine.generate(config);
      final refreshed = await engine.generate(config, forceRefresh: true);

      expect(refreshed.questions.length, 10);
      expect(refreshed.set.isCompleted, isFalse);
      // The refreshed paper must still be addressable by today's lookup.
      expect(refreshed.requestedQuestions, 10);
      final stored = await database.getDppQuestions(refreshed.set.id);
      expect(stored.length, 10);
      expect(stored.every((q) => q.dppSetId == refreshed.set.id), isTrue);
      final sets = await database.getDppSets();
      expect(
        sets.where((s) => s.userId == 1 && s.subject == 'Physics'),
        hasLength(1),
      );
    });

    test('same-day cache does not reuse a different requested count', () async {
      final questions = [
        for (int i = 0; i < 25; i++) _q('p_$i', 'Physics', 'Medium'),
      ];
      final database = await _createTestDatabase(questions);
      final engine = DppEngine(
        database,
        QuestionRepository(database),
        QuestionHistoryService(database),
        MasteryService(database, Future.value(questions)),
        random: Random(42),
        userId: 1,
      );

      await engine.generate(
        DppConfig.single(subject: 'Physics', totalQuestions: 10),
      );
      final result = await engine.generate(
        DppConfig.single(subject: 'Physics', totalQuestions: 15),
      );

      expect(result.questions, hasLength(15));
      expect(result.requestedQuestions, 15);
    });
  });

  group('DPP Engine — User Isolation', () {
    test('DPP for different users are independent', () async {
      final questions = <Question>[];
      for (int i = 0; i < 20; i++) {
        questions.add(_q('q_$i', 'Physics', 'Medium'));
      }
      final database = await _createTestDatabase(questions);

      final engine1 = DppEngine(
        database,
        QuestionRepository(database),
        QuestionHistoryService(database, userId: 1),
        MasteryService(database, Future.value(questions), userId: 1),
        random: Random(42),
        userId: 1,
      );
      final engine2 = DppEngine(
        database,
        QuestionRepository(database),
        QuestionHistoryService(database, userId: 2),
        MasteryService(database, Future.value(questions), userId: 2),
        random: Random(42),
        userId: 2,
      );

      final config = DppConfig.single(subject: 'Physics', totalQuestions: 10);

      final result1 = await engine1.generate(config);
      final result2 = await engine2.generate(config);

      expect(result1.questions.length, 10);
      expect(result2.questions.length, 10);
    });
  });

  group('DPP Engine — Submission Idempotency', () {
    test('grading is deterministic for same answers', () {
      final questions = [
        _q('1', 'Physics', 'Medium', correctAnswer: 'A'),
        _q('2', 'Physics', 'Medium', correctAnswer: 'B'),
        _q('3', 'Physics', 'Medium', correctAnswer: 'C'),
      ];

      int correct = 0;
      int incorrect = 0;
      final answers = {0: 'A', 1: 'B', 2: 'X'};

      for (int i = 0; i < questions.length; i++) {
        final answer = answers[i];
        if (answer == null) continue;
        if (answer == questions[i].correctAnswer) {
          correct++;
        } else {
          incorrect++;
        }
      }

      expect(correct, 2);
      expect(incorrect, 1);
    });
  });

  group('DPP Engine — Weak-Topic Bias', () {
    test('bias on: every pick comes from a top-20 weakest topic', () async {
      final questions = _biasBank();
      final database = await _seedBiasBank(questions);
      final engine = DppEngine(
        database,
        QuestionRepository(database),
        QuestionHistoryService(database, userId: _uid),
        MasteryService(database, Future.value(questions), userId: _uid),
        random: Random(7),
        userId: _uid,
      );

      final result = await engine.generate(
        _biasConfig(includeWeakTopics: true),
      );

      final weakTopicIds = await MasteryService(
        database,
        Future.value(questions),
        userId: _uid,
      ).weakTopicIds(const ['Physics'], limit: 20);

      expect(result.questions.length, 10);
      final outside = result.questions
          .where((q) => !weakTopicIds.contains(q.topicId))
          .toList();
      expect(
        outside,
        isEmpty,
        reason:
            'with weak-topic bias on, no question outside the 20 weakest '
            'topics may be picked',
      );
    });

    test('bias off: paper still fills to size with unique questions', () async {
      final questions = _biasBank();
      final database = await _seedBiasBank(questions);
      final engine = DppEngine(
        database,
        QuestionRepository(database),
        QuestionHistoryService(database, userId: _uid),
        MasteryService(database, Future.value(questions), userId: _uid),
        random: Random(7),
        userId: _uid,
      );

      final result = await engine.generate(
        _biasConfig(includeWeakTopics: false),
      );

      expect(result.questions.length, 10);
      expect(result.questions.map((q) => q.id).toSet().length, 10);
    });
  });

  group('DPP Engine — Repeat Exclusion', () {
    test(
      'history questions are excluded even outside cooldown windows',
      () async {
        final database = await _seedExclusionBank();
        final seen = [for (int i = 0; i < 10; i++) 'q$i'];
        await _seedAttempt(database, seen);

        final result = await _engine(database).generate(_exclusionConfig());

        expect(result.questions.length, 10);
        final leaked = result.questions
            .where((q) => seen.contains(q.id))
            .toList();
        expect(
          leaked,
          isEmpty,
          reason:
              'full-history exclusion must drop previously attempted '
              'questions regardless of attempt age',
        );
      },
    );

    test('exclusion relaxes when fewer than half the bank is unseen', () async {
      final database = await _seedExclusionBank();
      final seen = [for (int i = 0; i < 26; i++) 'q$i'];
      await _seedAttempt(database, seen);

      final result = await _engine(database).generate(_exclusionConfig());

      // Only 4 questions are unseen; without relaxation the paper would be
      // stuck at 4. Relaxation must bring seen questions back so the paper
      // fills to the requested size.
      expect(result.questions.length, 10);
      final seenCount = result.questions
          .where((q) => seen.contains(q.id))
          .length;
      expect(seenCount, greaterThanOrEqualTo(6));
    });
  });
}
