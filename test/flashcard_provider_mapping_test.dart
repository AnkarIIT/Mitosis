import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:neet_mitos/core/database/drift_database.dart' as db;
import 'package:neet_mitos/core/providers/content_providers.dart';
import 'package:neet_mitos/core/providers/core_providers.dart';
import 'package:neet_mitos/core/providers/current_user_provider.dart';

void main() {
  test('flashcard providers preserve FSRS and deck metadata', () async {
    final database = db.AppDatabase(NativeDatabase.memory());
    await database.insertFlashcard(
      db.FlashcardsCompanion.insert(
        userId: const Value(1),
        id: 'card-1',
        front: 'Front',
        back: 'Back',
        subject: 'Biology',
        deckId: const Value('deck-1'),
        deckName: const Value('Cell Biology'),
        cardType: const Value('cloze'),
        importance: const Value(4),
        failedReviews: const Value(3),
        fsrsState: const Value('{"state":"review"}'),
        dueAt: DateTime(2020),
        introducedAt: Value(DateTime(2024)),
      ),
    );
    final container = ProviderContainer(
      overrides: [
        databaseProvider.overrideWithValue(database),
        currentLocalUserIdProvider.overrideWith((ref) => 1),
      ],
    );
    addTearDown(() async {
      container.dispose();
      await database.close();
    });

    final allCards = await container.read(flashcardsFromDbProvider.future);
    final dueCards = await container.read(dueFlashcardsProvider.future);

    for (final card in [allCards.single, dueCards.single]) {
      expect(card.fsrsState, '{"state":"review"}');
      expect(card.failedReviews, 3);
      expect(card.deckId, 'deck-1');
      expect(card.deckName, 'Cell Biology');
      expect(card.cardType, 'cloze');
      expect(card.importance, 4);
      expect(card.introducedAt, DateTime(2024));
    }
  });
}
