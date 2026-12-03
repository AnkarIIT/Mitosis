import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/models/subject_model.dart';
import '../../../core/providers/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/tokens.dart';
import '../../../core/widgets/mitos_loading.dart';

enum _SubjectMode { notes, practice, mcqs, revision }

class SubjectDetailScreen extends ConsumerStatefulWidget {
  final String subjectId;
  final String subjectName;

  const SubjectDetailScreen({
    super.key,
    required this.subjectId,
    required this.subjectName,
  });

  @override
  ConsumerState<SubjectDetailScreen> createState() =>
      _SubjectDetailScreenState();
}

class _SubjectDetailScreenState extends ConsumerState<SubjectDetailScreen> {
  _SubjectMode _mode = _SubjectMode.notes;
  String _classFilter = 'All';

  @override
  Widget build(BuildContext context) {
    final subject = ref.watch(subjectByIdProvider(widget.subjectId));
    final batch = ref.watch(userPreferencesProvider).batch;
    final lockedClass = batch == 'Class 11' || batch == 'Class 12'
        ? batch
        : null;
    final activeClassFilter = lockedClass ?? _classFilter;
    final progress = ref.watch(userProgressProvider).topicProgress;
    final needsQuestionCounts =
        _mode == _SubjectMode.practice || _mode == _SubjectMode.mcqs;
    final questionBank = needsQuestionCounts
        ? ref.watch(allQuestionsProvider)
        : null;

    if (subject == null) {
      return Scaffold(
        appBar: AppBar(title: Text(widget.subjectName)),
        body: const Center(child: Text('This subject is not available.')),
      );
    }

    final topicCount = subject.chapters.fold<int>(
      0,
      (total, chapter) => total + chapter.topics.length,
    );
    final attemptedTopics = subject.chapters
        .expand((chapter) => chapter.topics)
        .where((topic) => progress.containsKey(topic.id))
        .length;
    final questionCounts = <String, int>{};
    for (final question in questionBank?.valueOrNull ?? const []) {
      questionCounts.update(
        question.topicId,
        (count) => count + 1,
        ifAbsent: () => 1,
      );
    }

    return Scaffold(
      backgroundColor: AdaptiveColors.background(context),
      appBar: AppBar(
        title: const Text('Study'),
        actions: [
          IconButton(
            tooltip: 'Search study content',
            onPressed: () => context.go('/study?section=learn'),
            icon: const Icon(Icons.search_rounded),
          ),
        ],
      ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: CustomScrollView(
            slivers: [
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 8, 20, 28),
                sliver: SliverList.list(
                  children: [
                    _SubjectHero(
                      subject: subject,
                      chapterCount: subject.chapters.length,
                      topicCount: topicCount,
                      attemptedTopics: attemptedTopics,
                    ),
                    const SizedBox(height: 24),
                    Text(
                      'Explore chapters',
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Choose a chapter, then study its topics at your pace.',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AdaptiveColors.textSecondary(context),
                      ),
                    ),
                    const SizedBox(height: 16),
                    _ModeSelector(
                      selected: _mode,
                      onChanged: (mode) => setState(() => _mode = mode),
                    ),
                    const SizedBox(height: 12),
                    if (lockedClass == null)
                      SegmentedButton<String>(
                        segments: const [
                          ButtonSegment(
                            value: 'All',
                            label: Text('All classes'),
                          ),
                          ButtonSegment(
                            value: 'Class 11',
                            label: Text('Class 11'),
                          ),
                          ButtonSegment(
                            value: 'Class 12',
                            label: Text('Class 12'),
                          ),
                        ],
                        selected: {_classFilter},
                        showSelectedIcon: false,
                        onSelectionChanged: (selection) =>
                            setState(() => _classFilter = selection.first),
                      )
                    else
                      Align(
                        alignment: Alignment.centerLeft,
                        child: Chip(
                          avatar: const Icon(Icons.school_outlined, size: 18),
                          label: Text('$lockedClass syllabus'),
                        ),
                      ),
                    const SizedBox(height: 18),
                    if (_mode == _SubjectMode.revision && attemptedTopics == 0)
                      _EmptyRevisionState(subjectName: widget.subjectName)
                    else if ((_mode == _SubjectMode.practice ||
                            _mode == _SubjectMode.mcqs) &&
                        (questionBank?.isLoading ?? false))
                      const Padding(
                        padding: EdgeInsets.all(32),
                        child: Center(
                          child: MitosLoading(
                            label: 'Loading questions',
                            size: 38,
                          ),
                        ),
                      )
                    else
                      _ChapterList(
                        subject: subject,
                        mode: _mode,
                        classFilter: activeClassFilter,
                        progress: progress,
                        questionCounts: questionCounts,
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

class _SubjectHero extends StatelessWidget {
  final Subject subject;
  final int chapterCount;
  final int topicCount;
  final int attemptedTopics;

  const _SubjectHero({
    required this.subject,
    required this.chapterCount,
    required this.topicCount,
    required this.attemptedTopics,
  });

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
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AdaptiveColors.surface(context),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: AdaptiveColors.divider(context)),
        boxShadow: AppShadows.card(AdaptiveColors.isDark(context)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 52,
                height: 52,
                decoration: BoxDecoration(
                  color: accent.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(17),
                ),
                child: Icon(icon, color: accent, size: 28),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      subject.name,
                      style: Theme.of(context).textTheme.headlineSmall
                          ?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    Text(
                      subject.description ?? 'NEET study library',
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                        color: AdaptiveColors.textSecondary(context),
                      ),
                    ),
                  ],
                ),
              ),
              Icon(Icons.arrow_outward_rounded, color: accent),
            ],
          ),
          const SizedBox(height: 20),
          Row(
            children: [
              _HeroMetric(value: '$chapterCount', label: 'Chapters'),
              _HeroDivider(),
              _HeroMetric(value: '$topicCount', label: 'Topics'),
              _HeroDivider(),
              _HeroMetric(value: '$attemptedTopics', label: 'Practiced'),
            ],
          ),
        ],
      ),
    );
  }
}

