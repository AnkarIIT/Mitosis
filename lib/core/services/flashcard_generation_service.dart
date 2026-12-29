import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../core/services/ncert_book_catalog.dart';
import '../../core/services/pdf_service.dart';
import '../../core/services/gemini_proxy_service.dart';

/// Progress events emitted while generating flashcards from an NCERT chapter.
class FlashcardGenerationProgress {
  const FlashcardGenerationProgress({
    required this.status,
    this.currentStep,
    this.processed,
    this.total,
    this.lastError,
    this.cards,
  });

  final String status;
  final String? currentStep;
  final int? processed;
  final int? total;
  final String? lastError;
  final List<GeneratedFlashcard>? cards;

  /// True if this progress event contains the final generated cards.
  bool get hasCards => cards != null && cards!.isNotEmpty;
}

/// A single AI-generated flashcard grounded in an NCERT source paragraph.
class GeneratedFlashcard {
  const GeneratedFlashcard({
    required this.front,
    required this.back,
    required this.ncertReference,
    required this.sourcePage,
    this.difficulty = 'Medium',
    this.type = 'definition',
    this.importance = 3,
    this.imageHint,
  });

  final String front;
  final String back;
  final String ncertReference;
  final int sourcePage;
  final String difficulty;
  final String type;
  final int importance;

  /// A short description of a visual that would help recall this card
  /// (e.g. "labelled nephron loop"). Only produced when the user asked for
  /// images; stored so a future image pass can render [Flashcard.imageUrl].
  final String? imageHint;
}

enum FlashcardLanguage { english, hinglish }

enum FlashcardDensity {
  lean(10),
  standard(20),
  deep(30);

  const FlashcardDensity(this.defaultCount);
  final int defaultCount;
}

/// Difficulty the user picked before generating. Drives the prompt rules and
/// becomes the default `difficulty` label on generated cards.
enum FlashcardDifficulty {
  easy('Easy'),
  medium('Medium'),
  hard('Hard');

  const FlashcardDifficulty(this.label);
  final String label;
}

/// Generates NotebookLM-style flashcards from bundled NCERT PDFs.
///
/// Flow:
/// 1. Resolve PDF asset path from chapter/subject
/// 2. Extract chapter text via [PdfService]
/// 3. Segment into paragraphs / key blocks
/// 4. Send NCERT-grounded prompt to [GeminiProxyService]
/// 5. Parse JSON response into [GeneratedFlashcard]s
class FlashcardGenerationService {
  FlashcardGenerationService({
    GeminiProxyService? proxy,
    Future<String> Function(String prompt, String systemPrompt)? directGenerate,
    this.batchSize = 5,
    this.delayBetweenBatchesMs = 1200,
  }) : _proxy = proxy,
       _directGenerate = directGenerate;

  final GeminiProxyService? _proxy;

  /// Direct-Gemini fallback using the user's own API key (used when the shared
  /// proxy is disabled/unreachable). Resolves to the response text.
  final Future<String> Function(String prompt, String systemPrompt)?
  _directGenerate;

  final int batchSize;
  final int delayBetweenBatchesMs;

  /// Whether a generation backend (proxy or direct key) is available.
  bool get _hasBackend =>
      (_proxy?.isConfigured ?? false) || _directGenerate != null;

