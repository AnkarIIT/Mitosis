import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/models/question_model.dart';
import '../../core/models/user_progress_model.dart';
import '../../core/providers/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/tokens.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/answer_normalizer.dart';
import '../../core/widgets/mitos_loading.dart';
import 'quiz_header.dart';
import 'question_card.dart';
import 'quiz_footer.dart';

class EnhancedQuizScreen extends ConsumerStatefulWidget {
  final List<Question>? questions;
  final String topicName;
  final String topicId;
  final String subject;
  final String? testType;
  final int? timeLimitSeconds; // Total time limit (default: 60s per question)
  final int marksPerCorrect;
  final int marksPerWrong;

  const EnhancedQuizScreen({
    super.key,
    this.questions,
    required this.topicName,
    required this.topicId,
    required this.subject,
    this.testType,
    this.timeLimitSeconds,
    this.marksPerCorrect = 4,
    this.marksPerWrong = -1,
  });

  @override
  ConsumerState<EnhancedQuizScreen> createState() => _EnhancedQuizScreenState();
}

class _EnhancedQuizScreenState extends ConsumerState<EnhancedQuizScreen>
    with WidgetsBindingObserver {
  late Stopwatch _stopwatch;
  int _elapsedSeconds = 0;
  final TextEditingController _shortAnswerController = TextEditingController();
  bool _isEvaluatingShortAnswer = false;
  double? _shortAnswerScore;
  String? _shortAnswerFeedback;

  bool _hasNavigatedToResults = false;
  bool _showPalette = false;
  bool _autoSubmitted = false;

  /// Single source of truth for the quiz time limit.
  ///
  /// Previously the auto-submit path derived the limit from `widget.questions`
  /// — which is null when the screen loads questions from a provider, falling
  /// back to a hard-coded 600s — while the timer bar independently recomputed
  /// `questions.length * 60`. The displayed clock and the enforced deadline
  /// disagreed, so a 25-question quiz counted down from 25:00 but auto-submitted
  /// at 10:00. Both now read this one value.
  int? _loadedTimeLimitSeconds;

  /// Set once a provider-backed load has resolved to an empty list, so the
  /// screen can show an empty state instead of an indefinite spinner.
  bool _loadResolvedEmpty = false;

  int get _timeLimitSeconds =>
      widget.timeLimitSeconds ?? _loadedTimeLimitSeconds ?? 600;
  int get _remainingSeconds =>
      (_timeLimitSeconds - _elapsedSeconds).clamp(0, _timeLimitSeconds);
  bool get _isTimeUp => _remainingSeconds <= 0 && _timeLimitSeconds > 0;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _stopwatch = Stopwatch()..start();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        final sessionId = 'quiz_${DateTime.now().millisecondsSinceEpoch}';
        if (widget.questions != null && widget.questions!.isNotEmpty) {
          _loadedTimeLimitSeconds = widget.questions!.length * 60;
          ref
              .read(quizProvider.notifier)
              .initializeQuiz(
                widget.questions!,
                timeLimitSeconds: _timeLimitSeconds,
                sessionId: sessionId,
                topicId: widget.topicId,
                subject: widget.subject,
                testType: widget.testType ?? 'topic',
              );
        } else if (widget.questions != null) {
          // Explicitly empty paper — resolve straight to the empty state rather
          // than starting a quiz over an empty list.
          _loadResolvedEmpty = true;
        } else if (widget.topicId.isNotEmpty) {
          _loadQuestionsFromProvider(sessionId: sessionId);
        } else {
          // No paper supplied AND no topic to load from. Previously no branch
          // ran here, so `quizState.questions` stayed empty, the screen spun
          // on "Loading...", and the 600s fallback still auto-submitted a
          // 0-question attempt — the exact failure the flag exists to prevent.
          _loadResolvedEmpty = true;
        }
      }
    });
    _startTimer();
  }

  Future<void> _loadQuestionsFromProvider({required String sessionId}) async {
    final recommendations = ref.read(learningRecommendationsProvider);
    final recommendation = recommendations
        .where((item) => item.topicId == widget.topicId)
        .firstOrNull;
    final questions = recommendation == null
        ? await ref.read(questionsForTopicProvider(widget.topicId).future)
        : await ref.read(
            adaptiveQuizQuestionsProvider(
              AdaptiveQuizRequest.fromRecommendation(recommendation),
            ).future,
          );
    if (!mounted) return;
    if (questions.isEmpty) {
      // Stop the 1s stopwatch loop rather than spinning forever, and render an
      // explicit empty state instead of an indefinite "Loading...".
      setState(() => _loadResolvedEmpty = true);
      return;
    }
    setState(() => _loadedTimeLimitSeconds = questions.length * 60);
    ref
        .read(quizProvider.notifier)
        .initializeQuiz(
          questions,
          sessionId: sessionId,
          timeLimitSeconds: _timeLimitSeconds,
          topicId: widget.topicId,
          subject: widget.subject,
          testType: widget.testType ?? 'topic',
        );
  }

  void _startTimer() {
    Future.doWhile(() async {
      await Future.delayed(const Duration(seconds: 1));
      if (!mounted) return false;
      // Nothing to time if the topic resolved to zero questions; otherwise the
      // loop kept running and auto-submitted an empty attempt at the 600s
      // fallback limit.
      if (_loadResolvedEmpty) return false;
      setState(() {
        _elapsedSeconds = _stopwatch.elapsed.inSeconds;
      });
      ref.read(quizProvider.notifier).updateTimeElapsed(_elapsedSeconds);

      // Auto-submit when time runs out
      if (_isTimeUp && !_autoSubmitted && !ref.read(quizProvider).isCompleted) {
        _autoSubmitted = true;
        _handleTimeUp();
        return false;
      }

      return !ref.read(quizProvider).isCompleted && mounted;
    });
  }

  void _handleTimeUp() {
    if (!mounted) return;
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: const Text('Time\'s Up!'),
        content: const Text(
          'The quiz time has expired. Your answers will be submitted automatically.',
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _submitQuiz();
            },
            child: const Text('Submit Now'),
          ),
        ],
      ),
    );
    // Auto-submit after 5 seconds if user doesn't respond
    Future.delayed(const Duration(seconds: 5), () {
      if (mounted && !_hasNavigatedToResults) {
        _submitQuiz();
      }
    });
  }

  void _submitQuiz() {
    if (_hasNavigatedToResults) return;
    _hasNavigatedToResults = true;
    _stopwatch.stop();
    ref.read(quizProvider.notifier).completeQuiz();
    _navigateToResults();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _stopwatch.stop();
    _shortAnswerController.dispose();
    super.dispose();
  }

  void _navigateToQuestion(int delta) {
    setState(() {
      _shortAnswerController.clear();
      _shortAnswerScore = null;
      _shortAnswerFeedback = null;
    });
    if (delta < 0) {
      ref.read(quizProvider.notifier).previousQuestion();
    } else {
      ref.read(quizProvider.notifier).nextQuestion();
    }
  }

  void _showHint(Question question) async {
    final localExplanation = question.explanation?.trim();
    if (localExplanation != null && localExplanation.isNotEmpty) {
      _showHintDialog('$localExplanation\n\n(Offline hint)');
      return;
    }

    final hint = await ref
        .read(geminiServiceProvider)
        .getQuizHint(question.questionText, question.options.join(', '));
    _showHintDialog(hint);
  }

  void _showHintDialog(String content) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.lightbulb, color: AdaptiveColors.warning(context)),
            const SizedBox(width: 8),
            const Text('Hint'),
          ],
        ),
        content: SingleChildScrollView(child: Text(content)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Got it'),
          ),
        ],
      ),
    );
  }

  Future<void> _navigateToResults() async {
    final quizState = ref.read(quizProvider);
    final Map<String, int> subjectScores = {};
    var correctCount = 0;
    var incorrectCount = 0;
    for (int i = 0; i < quizState.questions.length; i++) {
      final q = quizState.questions[i];
      final answer = quizState.selectedAnswers[i];
      // Prefer the verdict the notifier already recorded. `selectAnswer` stores
      // an ML short-answer grade in `answerResults`, NOT in `selectedAnswers`,
      // so re-deriving from the answer text threw the AI verdict away — and for
      // a free-text card `AnswerNormalizer` can never resolve it, so anything
      // the grader accepted was persisted as incorrect.
      final recordedVerdict = quizState.answerResults[i];
      final isCorrect =
          recordedVerdict ??
          (q.options.isEmpty
              ? answer != null &&
                    answer.trim().toLowerCase() ==
                        q.correctAnswer.trim().toLowerCase()
              : AnswerNormalizer.isCorrect(answer, q));
      if (isCorrect && answer != null && answer.trim().isNotEmpty) {
        correctCount++;
        subjectScores[q.subject] = (subjectScores[q.subject] ?? 0) + 1;
      } else if (answer != null && answer.trim().isNotEmpty) {
        incorrectCount++;
        subjectScores[q.subject] = subjectScores[q.subject] ?? 0;
      }
    }

    final attempt = QuizAttempt(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      topicId: widget.topicId,
      subject: widget.subject,
      testType:
          widget.testType ??
          (widget.topicId == 'mock_test' ? 'mock' : 'subject'),
      subjectScores: subjectScores,
      score: correctCount,
      incorrectCount: incorrectCount,
      totalQuestions: quizState.questions.length,
      timeSpentSeconds: _elapsedSeconds,
      attemptedAt: DateTime.now(),
      rawScore:
          correctCount * widget.marksPerCorrect +
          incorrectCount * widget.marksPerWrong,
      maxMarks: quizState.questions.length * widget.marksPerCorrect,
      seed: quizState.seed,
      selectedAnswers: List.generate(
        quizState.questions.length,
        (i) => quizState.selectedAnswers[i] ?? '',
      ),
    );

    // Persist with retry — a lost quiz attempt is a lost user session.
    bool recorded = false;
    for (int attemptNum = 1; attemptNum <= 3 && !recorded; attemptNum++) {
      try {
        await ref
            .read(userProgressProvider.notifier)
            .recordQuizAttempt(attempt);
        recorded = true;
      } catch (e) {
        if (attemptNum == 3) {
          debugPrint('Failed to record quiz attempt after 3 attempts: $e');
          if (!mounted) return;
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                'Failed to save quiz result after 3 attempts. '
                'Your progress is saved locally and will retry on next launch.',
              ),
              backgroundColor: AppColors.error,
              duration: const Duration(seconds: 5),
            ),
          );
          return;
        } else {
          await Future.delayed(Duration(milliseconds: 100 * attemptNum));
        }
      }
    }

    if (!mounted) return;
    context.go(
      '/quiz/result',
      extra: {
        'attempt': attempt,
        'questions': quizState.questions,
        'answerResults': quizState.answerResults,
      },
    );
  }

  Future<void> _evaluateShortAnswer(
    String studentAnswer,
    String correctAnswer,
  ) async {
    // Capture the target index BEFORE the await. It used to be read from
    // `currentIndex` after the ML call returned, so navigating during
    // evaluation recorded this answer and its verdict against whichever
    // question the user had since moved to.
    final targetIndex = ref.read(quizProvider).currentIndex;

    setState(() {
      _isEvaluatingShortAnswer = true;
      _shortAnswerScore = null;
      _shortAnswerFeedback = null;
    });

    try {
      final score = await ref
          .read(mlServiceProvider)
          .evaluateShortAnswer(studentAnswer, correctAnswer);
      if (!mounted) return;
      // Bail BEFORE the setState. The check used to sit below it, so navigating
      // during the ML round-trip still painted question N's verdict onto
      // question N+1 — only the write to the notifier was suppressed.
      if (ref.read(quizProvider).currentIndex != targetIndex) {
        // Drop the verdict for the question we navigated away from, and clear
        // the spinner so it cannot stay stuck on the new one.
        setState(() {
          _isEvaluatingShortAnswer = false;
          _shortAnswerScore = null;
          _shortAnswerFeedback = null;
        });
        return;
      }
      setState(() {
        _shortAnswerScore = score * 100;
        _isEvaluatingShortAnswer = false;
        _shortAnswerFeedback = _shortAnswerScore! >= 65
            ? "Excellent! You captured the core concept."
            : "Review the key terms in NCERT to improve.";
      });
      final isCorrect = _shortAnswerScore! >= 65;
      ref
          .read(quizProvider.notifier)
          .selectAnswer(targetIndex, studentAnswer, 0, isCorrect: isCorrect);
    } catch (e) {
      if (mounted) setState(() => _isEvaluatingShortAnswer = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final quizState = ref.watch(quizProvider);

    if (quizState.questions.isEmpty) {
      // A topic with no questions resolves to an empty list, so initializeQuiz
      // is never called and the state stays empty forever. Previously this
      // rendered a spinner indefinitely and then auto-submitted a 0-question
      // attempt when the timer expired.
      if (_loadResolvedEmpty) {
        return Scaffold(
          appBar: AppBar(title: const Text('Quiz')),
          body: const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'No questions available for this topic yet.\n\n'
                'Sync more content or pick a different topic.',
                textAlign: TextAlign.center,
              ),
            ),
          ),
        );
      }
      return Scaffold(
        appBar: AppBar(title: const Text('Loading...')),
        body: const Center(
          child: MitosLoading(label: 'Loading your questions'),
        ),
      );
    }

    if (quizState.isCompleted && !_hasNavigatedToResults) {
      _hasNavigatedToResults = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _navigateToResults());
    }

    final currentQuestion = quizState.questions[quizState.currentIndex];
    // In practice mode, show correctness immediately.
    // In exam/test mode, hide correctness until the quiz is complete.
    final showResults =
        quizState.isCompleted ||
        (widget.testType != 'mock' && widget.testType != 'exam');
    final isAnswered = quizState.selectedAnswers.containsKey(
      quizState.currentIndex,
    );
    final selectedAnswer = quizState.selectedAnswers[quizState.currentIndex];
    final bookmarks = ref.watch(bookmarksProvider);
    final isBookmarked = bookmarks.any(
      (b) => b.questionId == currentQuestion.id,
    );
    final isFlagged = quizState.flaggedQuestions.contains(
      quizState.currentIndex,
    );

    return Scaffold(
      backgroundColor: AdaptiveColors.surfaceWarm(context),
      appBar: QuizAppBar(
        topicName: widget.topicName,
        elapsedSeconds: _elapsedSeconds,
        currentIndex: quizState.currentIndex,
        totalQuestions: quizState.questions.length,
        isBookmarked: isBookmarked,
        currentQuestion: currentQuestion,
        onClose: () => Navigator.maybePop(context),
        onBookmarkToggle: () {
          ref
              .read(bookmarksProvider.notifier)
              .toggleBookmark(
                questionId: currentQuestion.id,
                subject: currentQuestion.subject,
                topicId: currentQuestion.topicId,
              );
        },
        onHintPressed: () => _showHint(currentQuestion),
      ),
      body: Stack(
        children: [
          SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                QuizProgressBar(
                  currentIndex: quizState.currentIndex,
                  totalQuestions: quizState.questions.length,
                ),
                const SizedBox(height: 8),
                // Timer bar with pulse when time is low
                _QuizTimerBar(
                  elapsedSeconds: _elapsedSeconds,
                  timeLimitSeconds: _timeLimitSeconds,
                ),
                const SizedBox(height: 12),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    QuizQuestionCounter(
                      currentIndex: quizState.currentIndex,
                      totalQuestions: quizState.questions.length,
                    ),
                    QuizScoreIndicator(
                      selectedAnswer: selectedAnswer,
                      correctAnswer: currentQuestion.correctAnswer,
                      marksPerCorrect: widget.marksPerCorrect,
                      marksPerWrong: widget.marksPerWrong,
                    ),
                  ],
                ),
                const SizedBox(height: 32),
                if (currentQuestion.type == 'shortAnswer')
                  _buildShortAnswerInput(currentQuestion, isAnswered)
                else
                  QuestionCard(
                    question: currentQuestion,
                    isAnswered: isAnswered,
                    showResults: showResults,
                    selectedAnswer: selectedAnswer,
                  ),
                if (isAnswered && showResults)
                  _buildExplanation(currentQuestion),
              ],
            ),
          ),
          // Question palette overlay
          if (_showPalette) _buildQuestionPalette(context, quizState),
        ],
      ),
      bottomNavigationBar: QuizFooter(
        currentIndex: quizState.currentIndex,
        totalQuestions: quizState.questions.length,
        isAnswered: isAnswered,
        isLastQuestion:
            quizState.currentIndex == quizState.questions.length - 1,
        isFlagged: isFlagged,
        onPrevious: () => _navigateToQuestion(-1),
        onNext: () => _navigateToQuestion(1),
        onFlagToggle: () =>
            ref.read(quizProvider.notifier).toggleFlag(quizState.currentIndex),
        onMarkForReviewAndNext: () =>
            ref.read(quizProvider.notifier).markForReviewAndNext(),
        onSubmit: () {
          if (quizState.currentIndex < quizState.questions.length - 1) {
            _navigateToQuestion(1);
          } else {
            ref.read(quizProvider.notifier).completeQuiz();
          }
        },
        onPaletteToggle: () => setState(() => _showPalette = !_showPalette),
      ),
    );
  }

  Widget _buildShortAnswerInput(Question question, bool isAnswered) {
    return Column(
      children: [
        TextField(
          controller: _shortAnswerController,
          enabled: !isAnswered,
          maxLines: 4,
          decoration: InputDecoration(
            hintText: 'Type your answer here...',
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
          ),
        ),
        const SizedBox(height: 16),
        if (!isAnswered)
          ElevatedButton(
            onPressed: _isEvaluatingShortAnswer
                ? null
                : () => _evaluateShortAnswer(
                    _shortAnswerController.text,
                    question.correctAnswer,
                  ),
            child: _isEvaluatingShortAnswer
                ? const CircularProgressIndicator()
                : const Text('SUBMIT FOR AI EVALUATION'),
          ),
        if (isAnswered && _shortAnswerScore != null)
          Text(
            'AI Score: ${_shortAnswerScore!.toStringAsFixed(0)}% - $_shortAnswerFeedback',
          ),
      ],
    );
  }

  Widget _buildExplanation(Question question) {
    return Padding(
      padding: const EdgeInsets.only(top: 24),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: AdaptiveColors.primaryContainer(context),
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Explanation',
              style: Theme.of(context).textTheme.labelLarge?.copyWith(
                color: AdaptiveColors.primary(context),
                fontWeight: FontWeight.w600,
              ),
            ),
            const SizedBox(height: 8),
            Text(
              question.explanation ?? 'No explanation available',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                color: AdaptiveColors.textPrimary(context),
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildQuestionPalette(BuildContext context, QuizState quizState) {
    return Positioned.fill(
      child: GestureDetector(
        onTap: () => setState(() => _showPalette = false),
        child: Container(
          color: Colors.black.withValues(alpha: 0.3),
          child: Align(
            alignment: Alignment.bottomCenter,
            child: GestureDetector(
              onTap: () {},
              child: Container(
                height: MediaQuery.of(context).size.height * 0.7,
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  borderRadius: const BorderRadius.vertical(
                    top: Radius.circular(24),
                  ),
                ),
                child: Column(
                  children: [
                    Container(
                      margin: const EdgeInsets.only(top: 12),
                      width: 40,
                      height: 4,
                      decoration: BoxDecoration(
                        color: AdaptiveColors.outline(context),
                        borderRadius: BorderRadius.circular(2),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            'Question Palette',
                            style: Theme.of(context).textTheme.titleLarge
                                ?.copyWith(fontWeight: FontWeight.bold),
                          ),
                          IconButton(
                            onPressed: () =>
                                setState(() => _showPalette = false),
                            icon: const Icon(Icons.close_rounded),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        alignment: WrapAlignment.center,
                        children: [
                          _paletteLegendDot(
                            AdaptiveColors.success(context),
                            'Answered',
                          ),
                          _paletteLegendDot(
                            AdaptiveColors.error(context),
                            'Not answered',
                          ),
                          _paletteLegendDot(
                            AdaptiveColors.warning(context),
                            'Flagged',
                          ),
                          _paletteLegendDot(
                            AdaptiveColors.primary(context),
                            'Current',
                          ),
                          _paletteLegendDot(
                            AdaptiveColors.outlineVariant(context),
                            'Not visited',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 8),
                    Expanded(
                      child: GridView.builder(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),
                        gridDelegate:
                            const SliverGridDelegateWithFixedCrossAxisCount(
                              crossAxisCount: 4,
                              childAspectRatio: 1,
                              crossAxisSpacing: 12,
                              mainAxisSpacing: 12,
                            ),
                        itemCount: quizState.questions.length,
                        itemBuilder: (context, index) {
                          final isCurrent = index == quizState.currentIndex;
                          final isAnswered = quizState.selectedAnswers
                              .containsKey(index);
                          final isFlagged = quizState.flaggedQuestions.contains(
                            index,
                          );
                          final isVisited = quizState.visitedQuestions.contains(
                            index,
                          );

                          Color bg;
                          Color fg = Colors.white;
                          if (isAnswered && isFlagged) {
                            bg = AdaptiveColors.success(context);
                          } else if (isAnswered) {
                            bg = AdaptiveColors.success(context);
                          } else if (isFlagged) {
                            bg = AdaptiveColors.warning(context);
                          } else if (isVisited) {
                            bg = AdaptiveColors.error(context);
                          } else {
                            bg = AdaptiveColors.outlineVariant(context);
                            fg = AdaptiveColors.textPrimary(context);
                          }

                          return InkWell(
                            onTap: () {
                              setState(() => _showPalette = false);
                              ref
                                  .read(quizProvider.notifier)
                                  .goToQuestion(index);
                            },
                            borderRadius: BorderRadius.circular(12),
                            child: Stack(
                              clipBehavior: Clip.none,
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    color: bg,
                                    borderRadius: BorderRadius.circular(12),
                                    border: Border.all(
                                      color: isCurrent
                                          ? AdaptiveColors.primary(context)
                                          : AdaptiveColors.divider(context),
                                      width: isCurrent ? 2.5 : 1,
                                    ),
                                  ),
                                  alignment: Alignment.center,
                                  child: Text(
                                    '${index + 1}',
                                    style: TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                      color: fg,
                                    ),
                                  ),
                                ),
                                if (isAnswered && isFlagged)
                                  Positioned(
                                    right: -4,
                                    top: -4,
                                    child: Container(
                                      padding: const EdgeInsets.all(2),
                                      decoration: BoxDecoration(
                                        color: AppColors.warning,
                                        shape: BoxShape.circle,
                                        border: Border.all(
                                          color: Colors.white,
                                          width: 1,
                                        ),
                                      ),
                                      child: const Icon(
                                        Icons.flag,
                                        size: 10,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                              ],
                            ),
                          );
                        },
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _paletteLegendDot(Color color, String label) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 12,
          height: 12,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 11,
            color: AdaptiveColors.textSecondary(context),
          ),
        ),
      ],
    );
  }
}

/// Timer bar that fills based on elapsed time and pulses red when < 30s remain.
class _QuizTimerBar extends StatelessWidget {
  final int elapsedSeconds;
  final int timeLimitSeconds;

  const _QuizTimerBar({
    required this.elapsedSeconds,
    required this.timeLimitSeconds,
  });

  @override
  Widget build(BuildContext context) {
    // Supplied by the caller so the bar and the auto-submit deadline can never
    // disagree. Guarded against 0 to keep the fraction finite.
    final timeLimit = timeLimitSeconds > 0 ? timeLimitSeconds : 1;
    final remaining = (timeLimit - elapsedSeconds).clamp(0, timeLimit);
    final fraction = (elapsedSeconds / timeLimit).clamp(0.0, 1.0);
    final isLow = remaining < 30;
    // Use semantic colors: warning amber when time is running low,
    // otherwise a muted teal that stays calm during study.
    final color = isLow
        ? AdaptiveColors.warning(context)
        : AppColors.primary.withValues(alpha: 0.6);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              'Time',
              style: TextStyle(
                color: AdaptiveColors.textSecondary(context),
                fontSize: 11,
              ),
            ),
            Text(
              _formatTime(remaining),
              style: TextStyle(
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        ClipRRect(
              borderRadius: BorderRadius.circular(3),
              child: LinearProgressIndicator(
                value: fraction.clamp(0.0, 1.0),
                minHeight: 4,
                backgroundColor: color.withValues(alpha: 0.12),
                valueColor: AlwaysStoppedAnimation(color),
              ),
            )
            .animate(
              onPlay: isLow
                  ? (c) => c.repeat(
                      reverse: true,
                      period: const Duration(milliseconds: 800),
                    )
                  : null,
            )
            .scale(
              begin: const Offset(1, 1),
              end: const Offset(1, 1.15),
              curve: Curves.easeInOut,
            )
            .fadeIn(duration: AppDuration.fast),
      ],
    );
  }

  String _formatTime(int seconds) {
    final m = seconds ~/ 60;
    final s = seconds % 60;
    return '${m.toString().padLeft(2, '0')}:${s.toString().padLeft(2, '0')}';
  }
}
