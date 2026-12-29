import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../core/models/learning_recommendation.dart';
import '../../../core/models/subject_model.dart';
import '../../../core/providers/providers.dart';
import '../../../core/services/exam_engine_service.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.dart';

/// Today is a real-data launchpad: no placeholder notes, syllabus percentages,
/// or checklist items are shown unless the underlying feature has that data.
class HomeTab extends ConsumerWidget {
  const HomeTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(authProvider).user;
    final rawName = (user?.fullName ?? user?.username ?? '').trim();
    final name = rawName.isEmpty ? 'there' : rawName.split(' ').first;
    final hour = DateTime.now().hour;
    final greeting = hour < 12
        ? 'Good morning'
        : hour < 17
        ? 'Good afternoon'
        : 'Good evening';
    final stats = ref.watch(overallStatsProvider);
    final attempted = (stats['totalAttempted'] as num).toInt();
    final accuracy = (stats['accuracy'] as num).toDouble();
    final preferences = ref.watch(userPreferencesProvider);
    final selectedBatch = preferences.batch;
    final catalogBatch =
        selectedBatch == 'Class 11' || selectedBatch == 'Class 12'
        ? selectedBatch!
        : 'Dropper';
    final subjects = ref.watch(subjectCatalogByBatchProvider(catalogBatch));
    final progress = ref.watch(userProgressProvider);
    final recommendations = ref.watch(learningRecommendationsProvider);
    final recommendation = attempted == 0 || recommendations.isEmpty
        ? null
        : recommendations.first;
    final dailyGoal = ref.watch(dailyGoalProvider);
    final goalTarget = preferences.dailyCommitmentMinutes == null
        ? null
        : dailyGoal['target'] as int;
    final goalCompleted = dailyGoal['completed'] as int? ?? 0;
    final dueCount = ref.watch(dueCardsProvider).valueOrNull?.length ?? 0;
    final checkpoint = ref.watch(activeCbtCheckpointProvider).valueOrNull;

