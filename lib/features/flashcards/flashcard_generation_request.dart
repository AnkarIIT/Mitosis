import 'package:flutter/foundation.dart';

import '../../core/services/flashcard_generation_service.dart';
import 'flashcard_draft_provider.dart';

/// Everything the Create Flashcards sheet collected, handed to the generation
/// screen once the student taps **Generate now**.
///
/// File paths are validated to exist by the time this is built, so the
/// generation screen can extract text without re-checking.
@immutable
class FlashcardGenerationRequest {
  const FlashcardGenerationRequest({
    required this.sourceMode,
    required this.filePaths,
    required this.fileNames,
    required this.pastedText,
    required this.density,
    required this.difficulty,
    required this.includeImages,
    required this.language,
    required this.subject,
    required this.deckName,
    required this.startPage,
    this.endPage,
  });

  final FlashcardDraftSource sourceMode;
  final List<String> filePaths;
  final List<String> fileNames;
  final String pastedText;
  final FlashcardDensity density;
  final FlashcardDifficulty difficulty;
  final bool includeImages;
  final FlashcardLanguage language;
  final String subject;
  final String deckName;
  final int startPage;
  final int? endPage;

  /// Rough number of proxy calls this deck will spend, used by the AI-usage
  /// meter before generation starts: one call per source section (capped at
  /// 24, matching `FlashcardGenerationService._sourceSections`) plus the
  /// final quality-review pass.
  int get expectedAiCalls {
    final sections = density.defaultCount < 24 ? density.defaultCount : 24;
    return sections + 1;
  }

  FlashcardDraft toDraft() => FlashcardDraft(
    density: density,
    difficulty: difficulty,
    includeImages: includeImages,
    language: language,
    subject: subject,
    deckName: deckName,
    sourceMode: sourceMode,
    filePaths: filePaths,
    fileNames: fileNames,
    pastedText: pastedText,
    startPage: startPage,
    endPage: endPage,
    savedAt: DateTime.now(),
  );
}
