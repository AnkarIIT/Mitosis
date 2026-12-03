import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/providers/providers.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_theme.dart';
import 'package:go_router/go_router.dart';

class SubjectsTab extends ConsumerWidget {
  const SubjectsTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final batch = ref.watch(userPreferencesProvider).batch;
    final visibleBatch = batch == 'Class 11' || batch == 'Class 12'
        ? batch!
        : 'Dropper';
    final subjects = ref.watch(subjectCatalogByBatchProvider(visibleBatch));

    return Scaffold(
      backgroundColor: AdaptiveColors.background(context),
      appBar: AppBar(
        title: const Text('Subjects'),
        elevation: 0,
        backgroundColor: Colors.transparent,
        iconTheme: IconThemeData(color: AdaptiveColors.textPrimary(context)),
        titleTextStyle: TextStyle(
          color: AdaptiveColors.textPrimary(context),
          fontSize: 20,
          fontWeight: FontWeight.bold,
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () {
              context.go('/study?section=learn');
            },
          ),
        ],
      ),
      body: subjects.isEmpty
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
                    'No subjects available',
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      color: AdaptiveColors.textSecondary(context),
                    ),
                  ),
                ],
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                childAspectRatio: 1.2,
              ),
              itemCount: subjects.length,
              itemBuilder: (context, index) {
                final subject = subjects[index];
                final subjectStats = ref.watch(
                  subjectStatsProvider(
                    subject.id == 'botany' ||
                            subject.id == 'zoology' ||
                            subject.id == 'general_bio'
                        ? 'Biology'
                        : subject.name,
                  ),
                );
                final accuracy = subjectStats['accuracy'] as double;
                final chapterCount = subject.chapters.length;

                return Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: () {
                      context.push(
                        '/subjects/${subject.id}',
                        extra: {'subjectName': subject.name},
                      );
                    },
                    borderRadius: BorderRadius.circular(16),
                    child: Container(
                      decoration: BoxDecoration(
                        color: AdaptiveColors.surface(context),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                          color: AdaptiveColors.divider(context),
                        ),
                      ),
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Container(
                                      width: 42,
                                      height: 42,
                                      decoration: BoxDecoration(
                                        color: _getSubjectColor(
                                          subject.id,
                                        ).withValues(alpha: 0.12),
                                        borderRadius: BorderRadius.circular(14),
                                      ),
                                      child: Icon(
                                        _getSubjectIcon(subject.id),
                                        color: _getSubjectColor(subject.id),
                                      ),
                                    ),
                                    const SizedBox(height: 8),
                                    Text(
                                      subject.name,
                                      style: Theme.of(context)
                                          .textTheme
                                          .titleLarge
                                          ?.copyWith(
                                            color: AdaptiveColors.textPrimary(
                                              context,
                                            ),
                                            fontWeight: FontWeight.bold,
                                          ),
                                    ),
                                  ],
                                ),
                              ),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 10,
                                      vertical: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: _getSubjectColor(
                                        subject.id,
                                      ).withValues(alpha: 0.12),
                                      borderRadius: BorderRadius.circular(20),
                                    ),
                                    child: Text(
                                      '$accuracy%',
                                      style: TextStyle(
                                        color: _getSubjectColor(subject.id),
                                        fontWeight: FontWeight.bold,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    '$chapterCount chapters',
                                    style: TextStyle(
                                      color: AdaptiveColors.textSecondary(
                                        context,
                                      ),
                                      fontSize: 11,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }

  Color _getSubjectColor(String subjectId) {
    switch (subjectId.toLowerCase()) {
      case 'biology':
      case 'botany':
      case 'zoology':
      case 'general_bio':
        return AppColors.biologyAccent;
      case 'chemistry':
      case 'chem':
        return AppColors.chemistryAccent;
      case 'physics':
      case 'phys':
        return AppColors.physicsAccent;
      default:
        return AppColors.primary;
    }
  }

  IconData _getSubjectIcon(String subjectId) => switch (subjectId) {
    'phys' => Icons.bolt_rounded,
    'chem' => Icons.science_outlined,
    'botany' => Icons.eco_outlined,
    'zoology' => Icons.pets_outlined,
    'general_bio' => Icons.biotech_outlined,
    _ => Icons.menu_book_outlined,
  };
}