  /// Generates a new deck from user-provided, already extracted source text.
  /// Content stays on device except for the selected snippets sent to the
  /// configured Gemini backend. The source is never silently described as
  /// NCERT unless the uploaded document itself identifies that source.
  Stream<FlashcardGenerationProgress> generateFromSource({
    required List<PdfParagraph> paragraphs,
    required String sourceName,
    required String subject,
    required String deckName,
    required FlashcardDensity density,
    required FlashcardLanguage language,
    FlashcardDifficulty difficulty = FlashcardDifficulty.medium,
    bool includeImages = false,
    int? requestedCount,
  }) async* {
    if (!_hasBackend) {
      yield const FlashcardGenerationProgress(
        status:
            'Flashcard generation is in beta. Add your Gemini API key in Settings to continue.',
        currentStep: 'ai',
        lastError: 'ai_unavailable',
      );
      return;
    }
    final source = paragraphs
        .where((p) => p.text.trim().length >= 25)
        .toList(growable: false);
    if (source.isEmpty) {
      yield const FlashcardGenerationProgress(
        status:
            'No selectable text was found. This PDF may be scanned; paste text or use a text-based PDF.',
        currentStep: 'extract',
        lastError: 'no_text',
      );
      return;
    }

    final targetCount = (requestedCount ?? density.defaultCount).clamp(4, 50);
    final sections = _sourceSections(source, targetCount);
    if (sections.isEmpty) {
      yield const FlashcardGenerationProgress(
        status:
            'There is not enough readable source text to make useful cards.',
        currentStep: 'segment',
        lastError: 'source_too_short',
      );
      return;
    }

    yield FlashcardGenerationProgress(
      status: 'Building a deck from ${sections.length} source sections…',
      currentStep: 'generate',
      processed: 0,
      total: sections.length,
    );

    final candidates = <GeneratedFlashcard>[];
    final sectionsToUse = sections
        .take(min(sections.length, targetCount))
        .toList();
    final perSection = max(1, (targetCount / sectionsToUse.length).ceil());
    for (var i = 0; i < sectionsToUse.length; i++) {
      final section = sectionsToUse[i];
      final prompt = _buildSourcePrompt(
        sourceName: sourceName,
        subject: subject,
        deckName: deckName,
        section: section,
        count: perSection,
        language: language,
        difficulty: difficulty,
        includeImages: includeImages,
      );
      final raw = await _generateText(prompt, _systemPrompt);
      final parsed = _parseFlashcards(
        raw,
        deckName,
        fallbackPage: section.first.page,
        fallbackSource: sourceName,
        fallbackDifficulty: difficulty.label,
      );
      candidates.addAll(parsed);
      yield FlashcardGenerationProgress(
        status: 'Reading and drafting cards…',
        currentStep: 'generate',
        processed: i + 1,
        total: sectionsToUse.length,
      );
      if (i + 1 < sectionsToUse.length && delayBetweenBatchesMs > 0) {
        await Future<void>.delayed(
          Duration(milliseconds: delayBetweenBatchesMs),
        );
      }
    }

    final unique = _qualityFilter(candidates).take(targetCount).toList();
    if (unique.isEmpty) {
      yield const FlashcardGenerationProgress(
        status:
            'No usable cards passed the quality check. Try a smaller page range or different source.',
        currentStep: 'quality',
        lastError: 'quality_filter_empty',
      );
      return;
    }

    final kept = await _aiQualityFilter(unique);
    yield FlashcardGenerationProgress(
      status:
          'Created ${kept.length} cards from $sourceName. Review them before saving.',
      currentStep: 'done',
      processed: sectionsToUse.length,
      total: sectionsToUse.length,
      cards: kept,
    );
  }

  /// Rewrites a repeatedly missed card using only its existing answer and
  /// source citation, so the alternate phrasing does not introduce new facts.
  Future<GeneratedFlashcard?> rewriteCard({
    required String front,
    required String back,
    required String sourceReference,
    required String type,
    int importance = 3,
    FlashcardLanguage language = FlashcardLanguage.english,
  }) async {
    if (!_hasBackend) return null;
    final languageRule = language == FlashcardLanguage.hinglish
        ? 'Write natural Hinglish while retaining standard science terminology.'
        : 'Write clear, concise English.';
    final response = await _generateText(
      '''Rewrite this flashcard with a clearer retrieval cue, a different angle, or a short mnemonic. Keep exactly the same scientific answer and do not add facts. Return a JSON array with one card and fields front, back, type, importance, difficulty, source, page.
Language: $languageRule
Type: $type
Importance: $importance
Source: $sourceReference
Current front: $front
Current answer: $back''',
      'You improve educational flashcards. Preserve the answer meaning exactly; never invent supporting facts.',
    );
    final cards = _qualityFilter(_parseFlashcards(response, sourceReference));
    if (cards.isEmpty) return null;
    final result = cards.first;
    if (_normalize(result.front) == _normalize(front) &&
        _normalize(result.back) == _normalize(back)) {
      return null;
    }
    return result;
  }

  List<List<PdfParagraph>> _sourceSections(
    List<PdfParagraph> paragraphs,
    int targetCount,
  ) {
    final byPage = <int, List<PdfParagraph>>{};
    for (final paragraph in paragraphs) {
      byPage.putIfAbsent(paragraph.page, () => []).add(paragraph);
    }
    final pages = byPage.keys.toList()..sort();
    if (pages.isEmpty) return const [];
    final targetSections = min(24, targetCount);
    final pagesPerSection = max(1, (pages.length / targetSections).ceil());
    final sections = <List<PdfParagraph>>[];
    for (var i = 0; i < pages.length; i += pagesPerSection) {
      final pageGroup = pages.skip(i).take(pagesPerSection);
      final group = <PdfParagraph>[];
      for (final page in pageGroup) {
        group.addAll(byPage[page]!);
      }
      if (group.isNotEmpty) sections.add(group);
    }
    return sections;
  }