class _HeroMetric extends StatelessWidget {
  final String value;
  final String label;
  const _HeroMetric({required this.value, required this.label});

  @override
  Widget build(BuildContext context) => Expanded(
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          value,
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
            color: AppColors.primary,
            fontWeight: FontWeight.w700,
          ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
            color: AdaptiveColors.textSecondary(context),
            letterSpacing: 0,
          ),
        ),
      ],
    ),
  );
}

class _HeroDivider extends StatelessWidget {
  @override
  Widget build(BuildContext context) => Container(
    width: 1,
    height: 34,
    margin: const EdgeInsets.symmetric(horizontal: 12),
    color: AdaptiveColors.divider(context),
  );
}

class _ModeSelector extends StatelessWidget {
  final _SubjectMode selected;
  final ValueChanged<_SubjectMode> onChanged;
  const _ModeSelector({required this.selected, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    const modes = [
      (_SubjectMode.notes, 'Notes'),
      (_SubjectMode.practice, 'Practice'),
      (_SubjectMode.mcqs, 'MCQs'),
      (_SubjectMode.revision, 'Revision'),
    ];
    return Container(
      padding: const EdgeInsets.all(5),
      decoration: BoxDecoration(
        color: AdaptiveColors.surfaceWarm(context),
        borderRadius: BorderRadius.circular(AppRadius.full),
      ),
      child: Row(
        children: [
          for (final (mode, label) in modes)
            Expanded(
              child: _ModeButton(
                label: label,
                selected: selected == mode,
                onTap: () => onChanged(mode),
              ),
            ),
        ],
      ),
    );
  }
}

class _ModeButton extends StatelessWidget {
  final String label;
  final bool selected;
  final VoidCallback onTap;
  const _ModeButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    child: Material(
      color: selected ? AppColors.primary : Colors.transparent,
      borderRadius: AppRadius.fullAll,
      child: InkWell(
        onTap: onTap,
        borderRadius: AppRadius.fullAll,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 42),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: Theme.of(context).textTheme.labelMedium?.copyWith(
                  color: selected
                      ? Colors.white
                      : AdaptiveColors.textSecondary(context),
                  fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
                ),
              ),
            ),
          ),
        ),
      ),
    ),
  );
}

