import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/question_model.dart';
import '../../core/models/user_progress_model.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/answer_normalizer.dart';

enum _ReviewFilter { all, incorrect, correct, skipped }

class AnswerReviewScreen extends StatefulWidget {
  final QuizAttempt attempt;
  final List<Question> questions;
  final Map<int, bool> answerResults;

  const AnswerReviewScreen({
    super.key,
    required this.attempt,
    required this.questions,
    required this.answerResults,
  });

  @override
  State<AnswerReviewScreen> createState() => _AnswerReviewScreenState();
}

class _AnswerReviewScreenState extends State<AnswerReviewScreen> {
  _ReviewFilter _filter = _ReviewFilter.all;

  List<int> get _visibleIndices {
    return List.generate(widget.questions.length, (index) => index).where((i) {
      final selected = _answerAt(i);
      return switch (_filter) {
        _ReviewFilter.all => true,
        _ReviewFilter.skipped => selected == null,
        _ReviewFilter.correct => selected != null && _isCorrect(i, selected),
        _ReviewFilter.incorrect => selected != null && !_isCorrect(i, selected),
      };
    }).toList();
  }

  String? _answerAt(int index) {
    if (index >= widget.attempt.selectedAnswers.length) return null;
    final value = widget.attempt.selectedAnswers[index].trim();
    return value.isEmpty ? null : value;
  }

  bool _isCorrect(int index, String answer) {
    final recorded = widget.answerResults[index];
    if (recorded != null) return recorded;
    final question = widget.questions[index];
    if (question.options.isEmpty) {
      return answer.trim().toLowerCase() ==
          question.correctAnswer.trim().toLowerCase();
    }
    return AnswerNormalizer.isCorrect(answer, question);
  }