    return Scaffold(
      backgroundColor: AdaptiveColors.background(context),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 28),
              children: [
                _HomeHeader(name: name),
                const SizedBox(height: 24),
                Text(
                  '$greeting, $name',
                  style: Theme.of(context).textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w700,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  DateFormat('EEEE, d MMMM').format(DateTime.now()),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AdaptiveColors.textSecondary(context),
                  ),
                ),
                const SizedBox(height: 20),
                _NextStepCard(
                  recommendation: recommendation,
                  hasStudied: attempted > 0,
                  mastery: recommendation != null && recommendation.mastery > 0
                      ? recommendation.mastery
                      : null,
                  onTap: () => _openNextStep(context, recommendation),
                ),
                if (checkpoint != null) ...[
                  const SizedBox(height: 12),
                  _ResumeMockCard(checkpoint: checkpoint),
                ],
                const SizedBox(height: 24),
                const _SectionHeading(title: 'Quick access'),
                const SizedBox(height: 12),
                const _QuickAccessGrid(),
                const SizedBox(height: 26),
                _SectionHeading(
                  title: 'Your subjects',
                  actionLabel: 'View all',
                  onAction: () => context.go('/study?section=learn'),
                ),
                const SizedBox(height: 12),
                _SubjectRow(
                  subjects: subjects,
                  attemptedTopics: progress.topicProgress,
                ),
                const SizedBox(height: 26),
                _TodayPlanCard(
                  commitmentMinutes: preferences.dailyCommitmentMinutes,
                  target: goalTarget,
                  completed: goalCompleted,
                  recommendation: recommendation,
                ),
                if (dueCount > 0) ...[
                  const SizedBox(height: 12),
                  _DueReviewCard(count: dueCount),
                ],
                if (attempted > 0) ...[
                  const SizedBox(height: 24),
                  _ProgressSnapshot(
                    accuracy: accuracy,
                    attempted: attempted,
                    onTap: () => context.go('/you'),
                  ),
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _openNextStep(
    BuildContext context,
    LearningRecommendation? recommendation,
  ) {
    if (recommendation == null) {
      context.go('/study?section=learn');
      return;
    }
    if (recommendation.primaryAction == LearningActionType.revise) {
      context.push(
        '/resources/notes?chapterId=${Uri.encodeComponent(recommendation.chapterId)}',
      );
      return;
    }
    context.push(
      '/quiz?topicId=${Uri.encodeComponent(recommendation.topicId)}'
      '&topicName=${Uri.encodeComponent(recommendation.topicName)}'
      '&subject=${Uri.encodeComponent(recommendation.subject)}',
    );
  }
}

class _HomeHeader extends StatelessWidget {
  final String name;
  const _HomeHeader({required this.name});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.asset(
            'assets/images/mitos-app-icon-1024.png',
            width: 44,
            height: 44,
            fit: BoxFit.cover,
            semanticLabel: 'Mitos',
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Mitos',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.w800,
                  height: 1.05,
                ),
              ),
              Text(
                'NEET preparation',
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: AdaptiveColors.textSecondary(context),
                ),
              ),
            ],
          ),
        ),
        IconButton.filledTonal(
          tooltip: 'Your profile',
          onPressed: () => context.go('/you'),
          style: IconButton.styleFrom(
            backgroundColor: AdaptiveColors.surface(context),
            foregroundColor: AdaptiveColors.textPrimary(context),
            minimumSize: const Size(44, 44),
          ),
          icon: CircleAvatar(
            radius: 15,
            backgroundColor: Theme.of(context).colorScheme.primaryContainer,
            child: Text(
              name.isEmpty || name == 'there' ? 'S' : name[0].toUpperCase(),
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: Theme.of(context).colorScheme.primary,
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _NextStepCard extends StatelessWidget {
  final LearningRecommendation? recommendation;
  final bool hasStudied;
  final double? mastery;
  final VoidCallback onTap;

  const _NextStepCard({
    required this.recommendation,
    required this.hasStudied,
    required this.mastery,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final title = recommendation == null
        ? hasStudied
              ? 'Keep your momentum going'
              : 'Start with a subject you like'
        : recommendation!.topicName;
    final detail = recommendation == null
        ? hasStudied
              ? 'Choose a focused practice session and build on your progress.'
              : 'Explore your NEET subjects and begin with one topic.'
        : '${recommendation!.subject}  ·  ${recommendation!.diagnosis}';
    final label = recommendation == null
        ? 'Explore subjects'
        : recommendation!.primaryAction == LearningActionType.revise
        ? 'Continue revision'
        : 'Start practice';

    return Material(
      color: AppColors.primary,
      borderRadius: BorderRadius.circular(22),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(22),
        child: Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            gradient: const LinearGradient(
              colors: [Color(0xFF16884B), Color(0xFF0D673B)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(AppRadius.full),
                    ),
                    child: Text(
                      'YOUR NEXT STEP',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Icon(
                    recommendation?.primaryAction == LearningActionType.revise
                        ? Icons.auto_stories_rounded
                        : Icons.menu_book_rounded,
                    color: Colors.white.withValues(alpha: 0.9),
                    size: 26,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                title,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  color: Colors.white,
                  fontSize: 24,
                  height: 1.15,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                detail,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: Colors.white.withValues(alpha: 0.9),
                  height: 1.35,
                ),
              ),
              if (mastery != null) ...[
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: ClipRRect(
                        borderRadius: AppRadius.fullAll,
                        child: LinearProgressIndicator(
                          value: mastery!.clamp(0.0, 1.0),
                          minHeight: 7,
                          backgroundColor: Colors.white.withValues(alpha: 0.24),
                          valueColor: const AlwaysStoppedAnimation(
                            Colors.white,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      'Topic retention ${(mastery! * 100).round()}%',
                      style: Theme.of(context).textTheme.labelMedium?.copyWith(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ],
              const SizedBox(height: 18),
              Container(
                constraints: const BoxConstraints(minHeight: 48),
                padding: const EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.full),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      recommendation?.primaryAction == LearningActionType.revise
                          ? Icons.description_outlined
                          : Icons.play_circle_outline_rounded,
                      color: AppColors.primary,
                      size: 20,
                    ),
                    const SizedBox(width: 8),
                    Flexible(
                      child: Text(
                        label,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: AppColors.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Icon(
                      Icons.arrow_forward_rounded,
                      color: AppColors.primary,
                      size: 19,
                    ),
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

class _QuickAccessGrid extends StatelessWidget {
  const _QuickAccessGrid();

  @override
  Widget build(BuildContext context) {
    final items = <_QuickItem>[
      _QuickItem(
        'Notes',
        Icons.menu_book_outlined,
        () => context.go('/study?section=learn'),
      ),
      _QuickItem(
        'Practice',
        Icons.track_changes_outlined,
        () => context.go('/study?section=practice'),
      ),
      _QuickItem('Test', Icons.fact_check_outlined, () => context.go('/tests')),
      _QuickItem(
        'AI Tutor',
        Icons.auto_awesome_outlined,
        () => context.push('/chat'),
      ),
    ];
    return Row(
      children: [
        for (var i = 0; i < items.length; i++) ...[
          if (i > 0) const SizedBox(width: 10),
          Expanded(child: _QuickAccessTile(item: items[i])),
        ],
      ],
    );
  }
}

class _QuickItem {
  final String label;
  final IconData icon;
  final VoidCallback onTap;
  const _QuickItem(this.label, this.icon, this.onTap);
}

class _QuickAccessTile extends StatelessWidget {
  final _QuickItem item;
  const _QuickAccessTile({required this.item});

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AdaptiveColors.surface(context),
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: item.onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          constraints: const BoxConstraints(minHeight: 88),
          padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AdaptiveColors.divider(context)),
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(item.icon, color: AppColors.primary, size: 25),
              const SizedBox(height: 7),
              Text(
                item.label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: AdaptiveColors.textPrimary(context),
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _SectionHeading extends StatelessWidget {
  final String title;
  final String? actionLabel;
  final VoidCallback? onAction;
  const _SectionHeading({required this.title, this.actionLabel, this.onAction});

  @override
  Widget build(BuildContext context) => Row(
    children: [
      Expanded(
        child: Text(
          title,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
          ),
        ),
      ),
      if (actionLabel != null)
        TextButton.icon(
          onPressed: onAction,
          iconAlignment: IconAlignment.end,
          icon: const Icon(Icons.arrow_forward_rounded, size: 16),
          label: Text(actionLabel!),
          style: TextButton.styleFrom(
            foregroundColor: AppColors.primary,
            visualDensity: VisualDensity.compact,
            padding: const EdgeInsets.symmetric(horizontal: 4),
          ),
        ),
    ],
  );
}

class _SubjectRow extends StatelessWidget {
  final List<Subject> subjects;
  final Map<String, dynamic> attemptedTopics;
  const _SubjectRow({required this.subjects, required this.attemptedTopics});

  @override
  Widget build(BuildContext context) {
    if (subjects.isEmpty) {
      return const _EmptyPanel(
        message: 'Subjects are loading. Please check back in a moment.',
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final columns = constraints.maxWidth >= 580 ? 3 : 2;
        const spacing = 12.0;
        final cardWidth =
            (constraints.maxWidth - spacing * (columns - 1)) / columns;
        return Wrap(
          spacing: spacing,
          runSpacing: spacing,
          children: [
            for (final subject in subjects)
              SizedBox(
                width: cardWidth,
                child: _SubjectTile(
                  subject: subject,
                  attemptedCount: subject.chapters
                      .expand((chapter) => chapter.topics)
                      .where((topic) => attemptedTopics.containsKey(topic.id))
                      .length,
                ),
              ),
          ],
        );
      },
    );
  }
}

class _SubjectTile extends StatelessWidget {
  final Subject subject;
  final int attemptedCount;
  const _SubjectTile({required this.subject, required this.attemptedCount});

  @override
  Widget build(BuildContext context) {
    final accent = SubjectColors.of(subject.name);
    final icon = switch (subject.name.toLowerCase()) {
      'botany' => Icons.eco_outlined,
      'zoology' => Icons.pets_outlined,
      'general biology' => Icons.biotech_outlined,
      'chemistry' => Icons.science_outlined,
      'physics' => Icons.bolt_outlined,
      _ => Icons.menu_book_outlined,
    };
    return Material(
      color: AdaptiveColors.surface(context),
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: () => context.push(
          '/subjects/${subject.id}?subjectName=${Uri.encodeComponent(subject.name)}',
        ),
        borderRadius: BorderRadius.circular(17),
        child: Container(
          constraints: const BoxConstraints(minHeight: 116),
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: AdaptiveColors.divider(context)),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                width: 34,
                height: 34,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(11),
                ),
                child: Icon(icon, size: 20, color: accent),
              ),
              Text(
                subject.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(
                  context,
                ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 3),
              Text(
                attemptedCount == 0
                    ? '${subject.chapters.length} chapters'
                    : '$attemptedCount topics practiced',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  color: AdaptiveColors.textSecondary(context),
                  letterSpacing: 0,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _TodayPlanCard extends StatelessWidget {
  final int? commitmentMinutes;
  final int? target;
  final int completed;
  final LearningRecommendation? recommendation;
  const _TodayPlanCard({
    required this.commitmentMinutes,
    required this.target,
    required this.completed,
    required this.recommendation,
  });

  @override
  Widget build(BuildContext context) {
    final hasGoal = commitmentMinutes != null && target != null;
    final percent = hasGoal && target! > 0
        ? (completed / target!).clamp(0.0, 1.0)
        : 0.0;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 38,
                  height: 38,
                  decoration: BoxDecoration(
                    color: AppColors.primarySoft,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Icon(
                    Icons.event_note_outlined,
                    color: AppColors.primary,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Today's plan",
                        style: Theme.of(context).textTheme.titleMedium,
                      ),
                      Text(
                        hasGoal
                            ? '$commitmentMinutes minutes · at your pace'
                            : 'Make a little room for learning',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AdaptiveColors.textSecondary(context),
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Edit study plan',
                  onPressed: () => context.push('/study-plan'),
                  icon: const Icon(Icons.tune_rounded),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (hasGoal) ...[
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '$completed of $target questions',
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  Text(
                    '${(percent * 100).round()}%',
                    style: Theme.of(
                      context,
                    ).textTheme.labelLarge?.copyWith(color: AppColors.primary),
                  ),
                ],
              ),
              const SizedBox(height: 9),
              ClipRRect(
                borderRadius: AppRadius.fullAll,
                child: LinearProgressIndicator(
                  value: percent,
                  minHeight: 9,
                  backgroundColor: AppColors.primarySoft,
                  color: AppColors.primary,
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => context.push('/study-plan'),
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                child: const Text('View study plan'),
              ),
            ] else ...[
              Text(
                recommendation == null
                    ? 'Choose how much time you want to study each day. You can change it any time.'
                    : 'Your next focus is ${recommendation!.topicName}. Set a daily commitment to build a steady routine.',
                style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                  color: AdaptiveColors.textSecondary(context),
                  height: 1.4,
                ),
              ),
              const SizedBox(height: 10),
              Align(
                alignment: Alignment.centerLeft,
                child: OutlinedButton.icon(
                  onPressed: () => context.push('/study-plan'),
                  icon: const Icon(Icons.arrow_forward_rounded, size: 18),
                  label: const Text('Set up my plan'),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _DueReviewCard extends StatelessWidget {
  final int count;
  const _DueReviewCard({required this.count});

  @override
  Widget build(BuildContext context) => Card(
    child: InkWell(
      onTap: () => context.go('/study?section=review'),
      borderRadius: AppRadius.lgAll,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            const Icon(Icons.replay_rounded, color: AppColors.primary),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$count cards ready to review',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  Text(
                    'A short review helps these concepts stick.',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const Icon(Icons.chevron_right_rounded),
          ],
        ),
      ),
    ),
  );
}

class _ProgressSnapshot extends StatelessWidget {
  final double accuracy;
  final int attempted;
  final VoidCallback onTap;
  const _ProgressSnapshot({
    required this.accuracy,
    required this.attempted,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Card(
    color: AdaptiveColors.surface(context),
    child: InkWell(
      onTap: onTap,
      borderRadius: AppRadius.lgAll,
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            const Icon(
              Icons.insights_outlined,
              color: AppColors.primary,
              size: 25,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Your progress',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  Text(
                    'Across $attempted questions attempted',
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Text(
              '${accuracy.toStringAsFixed(0)}%',
              style: Theme.of(context).textTheme.titleLarge?.copyWith(
                color: AppColors.primary,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.chevron_right_rounded),
          ],
        ),
      ),
    ),
  );
}

class _ResumeMockCard extends ConsumerWidget {
  final dynamic checkpoint;
  const _ResumeMockCard({required this.checkpoint});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final answered = checkpoint.answersByIndex.values
        .where((answer) => answer != null && answer.isNotEmpty)
        .length;
    final total = checkpoint.sectionQuestions.fold<int>(
      0,
      (sum, questions) => sum + questions.length,
    );
    final minutes = (checkpoint.remainingSecondsAt(DateTime.now()) / 60).ceil();
    return Card(
      color: AdaptiveColors.surface(context),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
        leading: const Icon(
          Icons.play_circle_outline_rounded,
          color: AppColors.primary,
          size: 28,
        ),
        title: const Text('Continue your mock'),
        subtitle: Text(
          '$answered of $total answered · about $minutes min left',
        ),
        trailing: const Icon(Icons.chevron_right_rounded),
        onTap: () async {
          final questions = ref.read(allQuestionsProvider).valueOrNull ?? [];
          final pool = ExamEngineService.validatePool(questions);
          context.push(
            '/cbt',
            extra: {
              'config': checkpoint.config,
              'questionPool': pool,
              'resumeCheckpoint': checkpoint,
            },
          );
        },
      ),
    );
  }
}

class _EmptyPanel extends StatelessWidget {
  final String message;
  const _EmptyPanel({required this.message});

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.all(16),
    decoration: BoxDecoration(
      color: AdaptiveColors.surface(context),
      borderRadius: AppRadius.lgAll,
      border: Border.all(color: AdaptiveColors.divider(context)),
    ),
    child: Text(message, style: Theme.of(context).textTheme.bodyMedium),
  );
}