  String _buildSourcePrompt({
    required String sourceName,
    required String subject,
    required String deckName,
    required List<PdfParagraph> section,
    required int count,
    required FlashcardLanguage language,
    FlashcardDifficulty difficulty = FlashcardDifficulty.medium,
    bool includeImages = false,
  }) {
    final firstPage = section.first.page;
    final lastPage = section.last.page;
    final text = section.map((p) => '[p.${p.page}] ${p.text}').join('\n');
    final languageRule = language == FlashcardLanguage.hinglish
        ? 'Write natural Hinglish: simple Hindi grammar with standard English science terms.'
        : 'Write clear, concise English.';
    final difficultyRule = switch (difficulty) {
      FlashcardDifficulty.easy =>
        'Difficulty: Easy. Prefer direct recall — definitions, labelled terms, one-step facts. '
            'Short, unambiguous fronts with obvious answers.',
      FlashcardDifficulty.medium =>
        'Difficulty: Medium. Balance recall with understanding — why/how mechanisms, '
            'comparisons, and short application prompts.',
      FlashcardDifficulty.hard =>
        'Difficulty: Hard. Prefer multi-step reasoning, application to a new situation, '
            'tricky distinctions, and easily-confused concepts. Avoid simple recall.',
    };
    final imageRule = includeImages
        ? '- Some cards should be visual: when the source describes a diagram, figure, '
              'process layout, or table, make a card that tests reading that visual, and add '
              'an "imageHint" field naming the single diagram or figure that would help '
              '(e.g. "labelled structure of nephron"). Do not invent figures the source does '
              'not mention. When a card needs no visual, omit imageHint.\n'
        : '';
    final imageExample = includeImages ? ',"imageHint":"..."' : '';
    return '''
Create up to $count high-value NEET study flashcards from the source excerpt below.
Deck: $deckName
Subject: $subject
Source document: $sourceName
$languageRule

Rules:
- Use only facts explicitly supported by the source. Do not invent page numbers.
- One recall target per card; make the front self-contained and answerable.
- Prefer definitions, why/how mechanisms, comparisons, calculations, or cloze prompts.
- Exclude trivia, vague prompts, duplicates, ambiguous references, and answer leakage.
- Back should explain the answer briefly (normally under 45 words).
- importance is 1 (low) to 5 (high) for NEET relevance. Avoid low-value trivia.
- type must be one of: definition, why, how, compare, calculation, cloze.
- The source page must be an integer from $firstPage to $lastPage, copied from its [p.N] marker.
- $difficultyRule
$imageRule
Return JSON only as an array:
[{"front":"...","back":"...","type":"definition","importance":4,"difficulty":"${difficulty.label}","page":$firstPage$imageExample}]

SOURCE EXCERPT:
"""
$text
"""
''';
  }

  List<GeneratedFlashcard> _qualityFilter(List<GeneratedFlashcard> cards) {
    final unique = <String, GeneratedFlashcard>{};
    for (final card in cards) {
      final front = _normalize(card.front);
      final back = _normalize(card.back);
      if (front.length < 8 || back.length < 2 || card.importance < 2) continue;
      if (front == back || (back.length > 12 && front.contains(back))) continue;
      unique.putIfAbsent(front, () => card);
    }
    return unique.values.toList(growable: false);
  }

  Future<List<GeneratedFlashcard>> _aiQualityFilter(
    List<GeneratedFlashcard> cards,
  ) async {
    if (cards.length < 2) return cards;
    final data = [
      for (var i = 0; i < cards.length; i++)
        {'index': i, 'front': cards[i].front, 'back': cards[i].back},
    ];
    final response = await _generateText(
      '''Review these candidate NEET flashcards. Return JSON only: {"keep":[indexes]}. Remove exact or near duplicates, ambiguous questions, facts unsupported by the supplied answers, trivia, and prompts that reveal the answer. Keep useful cards. Do not rewrite them.
${jsonEncode(data)}''',
      'You are a strict flashcard quality reviewer. Be conservative and never add facts.',
    );
    try {
      final decoded = _decodeJsonLoose(_extractJsonObject(response));
      if (decoded is! Map || decoded['keep'] is! List) return cards;
      final indices = (decoded['keep'] as List)
          .whereType<num>()
          .map((n) => n.toInt())
          .where((n) => n >= 0 && n < cards.length)
          .toSet();
      if (indices.isEmpty) return cards;
      return [
        for (var i = 0; i < cards.length; i++)
          if (indices.contains(i)) cards[i],
      ];
    } catch (_) {
      // A malformed review response must not destroy otherwise valid cards.
      return cards;
    }
  }