class _ChapterList extends StatelessWidget {
  final Subject subject;
  final _SubjectMode mode;
  final String classFilter;
  final Map<String, dynamic> progress;
  final Map<String, int> questionCounts;
  const _ChapterList({
    required this.subject,
    required this.mode,
    required this.classFilter,
    required this.progress,
    required this.questionCounts,
  });

  @override
  Widget build(BuildContext context) {
    final chapters = subject.chapters.where((chapter) {
      if (classFilter != 'All' && chapter.classLevel != classFilter) {
        return false;
      }
      if (mode == _SubjectMode.revision) {
        return chapter.topics.any((topic) => progress.containsKey(topic.id));
      }
      if (mode == _SubjectMode.practice || mode == _SubjectMode.mcqs) {
        return chapter.topics.any(
          (topic) =>
              (questionCounts[topic.id] ?? topic.questionCount) > 0 ||
              progress.containsKey(topic.id),
        );
      }
      return true;
    }).toList();

    if (chapters.isEmpty) {
      return _EmptyModeState(mode: mode, subjectName: subject.name);
    }

    return Column(
      children: [
        for (final chapter in chapters) ...[
          if (chapter.topics.isEmpty)
            Card(
              child: ListTile(
                leading: const Icon(Icons.menu_book_outlined),
                title: Text(chapter.name),
                subtitle: Text(
                  '${chapter.classLevel ?? 'NEET'} · Chapter index',
                ),
                enabled: false,
              ),
            )
          else
            _ChapterCard(
              chapter: chapter,
              subjectName: subject.name,
              mode: mode,
              progress: progress,
              questionCounts: questionCounts,
            ),
          const SizedBox(height: 10),
        ],
      ],
    );
  }
}

class _ChapterCard extends StatelessWidget {
  final Chapter chapter;
  final String subjectName;
  final _SubjectMode mode;
  final Map<String, dynamic> progress;
  final Map<String, int> questionCounts;
  const _ChapterCard({
    required this.chapter,
    required this.subjectName,
    required this.mode,
    required this.progress,
    required this.questionCounts,
  });

  @override
  Widget build(BuildContext context) {
    final topics = chapter.topics.where((topic) {
      if (mode == _SubjectMode.revision) return progress.containsKey(topic.id);
      if (mode == _SubjectMode.practice || mode == _SubjectMode.mcqs) {
        return (questionCounts[topic.id] ?? topic.questionCount) > 0 ||
            progress.containsKey(topic.id);
      }
      return true;
    }).toList();
    if (topics.isEmpty) return const SizedBox.shrink();

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 3),
          childrenPadding: const EdgeInsets.fromLTRB(14, 0, 14, 12),
          leading: Container(
            width: 42,
            height: 42,
            decoration: BoxDecoration(
              color: AppColors.primarySoft,
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.description_outlined,
              color: AppColors.primary,
            ),
          ),
          title: Text(
            chapter.name,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          subtitle: Text(
            '${topics.length} ${topics.length == 1 ? 'topic' : 'topics'}${chapter.classLevel == null ? '' : ' · ${chapter.classLevel}'}',
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: AdaptiveColors.textSecondary(context),
            ),
          ),
          children: [
            for (final topic in topics)
              _TopicListTile(
                topic: topic,
                chapter: chapter,
                subjectName: subjectName,
                mode: mode,
                topicProgress: progress[topic.id],
                availableQuestions:
                    questionCounts[topic.id] ?? topic.questionCount,
              ),
          ],
        ),
      ),
    );
  }
}

