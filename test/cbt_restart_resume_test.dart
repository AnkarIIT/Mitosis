import 'package:flutter_test/flutter_test.dart';
import 'package:neet_mitos/core/models/question_model.dart';
import 'package:neet_mitos/core/services/exam_checkpoint_service.dart';
import 'package:neet_mitos/core/services/exam_engine_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Simulates the real "app killed mid-CBT" flow at the persistence boundary:
/// a checkpoint is written by one ExamCheckpointService instance, then a
/// brand-new instance (fresh app process) reads it back and grading resumes
/// from the restored snapshots — even if the question pool changed meanwhile.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Question q(String id, String subject, String answer) => Question(
    id: id,
    subject: subject,
    chapter: 'Ch$id',
    topic: 'Topic $id',
    topicId: 'topic_$id',
    questionText: 'Question $id?',
    options: const ['A', 'B', 'C', 'D'],
    correctAnswer: answer,
    difficulty: 'Medium',
    tags: const ['test'],
    type: 'mcq',
  );

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  test(
    'checkpoint written before "kill" resumes identically in a fresh service',
    () async {
      final pool = [
        q('1', 'Physics', 'A'),
        q('2', 'Physics', 'B'),
        q('3', 'Chemistry', 'C'),
        q('4', 'Chemistry', 'D'),
      ];
      final config = ExamConfig.practice(questionCount: 4, durationMinutes: 10);
      final allocated = ExamEngineService.allocateQuestions(
        pool,
        config,
        seed: 7,
      );

      final startedAt = DateTime.now();
      final checkpoint = ExamCheckpoint(
        attemptId: 'restart-test',
        configJson: config.toJson(),
        sectionQuestionIds: [
          for (final s in allocated) [for (final question in s) question.id],
        ],
        sectionQuestions: allocated,
        answersByIndex: const {0: 'A', 1: 'X', 2: 'C'},
        flagged: const [1],
        visited: const [0, 1, 2],
        currentIndex: 2,
        currentSection: 0,
        phase: 'taking',
        deadlineEpochMs: startedAt
            .add(const Duration(minutes: 10))
            .millisecondsSinceEpoch,
        startedAtEpochMs: startedAt.millisecondsSinceEpoch,
        savedAtEpochMs: startedAt.millisecondsSinceEpoch,
        secondsPerQuestion: const {0: 12, 1: 30, 2: 8},
        violations: 1,
      );

      // "Before kill": persist through the real service.
      final writer = ExamCheckpointService(userId: 42);
      expect(await writer.save(checkpoint), isTrue);

      // "After relaunch": a brand-new service instance reads it back.
      final restored = await ExamCheckpointService(userId: 42).read();
      expect(restored, isNotNull);
      expect(restored!.attemptId, 'restart-test');
      expect(restored.answersByIndex, checkpoint.answersByIndex);
      expect(restored.flagged, [1]);
      expect(restored.violations, 1);
      expect(restored.secondsPerQuestion, checkpoint.secondsPerQuestion);
      expect(
        restored.remainingSecondsAt(DateTime.now()),
        inInclusiveRange(590, 600),
      );

      // Pool changed while the app was dead (questions deleted/edited):
      // grading must come from the checkpoint snapshots, and match grading
      // the original allocation.
      final mutatedPool = pool.where((question) => question.id != '2').toList();
      expect(mutatedPool, hasLength(3));
      final fromRestored = ExamEngineService.grade(
        config: restored.config,
        sectionQuestions: restored.sectionQuestions,
        answersByIndex: restored.answersByIndex,
      );
      final fromOriginal = ExamEngineService.grade(
        config: config,
        sectionQuestions: allocated,
        answersByIndex: checkpoint.answersByIndex,
      );
      expect(fromRestored.rawScore, fromOriginal.rawScore);
      expect(
        fromRestored.results.map((r) => r.marks),
        fromOriginal.results.map((r) => r.marks),
      );

      // Clear removes the checkpoint (submitted/discarded path).
      await ExamCheckpointService(userId: 42).clear();
      expect(await ExamCheckpointService(userId: 42).read(), isNull);
    },
  );

  test('a different user never sees this checkpoint after restart', () async {
    final service = ExamCheckpointService(userId: 42);
    final now = DateTime.now();
    final checkpoint = ExamCheckpoint(
      attemptId: 'owner-42',
      configJson: ExamConfig.practice(
        questionCount: 1,
        durationMinutes: 5,
      ).toJson(),
      sectionQuestionIds: const [
        ['1'],
      ],
      sectionQuestions: [
        [q('1', 'Physics', 'A')],
      ],
      answersByIndex: const {},
      flagged: const [],
      visited: const [],
      currentIndex: 0,
      currentSection: 0,
      phase: 'taking',
      deadlineEpochMs: now
          .add(const Duration(minutes: 5))
          .millisecondsSinceEpoch,
      startedAtEpochMs: now.millisecondsSinceEpoch,
      savedAtEpochMs: now.millisecondsSinceEpoch,
    );
    expect(await service.save(checkpoint), isTrue);

    expect(await ExamCheckpointService(userId: 99).read(), isNull);
    expect(await ExamCheckpointService(userId: 42).read(), isNotNull);
  });

  test(
    'expired deadline clamps remaining time to zero after restart',
    () async {
      final now = DateTime.now();
      final checkpoint = ExamCheckpoint(
        attemptId: 'expired',
        configJson: ExamConfig.practice(
          questionCount: 1,
          durationMinutes: 5,
        ).toJson(),
        sectionQuestionIds: const [
          ['1'],
        ],
        sectionQuestions: [
          [q('1', 'Physics', 'A')],
        ],
        answersByIndex: const {},
        flagged: const [],
        visited: const [],
        currentIndex: 0,
        currentSection: 0,
        phase: 'taking',
        deadlineEpochMs: now
            .subtract(const Duration(minutes: 1))
            .millisecondsSinceEpoch,
        startedAtEpochMs: now
            .subtract(const Duration(minutes: 6))
            .millisecondsSinceEpoch,
        savedAtEpochMs: now.millisecondsSinceEpoch,
      );
      expect(await ExamCheckpointService(userId: 7).save(checkpoint), isTrue);

      final restored = await ExamCheckpointService(userId: 7).read();
      expect(restored, isNotNull);
      expect(restored!.remainingSecondsAt(DateTime.now()), 0);
    },
  );
}