  String _extractJsonObject(String input) {
    final start = input.indexOf('{');
    final end = input.lastIndexOf('}');
    if (start < 0 || end <= start)
      throw const FormatException('No JSON object');
    return input.substring(start, end + 1);
  }

  /// Sends [prompt] to whichever backend is available: the shared proxy first
  /// (cache + rate limiting), else the user's direct Gemini key.
  Future<String> _generateText(String prompt, String systemPrompt) async {
    final proxy = _proxy;
    if (proxy != null && proxy.isConfigured) {
      final result = await proxy.generate(
        prompt: prompt,
        systemPrompt: systemPrompt,
      );
      if (result.text.trim().isNotEmpty) return result.text;
      return '';
    }
    final direct = _directGenerate;
    if (direct != null) {
      try {
        return (await direct(prompt, systemPrompt)).trim();
      } catch (e) {
        debugPrint('❌ Direct flashcard generation failed: $e');
        return '';
      }
    }
    return '';
  }

  /// Generates [count] flashcards for the given NCERT chapter.
  ///
  /// Throws if the PDF asset is missing or text extraction fails.
  Stream<FlashcardGenerationProgress> generateFromChapter({
    required String subject,
    required String chapterTitle,
    required int chapterNumber,
    required String classLevel,
    int count = 20,
    String? assetPathOverride,
  }) async* {
    if (count <= 0) {
      yield const FlashcardGenerationProgress(status: 'No cards requested');
      return;
    }

    if (!_hasBackend) {
      yield FlashcardGenerationProgress(
        status:
            'AI flashcard generation requires cloud sync. Please enable it in Settings.',
        currentStep: 'ai',
        lastError: 'ai_unavailable',
      );
      return;
    }

    // 1. Resolve asset path.
    final assetPath =
        assetPathOverride ??
        _resolveAssetPath(subject, chapterNumber, classLevel);
    if (assetPath == null) {
      yield FlashcardGenerationProgress(
        status: 'No bundled NCERT PDF found for this chapter.',
        currentStep: 'resolve',
        lastError: 'asset_missing',
      );
      return;
    }

    // 2. Extract text.
    yield const FlashcardGenerationProgress(
      status: 'Reading NCERT chapter…',
      currentStep: 'extract',
    );

    final fullText = await PdfService.extractTextFromAsset(assetPath);
    if (fullText.isEmpty || fullText.startsWith('Error')) {
      yield FlashcardGenerationProgress(
        status: 'Failed to read the NCERT PDF for this chapter.',
        currentStep: 'extract',
        lastError: 'extraction_failed',
      );
      return;
    }

    // 3. Segment into chunks.
    final paragraphs = PdfService.segmentParagraphs(fullText, 0);
    if (paragraphs.isEmpty) {
      yield const FlashcardGenerationProgress(
        status: 'No readable text found in this chapter.',
        currentStep: 'segment',
      );
      return;
    }

    final chunks = _chunkParagraphs(paragraphs, count);
    final total = chunks.length;

    yield FlashcardGenerationProgress(
      status: 'Generating $total flashcard blocks…',
      currentStep: 'generate',
      processed: 0,
      total: total,
    );

    final results = <GeneratedFlashcard>[];
    var processed = 0;
    var failed = 0;

    for (var i = 0; i < total; i += batchSize) {
      final batch = chunks.skip(i).take(batchSize).toList();

      for (final chunk in batch) {
        processed += 1;

        final prompt = _buildFlashcardPrompt(
          subject: subject,
          chapterTitle: chapterTitle,
          classLevel: classLevel,
          chunk: chunk,
          count: 1,
        );

        final text = await _generateText(prompt, _systemPrompt);
        if (text.isEmpty) {
          failed += 1;
          yield FlashcardGenerationProgress(
            status: 'Generating… ($processed/$total)',
            currentStep: 'generate',
            processed: processed,
            total: total,
            lastError: 'Empty response',
          );
          continue;
        }

        final cards = _parseFlashcards(text, chapterTitle);
        results.addAll(cards);

        yield FlashcardGenerationProgress(
          status: 'Generating… ($processed/$total)',
          currentStep: 'generate',
          processed: processed,
          total: total,
        );
      }

      if (i + batchSize < total && delayBetweenBatchesMs > 0) {
        await Future<void>.delayed(
          Duration(milliseconds: delayBetweenBatchesMs),
        );
      }
    }

    // Deduplicate by front text.
    final unique = <String, GeneratedFlashcard>{};
    for (final card in results) {
      final key = _normalize(card.front);
      if (!unique.containsKey(key)) {
        unique[key] = card;
      }
    }
    final deduped = unique.values.toList();

    if (deduped.isEmpty) {
      yield FlashcardGenerationProgress(
        status: 'No flashcards could be generated. Try another chapter.',
        currentStep: 'done',
        total: total,
        lastError: failed > 0 ? 'generation_failed' : null,
      );
      return;
    }

    yield FlashcardGenerationProgress(
      status: 'Generated ${deduped.length} flashcards from NCERT.',
      currentStep: 'done',
      processed: processed,
      total: total,
      cards: deduped,
    );
  }