class _TopicListTile extends StatelessWidget {
  final Topic topic;
  final Chapter chapter;
  final String subjectName;
  final _SubjectMode mode;
  final dynamic topicProgress;
  final int availableQuestions;
  const _TopicListTile({
    required this.topic,
    required this.chapter,
    required this.subjectName,
    required this.mode,
    required this.topicProgress,
    required this.availableQuestions,
  });

  @override
  Widget build(BuildContext context) {
    final hasQuestions = availableQuestions > 0;
    final subtitle = topicProgress != null
        ? '${topicProgress.questionsAttempted} attempted · ${topicProgress.accuracy.toStringAsFixed(0)}% accuracy'
        : hasQuestions
        ? '$availableQuestions questions available'
        : 'Topic overview';
    final topicLabel = topic.name == 'Overview' ? chapter.name : topic.name;
    return ListTile(
      dense: false,
      contentPadding: const EdgeInsets.symmetric(horizontal: 4),
      leading: Icon(
        topicProgress != null
            ? Icons.check_circle_outline_rounded
            : Icons.circle_outlined,
        color: topicProgress != null
            ? AppColors.primary
            : AdaptiveColors.textSecondary(context),
        size: 21,
      ),
      title: Text(topicLabel, maxLines: 2, overflow: TextOverflow.ellipsis),
      subtitle: Text(subtitle),
      trailing: const Icon(Icons.chevron_right_rounded),
      onTap: () {
        final canStart =
            hasQuestions &&
            (mode == _SubjectMode.practice || mode == _SubjectMode.mcqs);
        if (canStart) {
          context.push(
            '/quiz?topicId=${Uri.encodeComponent(topic.id)}'
            '&topicName=${Uri.encodeComponent(topicLabel)}'
            '&subject=${Uri.encodeComponent(subjectName)}',
          );
        } else if (mode == _SubjectMode.revision) {
          context.go('/study?section=review');
        } else {
          context.push(
            '/topic/${topic.id}?subjectName=${Uri.encodeComponent(subjectName)}'
            '&chapterName=${Uri.encodeComponent(chapter.name)}',
          );
        }
      },
    );
  }
}

class _EmptyModeState extends StatelessWidget {
  final _SubjectMode mode;
  final String subjectName;
  const _EmptyModeState({required this.mode, required this.subjectName});

  @override
  Widget build(BuildContext context) => _EmptyPanel(
    icon: mode == _SubjectMode.revision
        ? Icons.replay_rounded
        : Icons.quiz_outlined,
    title: mode == _SubjectMode.revision
        ? 'Your revision list is empty'
        : 'No questions listed here yet',
    message: mode == _SubjectMode.revision
        ? 'Practice a few $subjectName topics and your review list will build from your study history.'
        : 'You can still explore chapter notes and topic summaries.',
  );
}

class _EmptyRevisionState extends StatelessWidget {
  final String subjectName;
  const _EmptyRevisionState({required this.subjectName});

  @override
  Widget build(BuildContext context) => _EmptyPanel(
    icon: Icons.auto_stories_outlined,
    title: 'Revision follows your study history',
    message:
        'Practice a topic in $subjectName first. Topics you have studied will appear in this view.',
  );
}

class _EmptyPanel extends StatelessWidget {
  final IconData icon;
  final String title;
  final String message;
  const _EmptyPanel({
    required this.icon,
    required this.title,
    required this.message,
  });

  @override
  Widget build(BuildContext context) => Card(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: Column(
        children: [
          Icon(icon, size: 28, color: AppColors.primary),
          const SizedBox(height: 10),
          Text(
            title,
            textAlign: TextAlign.center,
            style: Theme.of(
              context,
            ).textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 5),
          Text(
            message,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.bodySmall,
          ),
        ],
      ),
    ),
  );
}
