import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/providers/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import 'package:go_router/go_router.dart';

class TopicBrowserScreen extends ConsumerWidget {
  final String subjectId;
  final String subjectName;

  const TopicBrowserScreen({
    super.key,
    required this.subjectId,
    required this.subjectName,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedBatch = ref.watch(userPreferencesProvider).batch;
    final activeBatch =
        selectedBatch == 'Class 11' || selectedBatch == 'Class 12'
        ? selectedBatch
        : null;
    final chapters = ref
        .watch(chaptersProvider(subjectId))
        .where(
          (chapter) => activeBatch == null || chapter.classLevel == activeBatch,
        )
        .toList();
    final syllabusLabel = activeBatch ?? 'Dropper · Classes 11 & 12';

    return Scaffold(
      backgroundColor: AdaptiveColors.background(context),
      appBar: AppBar(
        title: Text(subjectName),
        elevation: 0,
        backgroundColor: Colors.transparent,
        iconTheme: IconThemeData(color: AdaptiveColors.textPrimary(context)),
        titleTextStyle: TextStyle(
          color: AdaptiveColors.textPrimary(context),
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
      ),
      body: chapters.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.book_outlined,
                    size: 64,
                    color: AdaptiveColors.textSecondary(
                      context,
                    ).withValues(alpha: 0.4),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    'No chapters available',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AdaptiveColors.textSecondary(context),
                    ),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: chapters.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 12),
                    child: Row(
                      children: [
                        Icon(
                          Icons.school_outlined,
                          size: 18,
                          color: AdaptiveColors.textSecondary(context),
                        ),
                        const SizedBox(width: 8),
                        Text(
                          '$syllabusLabel · ${chapters.length} chapters',
                          style: Theme.of(context).textTheme.labelLarge
                              ?.copyWith(
                                color: AdaptiveColors.textSecondary(context),
                              ),
                        ),
                      ],
                    ),
                  );
                }
                final chapter = chapters[index - 1];
                return Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: Card(
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    elevation: 0,
                    color: AdaptiveColors.surface(context),
                    child: ExpansionTile(
                      title: Row(
                        children: [
                          Flexible(
                            child: Text(
                              chapter.name,
                              style: Theme.of(context).textTheme.titleMedium
                                  ?.copyWith(
                                    fontWeight: FontWeight.w600,
                                    letterSpacing: 0.2,
                                    color: AdaptiveColors.textPrimary(context),
                                  ),
                            ),
                          ),
                          if (chapter.isRemovedFromSyllabus) ...[
                            const SizedBox(width: 8),
                            const _RemovedFromSyllabusBadge(),
                          ],
                        ],
                      ),
                      subtitle: Padding(
                        padding: const EdgeInsets.only(top: 4),
                        child: Row(
                          children: [
                            Icon(
                              Icons.topic,
                              size: 14,
                              color: AdaptiveColors.textSecondary(context),
                            ),
                            const SizedBox(width: 4),
                            Text(
                              chapter.topics.isEmpty
                                  ? 'Syllabus chapter'
                                  : '${chapter.topics.length} topics',
                              style: Theme.of(context).textTheme.labelSmall
                                  ?.copyWith(
                                    color: AdaptiveColors.textSecondary(
                                      context,
                                    ),
                                  ),
                            ),
                          ],
                        ),
                      ),
                      collapsedBackgroundColor: Colors.transparent,
                      backgroundColor: Colors.transparent,
                      iconColor: AppColors.primary,
                      collapsedIconColor: AdaptiveColors.textSecondary(context),
                      children: [
                        Padding(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          child: Column(
                            children: [
                              if (chapter.topics.isEmpty)
                                Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: Align(
                                    alignment: Alignment.centerLeft,
                                    child: Text(
                                      'This chapter is on your syllabus. Topic lessons are not available yet.',
                                      style: Theme.of(context)
                                          .textTheme
                                          .bodySmall
                                          ?.copyWith(
                                            color: AdaptiveColors.textSecondary(
                                              context,
                                            ),
                                          ),
                                    ),
                                  ),
                                ),
                              ...chapter.topics.map((topic) {
                                final topicQuestions =
                                    ref
                                        .watch(
                                          questionsForTopicProvider(topic.id),
                                        )
                                        .valueOrNull ??
                                    [];
                                final progress = ref
                                    .watch(userProgressProvider)
                                    .topicProgress[topic.id];
                                final isCompleted =
                                    progress?.isCompleted ?? false;
                                final accuracy = progress?.accuracy ?? 0;

                                return Padding(
                                  padding: const EdgeInsets.only(bottom: 12),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: AdaptiveColors.background(context),
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: AppColors.primary.withValues(
                                          alpha: 0.2,
                                        ),
                                      ),
                                    ),
                                    child: Material(
                                      color: Colors.transparent,
                                      child: InkWell(
                                        onTap: () {
                                          context.push(
                                            '/topic/${topic.id}?subjectName=${Uri.encodeComponent(subjectName)}&chapterName=${Uri.encodeComponent(chapter.name)}',
                                          );
                                        },
                                        borderRadius: BorderRadius.circular(12),
                                        child: Padding(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 12,
                                            vertical: 12,
                                          ),
                                          child: Row(
                                            children: [
                                              // Leading icon
                                              Container(
                                                width: 40,
                                                height: 40,
                                                decoration: BoxDecoration(
                                                  shape: BoxShape.circle,
                                                  color: isCompleted
                                                      ? AppColors.primary
                                                            .withValues(
                                                              alpha: 0.2,
                                                            )
                                                      : AdaptiveColors.outlineVariant(
                                                          context,
                                                        ),
                                                ),
                                                child: Center(
                                                  child: isCompleted
                                                      ? const Icon(
                                                          Icons.check_circle,
                                                          color:
                                                              AppColors.primary,
                                                          size: 24,
                                                        )
                                                      : Text(
                                                          topicQuestions.length
                                                              .toString(),
                                                          style: TextStyle(
                                                            fontSize: 14,
                                                            fontWeight:
                                                                FontWeight.bold,
                                                            color:
                                                                AdaptiveColors.textPrimary(
                                                                  context,
                                                                ),
                                                          ),
                                                        ),
                                                ),
                                              ),
                                              const SizedBox(width: 12),
                                              // Title and subtitle
                                              Expanded(
                                                child: Column(
                                                  crossAxisAlignment:
                                                      CrossAxisAlignment.start,
                                                  children: [
                                                    Text(
                                                      topic.name,
                                                      style: Theme.of(context)
                                                          .textTheme
                                                          .bodyMedium
                                                          ?.copyWith(
                                                            fontWeight:
                                                                FontWeight.w600,
                                                            color:
                                                                AdaptiveColors.textPrimary(
                                                                  context,
                                                                ),
                                                          ),
                                                      maxLines: 1,
                                                      overflow:
                                                          TextOverflow.ellipsis,
                                                    ),
                                                    const SizedBox(height: 4),
                                                    Row(
                                                      children: [
                                                        Icon(
                                                          Icons
                                                              .help_outline_rounded,
                                                          size: 12,
                                                          color:
                                                              AdaptiveColors.textPrimary(
                                                                context,
                                                              ),
                                                        ),
                                                        const SizedBox(
                                                          width: 4,
                                                        ),
                                                        Text(
                                                          '${topicQuestions.length} questions',
                                                          style: Theme.of(context)
                                                              .textTheme
                                                              .labelSmall
                                                              ?.copyWith(
                                                                color:
                                                                    AdaptiveColors.textPrimary(
                                                                      context,
                                                                    ),
                                                              ),
                                                        ),
                                                      ],
                                                    ),
                                                  ],
                                                ),
                                              ),
                                              // Accuracy badge
                                              if (accuracy > 0)
                                                Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                        horizontal: 10,
                                                        vertical: 6,
                                                      ),
                                                  decoration: BoxDecoration(
                                                    color: accuracy >= 70
                                                        ? AppColors.primary
                                                              .withValues(
                                                                alpha: 0.15,
                                                              )
                                                        : AdaptiveColors.outlineVariant(
                                                            context,
                                                          ),
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          20,
                                                        ),
                                                    border: Border.all(
                                                      color: accuracy >= 70
                                                          ? AppColors.primary
                                                                .withValues(
                                                                  alpha: 0.3,
                                                                )
                                                          : AdaptiveColors.outline(
                                                              context,
                                                            ),
                                                    ),
                                                  ),
                                                  child: Text(
                                                    '${accuracy.toStringAsFixed(0)}%',
                                                    style: TextStyle(
                                                      fontSize: 12,
                                                      color: accuracy >= 70
                                                          ? AppColors.primary
                                                          : AdaptiveColors.textSecondary(
                                                              context,
                                                            ),
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                ),
                                              const SizedBox(width: 8),
                                              // Trailing arrow
                                              Icon(
                                                Icons.chevron_right,
                                                color:
                                                    AdaptiveColors.textSecondary(
                                                      context,
                                                    ),
                                                size: 20,
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              }),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

/// Marks a chapter that the rationalised NCERT syllabus dropped.
///
/// The chapter stays in the app because older PYQs still reference it, but no
/// current textbook chapter exists, so `NcertBookCatalog.entryFor` returns null
/// and the "read the chapter" action stays hidden.
class _RemovedFromSyllabusBadge extends StatelessWidget {
  const _RemovedFromSyllabusBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: AppColors.warningLight,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        'Not in current NCERT',
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: AppColors.warning,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