  /// Returns the generated flashcards synchronously.
  Future<List<GeneratedFlashcard>> generate({
    required String subject,
    required String chapterTitle,
    required int chapterNumber,
    required String classLevel,
    int count = 20,
    String? assetPathOverride,
  }) async {
    if (!_hasBackend) return const [];

    final cards = <GeneratedFlashcard>[];

    final assetPath =
        assetPathOverride ??
        _resolveAssetPath(subject, chapterNumber, classLevel);
    if (assetPath == null) return cards;

    final fullText = await PdfService.extractTextFromAsset(assetPath);
    if (fullText.isEmpty || fullText.startsWith('Error')) return cards;

    final paragraphs = PdfService.segmentParagraphs(fullText, 0);
    final chunks = _chunkParagraphs(paragraphs, count);

    for (var i = 0; i < chunks.length; i += batchSize) {
      final batch = chunks.skip(i).take(batchSize).toList();

      for (final chunk in batch) {
        final prompt = _buildFlashcardPrompt(
          subject: subject,
          chapterTitle: chapterTitle,
          classLevel: classLevel,
          chunk: chunk,
          count: 1,
        );

        final text = await _generateText(prompt, _systemPrompt);
        if (text.isEmpty) continue;

        final parsed = _parseFlashcards(text, chapterTitle);
        cards.addAll(parsed);
      }

      if (i + batchSize < chunks.length && delayBetweenBatchesMs > 0) {
        await Future<void>.delayed(
          Duration(milliseconds: delayBetweenBatchesMs),
        );
      }
    }

    // Deduplicate.
    final unique = <String, GeneratedFlashcard>{};
    for (final card in cards) {
      final key = _normalize(card.front);
      if (!unique.containsKey(key)) unique[key] = card;
    }

    return unique.values.toList();
  }

  // ─────────────────────────────────────────────────────────────
  // Helpers
  // ─────────────────────────────────────────────────────────────

  String? _resolveAssetPath(
    String subject,
    int chapterNumber,
    String classLevel,
  ) {
    final prefix = classLevel.toLowerCase().contains('12') ? 'le' : 'ke';
    final subjectPrefix = subject.toLowerCase().startsWith('bio')
        ? 'bo'
        : subject.toLowerCase().startsWith('chem')
        ? 'ch'
        : 'ph';
    final padded = chapterNumber.toString().padLeft(3, '0');
    final fileName = '$prefix$subjectPrefix$padded.pdf';

    // Try known paths from the catalog.
    for (final entry in NcertBookCatalog.allEntries) {
      if (entry.assetPath.endsWith(fileName)) return entry.assetPath;
    }

    // Fallback: generic structure.
    final folder = subject.toLowerCase();
    final book = subject.toLowerCase().startsWith('bio')
        ? (classLevel.toLowerCase().contains('12')
              ? 'Biology_Class_12'
              : 'Biology_Class_11')
        : (classLevel.toLowerCase().contains('12')
              ? '${subject}_Class_12_Part_1'
              : '${subject}_Class_11_Part_1');

    return 'assets/ncert_books/$folder/$book/$fileName';
  }

  List<String> _chunkParagraphs(
    List<PdfParagraph> paragraphs,
    int targetCount,
  ) {
    if (paragraphs.isEmpty) return const [];

    final shuffled = List<PdfParagraph>.from(paragraphs)..shuffle(Random());
    final selected = shuffled.take(max(targetCount, 1)).toList();

    return selected.map((p) => p.text).toList();
  }