  Widget _filterChip(_ReviewFilter filter, String label) => Padding(
    padding: const EdgeInsets.only(right: 8),
    child: ChoiceChip(
      label: Text(label),
      selected: _filter == filter,
      onSelected: (_) => setState(() => _filter = filter),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final correct = widget.attempt.score;
    final answered = widget.attempt.selectedAnswers
        .where((a) => a.trim().isNotEmpty)
        .length;
    final skipped = (widget.questions.length - answered).clamp(
      0,
      widget.questions.length,
    );
    final incorrect = (answered - correct).clamp(0, answered);

    return Scaffold(
      backgroundColor: AdaptiveColors.background(context),
      appBar: AppBar(
        title: const Text('Answer review'),
        leading: IconButton(
          tooltip: 'Back to results',
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_rounded),
        ),
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
                sliver: SliverList.list(
                  children: [
                    _SummaryCard(
                      correct: correct,
                      incorrect: incorrect,
                      skipped: skipped,
                    ),
                    const SizedBox(height: 20),
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: [
                          _filterChip(_ReviewFilter.all, 'All'),
                          _filterChip(
                            _ReviewFilter.incorrect,
                            'Incorrect ($incorrect)',
                          ),
                          _filterChip(
                            _ReviewFilter.correct,
                            'Correct ($correct)',
                          ),
                          _filterChip(
                            _ReviewFilter.skipped,
                            'Skipped ($skipped)',
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (_visibleIndices.isEmpty)
                      _EmptyFilterState(filter: _filter)
                    else
                      for (final index in _visibleIndices) ...[
                        _QuestionReviewCard(
                          index: index,
                          question: widget.questions[index],
                          selectedAnswer: _answerAt(index),
                          correct:
                              _answerAt(index) != null &&
                              _isCorrect(index, _answerAt(index)!),
                        ),
                        const SizedBox(height: 12),
                      ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SummaryCard extends StatelessWidget {
  final int correct;
  final int incorrect;
  final int skipped;

  const _SummaryCard({
    required this.correct,
    required this.incorrect,
    required this.skipped,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: AdaptiveColors.surface(context),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: AdaptiveColors.divider(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(
                Icons.fact_check_outlined,
                color: AppColors.primary,
                size: 24,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  'Your answers, with explanations',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Row(
            children: [
              _ReviewMetric(
                label: 'Correct',
                value: correct,
                color: AppColors.success,
              ),
              _ReviewMetric(
                label: 'Incorrect',
                value: incorrect,
                color: AppColors.error,
              ),
              _ReviewMetric(
                label: 'Skipped',
                value: skipped,
                color: AdaptiveColors.textSecondary(context),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _ReviewMetric extends StatelessWidget {
  final String label;
  final int value;
  final Color color;
  const _ReviewMetric({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          '$value',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: color,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: AdaptiveColors.textSecondary(context),
          ),
        ),
      ],
    ),
  );
}

class _QuestionReviewCard extends StatelessWidget {
  final int index;
  final Question question;
  final String? selectedAnswer;
  final bool correct;

  const _QuestionReviewCard({
    required this.index,
    required this.question,
    required this.selectedAnswer,
    required this.correct,
  });

  @override
  Widget build(BuildContext context) {
    final verdictColor = selectedAnswer == null
        ? AdaptiveColors.textSecondary(context)
        : correct
        ? AdaptiveColors.success(context)
        : AdaptiveColors.error(context);
    final label = selectedAnswer == null
        ? 'Not answered'
        : correct
        ? 'Correct'
        : 'Your answer · Incorrect';

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(
                  'Question ${index + 1}',
                  style: Theme.of(context).textTheme.labelLarge,
                ),
                const Spacer(),
                Icon(
                  selectedAnswer == null
                      ? Icons.remove_circle_outline
                      : correct
                      ? Icons.check_circle_outline
                      : Icons.cancel_outlined,
                  color: verdictColor,
                  size: 19,
                ),
                const SizedBox(width: 6),
                Flexible(
                  child: Text(
                    label,
                    style: Theme.of(
                      context,
                    ).textTheme.labelMedium?.copyWith(color: verdictColor),
                    textAlign: TextAlign.end,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              question.questionText,
              style: Theme.of(
                context,
              ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 14),
            if (question.options.isNotEmpty)
              for (
                var optionIndex = 0;
                optionIndex < question.options.length;
                optionIndex++
              )
                _OptionReviewRow(
                  text: question.options[optionIndex],
                  isSelected:
                      AnswerNormalizer.optionIndex(selectedAnswer, question) ==
                      optionIndex,
                  isAnswer:
                      AnswerNormalizer.optionIndex(
                        question.correctAnswer,
                        question,
                      ) ==
                      optionIndex,
                )
            else ...[
              _AnswerText(
                label: 'Your answer',
                value: selectedAnswer ?? 'Not answered',
              ),
              const SizedBox(height: 8),
              _AnswerText(
                label: 'Expected answer',
                value: question.correctAnswer,
              ),
            ],
            if ((question.explanation ?? '').trim().isNotEmpty) ...[
              const SizedBox(height: 14),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AdaptiveColors.surfaceWarm(context),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Why', style: Theme.of(context).textTheme.labelLarge),
                    const SizedBox(height: 5),
                    Text(
                      question.explanation!,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    if ((question.ncertReference ?? '').trim().isNotEmpty) ...[
                      const SizedBox(height: 8),
                      Text(
                        question.ncertReference!,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _OptionReviewRow extends StatelessWidget {
  final String text;
  final bool isSelected;
  final bool isAnswer;

  const _OptionReviewRow({
    required this.text,
    required this.isSelected,
    required this.isAnswer,
  });

  @override
  Widget build(BuildContext context) {
    final color = isAnswer
        ? AdaptiveColors.success(context)
        : isSelected
        ? AdaptiveColors.error(context)
        : AdaptiveColors.outline(context);
    final fill = isAnswer
        ? AppColors.successLight
        : isSelected
        ? AppColors.errorLight
        : AdaptiveColors.surface(context);
    final label = isAnswer && isSelected
        ? 'Correct answer · Your answer'
        : isAnswer
        ? 'Correct answer'
        : isSelected
        ? 'Your answer'
        : null;
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 11),
      decoration: BoxDecoration(
        color: fill,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: color,
          width: isAnswer || isSelected ? 1.4 : 1,
        ),
      ),
      child: Row(
        children: [
          Icon(
            isAnswer
                ? Icons.check_circle_outline
                : isSelected
                ? Icons.radio_button_checked
                : Icons.radio_button_unchecked,
            color: color,
            size: 20,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodyMedium),
          ),
          if (label != null) ...[
            const SizedBox(width: 8),
            Text(
              label,
              style: Theme.of(
                context,
              ).textTheme.labelSmall?.copyWith(color: color),
            ),
          ],
        ],
      ),
    );
  }
}

class _AnswerText extends StatelessWidget {
  final String label;
  final String value;
  const _AnswerText({required this.label, required this.value});

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 8),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 110,
          child: Text(label, style: Theme.of(context).textTheme.labelMedium),
        ),
        Expanded(
          child: Text(value, style: Theme.of(context).textTheme.bodyMedium),
        ),
      ],
    ),
  );
}

class _EmptyFilterState extends StatelessWidget {
  final _ReviewFilter filter;
  const _EmptyFilterState({required this.filter});

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        children: [
          const Icon(Icons.inbox_outlined, size: 36, color: AppColors.primary),
          const SizedBox(height: 10),
          Text(
            filter == _ReviewFilter.incorrect
                ? 'No incorrect answers'
                : filter == _ReviewFilter.correct
                ? 'No correct answers'
                : 'No skipped questions',
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: 4),
          Text(
            'Try another filter to see the rest of this attempt.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    ),
  );
}
