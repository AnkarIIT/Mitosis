import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme/app_theme.dart';

/// Footer widget for quiz screen with navigation buttons
class QuizFooter extends ConsumerWidget {
  final int currentIndex;
  final int totalQuestions;
  final bool isAnswered;
  final bool isLastQuestion;
  final bool isFlagged;
  final VoidCallback onPrevious;
  final VoidCallback onNext;
  final VoidCallback onFlagToggle;
  final VoidCallback onMarkForReviewAndNext;
  final VoidCallback onSubmit;
  final VoidCallback onPaletteToggle;

  const QuizFooter({
    super.key,
    required this.currentIndex,
    required this.totalQuestions,
    required this.isAnswered,
    required this.isLastQuestion,
    required this.isFlagged,
    required this.onPrevious,
    required this.onNext,
    required this.onFlagToggle,
    required this.onMarkForReviewAndNext,
    required this.onSubmit,
    required this.onPaletteToggle,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      decoration: BoxDecoration(
        color: theme.scaffoldBackgroundColor,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.05),
            blurRadius: 8,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Keep utility actions compact so the primary action never gets
          // squeezed on narrow phones.
          Row(
            children: [
              if (currentIndex > 0) ...[
                IconButton(
                  tooltip: 'Previous question',
                  onPressed: onPrevious,
                  style: IconButton.styleFrom(
                    minimumSize: const Size(48, 48),
                    side: BorderSide(color: AdaptiveColors.divider(context)),
                  ),
                  icon: const Icon(Icons.chevron_left_rounded),
                ),
                const SizedBox(width: 8),
              ],
              IconButton(
                tooltip: isFlagged ? 'Remove flag' : 'Flag question',
                onPressed: onFlagToggle,
                style: IconButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  foregroundColor: isFlagged
                      ? AdaptiveColors.warning(context)
                      : AdaptiveColors.textSecondary(context),
                  side: BorderSide(
                    color: isFlagged
                        ? AdaptiveColors.warning(context)
                        : AdaptiveColors.divider(context),
                  ),
                ),
                icon: Icon(
                  isFlagged ? Icons.flag_rounded : Icons.flag_outlined,
                ),
              ),
              const SizedBox(width: 8),
              IconButton(
                tooltip: 'Mark for review and continue',
                onPressed: isAnswered ? onMarkForReviewAndNext : null,
                style: IconButton.styleFrom(
                  minimumSize: const Size(48, 48),
                  foregroundColor: AdaptiveColors.warning(context),
                  side: BorderSide(color: AdaptiveColors.divider(context)),
                ),
                icon: const Icon(Icons.bookmark_add_outlined),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: isAnswered
                      ? () {
                          if (isLastQuestion) {
                            onSubmit();
                          } else {
                            onNext();
                          }
                        }
                      : null,
                  icon: Icon(
                    isLastQuestion
                        ? Icons.check_rounded
                        : Icons.arrow_forward_rounded,
                    size: 18,
                  ),
                  label: Text(isLastQuestion ? 'Submit' : 'Next question'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),

          // Question palette button
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onPaletteToggle,
              icon: const Icon(Icons.grid_view_rounded, size: 18),
              label: const Text('Question Palette'),
              style: OutlinedButton.styleFrom(
                side: BorderSide(color: AdaptiveColors.primary(context)),
                foregroundColor: AdaptiveColors.primary(context),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