  String _buildFlashcardPrompt({
    required String subject,
    required String chapterTitle,
    required String classLevel,
    required String chunk,
    required int count,
  }) {
    return '''
Generate exactly $count high-yield NEET flashcard(s) from this $classLevel $subject chapter text.
Chapter: $chapterTitle

TEXT:
"$chunk"

RULES:
- Front: a concise key term, definition, formula, fact, or direct question.
- Back: a short, accurate answer strictly grounded in the provided text.
- Keep back under 40 words.
- Add "Source: NCERT $classLevel $subject, Chapter $chapterTitle, p.<page_estimate>" at the end of the back.

OUTPUT FORMAT (strict JSON array, no markdown):
[
  {
    "front": "...",
    "back": "...",
    "source": "NCERT $classLevel $subject, Chapter $chapterTitle, p.X"
  }
]
''';
  }

  List<GeneratedFlashcard> _parseFlashcards(
    String raw,
    String chapterTitle, {
    int fallbackPage = 0,
    String? fallbackSource,
    String fallbackDifficulty = 'Medium',
  }) {
    String text = raw.trim();

    // Strip markdown fences.
    final fence = RegExp(r'```(?:json)?\s*([\s\S]*?)```');
    final fenceMatch = fence.firstMatch(text);
    if (fenceMatch != null) {
      text = fenceMatch.group(1)!.trim();
    }

    final start = text.indexOf('[');
    final end = text.lastIndexOf(']');
    if (start == -1 || end == -1 || end <= start) return const [];

    final slice = text.substring(start, end + 1);

    Object? decoded;
    try {
      decoded = slice.runes.isEmpty ? null : _decodeJsonLoose(slice);
    } on FormatException {
      return const [];
    }

    if (decoded is! List) return const [];

    final result = <GeneratedFlashcard>[];
    for (final item in decoded) {
      if (item is! Map) continue;
      final front = item['front']?.toString().trim();
      final back = item['back']?.toString().trim();
      final source = item['source']?.toString().trim() ?? '';

      if (front == null || front.isEmpty || back == null || back.isEmpty) {
        continue;
      }

      final pageFromSource = _extractPageNumber(source);
      final page =
          (item['page'] as num?)?.toInt() ??
          (pageFromSource > 0 ? pageFromSource : fallbackPage);

      final difficulty = item['difficulty']?.toString().trim();
      final validDifficulty =
          const {'Easy', 'Medium', 'Hard'}.contains(difficulty)
          ? difficulty!
          : fallbackDifficulty;
      final imageHint = item['imageHint']?.toString().trim();

      result.add(
        GeneratedFlashcard(
          front: front,
          back: back.replaceFirst(RegExp(r'Source:.*$'), '').trim(),
          ncertReference: source.isEmpty
              ? '${fallbackSource ?? chapterTitle}${page > 0 ? ' · p. $page' : ''}'
              : source,
          sourcePage: page,
          difficulty: validDifficulty,
          type: _normalizeType(item['type']?.toString()),
          importance: ((item['importance'] as num?)?.toInt() ?? 3).clamp(1, 5),
          imageHint: (imageHint == null || imageHint.isEmpty)
              ? null
              : imageHint,
        ),
      );
    }

    return result;
  }

  int _extractPageNumber(String source) {
    final match = RegExp(r'p\.?(\d+)', caseSensitive: false).firstMatch(source);
    if (match != null) return int.tryParse(match.group(1) ?? '') ?? 0;
    return 0;
  }

  String _normalizeType(String? value) {
    const valid = {
      'definition',
      'why',
      'how',
      'compare',
      'calculation',
      'cloze',
    };
    final normalized = value?.toLowerCase().trim() ?? '';
    return valid.contains(normalized) ? normalized : 'definition';
  }

  Object _decodeJsonLoose(String input) {
    // Remove control characters that can break jsonDecode.
    final cleaned = input.replaceAll(
      RegExp(r'[\x00-\x08\x0b\x0c\x0e-\x1f]'),
      '',
    );
    return jsonDecode(cleaned);
  }

  static String _normalize(String input) =>
      input.toLowerCase().replaceAll(RegExp(r'\s+'), ' ').trim();

  static const _systemPrompt =
      'You are an expert NEET flashcard creator. Generate concise, NCERT-grounded Q&A pairs. Never hallucinate.';
}
