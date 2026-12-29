import 'package:flutter_test/flutter_test.dart';
import 'package:neet_mitos/core/services/flashcard_generation_service.dart';
import 'package:neet_mitos/core/services/pdf_service.dart';
import 'package:neet_mitos/features/flashcards/create_flashcard_sheet.dart';
import 'package:neet_mitos/features/flashcards/flashcard_draft_provider.dart';
import 'package:neet_mitos/features/flashcards/flashcard_generation_request.dart';

/// One long-enough source paragraph (service drops text under 25 chars).
List<PdfParagraph> _sourceParagraphs() => [
  PdfParagraph(
    page: 1,
    text:
        'Osmosis is the net movement of water molecules through a semipermeable '
        'membrane from a region of lower solute concentration to higher solute '
        'concentration, driven by the water potential gradient across the cell.',
  ),
];

FlashcardGenerationService _serviceWithCapturedPrompts(
  List<String> captured,
  String response,
) {
  return FlashcardGenerationService(
    proxy: null,
    directGenerate: (prompt, _) async {
      captured.add(prompt);
      return response;
    },
    batchSize: 1,
    delayBetweenBatchesMs: 0,
  );
}

const _oneCardJson =
    '[{"front":"What is osmosis?","back":"Net movement of water across a '
    'semipermeable membrane","importance":3}]';

