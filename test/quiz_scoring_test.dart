import 'package:flutter_test/flutter_test.dart';
import 'package:neet_mitos/core/models/question_model.dart';
import 'package:neet_mitos/core/providers/quiz_providers.dart';
import 'package:neet_mitos/core/services/quiz_session_service.dart';
import 'package:neet_mitos/core/providers/current_user_provider.dart';

Question _question() => Question(
  id: 'q1',
  subject: 'Physics',
  chapter: 'Motion',
  topic: 'Speed',
  topicId: 'speed',
  questionText: 'Which option is correct?',
  options: ['First', 'Second', 'Third', 'Fourth'],
  correctAnswer: 'Second',
  difficulty: 'Easy',
  tags: const [],
  type: 'mcq',
);

void main() {
  test('quiz answer selection normalizes labels and indexes', () {
    final notifier = QuizNotifier(_FakeQuizSessionService(), guestOwnerId);
    addTearDown(notifier.dispose);
    notifier.initializeQuiz([_question()], seed: 7);

    final correctIndex = notifier.state.questions.first.options.indexOf(
      'Second',
    );
    final correctLabel = String.fromCharCode('A'.codeUnitAt(0) + correctIndex);
    notifier.selectAnswer(0, correctLabel, 1);

    expect(notifier.state.answerResults[0], isTrue);
    expect(notifier.state.score, 1);
    expect(notifier.state.incorrectCount, 0);
  });

  test('replacing an answer grades only the final selection', () {
    final notifier = QuizNotifier(_FakeQuizSessionService(), guestOwnerId);
    addTearDown(notifier.dispose);
    notifier.initializeQuiz([_question()], seed: 7);

    final question = notifier.state.questions.single;
    final correctIndex = question.options.indexOf(question.correctAnswer);
    final correctLabel = String.fromCharCode('A'.codeUnitAt(0) + correctIndex);
    final wrongLabel = correctLabel == 'A' ? 'B' : 'A';

    // Wrong first: score 0, one incorrect.
    notifier.selectAnswer(0, wrongLabel, 1);
    expect(notifier.state.score, 0);
    expect(notifier.state.incorrectCount, 1);
    expect(notifier.state.answerResults[0], isFalse);

    // Replace with the correct answer: the wrong contribution must be
    // removed, not stacked.
    notifier.selectAnswer(0, correctLabel, 2);
    expect(notifier.state.score, 1);
    expect(notifier.state.incorrectCount, 0);
    expect(notifier.state.answerResults[0], isTrue);
    expect(notifier.state.selectedAnswers[0], correctLabel);

    // Replace again with a wrong answer: contributions must not accumulate
    // across replacements.
    notifier.selectAnswer(0, wrongLabel, 3);
    expect(notifier.state.score, 0);
    expect(notifier.state.incorrectCount, 1);

    // And back to correct one final time.
    notifier.selectAnswer(0, correctLabel, 4);
    expect(notifier.state.score, 1);
    expect(notifier.state.incorrectCount, 0);
    expect(notifier.state.answerResults.length, 1);
    expect(notifier.state.selectedAnswers.length, 1);
  });

  test('restoring a quiz preserves its randomized option order', () async {
    final service = _FakeQuizSessionService();
    final original = QuizNotifier(service, guestOwnerId);
    final restored = QuizNotifier(service, guestOwnerId);
    addTearDown(original.dispose);
    addTearDown(restored.dispose);

    original.initializeQuiz([_question()], seed: 7, sessionId: 'session-1');
    final question = original.state.questions.single;
    final correctIndex = question.options.indexOf(question.correctAnswer);
    final correctLabel = String.fromCharCode('A'.codeUnitAt(0) + correctIndex);
    original.selectAnswer(0, correctLabel, 3);

    await restored.restoreSession(
      QuizSessionData(
        sessionId: 'session-1',
        topicId: 'speed',
        subject: 'Physics',
        testType: 'topic',
        quizMode: 'practice',
        timeLimitSeconds: 60,
        seed: original.state.seed,
        currentIndex: original.state.currentIndex,
        selectedAnswers: original.state.selectedAnswers,
        answerResults: original.state.answerResults,
        timeSpentPerQuestion: original.state.timeSpentPerQuestion,
        flaggedQuestions: original.state.flaggedQuestions,
        visitedQuestions: original.state.visitedQuestions,
        score: original.state.score,
        incorrectCount: original.state.incorrectCount,
        elapsedSeconds: original.state.timeElapsedSeconds,
        isCompleted: original.state.isCompleted,
        questionIds: [question.id],
        questions: original.state.questions,
      ),
    );

    expect(restored.state.questions.single.options, question.options);
    expect(restored.state.selectedAnswers[0], correctLabel);
    expect(restored.state.answerResults[0], isTrue);
    expect(restored.state.score, 1);
  });
}

class _FakeQuizSessionService implements QuizSessionService {
  @override
  Future<void> deleteCompletedSessions() async {}

  @override
  Future<void> deleteSession(String sessionId) async {}

  @override
  Future<List<QuizSessionData>> getAllSessions() async => [];

  @override
  Future<QuizSessionData?> restoreSession(String sessionId) async => null;

  @override
  Future<void> saveSession({
    required String sessionId,
    int userId = guestOwnerId,
    required String topicId,
    required String subject,
    required String testType,
    required String quizMode,
    required int timeLimitSeconds,
    required int seed,
    required int currentIndex,
    required Map<int, String> selectedAnswers,
    required Map<int, bool> answerResults,
    required Map<int, int> timeSpentPerQuestion,
    required Set<int> flaggedQuestions,
    required Set<int> visitedQuestions,
    required int score,
    required int incorrectCount,
    required int elapsedSeconds,
    required bool isCompleted,
    required List<String> questionIds,
    List<Question>? questions,
  }) async {}
}
