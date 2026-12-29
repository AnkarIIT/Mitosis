import 'dart:convert';
import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/models/flashcard_model.dart';
import '../../core/providers/providers.dart';
import '../../core/theme/app_colors.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/tokens.dart';
import '../../core/widgets/app_button.dart';
import '../../core/widgets/app_card.dart';
import '../../core/widgets/mitos_loading.dart';
import 'create_flashcard_sheet.dart';
import 'flashcard_draft_provider.dart';

class FlashcardDashboardScreen extends ConsumerWidget {
  const FlashcardDashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final dueFlashcardsAsync = ref.watch(dueFlashcardsProvider);
    final allFlashcards = ref.watch(flashcardsProvider);
    final draft = ref.watch(flashcardDraftProvider);

    return Scaffold(
      backgroundColor: AdaptiveColors.background(context),
      appBar: AppBar(
        title: const Text('Flashcards'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Export Anki TSV',
            icon: const Icon(Icons.ios_share_rounded),
            onPressed: allFlashcards.isEmpty
                ? null
                : () => _exportAnki(context, allFlashcards),
          ),
        ],
      ),
      body: dueFlashcardsAsync.when(
        loading: () =>
            const Center(child: MitosLoading(label: 'Loading your cards')),
        error: (e, _) => Center(child: Text('Error loading flashcards: $e')),
        data: (dueCards) =>
            _buildContent(context, dueCards, allFlashcards, draft),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _openCreateSheet(context),
        icon: const Icon(Icons.add),
        label: const Text('Create Cards'),
      ),
    );
  }

  /// Opens the Create Flashcards sheet; on "Generate now" it hands the
  /// collected settings to the generation screen.
  Future<void> _openCreateSheet(BuildContext context) async {
    final request = await showCreateFlashcardSheet(context);
    if (!context.mounted || request == null) return;
    context.push('/flashcards/generate', extra: request);
  }

  Widget _buildContent(
    BuildContext context,
    List<Flashcard> dueCards,
    List<Flashcard> allCards,
    FlashcardDraft? draft,
  ) {
    final dueCount = dueCards.length;
    final totalCount = allCards.length;

    return RefreshIndicator(
      onRefresh: () async {
        // Providers will auto-refresh when we navigate back
      },
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          if (draft != null) ...[
            _resumeDraftCard(context, draft),
            const SizedBox(height: 16),
          ],
          // Stats Card
          AppCard(
            padding: const EdgeInsets.all(20),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: _StatItem(
                        label: 'Due Now',
                        value: '$dueCount',
                        color: AppColors.warning,
                        icon: Icons.schedule,
                      ),
                    ),
                    Container(
                      height: 40,
                      width: 1,
                      color: AdaptiveColors.divider(context),
                    ),
                    Expanded(
                      child: _StatItem(
                        label: 'Total Cards',
                        value: '$totalCount',
                        color: AppColors.primary,
                        icon: Icons.style,
                      ),
                    ),
                    Container(
                      height: 40,
                      width: 1,
                      color: AdaptiveColors.divider(context),
                    ),
                    Expanded(
                      child: _StatItem(
                        label: 'Not due',
                        value: '${totalCount - dueCount}',
                        color: AppColors.success,
                        icon: Icons.check_circle,
                      ),
                    ),
                  ],
                ),
                if (dueCount > 0) ...[
                  const SizedBox(height: 16),
                  AppButton(
                    label: 'Start Review ($dueCount cards)',
                    icon: Icons.play_arrow,
                    onPressed: () => context.push('/flashcards/study'),
                  ),
                ] else ...[
                  const SizedBox(height: 16),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.check_circle_outline_rounded,
                        color: AdaptiveColors.success(context),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        'All caught up',
                        style: TextStyle(
                          fontSize: 15,
                          fontWeight: FontWeight.w600,
                          color: AdaptiveColors.textSecondary(context),
                        ),
                      ),
                    ],
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 24),

          // Quick Actions
          Text(
            'Quick Actions',
            style: Theme.of(
              context,
            ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: AppCard(
                  onTap: () => _openCreateSheet(context),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Icon(
                        Icons.auto_awesome,
                        size: 32,
                        color: AppColors.primary,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Generate with AI',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Create from topics',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AdaptiveColors.textSecondary(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: AppCard(
                  onTap: () => context.push('/flashcards/study'),
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    children: [
                      Icon(
                        Icons.quiz_outlined,
                        size: 32,
                        color: AppColors.success,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Study Session',
                        style: Theme.of(context).textTheme.labelLarge,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Spaced repetition',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AdaptiveColors.textSecondary(context),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 24),

          // Subject Breakdown
          if (allCards.isNotEmpty) ...[
            Text(
              'Your decks',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            _buildDeckList(context, allCards, dueCards),
            const SizedBox(height: 24),
            Text(
              'By Subject',
              style: Theme.of(
                context,
              ).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 12),
            _buildSubjectBreakdown(context, allCards),
          ],
        ],
      ),
    );
  }

  /// Banner shown while a "Generate later" draft exists — tapping it reopens
  /// the sheet with every saved setting restored.
  Widget _resumeDraftCard(BuildContext context, FlashcardDraft draft) {
    final theme = Theme.of(context);
    final sourceLabel = draft.sourceMode == FlashcardDraftSource.files
        ? '${draft.filePaths.length} file${draft.filePaths.length == 1 ? '' : 's'}'
        : 'Pasted notes';
    return AppCard(
      onTap: () => _openCreateSheet(context),
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: AdaptiveColors.primaryContainer(context),
              borderRadius: AppRadius.mdAll,
            ),
            child: Icon(
              Icons.schedule_send_rounded,
              color: AdaptiveColors.primary(context),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Draft waiting · Resume setup',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '${draft.deckName.isEmpty ? 'Untitled deck' : draft.deckName} · '
                  '$sourceLabel · ${draft.density.defaultCount} cards · '
                  '${draft.difficulty.label}',
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: AdaptiveColors.textSecondary(context),
                  ),
                ),
              ],
            ),
          ),
          Icon(
            Icons.chevron_right_rounded,
            color: AdaptiveColors.textSecondary(context),
          ),
        ],
      ),
    );
  }

  Widget _buildDeckList(
    BuildContext context,
    List<Flashcard> cards,
    List<Flashcard> dueCards,
  ) {
    final decks = <String, List<Flashcard>>{};
    for (final card in cards) {
      final key = card.deckId.isEmpty ? 'legacy:${card.subject}' : card.deckId;
      decks.putIfAbsent(key, () => []).add(card);
    }
    return Column(
      children: decks.entries.map((entry) {
        final deckCards = entry.value;
        final first = deckCards.first;
        final dueCount = dueCards
            .where(
              (card) => entry.key.startsWith('legacy:')
                  ? card.deckId.isEmpty && card.subject == first.subject
                  : card.deckId == entry.key,
            )
            .length;
        return Card(
          margin: const EdgeInsets.only(bottom: 8),
          child: ListTile(
            leading: const Icon(Icons.collections_bookmark_outlined),
            title: Text(
              first.deckName.isEmpty
                  ? '${first.subject} cards'
                  : first.deckName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            subtitle: Text(
              '${deckCards.length} cards · ${first.subject}${dueCount > 0 ? ' · $dueCount due' : ''}',
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => context.push(
              '/flashcards/study',
              extra: first.deckId.isEmpty ? null : first.deckId,
            ),
          ),
        );
      }).toList(),
    );
  }

  Future<void> _exportAnki(BuildContext context, List<Flashcard> cards) async {
    final tsv = cards
        .map((card) {
          String clean(String value) => value
              .replaceAll('\t', ' ')
              .replaceAll('\r\n', '<br>')
              .replaceAll('\n', '<br>')
              .trim();
          final tags = [
            card.subject,
            if (card.deckName.isNotEmpty) card.deckName,
            if (card.chapterId.isNotEmpty) card.chapterId,
          ].map((tag) => tag.replaceAll(RegExp(r'\s+'), '_')).join(' ');
          return '${clean(card.front)}\t${clean(card.back)}\t$tags';
        })
        .join('\n');
    final safeName = cards.first.deckName.isEmpty
        ? 'mitos_flashcards'
        : cards.first.deckName
              .toLowerCase()
              .replaceAll(RegExp(r'[^a-z0-9]+'), '_')
              .replaceAll(RegExp(r'^_|_$'), '');
    try {
      final saved = await FilePicker.saveFile(
        fileName: '${safeName}_anki.tsv',
        bytes: Uint8List.fromList(utf8.encode(tsv)),
        mimeType: 'text/tab-separated-values',
        dialogTitle: 'Export flashcards for Anki',
        type: FileType.custom,
        allowedExtensions: const ['tsv'],
      );
      if (context.mounted && saved != null) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(const SnackBar(content: Text('Anki TSV exported.')));
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Could not export cards: $error')),
        );
      }
    }
  }

  Widget _buildSubjectBreakdown(BuildContext context, List<Flashcard> cards) {
    final subjectCounts = <String, int>{};
    for (final card in cards) {
      subjectCounts[card.subject] = (subjectCounts[card.subject] ?? 0) + 1;
    }

    final subjects = subjectCounts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));

    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: subjects.map((entry) {
        return Chip(
          label: Text('${entry.key} (${entry.value})'),
          avatar: CircleAvatar(
            radius: 10,
            backgroundColor: _getSubjectColor(entry.key),
          ),
        );
      }).toList(),
    );
  }

  Color _getSubjectColor(String subject) {
    switch (subject.toLowerCase()) {
      case 'physics':
        return SubjectColors.physics;
      case 'chemistry':
        return SubjectColors.chemistry;
      case 'biology':
      case 'botany':
      case 'zoology':
        return SubjectColors.biology;
      default:
        return AppColors.primary;
    }
  }
}

class _StatItem extends StatelessWidget {
  final String label;
  final String value;
  final Color color;
  final IconData icon;

  const _StatItem({
    required this.label,
    required this.value,
    required this.color,
    required this.icon,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Icon(icon, color: color, size: 24),
        const SizedBox(height: 4),
        Text(
          value,
          style: Theme.of(context).textTheme.headlineMedium?.copyWith(
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
        Text(
          label,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: AdaptiveColors.textSecondary(context),
          ),
        ),
      ],
    );
  }
}