void main() {
  group('FlashcardDraft JSON round-trip', () {
    test('every chosen setting survives save → restore', () {
      final original = FlashcardDraft(
        density: FlashcardDensity.deep,
        difficulty: FlashcardDifficulty.hard,
        includeImages: false,
        language: FlashcardLanguage.hinglish,
        subject: 'Zoology',
        deckName: 'Neural Control',
        sourceMode: FlashcardDraftSource.paste,
        filePaths: ['/a/notes.pdf', '/b/slides.pdf'],
        fileNames: ['notes.pdf', 'slides.pdf'],
        pastedText:
            'The cerebellum coordinates voluntary movement and balance.',
        startPage: 4,
        endPage: 12,
        savedAt: DateTime(2026, 11, 3, 9, 30),
      );

      final restored = FlashcardDraft.fromJson(original.toJson());

      expect(restored.density, FlashcardDensity.deep);
      expect(restored.difficulty, FlashcardDifficulty.hard);
      expect(restored.includeImages, isFalse);
      expect(restored.language, FlashcardLanguage.hinglish);
      expect(restored.subject, 'Zoology');
      expect(restored.deckName, 'Neural Control');
      expect(restored.sourceMode, FlashcardDraftSource.paste);
      expect(restored.filePaths, ['/a/notes.pdf', '/b/slides.pdf']);
      expect(restored.fileNames, ['notes.pdf', 'slides.pdf']);
      expect(restored.pastedText, original.pastedText);
      expect(restored.startPage, 4);
      expect(restored.endPage, 12);
      expect(restored.savedAt, DateTime(2026, 11, 3, 9, 30));
    });

    test('unknown enum values and missing fields fall back to defaults', () {
      final draft = FlashcardDraft.fromJson(const {
        'density': 'Impossible',
        'difficulty': 'Nightmare',
        'language': 'Klingon',
        'sourceMode': 'unknown-mode',
        'savedAt': 'not-a-date',
      });

      expect(draft.density, FlashcardDensity.standard);
      expect(draft.difficulty, FlashcardDifficulty.medium);
      expect(draft.language, FlashcardLanguage.english);
      expect(draft.sourceMode, FlashcardDraftSource.files);
      expect(draft.includeImages, isTrue);
      expect(draft.startPage, 1);
      expect(draft.endPage, isNull);
      expect(draft.savedAt, isNotNull);
    });
  });

  group('expected AI calls', () {
    test('expectedAiCallsFor caps sections at 24 plus one review pass', () {
      expect(expectedAiCallsFor(4), 5);
      expect(expectedAiCallsFor(10), 11);
      expect(expectedAiCallsFor(20), 21);
      expect(expectedAiCallsFor(30), 25); // 24 sections + review
      expect(expectedAiCallsFor(50), 25);
    });

    test(
      'FlashcardGenerationRequest.expectedAiCalls matches the meter math',
      () {
        FlashcardGenerationRequest request(FlashcardDensity density) =>
            FlashcardGenerationRequest(
              sourceMode: FlashcardDraftSource.files,
              filePaths: const [],
              fileNames: const [],
              pastedText: '',
              density: density,
              difficulty: FlashcardDifficulty.medium,
              includeImages: true,
              language: FlashcardLanguage.english,
              subject: 'Biology',
              deckName: 'Deck',
              startPage: 1,
            );

        expect(request(FlashcardDensity.lean).expectedAiCalls, 11);
        expect(request(FlashcardDensity.standard).expectedAiCalls, 21);
        expect(request(FlashcardDensity.deep).expectedAiCalls, 25);
        expect(
          request(FlashcardDensity.standard).expectedAiCalls,
          expectedAiCallsFor(FlashcardDensity.standard.defaultCount),
        );
      },
    );
  });

  group('settings are threaded into the generation prompt', () {
    test('easy difficulty rule reaches the prompt', () async {
      final captured = <String>[];
      final service = _serviceWithCapturedPrompts(captured, _oneCardJson);

      await service
          .generateFromSource(
            paragraphs: _sourceParagraphs(),
            sourceName: 'ch.pdf',
            subject: 'Biology',
            deckName: 'Deck',
            density: FlashcardDensity.lean,
            language: FlashcardLanguage.english,
            difficulty: FlashcardDifficulty.easy,
          )
          .drain<void>();

      expect(captured, isNotEmpty);
      expect(captured.first, contains('Difficulty: Easy'));
      expect(captured.first, isNot(contains('Difficulty: Hard')));
    });

    test('hard difficulty rule reaches the prompt', () async {
      final captured = <String>[];
      final service = _serviceWithCapturedPrompts(captured, _oneCardJson);

      await service
          .generateFromSource(
            paragraphs: _sourceParagraphs(),
            sourceName: 'ch.pdf',
            subject: 'Biology',
            deckName: 'Deck',
            density: FlashcardDensity.lean,
            language: FlashcardLanguage.english,
            difficulty: FlashcardDifficulty.hard,
          )
          .drain<void>();

      expect(captured.first, contains('Difficulty: Hard'));
      expect(captured.first, isNot(contains('Difficulty: Easy')));
    });

    test('includeImages adds the imageHint rule, text-only omits it', () async {
      final withImages = <String>[];
      await _serviceWithCapturedPrompts(withImages, _oneCardJson)
          .generateFromSource(
            paragraphs: _sourceParagraphs(),
            sourceName: 'ch.pdf',
            subject: 'Biology',
            deckName: 'Deck',
            density: FlashcardDensity.lean,
            language: FlashcardLanguage.english,
            includeImages: true,
          )
          .drain<void>();

      final withoutImages = <String>[];
      await _serviceWithCapturedPrompts(withoutImages, _oneCardJson)
          .generateFromSource(
            paragraphs: _sourceParagraphs(),
            sourceName: 'ch.pdf',
            subject: 'Biology',
            deckName: 'Deck',
            density: FlashcardDensity.lean,
            language: FlashcardLanguage.english,
            includeImages: false,
          )
          .drain<void>();

      expect(withImages.first, contains('imageHint'));
      expect(withoutImages.first, isNot(contains('imageHint')));
    });

    test('hinglish language rule reaches the prompt', () async {
      final captured = <String>[];
      await _serviceWithCapturedPrompts(captured, _oneCardJson)
          .generateFromSource(
            paragraphs: _sourceParagraphs(),
            sourceName: 'ch.pdf',
            subject: 'Biology',
            deckName: 'Deck',
            density: FlashcardDensity.lean,
            language: FlashcardLanguage.hinglish,
          )
          .drain<void>();

      expect(captured.first, contains('Hinglish'));
    });
  });

  group('parser honors the selected difficulty as fallback', () {
    test('invalid model difficulty falls back to the chosen level', () async {
      const badDifficulty =
          '[{"front":"What is osmosis?","back":"Water moving across a membrane",'
          '"importance":3,"difficulty":"Nightmare"}]';
      final service = _serviceWithCapturedPrompts(<String>[], badDifficulty);

      final cards = <GeneratedFlashcard>[];
      await for (final progress in service.generateFromSource(
        paragraphs: _sourceParagraphs(),
        sourceName: 'ch.pdf',
        subject: 'Biology',
        deckName: 'Deck',
        density: FlashcardDensity.lean,
        language: FlashcardLanguage.english,
        difficulty: FlashcardDifficulty.hard,
      )) {
        if (progress.hasCards) cards.addAll(progress.cards!);
      }

      expect(cards, hasLength(1));
      expect(cards.single.difficulty, 'Hard');
    });

    test('valid model difficulty is preserved as-is', () async {
      const goodDifficulty =
          '[{"front":"What is osmosis?","back":"Water moving across a membrane",'
          '"importance":3,"difficulty":"Easy"}]';
      final service = _serviceWithCapturedPrompts(<String>[], goodDifficulty);

      final cards = <GeneratedFlashcard>[];
      await for (final progress in service.generateFromSource(
        paragraphs: _sourceParagraphs(),
        sourceName: 'ch.pdf',
        subject: 'Biology',
        deckName: 'Deck',
        density: FlashcardDensity.lean,
        language: FlashcardLanguage.english,
        difficulty: FlashcardDifficulty.hard,
      )) {
        if (progress.hasCards) cards.addAll(progress.cards!);
      }

      expect(cards, hasLength(1));
      expect(cards.single.difficulty, 'Easy');
    });

    test('imageHint from the model is parsed onto the card', () async {
      const withHint =
          '[{"front":"Label the nephron parts?","back":"Glomerulus, tubule, '
          'collecting duct","importance":3,"imageHint":"labelled structure of '
          'nephron"}]';
      final service = _serviceWithCapturedPrompts(<String>[], withHint);

      final cards = <GeneratedFlashcard>[];
      await for (final progress in service.generateFromSource(
        paragraphs: _sourceParagraphs(),
        sourceName: 'ch.pdf',
        subject: 'Biology',
        deckName: 'Deck',
        density: FlashcardDensity.lean,
        language: FlashcardLanguage.english,
        includeImages: true,
      )) {
        if (progress.hasCards) cards.addAll(progress.cards!);
      }

      expect(cards, hasLength(1));
      expect(cards.single.imageHint, 'labelled structure of nephron');
    });
  });

  group('request → draft', () {
    test('toDraft() keeps every setting for a later resume', () {
      final request = FlashcardGenerationRequest(
        sourceMode: FlashcardDraftSource.files,
        filePaths: const ['/x/ch.pdf'],
        fileNames: const ['ch.pdf'],
        pastedText: '',
        density: FlashcardDensity.lean,
        difficulty: FlashcardDifficulty.easy,
        includeImages: false,
        language: FlashcardLanguage.hinglish,
        subject: 'Physics',
        deckName: 'Kinematics',
        startPage: 2,
        endPage: 9,
      );

      final draft = request.toDraft();

      expect(draft.density, FlashcardDensity.lean);
      expect(draft.difficulty, FlashcardDifficulty.easy);
      expect(draft.includeImages, isFalse);
      expect(draft.language, FlashcardLanguage.hinglish);
      expect(draft.subject, 'Physics');
      expect(draft.deckName, 'Kinematics');
      expect(draft.sourceMode, FlashcardDraftSource.files);
      expect(draft.filePaths, ['/x/ch.pdf']);
      expect(draft.fileNames, ['ch.pdf']);
      expect(draft.startPage, 2);
      expect(draft.endPage, 9);
    });
  });
}
