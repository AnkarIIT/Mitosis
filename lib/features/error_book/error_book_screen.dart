import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/providers/providers.dart';
import '../../core/theme/app_theme.dart';
import '../../core/models/question_model.dart';
import '../../core/widgets/mitos_loading.dart';

class ErrorBookScreen extends ConsumerWidget {
  const ErrorBookScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final errorQuestionsAsync = ref.watch(errorBookProvider);

    return Scaffold(
      backgroundColor: AdaptiveColors.surfaceWarm(context),
      appBar: AppBar(
        title: const Text('Error Book'),
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
      ),
      body: errorQuestionsAsync.when(
        data: (questions) => questions.isEmpty
            ? _buildEmptyState(context)
            : _buildQuestionList(context, questions, ref),
        loading: () =>
            const Center(child: MitosLoading(label: 'Opening your error book')),
        error: (err, stack) => Center(child: Text('Error: $err')),
      ),
    );
  }

  Widget _buildEmptyState(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.check_circle_outline,
            size: 80,
            color: AdaptiveColors.success(context).withValues(alpha: 0.6),
          ),
          const SizedBox(height: 20),
          Text(
            'Your Error Book is Empty!',
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: AdaptiveColors.textPrimary(context),
            ),
          ),
          const SizedBox(height: 12),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: Text(
              'Incorrectly answered questions will appear here automatically for you to practice.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AdaptiveColors.textSecondary(context)),
            ),
          ),
          const SizedBox(height: 24),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 40),
            child: SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                onPressed: () => context.push('/practice'),
                icon: const Icon(Icons.edit_note_outlined, size: 20),
                label: const Text('Start practicing'),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildQuestionList(
    BuildContext context,
    List<Question> questions,
    WidgetRef ref,
  ) {
    return Column(
      children: [
        Container(
          padding: const EdgeInsets.all(16),
          margin: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AdaptiveColors.primary(context).withValues(alpha: 0.06),
            borderRadius: BorderRadius.circular(12),
            border: Border.all(
              color: AdaptiveColors.primary(context).withValues(alpha: 0.2),
            ),
          ),
          child: Row(
            children: [
              Icon(Icons.info_outline, color: AdaptiveColors.primary(context)),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  'Review and re-test your mistakes. Once you answer correctly in a re-test, they can be removed.',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AdaptiveColors.primary(context),
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ListView.builder(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: questions.length,
            itemBuilder: (context, index) {
              final q = questions[index];
              return _buildQuestionCard(context, q, ref);
            },
          ),
        ),
        Padding(
          padding: const EdgeInsets.all(16.0),
          child: SizedBox(
            width: double.infinity,
            height: 56,
            child: ElevatedButton.icon(
              onPressed: () => _startReTest(context, questions),
              icon: const Icon(Icons.play_arrow),
              label: const Text('RE-TEST ALL ERRORS'),
              style: ElevatedButton.styleFrom(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildQuestionCard(
    BuildContext context,
    Question question,
    WidgetRef ref,
  ) {
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(
          color: AdaptiveColors.divider(context).withValues(alpha: 0.5),
        ),
      ),
      child: ExpansionTile(
        title: Text(
          question.questionText,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Text(
          '${question.subject} • ${question.chapter}',
          style: TextStyle(
            fontSize: 12,
            color: AdaptiveColors.textSecondary(context),
          ),
        ),
        children: [
          Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Correct Answer:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                ),
                const SizedBox(height: 4),
                Text(
                  question.correctAnswer,
                  style: TextStyle(
                    color: AdaptiveColors.success(context),
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Explanation:',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                ),
                const SizedBox(height: 4),
                Text(
                  question.explanation ?? 'No explanation available',
                  style: const TextStyle(fontSize: 13),
                ),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton.icon(
                      onPressed: () async {
                        final db = ref.read(databaseProvider);
                        await db.removeFromErrorBook(question.id);
                        ref.invalidate(errorBookProvider);
                      },
                      icon: const Icon(Icons.delete_outline, size: 18),
                      label: const Text('Remove from Error Book'),
                      style: TextButton.styleFrom(
                        foregroundColor: AdaptiveColors.error(context),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  void _startReTest(BuildContext context, List<Question> questions) {
    context.push(
      '/quiz',
      extra: {
        'questions': questions,
        'topicName': 'Error Book Re-test',
        'topicId': 'error_retest',
        'subject': 'Mixed',
      },
    );
  }
}
